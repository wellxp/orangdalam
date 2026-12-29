extends SceneTree
const Career=preload("res://src/career.gd")
var errors=0
var checks=0
var scene

func check(condition,title):
	checks+=1
	if not condition:
		errors+=1
		print("FAIL ",title)

func _initialize():
	run.call_deferred()

func click(prefix):
	for button in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if button is Button and button.get_meta("full",button.text).begins_with(prefix):
			button.pressed.emit()
			return
	check(false,"UI "+prefix)

func run():
	var g=Career.new()
	g.d.seed=77
	check(g.d.cash==500000,"initial")
	g.work(1)
	g.work(2)
	g.establish(500000)
	check(g.d.cash==175000 and g.d.fund==500000,"modal")
	var initial=g.d.duplicate(true)
	check(g.bid(g.estimate(g.contract(false),800001,95))!="" and g.d.fund==500000,"pagu")
	check(Career.private_score(1000000,800000,80,100)==85,"score")
	g.d.hour=23
	check(g.bid(g.estimate(g.contract(false),800000,95))!="","deadline")
	for n in [2,3]:
		g.d=initial.duplicate(true)
		g.d.gift=true
		g.bid(g.estimate(g.contract(false),800000,70))
		g.d.project.roll=0
		g.decide(n)
		check(g.d.project.stage=="lost","false promise")
		check(g.decide(n)!="" and g.d.fund==(440000 if n==2 else 490000),"once")
		g.d.inside.traces=[]; g.violate(["Mutasi kas"],1)
		for day in 9: g.sleep_day()
		check(g.d.cases==0 and g.d.case.stage=="exam" and g.barrier()!="","examination opens")
		check(g.reply(0)=="","reply")
		for day in 2: g.sleep_day()
		check(g.d.cases==0 and g.d.case.is_empty(),"one proof is not enough")
	g.d=initial.duplicate(true)
	for i in range(120):
		if g.d.day<g.d.retry: g.sleep_day()
		if g.hurdle()=="": check(g.promote()=="","promotion")
		var job=g.contract(g.d.wins==1)
		while job.gov and g.prepare(job.kind)=="": pass
		check(g.bid(g.estimate(job,job.base if i==0 else int(job.base*.9),95))=="","bid")
		g.decide(0)
		if i==0: check(g.d.project.stage=="sign","winner")
		if g.d.project.stage=="lost":
			g.d.project={}
			g.d.retry=g.d.day+1
			continue
		g.sign_contract()
		if g.d.project.event!="": check(g.respond(0)=="","event")
		check(g.deliver()=="","delivery")
		if i==0:
			check(g.d.fund==150000,"cash")
			check(g.save_game("user://test"),"save")
			g=Career.new()
			check(g.load_game("user://test"),"load")
		for day in 30:
			if not g.d.project.is_empty(): g.sleep_day()
		check(g.d.project.is_empty(),"settled")
		if not g.d.project.is_empty(): break
		if i==0: check(g.d.fund==710000 and g.d.rep==10 and g.wealth()==885000,"settlement")
		if g.d.end!="": break
	check(g.d.end=="Miliarder Arunika","ending")
	print("Clean route ",g.d.wins," projects, ",g.wealth())
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	await process_frame
	check(scene.task.get_parent().get_rect().end.y<=720,"HUD bottom edge")
	print("HUD ",scene.bar.get_parent().get_rect()," ",scene.task.get_parent().get_rect())
	check(scene.walk.has_animation("Armature") and scene.find_children("*","Skeleton3D",true,false).size()==12+scene.street.cars.filter(func(car): return car.key in ["Ojek","Motor","MotorBiru","MotorKurir"]).size(),"rigs and riders")
	var spawn=scene.player.position
	for i in 5:
		scene.player.position=scene.SPOTS[i]+Vector3(1,.12,0)
		var interact=InputEventKey.new()
		interact.keycode=KEY_E
		interact.pressed=true
		scene._unhandled_input(interact)
		check(scene.nearest()==i and scene.overlay.visible,"destination %d"%i)
		scene.close()
	check(not scene.player.test_move(Transform3D(Basis.IDENTITY,Vector3(0,.09,4)),Vector3.BACK*9),"central garden aisle")
	# Check permanent geometry independently of passing traffic. Dynamic
	# vehicle interactions are exercised in street.gd and traffic.gd.
	var pedestrian_mask=scene.player.collision_mask
	scene.player.collision_mask=1
	for side in [-1,1]:
		var path=[Vector2(0,.55),Vector2(0,3),Vector2(11*side,3),Vector2(11*side,.45),Vector2(11*side,3),Vector2(2.82*side,3),Vector2(2.82*side,14.45),Vector2(8*side,14.45),Vector2(8*side,13.5)]
		for j in range(1,path.size()):
			var from=Vector3(path[j-1].x,.09,path[j-1].y)
			var to=Vector3(path[j].x,.09,path[j].y)
			check(not scene.player.test_move(Transform3D(Basis.IDENTITY,from),to-from),"walk %s to %s"%[from,to])
		check(scene.player.test_move(Transform3D(Basis.IDENTITY,Vector3(10*side,.09,-8.65)),Vector3.FORWARD*2),"parked vehicle")
	scene.player.collision_mask=pedestrian_mask
	scene.player.position=spawn
	scene.camera.position=spawn+scene.OFFSET
	check(scene.player.test_move(scene.player.transform,Vector3(0,0,-5)),"collision")
	Input.action_press("ui_right")
	for i in 12: await physics_frame
	check(scene.walk.is_playing(),"walk cycle")
	Input.action_release("ui_right")
	check(scene.player.position.x>0.3,"movement")
	scene.objective()
	click("Kerja")
	scene.objective()
	click("Kerja")
	scene.objective()
	click("Daftar usaha")
	scene.close()
	scene.objective()
	click("Lihat tender")
	click("Paket ATK")
	click("Pemasok utama")
	click("Ajukan")
	click("Tolak")
	click("Tanda")
	click("Beli")
	click("Pulang")
	for i in 3: click("Tidur")
	check(scene.d.fund==710000,"UI settlement")
	scene.phone()
	await process_frame
	await process_frame
	print("Phone ",scene.list.get_global_rect())
	print(checks," checks, ",errors," failures")
	quit(1 if errors else 0)
