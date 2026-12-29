extends SceneTree
# Salaried staff and several active projects.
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

func firm(tier=2,fund=50000000):
	var g=Career.new()
	g.d.merge({"seed":77,"business":true,"jobs":3,"wins":5,"done":5,"rep":60,"fund":fund,"tier":tier},true)
	return g

# Win a contract without depending on the competitors.
func win(g,share=.3,gov=false):
	# Immediate work only, a different kind each time.
	var kind=["laptop","printer","logistik","katering"][g.active().size()]
	var job=g.contract(gov,share,kind)
	var error=g.bid(g.estimate(job,int(job.base*.9),95))
	if error!="": return error
	g.decide(0)
	g.d.project.stage="sign"
	g.sign_contract()
	g.d.project.event=""
	return ""

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func heading() -> String: return scene.list.get_child(0).get_child(0).text

func fits(name):
	for i in 3: await process_frame
	var rect=scene.list.get_global_rect()
	check(rect.position.y>10 and rect.end.y<710,"page fits "+name)

func run():
	# Hiring.
	var g=firm(0)
	check(g.hire("dedi")!="" and g.d.crew.is_empty(),"first tier cannot hire")
	g=firm(2,1000000); check(g.hire("dedi")!="","needs one month of wages")
	g=firm(); var worth=g.wealth()
	check(g.hire("dedi")=="" and g.hire("dedi")!="" and g.d.hour==8 and g.wealth()==worth,"hire once")
	check(g.slots()==2,"operations staff open a slot")
	g.hire("wati"); check(g.slots()==3,"tier limits slots")
	g.d.tier=1; check(g.slots()==2,"second tier has two")
	check(firm().slots()==1,"owner alone runs one")
	# Effects.
	g=firm()
	var job=g.contract(false)
	var plain=g.estimate(job,job.base,95)
	var score=g.evaluate(plain).ranking.filter(func(e): return e.order==0)[0].score
	g.hire("yusuf"); g.hire("joko"); g.d.hour=7
	var helped=g.estimate(job,job.base,95)
	check(helped.cost==roundi(plain.cost*.9575) and helped.profit==plain.profit+plain.cost-helped.cost,"buyer lowers cost")
	check(absf(g.evaluate(helped).ranking.filter(func(e): return e.order==0)[0].score-score-85/15.0)<.001,"tender staff raise score")
	# Three projects at once, with money set aside for each.
	g=firm(); g.hire("wati"); g.hire("putri"); g.d.hour=7
	check(win(g)=="" and g.workload("putri")==1 and g.d.project.buy=="putri","buyer assigned")
	var first=g.d.project
	check(g.reserved()==first.cost,"cost reserved")
	check(win(g,.5)=="" and g.d.project.buy=="","buyer never exceeds capacity")
	check(win(g,.5,true)=="" and g.active().size()==3,"three projects")
	check(win(g)!="","no fourth project")
	check(g.d.fund>=g.reserved(),"every contract can be paid")
	var energy=g.d.energy
	var hour=g.d.hour
	g.focus(first); check(is_same(g.d.project,first) and g.active().size()==3,"focus keeps all")
	for q in g.active():
		g.focus(q)
		var error=g.deliver(true)
		if g.workload("wati")==2 and error!="": check(g.deliver()=="" and g.d.energy==energy-15,"owner takes the third")
		else: check(error=="" and g.d.energy==energy and g.d.hour==hour,"delegated delivery")
	check(g.workload("wati")==2 and g.active().size()==3 and g.d.fund>=0,"operations capacity")
	check(g.dismiss("wati")!="","busy staff stay")
	# Settlement of parked projects, exactly once each, also after loading.
	g.save_game("user://crew")
	for i in 2:
		var copy=Career.new(); copy.load_game("user://crew")
		check(copy.active().size()==3,"parked projects saved")
		var net=copy.wealth()
		for day in 9: copy.sleep_day()
		check(copy.d.wins==8 and copy.active().is_empty() and copy.d.project.is_empty() and copy.wealth()==net,"all settled once %d"%i)
	# Wages.
	g=firm(); g.hire("mira"); worth=g.wealth()
	for i in 29: g.sleep_day()
	check(g.wealth()==worth,"no early payday")
	g.sleep_day(); check(g.d.fund==50000000-2400000 and g.d.crew[0].due==61,"payday")
	for i in 10: g.sleep_day()
	check(g.dismiss("mira")=="" and g.d.fund==50000000-2400000-800000 and g.d.crew.is_empty(),"earned wages on leaving")
	g=firm(); g.hire("mira"); g.d.fund=0
	for i in 30: g.sleep_day()
	check(g.d.arrears==2400000 and g.d.debt==2400000 and g.d.loan.is_empty(),"unpaid wages")
	check(g.hire("dedi")!="" and g.refusal()!="","arrears block hiring and loans")
	g.d.fund=2400000; g.pay_arrears()
	check(g.d.debt==0 and g.d.arrears==0 and g.d.fund==0,"wages caught up")
	g.d.fund=0
	for i in 30: g.sleep_day()
	check(g.restructure()=="" and g.d.loan.rest==2400000 and g.d.arrears==0,"wages can be rescheduled")
	# Forecast.
	g=firm(); g.borrow(1000000); g.hire("mira")
	check(g.bills(7)==0 and g.bills(8)==270000 and g.bills(31)==1080000+2400000,"bills %d"%g.bills(31))
	# Failed bid and cancelled contract leave the others alone.
	g=firm(); g.hire("wati"); win(g); first=g.d.project; win(g,.5)
	check(g.cancel()=="" and is_same(g.d.project,first) and g.active().size()==1,"cancel only one")
	# Interface.
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.d.merge(firm(2,30000000).d,true)
	scene.business(); await fits("business"); click("Staf"); await fits("crew")
	click("Wati"); await fits("candidate"); click("Rekrut")
	check(scene.d.crew.size()==1 and heading()=="Staf","hired in the page")
	click("Wati"); await fits("member")
	scene.tender(false); click("Modal dipakai"); click("Modal dipakai"); await fits("tender")
	var large=scene.game.contract(false).base
	click("Pemasok utama"); await fits("review"); click("Ajukan"); click("Tolak")
	check(scene.d.project.base<large and scene.d.project.share==.3,"smaller contract")
	scene.d.project.stage="sign"; scene.project(); click("Tanda tangan"); scene.d.project.event=""
	win(scene.game,.5,true)
	scene.tenders(); await fits("projects")
	check(heading()=="Proyek aktif  2/3","project list")
	click(scene.game.active()[0].title); await fits("delivery"); click("Serahkan ke Wati")
	check(scene.d.project.stage=="wait" and "Proyek aktif" in scene.goal()[1],"next urgent project in mission")
	scene.objective(); check(scene.d.project.stage=="ship","mission opens it")
	click("Serahkan ke Wati"); check(scene.goal()[0]>=0,"free slot leads to the market")
	scene.sleep_day(); check(heading()=="Proyek aktif  2/3","list after sleeping")
	win(scene.game,.3); scene.game.deliver()
	check("Menunggu" in scene.goal()[1],"all slots busy"); scene.tenders(); await fits("full list")
	print(checks," crew checks, ",errors," failures")
	quit(1 if errors else 0)
