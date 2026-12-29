extends SceneTree
# The third quarter: reachable on foot, useful, and shown on the map.
const Career=preload("res://src/career.gd")
const City=preload("res://src/city.gd")
var checks=0
var errors=0
var scene

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func _initialize(): run.call_deferred()

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func stocked():
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":12,"done":12,"rep":80,"fund":600000000,"cash":5000000,"tier":2},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	var job=g.contract(false,.3); g.bid(g.estimate(job,job.base,95)); g.decide(0); g.d.project.stage="sign"; g.sign_contract(); g.d.project.event="stock"
	return g

func run():
	var g=stocked(); var before=[g.d.project.cost,g.d.project.quality,g.d.project.profit]
	check(g.fetch_stock()=="" and [g.d.project.cost,g.d.project.quality,g.d.project.profit]==before and g.d.hour==9 and g.d.energy==90,"stock in person costs time only")
	check(g.fetch_stock()!="" and g.d.hour==9,"only when stock is short")
	g=stocked(); g.d.energy=5; check(g.fetch_stock()!="" and g.d.project.event=="stock","too tired")
	g=stocked(); g.d.parked=[g.d.project]; g.d.project={}; check(g.fetch_stock()=="" and g.d.parked[0].event=="","parked project")
	g=Career.new(); g.work(2,false); check(g.d.jobs==0 and g.d.cash==650000 and g.audit_book()=="","warehouse work is not Rani's lesson")
	var seen={}
	for x in range(-84,85,3): for z in range(-70,54,3): seen[City.zone(Vector2(x,z))]=true
	check(seen.has("Pusat Kota") and seen.has("Pasar Lama") and seen.has("Kawasan Industri"),"three quarters")

	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	for i in 3: await physics_frame
	# Walk from home to the warehouse and to every side of the quarter.
	var grid=scene.schedule.grid
	for goal in [City.STOPS[11],Vector3(-72.8,0,27.4),Vector3(-79.5,0,30.3),Vector3(-70,0,46),Vector3(-67,0,35),Vector3(-49.9,0,50)]:
		var line=grid.get_id_path(Vector2i((Vector2(0,.5)*2).round()),Vector2i((Vector2(goal.x,goal.z)*2).round()))
		check(line.size()>1,"on foot to %s"%goal)
	for road in City.ROADS:
		var line=City.path(road[2])
		for j in range(1,line.size()):
			for i in range(20,scene.city.footprints.size()):
				var lot=scene.city.footprints[i]
				for k in 41:
					var p=line[j-1].lerp(line[j],k/40.0)
					if lot.grow(road[1]*.5).has_point(p): check(false,"building %s on %s"%[lot,road[0]]); break
	scene.adopt(stocked())
	scene.project(); click("Cari sendiri di Gudang Karya")
	check(scene.nearest()==11 and scene.list.get_child(0).get_child(0).text=="Gudang Karya","travel to the warehouse")
	check("Kawasan Industri" in scene.address.text,"address names the quarter")
	click("Ambil stok sendiri"); check(scene.d.project.event=="" and scene.list.get_child(0).get_child(0).text=="Kirim pesanan","stock found")
	scene.open_service(11); click("Angkut barang"); check(scene.d.cash==5150000,"wage")
	for id in ["karto","hadi"]:
		scene.open_service(11); click("Bicara dengan "+Career.People.PEOPLE[id].name); check(scene.game.acquainted(id),"met "+id)
	# The builders turn to the player and move a hand.
	scene.close()
	var man=scene.city.get_children().filter(func(node): return node.get_script()==preload("res://src/builder.gd"))[0]
	scene.player.position=man.position+Vector3(1.6,.09,1.2)
	for i in 60: man._process(.03); man.talk._process(.03)
	var hand=man.talk.skeleton.find_bone("mixamorig_RightHand")
	var high=(man.talk.skeleton.global_transform*man.talk.skeleton.get_bone_global_pose(hand)).origin.y
	check(absf(angle_difference(man.rotation.y,atan2(1.6,1.2)))<.05,"turns to the player")
	scene.player.position=Vector3(0,.1,.5)
	for i in 120: man._process(.03); man.talk._process(.03)
	var low=(man.talk.skeleton.global_transform*man.talk.skeleton.get_bone_global_pose(hand)).origin.y
	check(high>low+.15 and absf(angle_difference(man.rotation.y,man.home))<.05,"gesture %.2f then rest %.2f"%[high,low])
	print(checks," industry checks, ",errors," failures")
	quit(1 if errors else 0)
