extends SceneTree
# Title screen, the light of the day, whoever opens the door, and the faces.
const Dusk=preload("res://src/dusk.gd")
const Portrait=preload("res://src/portrait.gd")
var checks=0
var failures=0
var scene

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",what)

func _initialize(): run.call_deferred()

func press(from:Node,title:String) -> bool:
	for b in from.find_children("*","Button",true,false):
		if b.text.begins_with(title) or str(b.get_meta("full","")).begins_with(title):
			b.pressed.emit()
			return true
	return false

func run():
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	light()
	faces()
	await door()
	await title()
	print("stage: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)

func light():
	check(Dusk.darkness(9*60)==0 and Dusk.darkness(17*60)==0,"daylight until five")
	check(Dusk.darkness(19*60)==1 and Dusk.darkness(23*60)==1,"night from seven")
	var last=0.0
	for minute in range(12*60,1381,5):
		check(Dusk.darkness(minute)>=last,"never lighter in the evening %d"%minute)
		last=Dusk.darkness(minute)
	var at=Vector3(0,0,3)
	scene.dusk.update(600,false,at)
	var noon=scene.get_node("Sun").light_energy
	check(noon>.65 and not scene.dusk.glow.visible and not scene.dusk.lamps[0].visible,"lamps are off by day")
	scene.dusk.update(1200,false,at)
	check(scene.get_node("Sun").light_energy<noon*.5 and scene.dusk.glow.visible and scene.dusk.lamps[0].visible,"lamps are on at night")
	check(scene.city.kampung.panes.size()>=2 and scene.city.kampung.panes.all(func(p): return p.emission_energy_multiplier>1),"windows shine")
	check(scene.city.lanterns.size()>20,"street lamps found")
	scene.dusk.update(1200,true,at)
	check(is_equal_approx(scene.get_node("Sun").light_energy,noon) and not scene.dusk.lamps[0].visible,"rooms keep their own light")

func faces():
	for id in scene.Career.People.PEOPLE:
		var person=scene.Career.People.PEOPLE[id].name
		check(ResourceLoader.exists(Portrait.model_of(person)),"a face for "+person)
	for id in scene.Career.Election.PEOPLE: check(ResourceLoader.exists(Portrait.model_of(scene.Career.Election.name_of(id))),"a face for "+id)
	for id in scene.Career.CREW: check(ResourceLoader.exists(Portrait.model_of(scene.Career.CREW[id].name)),"a face for "+id)
	var main=["Ibu","Surya","Hendra","Gunawan","Rani","Mega","Lina"].map(func(who): return Portrait.model_of(who))
	for path in main: check(main.count(path)==1,"nobody shares "+path)
	check(Portrait.model_of("Ibu")!="res://assets/district/Character_Female_04.glb","Ibu looks like a mother")

func door():
	var g=scene.Career.new()
	g.d.merge({"seed":5,"name":"Arka","business":true,"tier":1,"fund":500000000,"day":12,"wins":6,"done":6},true)
	scene.adopt(g)
	for id in scene.doors:
		g.d.hour=20
		g.d.inside.mail=[]
		if scene.Career.People.PEOPLE.has(id): g.known(id)
		g.d.errand={"kind":"test","who":id,"label":scene.Career.People.PEOPLE.get(id,{"name":"petugas"}).name,"amount":1000000,"until":99,"purse":g.BUSINESS,"ride":false}
		scene.player.position=scene.spot(102)+Vector3(0,.12,0)
		scene.answer_door()
		check(scene.host.actor!=null and scene.host.lamp.visible,"somebody opens at "+id)
		if not scene.host.actor: continue
		var at=scene.host.actor.position
		var inside=scene.city.kampung.ruko_lots.any(func(lot): return lot.has_point(Vector2(at.x,at.z)))
		check(not inside and at.distance_to(scene.player.position)<2,"visible at the door of "+id)
		scene.player.position+=Vector3(0,0,12)
		scene.answer_door()
		check(scene.host.actor==null,"the door closes at "+id)
	# Officials are not home during working hours.
	g.d.hour=10
	g.d.errand.who="bayu"
	scene.player.position=scene.spot(102)
	scene.answer_door()
	check(scene.host.actor==null,"nobody home at ten")
	g.d.errand.who="surya"
	scene.player.position=scene.spot(102)
	scene.answer_door()
	check(scene.host.actor!=null,"Surya is always home")
	scene.host.watch(scene.player.position+Vector3(4,0,0),scene.player.position)
	check(scene.host.witness!=null,"a neighbour looks")
	g.d.errand={}
	scene.player.position+=Vector3(30,0,0)
	scene.answer_door()
	check(scene.host.witness==null and scene.host.actor==null,"everybody goes home")
	scene.doorstep()

func title():
	var g=scene.Career.new()
	g.d.merge({"seed":5,"name":"Arka","business":true,"day":12,"hour":11},true)
	scene.adopt(g)
	scene.title()
	await process_frame
	var before=[g.d.day,g.d.hour,g.d.minute]
	check(scene.front!=null and not scene.player.visible and not scene.task.is_visible_in_tree(),"only the title")
	for i in 90: await physics_frame
	check([g.d.day,g.d.hour,g.d.minute]==before,"time stands still behind the title")
	for name_of in ["Pengaturan","Kredit dan lisensi","Muat dari slot"]:
		check(press(scene.front,name_of) and scene.overlay.visible,"opens "+name_of)
		await process_frame
		var box=scene.scroll.get_global_rect()
		check(root.get_visible_rect().encloses(box),"fits "+name_of)
		check(press(scene.list,"Kembali") and scene.front!=null and not scene.overlay.visible,"back from "+name_of)
	press(scene.front,"Pengaturan")
	scene.change_text()
	check(scene.front!=null and not scene.task.is_visible_in_tree(),"text size keeps the title")
	scene.settings.text=1.0
	scene.close()
	press(scene.front,"Kredit")
	check(press(scene.list,"Lisensi") and "Godot" in Engine.get_license_text(),"licences")
	scene.close()
	press(scene.front,"Karier baru")
	check(scene.game==g and scene.overlay.visible,"asks before replacing a career")
	press(scene.list,"Batal")
	press(scene.front,"Lanjutkan")
	check(scene.front==null and scene.player.visible and scene.task.is_visible_in_tree() and scene.game==g,"continues the career")
	scene.title()
	press(scene.front,"Karier baru")
	press(scene.list,"Ya, mulai baru")
	check(scene.front==null and scene.game!=g and scene.d.day==1,"a new career")
	scene.title()
	await process_frame
	check(not scene.front.find_children("*","Button",true,false).any(func(b): return b.text=="Lanjutkan"),"nothing to continue")
	press(scene.front,"Karier baru")
	check(scene.front==null,"starts at once")
