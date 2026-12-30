extends SceneTree
# Total of corruption, the inspection it brings, and the two who judge it.
const Career=preload("res://src/career.gd")
const B=preload("res://src/bureau.gd")
var checks=0
var errors=0
var scene

func check(ok,what):
	checks+=1
	if not ok: errors+=1; print("FAIL ",what)

func firm(total=0,tier=2):
	var g=Career.new()
	g.d.merge({"name":"Arka","business":true,"tier":tier,"wins":12,"done":12,"rep":70,"day":50,"crowned":true},true)
	g.move("Uji",g.BUSINESS,20000000000,"Modal uji")
	g.d.patron.asked=[0,1,2,3,4]; g.d.coach.met="self"; g.d.coach.warned=true; g.d.election.stage=""
	g.d.bureau.total=total; g.d.bureau.last=g.d.day
	return g

func job(price:int,profit:int) -> Dictionary: return {"stage":"offer","title":"Taman","no":"P001 Taman","price":price,"base":price,"gov":true,"quality":95,"cost":price-profit,"dp":0,"fee":0,"kind":"taman","profit":profit,"tax":0,"bond":0}

# Small sums are safe, whatever is done with them.
func small():
	for seed in 30:
		var g=firm(900000000); g.d.seed=seed
		for i in 60:
			g.Insider.trace(g,"Memberi uang",["Mutasi kas"],"bayu"); g.Insider.expose(g)
			g.d.inside.mail.clear(); g.sleep_day(); g.d.inside.mail.clear()
			if g.d.end!="": break
		check(B.risk(g)==0 and g.d.case.is_empty() and g.d.cases==0,"below a billion nobody comes")
	var clean=firm(); for i in 100: clean.sleep_day(); clean.d.inside.mail.clear()
	check(B.risk(clean)==0 and clean.d.bureau.total==0,"clean stays at zero")

# The larger the total, the faster it goes. Silence brings it down.
func speed():
	var before=0.0
	for total in [1000000000,10000000000,100000000000]:
		var g=firm(total); check(B.drift(g)>before,"faster at %d"%total); before=B.drift(g)
	var g=firm(5000000000); B.raise(g,40); check(B.risk(g)==40,"raised")
	g.d.day+=B.QUIET+1; check(B.drift(g)<0,"quiet"); g.sleep_day(); check(B.risk(g)==39,"goes down by itself")
	g=firm(5000000000); g.d.election.mine=true; var held=B.drift(g); g.d.election.mine=false; check(held<B.drift(g)*.2,"a mayor of your own slows it")

# A bribe that works raises the contract, and its profit joins the total.
func lucrative():
	var won=0
	for seed in 60:
		var g=firm(); g.d.seed=seed; var q=job(100000000,20000000); g.d.project=q; q.rivals=g.rivals(true,q.base,"taman")
		check(g.decide(2,2,"bayu")=="","bribe")
		if q.price>100000000:
			won+=1; check(q.stage=="sign" and q.price==125000000 and q.profit==45000000 and q.dirty,"contract raised")
			q.stage="wait"; q.due=g.d.day+1; q.merge({"penalty":0,"terms":false,"held":0}); g.sleep_day()
			check(g.d.bureau.total==q.profit,"profit counted %d"%g.d.bureau.total); check(g.audit_book()=="","book")
	check(won>25,"often enough %d"%won)
	var g=firm(); var q=job(100000000,20000000); q.stage="wait"; q.due=g.d.day+1; q.merge({"penalty":0,"terms":false}); g.d.project=q; g.sleep_day(); check(g.d.bureau.total==0 and g.d.wins==13,"honest work is not counted")

func visits():
	var g=firm(4000000000); g.d.bureau.risk=49.5; check(B.reachable(g).is_empty(),"nobody yet")
	g.sleep_day(); check(g.d.bureau.who in B.INSPECTORS and g.d.inside.mail.any(func(m): return m.type=="inspektur"),"the name arrives at half")
	for id in B.INSPECTORS:
		var taken=0
		for seed in 100:
			g=firm(4000000000); g.d.seed=seed; g.d.bureau.risk=60.0; g.d.bureau.who=id; var fund=g.d.fund; var fee=B.price(g,id)
			check(B.bribe(g,id)=="" and g.audit_book()=="","visit")
			if g.d.bureau.risk==0.0: taken+=1; check(g.d.fund==fund-fee and B.open(g)==0 and g.d.bureau.total==4000000000,"paid and closed")
			else: check(g.d.fund==fund and B.risk(g)>=79 and B.tried(g,id) and B.bribe(g,id)!="","refused, money back")
		check(absi(taken-B.odds(g,id))<16,"%s took it %d of 100"%[id,taken])
	check(B.odds(g,"nurul",true)==0,"some cannot be bought")
	g=firm(4000000000); g.d.bureau.risk=60.0; g.d.bureau.who="gatot"; var first=B.price(g,"gatot"); g.d.bureau.paid=2; check(B.price(g,"gatot")>first,"dearer every time")
	g.d.case={"stage":"exam","due":60,"extra":0,"tried":[],"items":[]}; g.d.bureau.paid=0; check(B.price(g,"gatot")==first*2,"twice as much during an inspection"); g.d.case={}
	check(B.study(g,"gatot")=="" and g.d.bureau.known.has("gatot") and B.study(g,"gatot")!="","asked around")
	g=firm(200000000000); g.d.bureau.risk=60.0; g.d.bureau.who="gatot"; check(B.reachable(g)==["harsono"],"too large for an inspector")

# Inspection, prosecutor, judge.
func court():
	var g=firm(4000000000); g.d.bureau.risk=99.9; g.sleep_day(); check(g.d.case.get("stage","")=="exam" and g.barrier()!="","inspection at 100")
	for i in 4: g.d.inside.mail.clear(); g.sleep_day()
	check(g.d.case.stage=="jaksa" and g.d.case.who in B.PROSECUTORS,"silence goes to the prosecutor")
	check(B.lawyer(g)=="" and B.guilt(g)==50 and B.lawyer(g)!="","a lawyer helps")
	for i in 5: g.d.inside.mail.clear(); g.sleep_day()
	check(g.d.case.stage=="sidang" and g.d.case.who in B.JUDGES,"then the judge")
	for i in 6: g.d.inside.mail.clear(); g.sleep_day()
	check(g.d.case.is_empty() and B.open(g)==0 and g.d.business and g.d.end=="","judged, and still in business")
	for stage in ["jaksa","sidang"]:
		for id in (B.PROSECUTORS if stage=="jaksa" else B.JUDGES):
			var free=0
			for seed in 100:
				g=firm(4000000000); g.d.seed=seed; g.d.case={"stage":stage,"who":id,"due":60,"extra":0,"tried":[],"items":[]}; var chance=B.guilt(g)
				check(B.bribe(g,id)=="" and g.audit_book()=="","visit "+id)
				if g.d.case.is_empty(): free+=1; check(g.d.cases==0 and B.open(g)==0 and g.barrier()=="","free to go on")
				else: check(B.guilt(g)>chance,"a refusal weighs")
			check(absi(free-B.odds(g,id))<16,"%s %d of 100"%[id,free])
	# Confessing is the light way.
	g=firm(4000000000); B.begin(g); var fund=g.d.fund; check(g.reply(2)=="" and g.d.cases==0 and g.d.fund==fund-960000000 and g.d.case.is_empty(),"confessed")
	g=firm(4000000000); B.begin(g); g.d.inside.ring={"bayu":{"owed":0,"next":99,"nephew":false,"wage":0}}; fund=g.d.fund; check(g.reply(4)=="" and g.d.fund==fund and g.d.inside.whistle,"named everybody")
	g=firm(4000000000); B.begin(g); B.punish(g,false); check(g.d.cases==1 and g.d.end=="" and g.d.business and g.d.ban==g.d.day+B.BAN,"first ruling")
	g.d.bureau.total+=4000000000; B.begin(g); B.punish(g,false); check(g.d.end=="Harga Sebuah Keputusan" and g.dossier().size()>1,"second ruling")

func saves():
	var g=firm(); g.d.erase("bureau"); g.d.merge({"audit":60,"violations":[{"day":1,"proof":["A","B"]}],"case":{"stage":"ruling","due":51,"items":[]},"cases":1},true); g.d.inside.mail=[{"type":"stage","until":99}]
	check(g.save_game("user://bureau_test"),"saved")
	var n=Career.new(); check(n.load_game("user://bureau_test"),"loaded"); check(n.d.bureau.total==0 and n.d.case.is_empty() and n.d.cases==0 and n.d.inside.mail.is_empty(),"old verdicts dropped"); n.sleep_day()

func large():
	var g=firm(0,3); g.d.wins=30; g.d.rep=90; g.move("Uji",g.BUSINESS,500000000000,"Modal uji"); check(g.promote()=="" and g.d.tier==4,"conglomerate")
	g.d.skills.bangunan=9; var q=g.published(true,1.0,"gedung"); check(q.base>20000000000 and q.title=="Stadion kota" and q.rivals.size()>=2,"stadium of %d"%q.base)
	check(Career.Portal.short(1500000000000)=="1,5 T","trillion")
	g.move("Uji",g.BUSINESS,Career.TRILLION,"Modal uji"); g.sleep_day(); check(g.d.end=="Triliuner Arunika","the last goal"); g.proceed(); g.sleep_day(); check(g.d.end=="","play on")
	g=firm(); q=job(100000000,1); q.stage="fix"; q.dp=50000000000; g.d.project=q; check(g.cancel()=="" and g.d.fund==0 and g.d.arrears==30000000000 and g.audit_book()=="","an advance that is gone becomes debt")

func texts() -> String: return " ".join(scene.list.find_children("*","Label",true,false).map(func(n): return n.text)+scene.list.find_children("*","Button",true,false).map(func(n): return n.get_meta("full",n.text)))
func click(word:String):
	for b in scene.list.find_children("*","Button",true,false):
		if word in b.get_meta("full",b.text): b.pressed.emit(); return
	check(false,"no button "+word+" in "+texts())
func fits(what:String):
	await process_frame; await process_frame; await process_frame
	var room=root.get_visible_rect().size; var size=scene.list.get_combined_minimum_size()
	check(size.x<=room.x-40 and size.y<710,what+" fits %s"%size)

func pages():
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true; root.size=Vector2i(1280,720); root.add_child(scene); await process_frame
	var g=firm(); scene.adopt(g); scene.close(); check(not scene.stain.visible,"nothing to show when clean")
	g=firm(4000000000); g.d.bureau.risk=62.0; g.d.bureau.who="gatot"; scene.adopt(g); scene.close(); check(scene.stain.visible and "4 M" in scene.readings.korupsi[1].text and "62%" in scene.readings.audit[1].text,"both numbers on screen")
	check("inspektur" in scene.goal()[1],"goal points there"); scene.risk_page(); await fits("risk"); click("Datangi Gatot"); await fits("visit"); check("?" in texts(),"unknown odds"); click("Cari tahu"); scene.visit_page("gatot",scene.risk_page); check("85%" in texts(),"odds known")
	click("Bawa uang"); check(scene.d.errand.get("kind","")=="law" and scene.doors.has("gatot"),"carried to his house")
	for id in B.all(): check(scene.doors.has(id),"door of "+id)
	scene.d.hour=20; scene.doorstep(); await fits("door"); click("Masuk ke rumah"); scene.converse(0); await fits("living room"); click("Serahkan amplopnya"); check(scene.d.errand.is_empty(),"handed over"); click("Pamit"); check(scene.office==null,"outside again"); scene.close()
	for stage in ["exam","jaksa","sidang"]:
		g=firm(4000000000); B.begin(g); if stage!="exam": B.advance(g,stage)
		g.d.inside.mail.clear(); scene.adopt(g); scene.case_status(); await fits(stage); check(scene.goal()[1].begins_with(B.NAMES[stage]) or scene.goal()[0]!=-1,"goal "+stage); scene.deeds()
	g=firm(4000000000); B.begin(g); scene.adopt(g); scene.examination(); click("Serahkan dokumen"); check(scene.d.case.stage=="jaksa","answered"); scene.close()
	scene.queue_free(); await process_frame

func run():
	small(); speed(); lucrative(); visits(); court(); saves(); large(); await pages()
	print(checks," bureau checks, ",errors," failures")
	quit(1 if errors else 0)
func _initialize(): run.call_deferred()
