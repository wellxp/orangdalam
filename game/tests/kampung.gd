extends SceneTree
# Kampung streets, riding, the home interior, the full office and difficulty.
const Career=preload("res://src/career.gd")
const Store=preload("res://src/store.gd")
const City=preload("res://src/city.gd")
var scene
var fails=0
var n=0

func check(ok:bool,what:String):
	n+=1
	if ok: return
	fails+=1
	print("FAIL ",what)

func click(prefix:String):
	for item in scene.list.find_children("*","Button",true,false):
		if str(item.get_meta("full",item.text)).begins_with(prefix) and not item.disabled:
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func heading() -> String: return scene.list.get_child(0).get_child(0).text
func steer(goal:Vector3,frames:int) -> bool:
	for k in frames:
		var way=goal-scene.player.position
		way.y=0
		if way.length()<1.6: return true
		scene.drive.advance(1/60.0,way.normalized())
	return false

func _initialize(): run.call_deferred()

func run():
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	for i in 3: await physics_frame
	scene.close()
	var city=scene.city
	# Gangs can be walked from end to end, and no house stands on a road.
	var gangs=city.kampung.gangs
	check(gangs.size()>=4,"gangs %d"%gangs.size())
	for gang in gangs:
		var back=INF
		for lot in city.footprints: if lot.grow(.1).has_point(Vector2(gang.position.x,gang.position.z-.1)): back=lot.position.y
		check(back<INF,"gang in a plot")
		var at=Vector3(gang.position.x,.15,gang.position.z+.2)
		while at.z>back:
			check(not scene.player.test_move(Transform3D(scene.player.basis,at),Vector3.ZERO,null,.001,true),"gang blocked %s"%at)
			at.z-=.5
	for i in city.footprints.size():
		for k in i: check(not city.footprints[i].grow(-.05).intersects(city.footprints[k]),"plots %d %d overlap"%[i,k])
	for body in scene.get_children():
		if body is StaticBody3D and body.get_child(0).shape is BoxShape3D and is_equal_approx(body.get_child(0).shape.size.x,.24) and not is_equal_approx(body.position.z,-.22): check(not city.on_bridge(Vector2(body.position.x,body.position.z)),"pole on a road %s"%body.position)
	# Every stop is still reachable on foot.
	var grid=scene.schedule.grid
	for stop in City.STOPS: check(grid.get_id_path(Vector2i(0,1),Vector2i((Vector2(stop.x,stop.z)*2).round())).size()>0,"walk to %s"%stop)

	# The borrowed motorbike stands by the door from the first day.
	for car in scene.street.cars: car.body.collision_layer=0
	for i in 3: await physics_frame
	scene.player.position=Vector3(-4.6,.15,1.2)
	check(scene.drive.near() and scene.homestead.car==null,"bike at home")
	scene.refresh_exterior_hud(); check("motor pinjaman" in scene.hint_text.text and scene.keycap.text=="F","hint")
	scene.mount(); check(scene.drive.active and scene.get_node("Player/Model").visible,"on the bike")
	check(scene.drive.corners().size()==4,"traffic sees the bike")
	check(steer(Vector3(-4.3,0,2.2),300) and steer(Vector3(-20,0,2.2),900),"along Trunojoyo")
	check(steer(Vector3(-20.6,0,14),900) and steer(Vector3(-2,0,16),900),"round the block")
	var bike=scene.homestead.ride
	check(bike.position.distance_to(scene.player.position)<.2,"bike under the rider")
	scene.mount(); check(not scene.drive.active and bike.position.distance_to(scene.player.position)<3 and scene.player.get_node("Collider").shape is CapsuleShape3D,"parked in the street")
	check(not scene.player.test_move(scene.player.transform,Vector3.ZERO,null,.001,true),"free after getting off")
	scene.mount(); check(scene.drive.active,"on again"); scene.travel(9); check(not scene.drive.active and scene.nearest()==9 and bike.position.distance_to(scene.drive.BIKE)<.01,"fast travel sends the bike home")
	# Walls stop a car and it can always get away.
	scene.d.cash=400000000; scene.d.vehicle="suv"; scene.settle_in()
	check(scene.homestead.car!=null and scene.homestead.ride==scene.homestead.car,"car replaces the bike")
	scene.home(); click("Naik suv"); check(scene.drive.active and not scene.get_node("Player/Model").visible,"in the car")
	check(steer(Vector3(0,0,-14),600),"onto Pakubuwono")
	for k in 400: scene.drive.advance(1/60.0,Vector3(0,0,-1))
	var pinned=scene.player.position
	for lot in city.footprints: check(not lot.grow(-.3).has_point(Vector2(pinned.x,pinned.z)),"car inside a house")
	check(steer(Vector3(0,0,-14),1500),"away from the wall %s"%scene.player.position)
	check(steer(Vector3(19,0,-14),1200),"to the junction")
	for aim in [Vector3(1,0,0),Vector3(0,0,1),Vector3(-1,0,0),Vector3(0,0,-1),Vector3(1,0,1).normalized()]:
		for k in 500: scene.drive.advance(1/60.0,aim)
		var at=scene.player.position
		check(City.LIMIT.has_point(Vector2(at.x,at.z)) and absf(at.y-.1)<.01,"inside the city %s"%at)
	scene.game.sell_vehicle(); scene.settle_in(); check(not scene.drive.active and scene.homestead.car==null and scene.homestead.ride!=null,"sold while driving")
	scene.drive.enter(); scene.d.hour=23; scene.retire(); check(not scene.drive.active and scene.d.hour==7,"night ends the ride")
	scene.close()

	# Home: three stages, a bed that works, one frame per project.
	var parts=[]
	for level in 3:
		scene.d.home=level; scene.d.wins=level*4
		scene.home(); click("Masuk rumah")
		check(scene.office is Store and scene.office.location==Store.HOUSE,"inside home %d"%level)
		parts.append(scene.office.get_child_count())
		scene.player.position=Store.ORIGIN+scene.office.display[0][1]+Vector3.UP*.1
		check(not scene.player.test_move(scene.player.transform,Vector3.ZERO,null,.001,true),"room beside the bed %d"%level)
		scene.office.approach(scene.player.position,0); check(scene.office.target==3,"bed %d"%level)
		scene.converse(3); check(heading()=="Rumah","bed page"); scene.close()
		scene.exit_office(); check(scene.office==null and scene.nearest()==1,"back at the door")
	check(parts[0]<parts[1] and parts[1]<parts[2],"homes fill up %s"%[parts])
	# The office shows everyone who was hired.
	scene.d.premises=2
	for count in 7:
		scene.d.crew=Career.CREW.keys().slice(0,count).map(func(id): return {"id":id,"due":90})
		scene.enter_office(Store.OWN); check(scene.office.workers.size()==count,"%d at work"%count)
		for i in count:
			scene.player.position=Store.ORIGIN+scene.office.desks[i]+Vector3.UP*.1
			check(not scene.player.test_move(scene.player.transform,Vector3.ZERO,null,.001,true),"room before desk %d of %d"%[i,count])
			for k in 5: scene.office.approach(scene.player.position,.1)
			check(scene.office.target==i,"desk %d of %d"%[i,count])
		scene.exit_office()

	# The law: light offences are punished, only grave ones end a career.
	for sample in [[true,3,0,"",3],[false,2,2,"Harga Sebuah Keputusan",7]]:
		var g=Career.new(); g.d.rep=80
		for round in sample[1]:
			g.violate(["A","B"],1,"Uji",sample[0]); g.d.hour=7
			g.d.audit=0; g.d.case={"stage":"ruling","items":g.d.violations,"due":g.d.day,"reply":1}; g.d.violations=[]; g.verdict()
			check(g.d.ban==g.d.day+sample[4],"days closed")
		check(g.d.cases==sample[2] and g.d.end==sample[3] and g.d.verdicts.size()==sample[1] and g.d.rep<80,"law %s"%[sample])
	var mixed=Career.new(); mixed.violate(["A","B"],1,"ringan",true); mixed.violate(["A"],1,"berat")
	mixed.d.case={"stage":"ruling","items":mixed.d.violations,"reply":1}; mixed.verdict(); check(mixed.d.cases==0,"a grave act without proof does not count")
	mixed.d.case={"stage":"exam","items":[{"day":1,"proof":["A"],"act":"x","light":false}],"reply":2}; mixed.verdict(true); check(mixed.d.cases==1,"confessed")
	# Every illegal choice is marked and asks once more.
	for id in Career.News.EVENTS:
		var choices=Career.News.EVENTS[id].choices
		for i in choices.size():
			if not choices[i][2].has("proof"): continue
			scene.adopt(Career.new()); scene.d.business=true; scene.d.fund=90000000; scene.d.news.id=id
			scene.news(); click(choices[i][0]); check(heading()=="Ini melanggar hukum" and scene.d.news.id==id,"warning "+id)
			click("Batal"); check(scene.d.news.id==id and scene.d.inside.traces.is_empty(),"changed my mind "+id)
			click(choices[i][0]); click("Tetap lakukan"); check(scene.d.inside.traces.size()==1 and scene.d.news.id=="","done anyway "+id)
	# Calendar and conversations stay readable with a full book.
	scene.adopt(Career.new()); scene.d.name="Arka"; scene.d.business=true; scene.d.day=26; scene.d.ban=31
	scene.d.crew=Career.CREW.keys().map(func(id): return {"id":id,"due":30}); scene.d.rents={"home":{"id":1,"due":27},"office":{"id":1,"due":28}}
	for size in [1.0,1.5]:
		scene.settings.text=size; scene.rebuild_ui()
		scene.calendar()
		for k in 3: await process_frame
		check(scene.list.find_children("*","GridContainer",true,false)[0].get_child_count()==28 and (size>1 or scene.list.size.y<710),"calendar %d"%scene.list.size.y)
		for beat in scene.Story.BEATS:
			scene.speech(beat.who,scene.Story.body(beat,scene.d))
			for k in 2: await process_frame
			check(scene.list.size.x<=scene.list.custom_minimum_size.x+1 and (size>1 or scene.list.size.y<600),"speech %s %s"%[beat.id,scene.list.size])
	scene.settings.text=1.0; scene.rebuild_ui()
	# Angkot and motorbikes are in traffic, and a blocked driver honks.
	var kinds=scene.street.cars.map(func(c): return c.key)
	for key in ["Angkot","AngkotHijau","Ojek","Motor","MotorBiru","MotorKurir"]: check(key in kinds,"in traffic "+key)
	scene.close(); scene.set_physics_process(false)
	for car in scene.street.cars: if car.key=="Angkot": scene.player.position=Vector3(car.body.position.x+car.heading.x*4.5,.1,car.body.position.z+car.heading.y*4.5)
	var before=scene.street.traffic.honks
	for k in 420: scene.street.advance(1/60.0)
	check(scene.street.traffic.honks>before and scene.street.traffic.honks<before+8,"horn %d"%(scene.street.traffic.honks-before))
	scene.set_physics_process(true)

	# Difficulty: the lesson tender is the same everywhere, then rivals differ.
	var totals=[0,0,0]
	for level in 3:
		var g=Career.new(); g.d.seed=5; g.d.level=level
		check(str(g.rivals(false,800000,"atk"))==str(Career_first()),"first tender at level %d"%level)
		g.d.wins=4
		for day in 20:
			g.d.day=day+1
			for firm in g.rivals(false,50000000,"atk"): totals[level]+=firm.price
		g.d.business=true; g.d.cash=5000000; g.d.home=1; g.d.day=1; g.d.ledger.open=[5000000,0]; g.d.fund=0
		for day in 14: g.sleep_day()
		check(5000000-g.d.cash==g.living_cost()*2 and g.audit_book()=="","living cost at level %d: %d"%[level,5000000-g.d.cash])
		g.d.cash=0; g.d.ledger={"open":[0,g.d.fund],"rows":[],"projects":0}; g.d.stress=0; g.d.living=g.d.day; g.pay_living()
		check(g.d.cash==0 and g.d.stress==(15 if level else 0),"no money for living, level %d"%level)
	check(totals[0]>totals[1] and totals[1]>totals[2],"rivals sharpen %s"%[totals])
	check(Career.new().d.level==0,"old careers stay relaxed")
	scene.adopt(Career.new()); scene.introduce(); check(scene.d.level==1,"new careers are normal")
	click("Kesulitan"); check(scene.d.level==2,"hard"); click("Kesulitan"); check(scene.d.level==0,"relaxed"); click("Mulai")
	scene.settings_page(); click("Kesulitan"); check(scene.d.level==1,"changed later")
	for size in [1.0,1.5]:
		scene.settings.text=size; scene.rebuild_ui()
		for view in [scene.home,scene.settings_page,scene.introduce,scene.menu]:
			view.call()
			for k in 3: await process_frame
			check(scene.overlay.visible and (size>1 or scene.list.size.y<710),"page height %s %d"%[view.get_method(),scene.list.size.y])
	print("kampung: %d checks, %d failures"%[n,fails])
	quit(1 if fails else 0)

func Career_first() -> Array:
	var g=Career.new()
	g.d.seed=5
	return g.rivals(false,800000,"atk")
