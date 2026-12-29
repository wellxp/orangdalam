extends SceneTree
# Points taken straight from the PRD: contacts, phone apps, endings.
const Career=preload("res://src/career.gd")
const Story=preload("res://src/story.gd")
var checks=0
var errors=0
var scene

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func _initialize(): run.call_deferred()

func firm():
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":12,"done":12,"rep":60,"fund":600000000,"cash":5000000,"tier":2,"day":10},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	return g

func friends(g): return Career.People.PEOPLE.keys().filter(func(id): return g.acquainted(id))
func heading() -> String: return scene.list.get_child(0).get_child(0).text
func words() -> String:
	var all=""
	for node in scene.list.find_children("*","",true,false): if "text" in node: all+=node.get_meta("full",node.text)+"\n"
	return all
func click(prefix):
	for item in scene.list.find_children("*","Button",true,false):
		if item.get_meta("full",item.text).begins_with(prefix) or (item.get_child_count()>1 and "text" in item.get_child(1) and item.get_child(1).text==prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func settle(): for i in 3: await process_frame

func readable(name):
	for i in 4: await process_frame
	var panel=scene.scroll.get_global_rect()
	var ok=panel.position.y>=0 and panel.end.y<=720 and panel.position.x>=0 and panel.end.x<=1280
	for item in scene.list.find_children("*","Control",true,false): if item.get_global_rect().end.x>panel.end.x+1: ok=false
	check(ok,"readable %s %s"%[name,panel])

func run():
	# T01: two contacts at the start.
	var g=Career.new(); g.d.seed=5
	check(friends(g)==["ibu","rani"] and g.d.cash==500000 and not g.d.business,"T01")
	g.work(1); g.work(2); g.establish(500000); check(friends(g).size()==2,"work adds nobody")
	var job=g.contract(false); g.bid(g.estimate(job,800000,95))
	var expected=job.rivals.filter(func(rival): return rival.name!="CV Cakrawala").size()+3
	check(friends(g).size()==expected and g.Contact.speaker(g,g.d.project) in friends(g) and not "surya" in friends(g) and not "hendra" in friends(g),"rivals and the buyer after the first bid")
	g=firm(); g.d.news.next=0; g.sleep_day(); check(Career.News.EVENTS[g.d.news.id].who in friends(g),"writer of a message")
	g=firm(); g.d.case={"stage":"ruling","items":[{"day":1,"proof":["a","b"]}],"due":1}; g.verdict(); check(friends(g).size()==2,"a verdict introduces nobody")
	# Epilogue tells the truth about every way to cheat.
	for id in Career.News.EVENTS:
		for i in Career.News.EVENTS[id].choices.size():
			g=firm(); g.d.news.id=id; g.react(id,i)
			var bad=Career.News.EVENTS[id].choices[i][2].has("proof")
			check((Story.conscience(g.d)=="clean")!=bad,"conscience %s %d"%[id,i])
	g=firm(); g.d.story.told["hendra"]=1; check(Story.conscience(g.d)=="secret","money from Hendra")
	g.d.story.bribes=1; g.d.end="Miliarder Arunika"; check("pernah kamu bayar" in Story.epilogue(g.d),"bribe in the epilogue")
	g=firm(); g.d.end="Miliarder Arunika"; check("tanpa pernah membayar" in Story.epilogue(g.d),"clean epilogue")
	g.d.news.seen["jabatan_bayu"]=1; check(not "tanpa pernah membayar" in Story.epilogue(g.d),"Bayu is remembered")
	# FR-08: the legal ending links evidence, decisions and losses.
	g=firm(); g.d.news.id="jabatan_bayu"; g.react("jabatan_bayu",1); g.Insider.expose(g)
	while g.d.case.is_empty(): g.sleep_day()
	g.reply(1); while g.d.cases==0: g.sleep_day()
	g.d.ban=0; job=g.contract(true); g.bid(g.estimate(job,job.base,95)); g.d.project.roll=2; g.decide(2); g.d.inside.traces[-1].proof=["Mutasi kas","Keterangan saksi"]; g.Insider.expose(g); var no=g.People.PEOPLE[g.Contact.speaker(g,g.d.project)].name+" untuk "+g.d.project.no
	g.d.project.stage="ship"; g.d.project.deadline=99
	while g.d.case.is_empty(): g.sleep_day()
	g.reply(2)
	check(g.d.end=="Harga Sebuah Keputusan" and g.d.verdicts.size()==2,"two rulings")
	var file="\n".join(g.dossier())
	for part in ["Beri dukungan dana, Bayu","Keterangan sopir","membantah tuduhan","Memberi uang Rp80.000 kepada "+no,"Mutasi kas, Keterangan saksi","mengakui pelanggaran","Reputasi −25","1 kontrak senilai"]: check(part in file,"dossier: "+part)
	g.save_game("user://prd"); var other=Career.new(); other.load_game("user://prd"); check(other.dossier()==g.dossier(),"dossier is saved")
	var ended=g
	# Agenda.
	g=firm(); g.borrow(100000000); g.hire("mira"); job=g.contract(false,.3); g.bid(g.estimate(job,job.base,95)); g.decide(0); g.d.project.stage="sign"; g.sign_contract(); g.d.ban=30
	var agenda=g.agenda(); check(agenda.size()==4 and range(1,4).all(func(i): return agenda[i-1][0]<=agenda[i][0]),"agenda %s"%[agenda])
	g.d.audit=11; check(g.agenda()==agenda,"audits stay hidden")
	g.d.project.event=""; g.deliver(); check(g.agenda().any(func(entry): return "Pelunasan" in entry[1] and entry[0]==g.d.project.due),"payment date")

	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.phone()
	for key in ["ChatKita","e-Proyek","BizMarket","BankKu","CompanyOS","Kalender"]: check(key in words(),"app "+key)
	check("Beranda" in heading(),"home screen")
	scene.contacts(); check("Ibu  •" in words() and "Rani  •" in words() and not "Dimas" in words() and not "Berikutnya" in words(),"two contacts on screen")
	scene.adopt(firm())
	for step in [["ChatKita","ChatKita"],["e-Proyek","e-Proyek"],["BizMarket","BizMarket"],["BankKu","BankKu"],["CompanyOS","CompanyOS"],["Kalender","Kalender"]]:
		scene.phone(); click(step[0]); check((scene.web.visible and scene.web.gov==(step[0]=="e-Proyek")) if step[0] in ["e-Proyek","BizMarket"] else heading().begins_with(step[1]),"opens "+step[0]+", got "+heading())
	scene.enter_office(4); scene.d.hour=10; scene.sync_clock(); scene.converse(0); check(scene.game.acquainted("wulan") and not scene.game.acquainted("rizal"),"met at the counter"); scene.exit_office()
	for size in [1.0,1.25,1.5]:
		scene.settings.text=size; scene.rebuild_ui()
		scene.adopt(g); scene.phone(); await readable("phone"); scene.calendar(); await readable("calendar"); scene.ride(); await readable("ride"); scene.contacts(); await readable("chat")
		scene.adopt(firm()); for gov in [true,false]: scene.market(gov); await settle(); check(scene.web.links().size()>0 and scene.web.get_child(0).get_global_rect().end.x<=1280 and scene.web.get_child(0).get_global_rect().end.y<=720 and scene.web.body.get_combined_minimum_size().x<=scene.web.body.size.x+1,"site at %s"%size); scene.tender(gov); await readable("card"); check("23.00" in words() and "setelah diterima" in words(),"card shows closing and payment")
		scene.adopt(ended); check("Kerugian" in words() and "Putusan 2" in words(),"ending page"); await readable("ending")
	print(checks," prd checks, ",errors," failures")
	quit(1 if errors else 0)
