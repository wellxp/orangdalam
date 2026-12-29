extends SceneTree
# People inside: what they do, what they want back, traces, the hunt, victims.
const Career=preload("res://src/career.gd")
const Insider=preload("res://src/insider.gd")
const Story=preload("res://src/story.gd")
var scene
var fails=0
var n=0

func check(ok:bool,what:String):
	n+=1
	if ok: return
	fails+=1
	print("FAIL ",what)

func _initialize(): run.call_deferred()

func firm(ring=[]):
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":12,"done":12,"rep":60,"fund":900000000,"cash":5000000,"tier":2,"day":10},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	for field in g.d.skills: g.d.skills[field]=9
	for id in ring:
		g.known(id)
		g.d.inside.ring[id]={"owed":0,"next":99,"nephew":false,"wage":0}
	return g

func fresh_day(g): g.d.hour=8; g.d.energy=100

func click(part:String):
	for button in scene.list.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and part in button.text+button.tooltip_text: button.pressed.emit(); return
	check(false,"button "+part)

func run():
	# Winning people over depends on who they are.
	var g=firm()
	check(Insider.recruit(g,"bayu")!="","strangers do not agree")
	check(Insider.treat(g,"bayu")=="" and g.relation("bayu")>20,"Bayu enjoys a dinner")
	check(Insider.treat(g,"bayu")!="","not two dinners in a row")
	var before=g.d.fund
	check(Insider.treat(g,"wulan")=="" and g.d.fund==before and g.relation("wulan")<20,"Wulan pays for the coffee")
	g.known("sari").rel=90; fresh_day(g)
	check(Insider.odds(g,"sari")==0,"honest people never agree")
	Insider.recruit(g,"sari")
	check(not g.d.inside.ring.has("sari") and g.d.inside.traces.any(func(t): return "Laporan Sari" in t.proof),"an honest official reports it")
	# Relations alone still change nothing.
	g=firm(); var job=g.published(true,1.0,"penerangan"); check(not job.has("modes"),"clean tender")
	check(Insider.refused(g,"steer",job)!="","nobody inside, nothing to arrange")
	# Each way does what it says.
	g=firm(["rizal"]); job=g.published(true,1.0,"penerangan"); var rivals=job.rivals.size()
	check(rivals>1 and Insider.use(g,"steer",job)=="","steer")
	var bent=g.published(true,1.0,"penerangan"); check(bent.rivals.size()==1,"rivals drop out")
	check(g.d.inside.ring.rizal.owed>0 and g.d.inside.traces.size()==1,"a debt and a trace")
	check(Insider.use(g,"steer",bent)!="","only once")
	check("Satu tender" in Insider.refused(g,"leak",bent),"one way per tender"); var other=g.published(true,1.0,"taman"); check("jeda" in Insider.refused(g,"steer",other),"he wants to rest")
	g=firm(["bayu"]); bent=g.published(true,1.0,"penerangan"); check("tidak bisa membantu" in Insider.refused(g,"steer",bent),"Bayu does not write conditions"); check(Insider.use(g,"markup",bent)=="","markup"); bent=g.published(true,1.0,"penerangan")
	check(Insider.limit(bent)==int(bent.base*1.4),"higher ceiling")
	check(g.bid(g.estimate(bent,int(bent.base*1.15),95))=="","bid above the old ceiling")
	check(Insider.modes(g,"taman",true).is_empty() and Insider.modes(g,"penerangan",false).is_empty(),"other tenders untouched")
	g.sleep_day(); check(Insider.modes(g,"penerangan",true).is_empty(),"arranged for one day")
	g=firm(["rizal"]); job=g.published(true,1.0,"penerangan"); Insider.use(g,"leak",job); check(job.rivals[0].name in Insider.whisper(g,job),"the leak names offers")
	check(Insider.helper(firm(["rizal"]),"katering")=="rizal" and Insider.helper(firm(["bayu"]),"katering")=="","town hall reaches every office")
	g=firm(); g.d.skills.bangunan=0; g.d.wins=5; var closed=g.locked("gedung"); job=g.published(true,1.0,"gedung"); Insider.use(g,"flag",job)
	check(closed!="" and g.entry_lock("gedung")=="" and g.entry_lock("renovasi")==g.locked("renovasi"),"a borrowed name opens one kind")
	# Debts of favour.
	g=firm(["bayu"]); g.d.inside.ring.bayu.owed=5000000; g.d.inside.ring.bayu.next=11
	Insider.tick(g); check(not Insider.waits(g,"claim"),"not yet"); g.d.day=11; Insider.tick(g); check(Insider.waits(g,"claim"),"the bill comes")
	var bill={"type":"claim","who":"bayu","kind":"cut","amount":5000000,"until":15}; g.d.inside.mail=[bill]; before=g.d.fund
	check(Insider.answer(g,bill,0)=="" and before-g.d.fund==5000000 and g.d.inside.ring.bayu.owed==0 and g.d.inside.mail.is_empty(),"paid")
	bill={"type":"claim","who":"bayu","kind":"nephew","until":15}; g.d.inside.mail=[bill]; Insider.answer(g,bill,0); g.d.day=g.d.inside.ring.bayu.wage; before=g.d.fund; Insider.tick(g)
	check(before-g.d.fund==Insider.NEPHEW[2],"the nephew draws a wage")
	var betrayed=0
	for i in 60:
		g=firm(["bayu"]); g.d.seed=i; Insider.trace(g,"x",["A"],"bayu"); bill={"type":"claim","who":"bayu","kind":"cut","amount":1,"until":15}; g.d.inside.mail=[bill]; Insider.answer(g,bill,2)
		if g.d.audit>0:
			betrayed+=1
			check(g.d.violations[0].proof.size()==2 and not g.d.inside.ring.has("bayu"),"betrayal gives a witness")
	check(betrayed>10 and betrayed<40,"refusing is a gamble: %d"%betrayed)
	# Traces can be tidied, at a risk.
	var gone=0; var worse=0; var calm=0
	for i in 80:
		g=firm(); g.d.seed=i; Insider.trace(g,"x",["Mutasi kas","Rincian pagu"]); Insider.cover(g,g.d.inside.traces[0],0); calm+=int(g.d.inside.traces.any(func(t): return t.proof.size()>2))
		g=firm(); g.d.seed=i; for k in 5: Insider.trace(g,"z",["A","B"])
		g.d.inside.traces.reverse(); g.d.inside.traces.insert(0,g.d.inside.traces.pop_back()); Insider.trace(g,"x",["Mutasi kas","Rincian pagu"]); Insider.cover(g,g.d.inside.traces[-1],0)
		gone+=int(g.d.inside.traces.size()==5); worse+=int(g.d.inside.traces.size()==6 and g.d.inside.traces[-1].proof.size()==3)
	check(calm==0 and gone>45 and worse>8 and gone+worse==80,"tidy books %d, %d, %d"%[calm,gone,worse])
	var hunted=0
	for i in 80:
		g=firm(); g.d.seed=i; Insider.trace(g,"x",["Keterangan saksi"]); check(Insider.cover(g,g.d.inside.traces[0],0)!="","a witness is no paper"); Insider.cover(g,g.d.inside.traces[0],2); hunted+=int(g.d.audit>0)
	check(hunted>25 and hunted<60,"threats backfire %d"%hunted)
	# The hunt: gossip, press, then the summons.
	g=firm(); g.violate(["A","B"],1); var seen=[]
	while g.d.case.is_empty() and seen.size()<30: g.sleep_day(); seen.append(g.d.inside.mail.map(func(m): return m.type))
	var flat=seen.reduce(func(all,row): return all+row,[])
	check(flat.find("gossip")>=0 and flat.find("press")>flat.find("gossip"),"gossip before the press")
	check(not g.d.case.get("raid",false) and g.d.inside.chase==0,"a small case is a summons")
	g=firm(["bayu"]); for i in 3: Insider.trace(g,"x%d"%i,["A","B"],"bayu")
	Insider.expose(g); while g.d.case.is_empty(): g.sleep_day()
	check(g.d.case.get("raid",false) and g.hush_odds(0)==10 and g.hush_odds(2)==60,"a raid is harder to buy off")
	var small=firm(["bayu"]); for i in 8: Insider.trace(small,"x%d"%i,["Mutasi kas"],"bayu",true)
	Insider.expose(small); while small.d.case.is_empty(): small.sleep_day()
	check(not small.d.case.get("raid",false),"small things do not bring a raid")
	g.reply(0); for i in 3: g.sleep_day()
	check(g.d.cases==1 and g.reachable("bayu")!="" and not g.d.inside.ring.has("bayu"),"the official is held")
	for i in Insider.HELD+1: g.sleep_day()
	check(g.reachable("bayu")=="","and comes back")
	# Naming everyone.
	g=firm(["bayu","agus"]); Insider.trace(g,"x",["A","B"],"bayu"); Insider.expose(g); while g.d.case.is_empty(): g.sleep_day()
	check(g.reply(4)=="" and g.d.inside.ring.is_empty() and g.d.inside.whistle,"names given"); for i in 3: g.sleep_day()
	check(g.d.cases==0 and g.d.verdicts.size()==1 and g.d.verdicts[0].light,"a lighter ruling")
	g.violate(["A","B"],1); while g.d.case.is_empty(): g.sleep_day()
	check(g.reply(4)!="","only once in a career")
	# Victims.
	g=firm(["rizal"]); job=g.published(true,1.0,"penerangan"); Insider.use(g,"steer",job); job=g.published(true,1.0,"penerangan"); g.bid(g.estimate(job,job.base,95)); g.decide(0)
	var q=g.d.project; check(q.stage=="sign","a steered tender is won"); g.sign_contract(); q.event=""
	check(not Insider.can_thin(g,q),"one way per contract"); q.modes=[]; g.d.inside.ring={}; g.known("bayu"); g.d.inside.ring.bayu={"owed":0,"next":99,"nephew":false,"wage":0}
	var cost=q.cost; var gain=q.profit
	check(Insider.thin(g)=="" and q.cost<cost and q.profit-gain==cost-q.cost and Insider.thin(g)!="","cheaper goods, once")
	Insider.delivered(g,q); g.d.day=g.d.inside.harm[0].day; Insider.tick(g)
	check(g.d.inside.harm[0].state=="seen" and Insider.waits(g,"harm"),"somebody gets hurt")
	var hurt=g.d.inside.mail.filter(func(m): return m.type=="harm")[0]; Insider.answer(g,hurt,0); check(g.d.inside.harm[0].state=="fixed","repaired")
	g=firm(); for i in 3: Insider.won(g)
	check(Insider.waits(g,"fall") and Career.People.PEOPLE.tigor.firm in g.d.inside.closed,"Tigor closes")
	for i in 20: check(not g.published(i%2==0,1.0,"furnitur").rivals.any(func(r): return r.name==Career.People.PEOPLE.tigor.firm),"and never bids again"); g.d.day+=1
	# Suspicion climbs in steps.
	g=firm(["bayu","agus"]); check(Insider.stage(g)==0 and Insider.unwilling(g,"agus")=="","quiet"); for i in 3: Insider.trace(g,"x%d"%i,["A","B"],"bayu")
	check(Insider.stage(g)==1,"watched"); Insider.press_on(g); check(Insider.waits(g,"stage"),"somebody warns"); g.d.inside.mail=[]; Insider.press_on(g); check(not Insider.waits(g,"stage"),"one warning")
	var early=Insider.found(g); for i in 3: Insider.trace(g,"y%d"%i,["A","B"],"bayu")
	check(Insider.stage(g)==2 and Insider.found(g)>early*2 and "tidak berani" in Insider.unwilling(g,"agus") and Insider.unwilling(g,"bayu")=="","tapped: Agus hides, Bayu does not")
	var raids=0
	for i in 40:
		g=firm(["bayu"]); g.d.seed=i; for k in 9: Insider.trace(g,"x%d"%k,["A","B"],"bayu")
		for k in 10: if g.d.case.is_empty(): g.sleep_day()
		raids+=int(g.d.case.get("raid",false))
	check(raids>18 and raids<40,"a hundred means a raid within days: %d"%raids)
	g=firm(["bayu"]); for k in 9: Insider.trace(g,"x%d"%k,["A","B"],"bayu")
	Insider.press_on(g); var plea=g.d.inside.mail.filter(func(m): return m.type=="plea"); check(plea.size()==1,"a last chance"); if plea.size()==1 and g.d.audit==0: check(Insider.answer(g,plea[0],0)=="" and g.audit_book()=="" and g.d.inside.confessed,"confess"); g.sleep_day(); check(g.d.case.get("stage","")=="exam","at once"); g.reply(0); for i in 4: g.sleep_day()
	check(g.d.cases==0,"a light ruling")
	# Complaints come together.
	g=firm(); for i in 4: g.d.inside.harm.append({"day":10,"kind":"taman","title":"Taman","cost":1000,"place":8,"state":"wait"})
	Insider.tick(g); var pile=g.d.inside.mail.filter(func(m): return m.type=="harm"); check(pile.size()==1 and "3 pekerjaan lain" in Insider.letter(g,pile[0])[1],"one letter for four"); before=g.d.fund; Insider.answer(g,pile[0],0); check(before-g.d.fund==4000 and g.d.inside.harm.all(func(scar): return scar.state=="fixed"),"all repaired")
	for kind in Career.Catalog.JOBS: if kind in Career.Catalog.kinds(true): check(Insider.HARM.has(kind),"a victim for "+kind)
	# What each of them asks for.
	for pair in [["agus","clean"],["irfan","gift"]]:
		g=firm([pair[0]]); Insider.trace(g,"x",["A","B"],pair[0]); g.d.inside.ring[pair[0]].owed=5000000; var ask={"type":"claim","who":pair[0],"kind":pair[1],"amount":3000000,"until":15}; g.d.inside.mail=[ask]; check(Insider.answer(g,ask,0)=="" and g.d.inside.ring[pair[0]].owed==0 and (g.d.inside.traces[0].proof.size()==1)==(pair[1]=="clean") and g.audit_book()=="",pair[1])
	# Hendra strikes back, but only at those who play his game.
	g=firm(); for i in 60: g.d.day+=1; Insider.strike(g)
	check(not Insider.waits(g,"war"),"clean firms are left alone"); g.d.inside.dirty=2; for i in 60: g.d.day+=1; Insider.strike(g)
	check(Insider.waits(g,"war"),"war")
	for kind in ["poach","file","offer"]:
		for index in 2:
			g=firm(["bayu"]); Insider.trace(g,"x",["A"],"bayu"); var m={"type":"war","kind":kind,"who":"bayu","amount":1000000,"until":15}; g.d.inside.mail=[m]
			check(Insider.answer(g,m,index)=="" and g.d.inside.mail.is_empty() and g.audit_book()=="","war %s %d"%[kind,index])
			if kind=="poach": check(g.d.inside.ring.has("bayu")==(index==0),"loyalty %d"%index)
			if index==1 and kind!="offer": check("Berkas dari Hendra" in g.d.inside.traces[0].proof,"his file "+kind)
	# Every message can be read and ignored.
	for type in ["gossip","press","betray","fall","staff"]:
		g=firm(["bayu"]); g.d.crew=[{"id":Career.CREW.keys()[0],"paid":10}] if Career.CREW is Dictionary else []
		Insider.mail(g,{"type":type,"who":"tigor" if type=="fall" else "bayu","staff":Career.CREW.keys()[0],"amount":1000000}); g.d.day+=5; Insider.tick(g); check(not Insider.waits(g,type),"silence answers "+type)
	# Endings.
	g=firm(); g.d.end="Miliarder Arunika"; check(Story.headline(g.d)=="Miliarder Arunika","clean ending")
	g.d.inside.dirty=1; check(Story.headline(g.d)=="Kaya, tapi Terjerat","entangled"); g=firm(["bayu","agus"]); g.d.end="Miliarder Arunika"; check(Story.headline(g.d)=="Surya Berikutnya" and "Surya" in Story.epilogue(g.d),"the next Surya")
	g.d.inside.whistle=true; check(Story.headline(g.d)=="Saksi Pelapor","whistleblower")
	# Old saves know nothing of this.
	var past=firm(["bayu"]).d.duplicate(true); for key in ["grief","stage","war","confessed"]: past.inside.erase(key)
	past=Career.new().upgrade(past); check(past.inside.war.next==0 and past.inside.ring.has("bayu"),"a save from 0.32")
	var old=firm().d.duplicate(true); old.erase("inside"); check(Career.new().upgrade(old).inside.ring.is_empty(),"old save")
	await pages()
	print("%d insider checks, %d failures"%[n,fails])
	quit(1 if fails>0 else 0)

func fits(what:String):
	for i in 3: await process_frame
	check(scene.list.get_combined_minimum_size().y<710,"%s fits: %d"%[what,scene.list.get_combined_minimum_size().y])

func pages():
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true
	root.size=Vector2i(1280,720)
	root.add_child(scene); await process_frame
	var g=firm(["bayu","rizal"]); scene.adopt(g)
	scene.tender(true,"penerangan"); await fits("tender"); click("Jalan belakang"); await fits("back door")
	click("Minta bocoran"); check("melanggar hukum" in scene.list.get_child(0).get_child(0).text,"warning first"); click("Tetap lakukan"); await fits("after the leak")
	check(g.d.inside.traces.size()==1,"used from the page")
	for id in ["bayu","rizal","agus"]: scene.game.known(id).rel=80; scene.person_page(id); await fits(id)
	scene.business(); await fits("business"); click("Jejak"); await fits("traces"); scene.trace_page(g.d.inside.traces[0]); await fits("one trace")
	for type in ["gossip","press","betray","fall","harm","staff","claim","stage","plea","war"]:
		g.d.inside.harm=[{"day":1,"kind":"penerangan","title":"Lampu jalan","cost":4000000,"place":8,"state":"seen"}]
		for kind in {"claim":["cut","nephew","campaign","squeeze","clean","gift"],"war":["poach","file","offer"]}.get(type,[""]):
			g.d.inside.mail=[]; Insider.mail(g,{"type":type,"kind":kind,"index":0,"level":2,"who":"tigor" if type=="fall" else "bayu","staff":Career.CREW.keys()[0],"amount":1000000})
			check(scene.letter(),"letter "+type+kind); await fits(type+kind)
	g.d.inside.mail=[]
	scene.update_ui(); check(scene.scars.get_child_count()==1,"damage stands in the street"); g.d.inside.harm[0].state="fixed"; scene.update_ui(); await process_frame; check(scene.scars.get_child_count()==0,"and goes away")
	Insider.trace(g,"Naikkan pagu 40%, Lampu jalan",["A","B","C"],"bayu"); Insider.trace(g,"y",["A","B","C"],"bayu"); Insider.expose(g); while g.d.case.is_empty(): g.sleep_day()
	g.d.inside.mail=[]; scene.examination(); await fits("raid"); click("Buka semua nama"); check(g.d.inside.whistle,"named from the page")
	g.d.end="Miliarder Arunika"; scene.ending(); await fits("ending"); check(scene.list.get_child(0).get_child(0).text=="Saksi Pelapor","ending title")
