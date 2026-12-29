extends SceneTree
# The end of the day, the public tender checklist and see-through buildings.
const Career=preload("res://src/career.gd")
var checks=0
var errors=0
var scene

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func _initialize(): run.call_deferred()

func firm(tier=1):
	var g=Career.new()
	g.d.merge({"seed":5,"name":"Arka","business":true,"jobs":3,"wins":12,"done":12,"rep":70,"fund":90000000,"cash":5000000,"tier":tier},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	return g

func heading() -> String: return scene.list.get_child(0).get_child(0).text

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func mine(g,q): return g.evaluate(q).ranking.filter(func(e): return e.order==0)[0].parts

func run():
	# Documents: three of five are ready, the others take an hour each.
	var g=firm()
	var job=g.contract(true,.3)
	var q=g.estimate(job,job.base,95)
	check(q.docs==60 and is_equal_approx(mine(g,q).dokumen,9),"60 percent at first")
	check(g.prepare(job.kind)=="" and g.d.hour==8 and g.d.energy==95 and g.estimate(job,job.base,95).docs==80,"one paper")
	check(g.prepare(job.kind)=="" and g.estimate(job,job.base,95).docs==100 and g.prepare(job.kind)!="" and g.d.hour==9,"complete, no fourth hour")
	check(g.papers("lain")==3,"papers belong to one tender")
	g.d.day+=1; check(g.papers(job.kind)==3,"papers expire with the tender")
	g.d.energy=2; check(g.prepare(job.kind)!="" and g.d.hour==9,"too tired")
	g=firm(); g.hire("mira"); check(g.estimate(job,job.base,95).docs==100,"tender officer completes them")
	# Capacity: people without a project against people needed.
	g=firm(2)
	for pair in [[5000000,1,100.0],[5000001,2,50.0],[100000000,2,50.0],[100000001,3,100.0/3]]:
		job.base=pair[0]
		check(Career.needed(pair[0])==pair[1] and is_equal_approx(g.estimate(job,job.base,95).cap,pair[2]),"capacity at %d"%pair[0])
	g.hire("wati"); check(is_equal_approx(g.estimate(job,job.base,95).cap,100),"crew raises capacity, never above 100")
	g.d.parked=[{"stage":"work"},{"stage":"work"}]; check(is_equal_approx(g.estimate(job,job.base,95).cap,100.0/3),"busy people do not count")
	# Offers made before this rule keep their score.
	q=firm().estimate(job,1000000,95); q.erase("docs"); q.erase("cap"); check(mine(firm(),q).dokumen==15 and mine(firm(),q).kapasitas==10,"old offers")
	var old=firm().d; old.erase("papers"); g=Career.new(); g.d=g.upgrade(old); check(g.papers("seragam")==3 and g.prepare("seragam")=="","old saves")

	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	for i in 3: await physics_frame
	scene.adopt(firm()); scene.close()
	# The clock reaches 23.00 on foot, far from home.
	scene.player.position=scene.landing(8)
	scene.d.hour=22; scene.d.minute=59; scene.d.stress=50; scene.d.energy=10
	for i in 90: scene._physics_process(1.0/60)
	check(scene.d.day==2 and scene.d.hour==7 and scene.d.minute==0 and scene.d.energy==80 and scene.d.stress==35,"home too late")
	check(heading()=="Hari 1 selesai" and scene.player.position.distance_to(scene.landing(1))<.1,"morning at home")
	for i in 60: scene._physics_process(1.0/60)
	check(scene.d.day==2 and scene.d.minute==0,"clock waits for the player")
	click("Mulai hari"); check(not scene.overlay.visible,"day begins")
	# An action that ends at 23.00 finishes first.
	scene.d.hour=19; scene.open_service(11); click("Angkut barang")
	check(scene.d.hour==23 and scene.d.day==2 and scene.overlay.visible,"result is shown first")
	scene.close(); scene._physics_process(.016); check(scene.d.day==3,"then the day ends")
	scene.close()
	scene.d.hour=20; var cash=scene.d.cash; check(scene.game.work(2)!="" and scene.d.cash==cash and scene.d.hour==20,"past midnight is refused free of charge")
	scene.enter_office(8); scene.close(); scene.d.hour=23; scene._physics_process(.016)
	check(scene.d.day==4 and scene.office==null,"rest from inside an office"); scene.close()
	scene.speed_index=2; scene.d.hour=22; scene.d.minute=58
	for i in 200: scene._physics_process(1.0/60)
	check(scene.d.day==5 and scene.d.hour==7,"no day is skipped at 4x"); scene.close()
	# The tender page shows the checklist and prepares it.
	scene.tender(true,"seragam",.3); click("Siapkan rencana kerja"); click("Siapkan jaminan mutu")
	check(scene.game.papers("seragam")==5 and scene.d.hour==9 and not scene.list.get_children().any(func(n): return n is Button and n.text.begins_with("Siapkan")),"checklist page")
	scene.close()
	# Behind every building the player stays visible, in front nothing fades.
	for wall in scene.veil.walls:
		var middle=wall.box.get_center()
		scene.player.position=Vector3(middle.x,.1,wall.box.position.z-.6)
		scene.update_camera(1.0)
		check(wall.alpha<.5 and wall.node.get_surface_override_material(0)!=null,"%s fades"%wall.node.name)
		scene.player.position=Vector3(middle.x,.1,wall.box.end.z+1.2)
		scene.update_camera(1.0)
		check(wall.alpha==1 and wall.node.get_surface_override_material(0)==null,"%s returns"%wall.node.name)
	for k in 12:
		scene.player.position=scene.landing(k); scene.update_camera(1.0)
		check(not scene.veil.walls.any(func(wall): return wall.alpha<1 and wall.box.grow(1).has_point(scene.player.position+Vector3.UP)),"own building solid at the door %d"%k)
	scene.player.position=Vector3(-8,.1,4.2); scene.update_camera(1.0)
	var roof=scene.find_child("Prop_ACUnit",true,false); check(roof!=null and not roof.visible,"roof units fade along")
	scene.player.position=Vector3(0,.1,.5); scene.update_camera(1.0); check(roof.visible,"roof units return")
	var angle=scene.camera.rotation
	scene.player.position=Vector3(8,.1,4.2); scene.update_camera(1.0); check(scene.camera.rotation.is_equal_approx(angle),"camera keeps its angle")
	print(checks," night checks, ",errors," failures")
	quit(1 if errors else 0)
