extends SceneTree
# Twenty kinds of work, ten competitors, and work that takes days.
const Career=preload("res://src/career.gd")
const Catalog=preload("res://src/catalog.gd")
var checks=0
var errors=0
var scene

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func _initialize(): run.call_deferred()

func firm(wins=6):
	var g=Career.new()
	g.d.merge({"seed":77,"business":true,"jobs":3,"wins":wins,"done":wins,"rep":60,"fund":50000000,"tier":1},true)
	return g

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func fits(name):
	for i in 3: await process_frame
	var rect=scene.list.get_global_rect()
	check(rect.position.y>10 and rect.end.y<710,"page fits "+name)

func run():
	check(Catalog.JOBS.size()==20 and Catalog.FIRMS.size()==10,"catalogue size")
	var profiles={}
	for kind in Catalog.JOBS:
		var job=Catalog.JOBS[kind]
		profiles[[job.ratio,job.need,job.work,job.xp,job.risk,job.chance,job.field]]=true
		check(Catalog.FIELDS.has(job.field) and Catalog.RISKS.has(job.risk) and Career.EVENTS.has(job.risk),"valid "+kind)
		# Every kind can be delivered to standard, at a profit, in both markets.
		var g=firm(); g.d.skills[job.field]=5
		var gov=kind in Catalog.PUBLIC_ONLY
		var q=g.estimate(g.contract(gov,1.0,kind),g.contract(gov,1.0,kind).base*9/10,95)
		check(q.need<=95 and q.profit>0 and q.work<q.days,"feasible "+kind)
		check(g.bid(q)=="","affordable "+kind)
		g.decide(0); g.d.project.stage="sign"; g.sign_contract()
		g.d.project.event=job.risk
		check(g.respond(0)=="" and g.d.fund>=g.d.project.cost,"event affordable "+kind)
		g.d.energy=100; g.d.hour=7
		if g.d.project.quality<g.d.project.need: continue
		check(g.deliver()=="","delivery "+kind)
		if job.work>0:
			check(g.d.project.stage=="work" and g.urgent()==null,"work starts "+kind)
			for i in job.work-1: g.sleep_day()
			check(g.d.project.stage=="work","work lasts "+kind)
			g.sleep_day()
		check(g.d.project.stage=="wait" and g.d.project.late==0,"accepted on time "+kind)
		var before=g.d.skills[job.field]
		for i in 24: g.sleep_day()
		check(g.d.skills[job.field]==before+1 and g.d.project.is_empty(),"experience "+kind)
	check(profiles.size()>=18,"kinds differ")
	# Poor work fails when it is finished, not before.
	var g=firm()
	var q=g.estimate(g.contract(false,1.0,"cctv"),g.contract(false,1.0,"cctv").base,70)
	g.bid(q); g.decide(0); g.d.project.stage="sign"; g.sign_contract(); g.d.project.event=""
	g.deliver(); check(g.reserved()==roundi(q.base*.1),"repair money reserved")
	g.sleep_day(); check(g.d.project.stage=="fix" and g.repair()=="" and g.d.project.stage=="wait","repair after work")
	# Locks.
	g=firm(); check("3 proyek" in g.locked("aplikasi") and g.locked("web")!="" and g.locked("laptop")=="","advanced work locked")
	g.d.skills.teknologi=3; check(g.locked("aplikasi")=="" and g.locked("renovasi")!="","experience is per field")
	# The board: stable, at least two open, no repeats on the same day.
	var seen={}
	for day in 60:
		g=firm(); g.d.day=day+1
		for gov in [false,true]:
			var list=g.board(gov)
			check(list==g.board(gov) and list.size()==3 and list.filter(func(kind): return g.locked(kind)=="").size()>=2,"board day %d"%day)
			for kind in list: seen[kind]=true
	check(seen.size()==20,"all kinds appear (%d)"%seen.size())
	for k in Catalog.SERVICES: check(g.board(true,Catalog.SERVICES[k]).all(func(kind): return kind in Catalog.SERVICES[k]),"department %d"%k)
	g=firm(); var kind=g.board(false)[0]
	g.bid(g.estimate(g.contract(false,1.0,kind),g.contract(false,1.0,kind).base,95)); g.d.project={}
	check(not kind in g.board(false) and "besok" in g.bid(g.estimate(g.contract(false,1.0,kind),1000000,95)),"one bid per tender")
	check(g.board(false).size()==2,"other tenders stay open")
	g=Career.new(); check(g.board(false)==["atk"],"first tender is the lesson")
	# Competitors.
	g=firm(); var offers=g.contract(false).rivals
	check(offers==g.contract(false).rivals,"offers stay as published")
	for name in Catalog.FIRMS: g.d.market[name].jobs=[[1,99,0],[1,99,0],[1,99,0]]
	g.d.market["PT Nusa Digital"].jobs=[]
	check(g.bidders(1000000)==["PT Nusa Digital"] and g.contract(false).rivals.size()==1,"busy firms sit out")
	g=firm(); check(not "UD Makmur Jaya" in g.bidders(1000000000) and "PT Mega Niaga" in g.bidders(1000000000),"cash limits firms")
	g=firm(12); check(not "CV Cakrawala" in g.bidders(1000000),"Cakrawala closes in the story")
	g=firm(); q=g.estimate(g.contract(false),g.contract(false).base,70); g.bid(q)
	var load=func(): return Catalog.FIRMS.keys().reduce(func(sum,name): return sum+g.d.market[name].jobs.size(),0)
	g.decide(0); check(g.d.project.stage=="lost" and load.call()==1,"winner takes the work")
	for i in 40: g.sleep_day()
	check(g.d.market["PT Mega Niaga"].cash>Catalog.FIRMS["PT Mega Niaga"].cash,"firms grow")
	# New events.
	for event in ["spec","sick","permit"]:
		for i in 3:
			g=firm(); q=g.estimate(g.contract(false),g.contract(false).base,95); g.bid(q); g.decide(0)
			g.d.project.stage="sign"; g.sign_contract(); g.d.project.event=event
			var day=g.d.day; var hour=g.d.hour; var cost=g.d.project.cost
			check(g.respond(i)=="" and (g.d.project.cost>cost if i==0 else (g.d.hour>hour if i==1 else (g.d.project.quality==85 if event=="spec" else g.d.day==day+1))),"%s choice %d"%[event,i])
	# Saves from before the catalogue.
	g=firm(9); g.d.erase("skills"); g.d.erase("market"); g.d.erase("tried"); g.save_game("user://catalog")
	var old=Career.new(); old.load_game("user://catalog")
	check(old.d.skills.jasa==9 and old.d.market.size()==10 and old.board(false).size()==3,"old save")
	# Interface.
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.d.merge(firm().d,true)
	for pool in [[]]+Catalog.SERVICES.values():
		scene.market(true,pool)
		for i in 3: await process_frame
		check(scene.web.visible and scene.web.links().size()>0 and scene.web.body.get_global_rect().end.x<=1262,"site fits")
	for name in Catalog.JOBS:
		scene.tender(name in Catalog.PUBLIC_ONLY,name)
		await fits(name)
	scene.market(false)
	kind=scene.game.board(false)[0]
	click(Catalog.JOBS[kind].title); click("Pemasok utama"); await fits("review"); click("Ubah")
	check(scene.list.get_child(0).get_child(0).text==Catalog.JOBS[kind].title,"change keeps the tender")
	click("Pemasok utama"); click("Ajukan"); check(scene.d.project.kind==kind,"chosen tender")
	scene.d.project.merge({"stage":"work","ready":3,"deadline":6},true); scene.project(); await fits("work")
	scene.tenders(); await fits("list")
	print(checks," catalog checks, ",errors," failures")
	quit(1 if errors else 0)
