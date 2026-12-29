extends SceneTree
# Homes, vehicles, profit withdrawal, save slots and settings.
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

func firm(cash=0,fund=600000000):
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":12,"done":12,"rep":80,"fund":fund,"cash":cash,"tier":2},true)
	return g

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func heading() -> String: return scene.list.get_child(0).get_child(0).text

# Everything is reachable: inside the screen sideways, and scrollable downwards.
func readable(name):
	for i in 4: await process_frame
	var panel=scene.scroll.get_global_rect()
	var ok=panel.position.y>=0 and panel.end.y<=720 and panel.position.x>=0 and panel.end.x<=1280
	for item in scene.list.get_children():
		var rect=item.get_global_rect()
		if rect.position.x<panel.position.x-1 or rect.end.x>panel.end.x+1: ok=false
		if item is Button and item.get_combined_minimum_size().y>item.size.y+1: ok=false
	if scene.list.size.y>panel.size.y+1 and not scene.scroll.get_v_scroll_bar().visible: ok=false
	check(ok,"readable %s at %d%% %s"%[name,scene.settings.text*100,panel])

func run():
	# Buying is a change of form, minus the loss on resale. T11.
	var g=firm(100000000)
	var worth=g.wealth()
	check(g.buy_home(1)=="" and g.d.cash==25000000 and g.wealth()==worth-3750000,"home at resale value")
	check(g.buy_home(1)!="" and g.buy_home(2)!="" and g.d.cash==25000000,"refusals cost nothing")
	check(g.buy_vehicle("motor")=="" and g.d.cash==10000000 and g.d.vehicle=="motor","motorcycle")
	g.d.cash=500000000; worth=g.wealth()
	check(g.buy_home(2)=="" and g.d.cash==500000000-350000000+71250000 and g.wealth()==worth-17500000,"trade in")
	check(g.buy_vehicle("mobil")=="" and g.buy_vehicle("motor")!="" ,"no downgrade by buying")
	worth=g.wealth()
	check(g.sell_home()=="" and g.sell_vehicle()=="" and g.wealth()==worth and g.d.home==0 and g.d.vehicle=="","sale at book value")
	check(g.sell_home()!="" and g.sell_vehicle()!="","nothing left to sell")
	# Property stays personal.
	g=firm(400000000); var equity=g.equity(); g.buy_home(2)
	check(g.equity()==equity,"home is not business equity")
	# Withdrawal.
	g=firm(0,10000000); worth=g.wealth()
	check(g.withdraw(4000000)=="" and g.d.cash==4000000 and g.d.fund==6000000 and g.wealth()==worth,"withdraw")
	check(g.withdraw(6000001)!="" and g.withdraw(0)!="" and g.withdraw(-5)!="","limits")
	g.borrow(100000000); check(g.spare()==6000000,"borrowed money stays")
	g=firm(0,10000000); var job=g.contract(false,.5)
	g.bid(g.estimate(job,job.base,95)); g.decide(0); g.d.project.stage="sign"; g.sign_contract()
	check(g.spare()==g.d.fund-g.d.project.cost,"contract money stays")
	g=firm(0); g.d.arrears=1; g.d.debt=1; check(g.spare()==0 and g.withdraw(1)!="","arrears block withdrawals")
	# Effects.
	for level in 3:
		g=firm(); g.d.home=level; g.d.stress=90; g.sleep_day()
		check(g.d.stress==90-[20,30,40][level],"sleep at home %d"%level)
	for sample in [["",2,15],["motor",2,10],["mobil",1,10],["suv",1,5]]:
		g=firm(); g.d.vehicle=sample[0]
		job=g.contract(false,.3); g.bid(g.estimate(job,job.base,95)); g.decide(0); g.d.project.stage="sign"; g.sign_contract(); g.d.project.event=""
		check(g.deliver()=="" and g.d.hour==7+sample[1] and g.d.energy==100-sample[2],"delivery by "+sample[0])
	g=firm(400000000); g.buy_home(1); g.d.arrears=1; g.d.debt=700000000; g.d.overdue=1; g.d.day=20; g.liquidate(); g.reopen()
	check(g.d.home==1 and g.d.end=="","home survives liquidation")
	g=firm(); g.d.erase("home"); g.d.erase("vehicle"); g.d.erase("look"); g.save_game("user://property")
	var old=Career.new(); old.load_game("user://property"); check(old.d.home==0 and old.d.vehicle=="" and old.d.look=="01","old save")

	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	await physics_frame
	# The parking place touches no commuter route.
	for p in scene.schedule.roster:
		for route in [p.route,p.lunch]:
			for point in route.get_baked_points(): if absf(point.x)<2.6 and absf(point.z+10.25)<1.35: check(false,"route through parking "+p.person[0])
	scene.d.merge(firm(500000000).d,true)
	scene.home(); click("Rumah dan kendaraan"); click("Rumah sendiri"); click("Beli")
	check(scene.d.home==1 and scene.homestead.decor.get_child_count()>10,"home in the world")
	check(not scene.list.get_children().any(func(n): return n is Button and n.text.begins_with("SUV")),"no cars from the sofa")
	click("Arunika Motor"); check(scene.nearest()==13,"at the dealer"); click("SUV"); click("Beli"); check(scene.homestead.car!=null,"car in the world")
	await physics_frame
	click("Lihat mobil"); scene.player.position.y=.15
	check(not scene.player.test_move(scene.player.transform,Vector3.ZERO,null,.001,true),"free place beside the car")
	check(absf(scene.player.position.z+10.25)<.8 and scene.player.test_move(scene.player.transform,Vector3(-2*signf(scene.player.position.x),0,0)),"car is solid, player on the sidewalk")
	check(not scene.player.test_move(scene.player.transform,Vector3(0,0,-1.2)),"way out")
	scene.assets(); click("Jual kendaraan"); click("Ya"); check(scene.homestead.car==null and scene.player.position.z>-1,"car removed")
	scene.bank(); click("Tarik laba"); check(scene.d.cash>500000000-400000000,"withdraw button")
	# Looks: always one of a kind, whatever is chosen.
	for i in scene.LOOKS.size()+1:
		scene.change_look()
		var keys=scene.street.people.map(func(p): return p.key)
		check(not scene.d.look in keys and scene.player.get_node("Model").get_meta("key")==scene.d.look and is_instance_valid(scene.walk),"look "+scene.d.look)
	scene.close()
	for i in 30: await physics_frame
	# Slots.
	for slot in [1,2,3]: DirAccess.remove_absolute(ProjectSettings.globalize_path(scene.manual_path(slot)+".sav")); DirAccess.remove_absolute(ProjectSettings.globalize_path(scene.manual_path(slot)+".bak"))
	for slot in [1,2,3]:
		scene.d.day=slot*10; scene.slots_page(true); click("Slot %d  •  kosong"%slot)
	scene.d.day=99; scene.d.home=0
	scene.slots_page(true); click("Slot 2"); check(heading()=="Timpa slot 2?","overwriting asks"); click("Batal")
	scene.slots_page(false); check("hari 20" in scene.slot_info(2),"slot summary")
	click("Slot 2"); click("Ya, muat")
	check(scene.d.day==20 and scene.d.home==1 and scene.homestead.shown[0]==1,"slot restores world")
	check(scene.manual_path(1)=="user://test_manual","first slot keeps its file")
	# T15 and the other settings.
	scene.settings_page(); click("Volume"); check(AudioServer.is_bus_mute(0)==false and scene.settings.volume==1.0,"volume up"); click("Volume"); check(AudioServer.is_bus_mute(0),"mute"); click("Volume")
	click("Gerakan kamera"); check(scene.settings.calm,"calm camera")
	scene.close(); scene.player.position=Vector3(3.2,.1,3.2); scene.update_camera(.016)
	var angle=scene.camera.rotation.x
	scene.player.position=Vector3(9,.1,12); scene.update_camera(.016)
	check(is_equal_approx(angle,scene.camera.rotation.x) and scene.camera.is_position_in_frustum(scene.player.position),"steady angle")
	scene.settings.calm=false
	for size in [1.0,1.25,1.5]:
		scene.settings.text=size; scene.rebuild_ui()
		scene.d.merge(firm(500000000).d,true); scene.game.d.home=1; scene.game.d.vehicle="mobil"; scene.game.d.project={}; scene.game.d.parked=[]
		var g2=scene.game
		var pages={"menu":scene.menu,"bank":scene.bank,"business":scene.business,"assets":scene.assets,"home":scene.home,"phone":scene.phone,"crew":scene.crew,"slots":scene.slots_page.bind(true),"settings":scene.settings_page,"tenders":scene.tenders,"market":scene.market.bind(true),"tender":scene.tender.bind(false,"web"),"loan":scene.loan,"terms":scene.confirm_loan.bind(25000000),"journal":scene.journal,"name":scene.introduce,"times":scene.timetable,"vehicle":scene.offer_vehicle.bind("suv"),"member":scene.member_page.bind("wati")}
		for name in pages:
			pages[name].call(); await readable(name)
		var bid=g2.estimate(g2.contract(false),g2.contract(false).base,70)
		scene.confirm_bid(bid); await readable("review")
		g2.d.tried={}; g2.bid(bid)
		scene.project(); await readable("offer")
		g2.decide(0); scene.project(); await readable("result")
		for stage in ["ship","fix","work","wait"]:
			g2.d.project.merge({"stage":stage,"event":"","deadline":3,"due":9,"ready":4},true)
			scene.project(); await readable(stage)
		for event in Career.EVENTS:
			g2.d.project.event=event; scene.incident(); await readable(event)
		g2.d.project={}
		g2.violate(["Mutasi kas","Keterangan saksi","Catatan Surya"],0); g2.d.case={"stage":"exam","items":g2.d.violations}
		scene.examination(); await readable("examination")
		g2.d.case={}; g2.d.violations=[]; g2.d.audit=0
		for beat in Career.Story.BEATS:
			scene.d.story.told={}
			for other in Career.Story.BEATS:
				if other.id==beat.id: break
				scene.d.story.told[other.id]=0
			scene.d.wins=20; scene.d.cases=1; scene.telling=true; scene.tell(true); scene.telling=false
			await readable("story "+beat.id)
		scene.d.end="Miliarder Arunika"; scene.ending(); await readable("ending"); scene.d.end=""
		scene.close()
		for i in 3: await process_frame
		for part in [scene.bar.get_parent(),scene.task.get_parent(),scene.hint,scene.info,scene.pace]:
			var rect=part.get_global_rect()
			check(rect.position.x>=0 and rect.end.x<=1281 and rect.position.y>=0 and rect.end.y<=720,"bar %s %s at %d%%"%[part.name,rect,size*100])
	print(checks," property checks, ",errors," failures")
	quit(1 if errors else 0)
