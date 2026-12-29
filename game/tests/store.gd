extends SceneTree
# Shops, the car dealer, the company office and values that hold all day.
const Career=preload("res://src/career.gd")
const Store=preload("res://src/store.gd")
var checks=0
var errors=0
var scene

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func _initialize(): run.call_deferred()

func firm(fund=90000000):
	var g=Career.new()
	g.d.merge({"seed":5,"name":"Arka","business":true,"jobs":3,"wins":13,"done":13,"rep":60,"fund":fund,"cash":900000000,"tier":1},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	return g

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func heading() -> String: return scene.list.get_child(0).get_child(0).text
func settle(): for i in 3: await physics_frame
func use():
	var e=InputEventKey.new(); e.pressed=true; e.keycode=KEY_E
	scene._unhandled_input(e)

func signed():
	var g=scene.game; var job=g.contract(false,.3,"atk"); g.bid(g.estimate(job,job.base,95)); g.decide(0)
	g.d.project.stage="sign"; g.sign_contract(); g.d.project.event=""

# Can the player walk from the entry to a point? Slides like the real controls.
func stand(point:Vector3,label):
	scene.player.position=scene.Office.ORIGIN+point+Vector3.UP*.08
	await settle()
	check(not scene.player.test_move(scene.player.transform.translated(Vector3.UP*.05),Vector3.ZERO,null,.001,true),"free to stand "+label)

func run():
	# Announced values hold until morning.
	var g=firm(); var value=g.published(false,1.0,"atk").base
	g.d.fund=20000000; g.d.wins=14; check(g.published(false,1.0,"atk").base==value,"value holds")
	g.save_game("user://store"); var copy=Career.new(); copy.load_game("user://store"); check(copy.published(false,1.0,"atk").base==value,"value survives loading")
	g.sleep_day(); check(g.published(false,1.0,"atk").base<value,"new value next day")
	var old=firm().d; old.erase("budget"); g=Career.new(); g.d=g.upgrade(old); check(g.published(true).base>0,"old saves")

	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.adopt(firm())
	# Every shop can be reached, entered and left.
	for k in [Store.WHOLESALE,Store.DEALER]:
		scene.travel(k); await settle(); check(scene.nearest()==k,"at the door %d"%k); scene.close(); use(); click("Masuk  •"); await settle()
		check(scene.office is Store and scene.d.office==k and scene.office.workers.size()==2,"inside %d"%k)
		for i in 2:
			await stand(scene.office.desks[i],"desk %d %d"%[k,i]); use(); check(scene.overlay.visible and heading()==scene.TITLES[k],"clerk %d"%i); scene.close()
		scene.player.position=scene.Office.ORIGIN+Vector3(0,.08,3.4); await settle(); use(); check(scene.office==null and scene.nearest()==k,"back outside %d"%k)
	# Goods bought at the counter.
	scene.adopt(firm()); signed(); var q=scene.d.project
	scene.open_service(Store.WHOLESALE); click("Beli kebutuhan"); check(heading()=="Grosir Hemat","at the wholesaler")
	var rows=scene.list.get_children().filter(func(n): return n is HFlowContainer); check(rows.size()==3 and rows[0].get_child_count()==1,"only its own goods")
	var usual=scene.game.price_at(q,0,"hemat"); var till=scene.d.fund
	rows[0].get_child(0).pressed.emit(); check(absf(till-scene.d.fund-usual*.97)<=1,"3% less in the shop")
	check(q.basket[0].shop=="hemat" and heading()=="Grosir Hemat","bought here")
	scene.open_service(2); click("Beli kebutuhan"); scene.list.get_children().filter(func(n): return n is HFlowContainer)[0].get_child(0).pressed.emit(); check(q.basket[1].shop=="rani","bought from Rani")
	scene.open_service(11); click("Beli kebutuhan"); scene.list.get_children().filter(func(n): return n is HFlowContainer)[0].get_child(0).pressed.emit(); check(q.basket[2].shop=="karya" and scene.game.shopping_for()==null,"bought at the depot")
	check(scene.game.audit_book()=="","books")
	# Remote orders keep the usual price.
	scene.adopt(firm()); signed(); q=scene.d.project; usual=scene.game.price_at(q,0,"rani"); till=scene.d.fund; scene.shopping()
	scene.list.get_children().filter(func(n): return n is HFlowContainer)[0].get_child(0).pressed.emit(); check(till-scene.d.fund==usual,"usual price from afar")
	scene.close()
	# Main screen: facts, marks and hints.
	check(scene.readings.hari[1].text=="Hari %d"%scene.d.day and scene.readings.energi[2].value==scene.d.energy and scene.readings.uang[1].text=="Rp900 jt" and scene.readings.usaha[0].visible,"readings")
	check(scene.tiles.tender.badge=="1" and scene.tiles.bank.badge=="","marks")
	scene.d.day=5; scene.player.position=Vector3(0,.12,2); scene.refresh_exterior_hud()
	scene.travel(6); scene.close(); check(scene.hint.visible and scene.keycap.visible and scene.hint_text.text=="Dinas Pendidikan","E beside a door")
	scene.player.position=Vector3(22,.12,16); scene.refresh_exterior_hud(); check(not scene.hint.visible,"quiet elsewhere")
	var front=scene.d.project; scene.refresh_marks(); check(is_same(front,scene.d.project),"marks change nothing")
	# Cars.
	scene.enter_office(Store.DEALER); await settle()
	for i in 2:
		await stand(scene.office.display[i][1],"car %d"%i); check("Lihat" in scene.office.approach(scene.player.position,0),"car hint"); use(); check(heading()==["Mobil keluarga","SUV"][i],"car page %d"%i); scene.close()
	scene.player.position=scene.Office.ORIGIN+scene.office.display[0][1]+Vector3.UP*.08; await settle(); use(); click("Beli  •")
	check(scene.d.vehicle=="mobil" and scene.office==null and scene.homestead.car!=null and heading()=="Rumah dan kendaraan","car delivered home")
	scene.enter_office(Store.DEALER); scene.converse(0); click("SUV"); click("Kembali"); check(heading()=="Arunika Motor","back to the clerk")
	click("SUV"); click("Sewa"); check(scene.game.ride()=="suv" and scene.office==null,"rented in the showroom")
	# The company office.
	check(not scene.enterable(Store.OWN),"no office yet"); scene.enter_office(Store.OWN); check(scene.office==null,"stays outside")
	for level in [1,2]:
		scene.adopt(firm(900000000)); scene.d.tier=2; scene.game.buy_office(level); scene.sync_clock(); scene.homestead.nameplate(level,"Arka")
		scene.travel(Store.OWN); await settle(); check(scene.nearest()==Store.OWN and not scene.player.test_move(scene.player.transform,Vector3.ZERO,null,.001,true),"own door %d"%level)
		scene.close(); use(); check(heading()=="Kantor Arka","own page"); click("Masuk  •"); await settle(); check(scene.office!=null and scene.office.workers.is_empty(),"empty office")
		scene.exit_office(); scene.game.hire("wati"); scene.game.hire("mira"); scene.premises(); click("Pergi ke kantor"); await settle()
		check(scene.office.workers.size()==2,"staff at work"); await stand(scene.office.desks[0],"own desk"); use(); check(heading()=="Wati  /  Operasional","talk to staff "+heading()); scene.close()
		check(scene.d.office==Store.OWN and scene.world_position().distance_to(scene.spot(Store.OWN))<.2,"saved place")
		var saved=scene.game; scene.adopt(saved); check(scene.office is Store,"returns to the office")
	print(checks," store checks, ",errors," failures")
	quit(1 if errors else 0)
