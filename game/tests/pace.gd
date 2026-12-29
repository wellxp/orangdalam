extends SceneTree
# 0.36: Surya's money, sleep at home, the evening page, near misses, the
# moving town, steps, achievements and endings.
const Career=preload("res://src/career.gd")
const Story=preload("res://src/story.gd")
const Insider=Career.Insider
const Patron=Career.Patron
const Town=Career.Town
var checks=0
var errors=0
var scene

func check(ok,what):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",what)

func firm(tier=0):
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":4,"done":4,"rep":40,"fund":[3000000,60000000,900000000][tier],"cash":500000,"tier":tier,"day":20},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	g.d.story.told={"prolog":0,"rani":0,"usaha":0,"nama":0,"map":0,"pajak":0,"seret":0}
	for field in g.d.skills: g.d.skills[field]=9
	g.d.goals.ready=true
	g.d.news.next=999
	g.d.dilemma.next=999
	return g

func find(g,type:String):
	for m in g.d.inside.mail: if m.type==type: return m
	return null

func texts() -> String:
	var found=[]
	for node in scene.list.find_children("*","",true,false): if node is Label or node is Button: found.append(node.text)
	return "\n".join(found)

func click(prefix:String):
	for b in scene.list.find_children("*","Button",true,false):
		if (b.text+" "+" ".join(b.find_children("*","Label",true,false).map(func(l): return l.text))).strip_edges().begins_with(prefix):
			b.pressed.emit()
			return
	check(false,"button "+prefix)

func heading() -> String: return scene.list.get_child(0).get_child(0).text

func fits(what:String):
	for i in 3: await process_frame
	check(scene.scroll.get_child(0).size.y<=scene.scroll.size.y+1,"%s fits (%d of %d)"%[what,scene.scroll.get_child(0).size.y,scene.scroll.size.y])

func patron():
	for tier in 3:
		var g=firm(tier); g.sleep_day()
		var m=find(g,"modal"); check(m!=null and m.amount==Patron.LOAN[tier],"offer %d"%tier)
		var worth=g.wealth(); var fund=g.d.fund; var bond=g.relation("bayu")
		check(Insider.answer(g,m,0)=="" and g.d.fund==fund+m.amount and g.d.patron.debt==Patron.owed(m.amount),"money first")
		check(g.wealth()==worth-(Patron.owed(m.amount)-m.amount),"the debt counts against wealth")
		check(g.relation("bayu")==bond+25 and g.audit_book()=="","introductions and book")
		g.sleep_day(); check(find(g,"modal")==null,"offered once per size")
	# Paid by hand, extended twice, seized, or worked off.
	var g=firm(1); g.sleep_day(); Insider.answer(g,find(g,"modal"),0)
	while find(g,"tagih")==null and g.d.day<80: g.sleep_day()
	check(g.d.day==g.d.patron.due,"bill on the day it was promised")
	var bill=find(g,"tagih")
	check(Career.Errand.by_hand(bill) and Career.Errand.for_letter(g,bill).who=="surya","carried to his home")
	check(Career.Errand.start(g,Career.Errand.for_letter(g,bill))=="" and Career.Errand.hand_over(g,false).error=="" and g.d.patron.debt==0 and g.d.patron.settled==1 and find(g,"tagih")==null,"settled")
	for refuse in [false,true]:
		g=firm(1); g.sleep_day(); Insider.answer(g,find(g,"modal"),0)
		if not refuse:
			while find(g,"tagih")==null: g.sleep_day()
			check(Insider.answer(g,find(g,"tagih"),1)=="" and g.d.patron.debt==0 and g.d.inside.traces[-1].proof.size()==2,"a borrowed name leaves two proofs")
			continue
		for round in 3:
			while find(g,"tagih")==null: g.sleep_day()
			var before=g.d.fund
			check(Insider.answer(g,find(g,"tagih"),2)=="","no money, round %d"%round)
			if round==2: check(g.d.fund>=before/2 and g.d.fund<before and g.d.patron.debt==0 and g.d.audit>0 and g.audit_book()=="","he takes at most half and opens the book")
	# His arrest brings the notebook to light, for those who are in it.
	for taken in [0,1]:
		g=firm(1); g.d.patron.taken=taken; g.d.patron.asked=[0,1,2]; g.d.story.told.kabar=0; g.sleep_day()
		check((find(g,"buku")!=null)==(taken==1) and g.d.patron.read==(taken==1),"notebook %d"%taken)
	g=firm(1); g.d.patron.merge({"debt":5000000,"due":21,"taken":1},true); g.d.story.told.kabar=0; g.sleep_day()
	check(find(g,"tagih")!=null and not Career.Errand.by_hand(find(g,"tagih")) and Insider.answer(g,find(g,"tagih"),0)=="","the debt survives his arrest")
	g=firm(); g.sleep_day(); var rep=g.d.integrity; Insider.answer(g,find(g,"modal"),1); check(g.d.integrity==rep+3 and g.d.patron.taken==0,"refusal")
	# A small firm is watched less; an arranged tender pays up front.
	var small=firm(0); var large=firm(2)
	for one in [small,large]: for i in 4: Insider.trace(one,"x%d"%i,["A","B"])
	check(Insider.danger(small)<Insider.danger(large),"attention grows with size")
	g=firm(1); g.d.fund=6000000; g.d.inside.ring.bayu={"owed":0,"next":99,"nephew":false,"wage":0}; g.known("bayu").rel=80
	var plain=g.contract(true,1.0,"taman")
	check(Insider.use(g,"markup",g.published(true,1.0,"taman"))=="","arranged")
	var rushed=g.published(true,1.0,"taman")
	check(rushed.rush and not plain.rush and rushed.base>plain.base,"larger contract from the same cash")
	var q=g.estimate(rushed,rushed.base,95); check(q.dp==int(rushed.base*Insider.RUSH) and g.bid(q)=="","up-front part")

func nearly():
	var helped=0
	for seed in 60:
		var g=firm(1); g.d.seed=seed
		var job=g.published(seed%2==0,1.0,"")
		var q=g.estimate(job,job.base,95)
		if g.bid(q)!="": continue
		g.decide(0)
		if g.d.project.stage!="lost": check(g.d.lost==0 and not g.d.project.has("near"),"a win needs no advice"); continue
		var tip=g.d.project.near
		check(g.d.lost==1 and tip.gap>=0 and tip.tip!="" and tip.name!="Kamu","advice")
		if tip.tip.begins_with("Dengan harga"):
			helped+=1
			var again=g.d.project.duplicate(true)
			again.price=int(tip.tip.get_slice("Rp",1).get_slice(",",0).replace(".",""))
			var kept=g.d.lost; g.d.lost=0; check(g.evaluate(again).win,"the advice is true %d"%seed); g.d.lost=kept
	check(helped>5,"often a price is enough")
	var g=firm()
	for pair in [[0,0.0],[2,0.0],[3,1.5],[4,3.0],[9,6.0]]: g.d.lost=pair[0]; check(is_equal_approx(g.drill(),pair[1]),"lesson after %d"%pair[0])

func town():
	var g=firm(1); g.d.day=39; g.d.patron.asked=[0,1,2]
	g.sleep_day(); check(find(g,"kota")!=null and g.d.town.id!="","the season starts on day 40")
	var seen=[]
	for id in Town.EVENTS:
		g.d.town.id=id; g.d.town.until=g.d.day+5
		for kind in Town.EVENTS[id].kinds:
			check(Career.Catalog.JOBS.has(kind),"kind "+kind)
			var job=g.contract(not kind in Career.Catalog.PRIVATE_ONLY,1.0,kind)
			check(is_equal_approx(job.ratio,Career.Catalog.JOBS[kind].ratio-Town.EVENTS[id].ease),"margin %s %s"%[id,kind])
			check(Town.note(g,kind)!="","note")
	for i in 260:
		g.sleep_day()
		if g.d.town.id!="" and not g.d.town.id in seen: seen.append(g.d.town.id)
		if g.d.town.star!="": check(Career.Catalog.FIRMS.has(g.d.town.star),"star")
		for m in g.d.inside.mail.duplicate(): check(Insider.letter(g,m)[1]!="","letter"); Insider.answer(g,m,Insider.letter(g,m)[2].size()-1)
		if g.d.end!="": break
	check(seen.size()>=7,"seasons change (%d)"%seen.size())
	# A rising firm is sharper, always there in its field, and can be beaten.
	g=firm(1); var before=g.rivals(true,50000000,"laptop"); g.d.town.merge({"star":"PT Nusa Digital","left":2,"end":99},true)
	var after=g.rivals(true,50000000,"laptop"); check(after.any(func(r): return r.name=="PT Nusa Digital"),"present")
	Town.beaten(g,{"rivals":before.filter(func(r): return r.name!="PT Nusa Digital")}); check(g.d.town.left==2,"others do not count")
	var rep=g.d.rep
	for i in 2: Town.beaten(g,{"rivals":after})
	check(g.d.town.star=="" and g.d.town.fallen==1 and g.d.rep==rep+4,"fallen")

func steps():
	var g=firm(); g.d.wins=0; g.d.fund=0; g.d.day=2; g.d.goals.ready=false
	check(Career.Goals.tick(g).is_empty(),"nothing yet")
	g.d.wins=3; var passed=Career.Goals.tick(g); check(passed.size()==1 and Career.Goals.tick(g).is_empty(),"each step once")
	var last=[0,0]
	for step in Career.Goals.STEPS:
		var k=0 if step[0]=="kaya" else 1
		check(step[1]>last[k],"rising "+step[2]); last[k]=step[1]
	g=firm(2); g.d.goals={"done":[],"ready":false}; check(Career.Goals.tick(g).is_empty() and g.d.goals.done.size()>10,"an older career is not flooded")
	check(not Career.Goals.next(g).is_empty(),"always a next step")

func endings():
	var g=firm(2); check(g.stop()=="" and g.d.end==Career.ENOUGH and "menutup buku" in Story.epilogue(g.d) and Story.headline(g.d)==Career.ENOUGH,"enough")
	g.proceed(); check(g.d.end=="" and not g.d.crowned,"changed their mind")
	g.d.patron.debt=1; check(not g.can_stop() and g.stop()!="","not with Surya's money")
	g=firm(1); check(not g.can_stop(),"too early")
	var rich=func(change:Dictionary): var one=firm(2); one.d.end="Miliarder Arunika"; one.d.merge(change,true); return Story.headline(one.d)
	check(rich.call({})=="Miliarder Arunika" and rich.call({"story":{"told":{"saksi":0},"bribes":0,"gov":0,"reports":0}})=="Nama Baik Pak Hasan","clean endings")
	var election=firm().d.election.duplicate(true); election.mine=true; check(rich.call({"election":election})=="Pemilik Kota","the mayor")
	var debt=Patron.fresh(); debt.taken=1; check(rich.call({"patron":debt})=="Kaya, tapi Terjerat","his money")
	var book=preload("res://src/records.gd").new(); book.keep=false
	g=firm(2); check("Kontrak pertama" in book.check(g) and book.check(g).is_empty(),"achievement once")
	g.d.wins=12; check("Tanpa amplop" in book.check(g),"clean")
	g=firm(2); g.d.end="Miliarder Arunika"; g.d.patron.taken=1; var got=book.check(g); check("Miliarder" in got and "Kilat" in got and not "Miliarder bersih" in got,"rich, not clean")
	check(book.finish(g,"X") and not book.finish(g,"X") and book.best==20,"endings counted")
	for id in book.LIST: book.earned(g,id)

# Nobody is examined before the first warning, whatever kind of bribe it was.
func warned():
	for seed in 25:
		var g=firm(); g.d.seed=seed; g.d.patron.asked=[0,1,2]
		for i in 2:
			g.d.project={"stage":"offer","title":"x","no":"P%d"%i,"price":4000000,"base":4000000,"gov":false,"quality":95,"cost":0,"dp":0,"fee":0,"kind":"atk","profit":1000000,"rivals":g.rivals(false,4000000,"atk"),"roll":2,"bond":0}
			check(g.decide(2,1)=="" and g.d.audit==0 and g.d.inside.traces.size()==i+1,"a trace, not a summons"); g.d.project={}
		check(Insider.stage(g)==0 and Insider.found(g)==0,"two bribes stay unnoticed (%d)"%Insider.heat(g))
		for day in 20: g.sleep_day()
		check(g.d.case.is_empty() and g.d.audit==0,"no examination after two")
	var caught=0
	for seed in 25:
		var g=firm(); g.d.seed=seed; g.d.patron.asked=[0,1,2]; var notice=false
		for day in 60:
			if day%2==0: Insider.trace(g,"Memberi uang",["Mutasi kas","Keterangan saksi","Catatan Surya"],"surya")
			g.sleep_day(); notice=notice or find(g,"stage")!=null
			if g.d.audit>0 or not g.d.case.is_empty(): caught+=1; check(notice,"warned first %d"%seed); break
	check(caught==25,"but it does not last (%d of 25)"%caught)

# An examiner can be bought, also during a search and by a small firm.
func bought():
	for raid in [false,true]:
		var freed=0; var fee=0
		for seed in 200:
			var g=firm(); g.d.seed=seed; g.d.case={"stage":"exam","raid":raid,"items":[{"day":1,"proof":["A","B"],"act":"x","light":false}]}
			fee=g.hush(2); var fund=g.d.fund
			if fee>fund: check(false,"affordable"); break
			check(g.bribe_examiner(2)=="" and g.d.fund==fund-fee and g.audit_book()=="","paid")
			if g.d.case.is_empty() and g.d.cases==0: freed+=1
			else: check(g.d.cases==1,"or judged at once")
		check(absf(freed/2.0-(60 if raid else 80))<9,"let go %d of 200, raid %s, fee %d"%[freed,raid,fee])

# The price of an offer: typed, clicked, remembered.
func money():
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true; root.add_child(scene); await process_frame
	var g=firm(1); scene.adopt(g); scene.tender(true,"laptop")
	var find_box=func(): return scene.list.get_children().filter(func(node): return node.has_method("nudge"))[0]
	var box=find_box.call(); var top=box.value
	check(top==Insider.limit(g.published(true,1.0,"laptop")) and box.field.text==Career.money(top) and "100% dari pagu" in texts(),"starts at the limit")
	click("+5%"); check(box.value==top,"never above the limit")
	click("−5%"); check(absi(box.value-roundi(top*.95))<=500 and "95% dari pagu" in texts(),"five percent less")
	click("−1%"); check(absi(box.value-roundi(top*.94))<=1000,"one more")
	for sample in [["Rp1.234.567",1234567],["abc",0],["12x3",123],["99999999999999",top]]:
		box.field.text=sample[0]; box.field.caret_column=box.field.text.length(); box.typed(box.field.text)
		check(box.value==sample[1] and box.field.text==Career.money(sample[1]),"typed "+sample[0])
	check("0% dari pagu" in texts() or box.value==top,"live percentage")
	box.set_value(1000); check("rugi" in texts(),"a loss is called a loss")
	box.set_value(1500000); scene.tender(true,"laptop"); check(find_box.call().value==1500000,"the price is remembered")
	scene.tender(true,"printer"); check(find_box.call().value!=1500000,"for this tender only")
	scene.bank(); box=find_box.call(); click("½"); check(box.value==floori(box.ceiling*.5),"half"); click("Semua"); check(box.value==box.ceiling,"all of it"); await fits("bank")
	# The map stays inside every window shape.
	for size in [Vector2i(1280,720),Vector2i(1280,800),Vector2i(1706,720)]:
		root.size=size; await process_frame; scene.open_map(); await process_frame
		check(absf(scene.atlas.position.x*2+1280-root.get_visible_rect().size.x)<=1 and scene.atlas.position.x>=0 and scene.atlas.position.y>=0,"map in the middle of %s"%size); scene.close()
	root.size=Vector2i(1280,720); check(scene.settings.full,"full screen from the start"); scene.toggle_screen(); check(not scene.settings.full,"window setting"); scene.toggle_screen(); var room=scene.settings.window_for(Rect2i(0,50,2560,1500)); check(room.size.x>2000 and Rect2i(0,50,2560,1500).encloses(room),"a large window"); check(scene.settings.detail(Vector2i(1920,1080))==1.0 and scene.settings.detail(Vector2i(3360,2100))<.7,"3D detail"); scene.settings_page(); await fits("settings")
	scene.queue_free(); await process_frame

func pages():
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true; root.add_child(scene); await process_frame
	scene.reporting=true
	var g=firm(1); g.d.patron.asked=[0,1,2]; g.sleep_day(); scene.adopt(g); scene.close()
	# Away from home nobody sleeps.
	scene.player.position=scene.landing(8); check(not scene.at_home(),"away")
	scene.home(); check(not "Tidur sampai" in texts() and not "Istirahat satu" in texts(),"no bed out here"); await fits("away")
	var day=scene.d.day; scene.rest(); check(scene.d.day==day and scene.d.hour==7,"no rest out here")
	click("Pulang naik ojek"); check(scene.at_home() and "Tidur sampai" in texts(),"home")
	click("Tidur sampai"); check(scene.d.day==day+1 and scene.d.energy==100 and heading()=="Hari %d selesai"%day,"evening page")
	for word in ["Hasil hari ini","Mulai hari %d"%(day+1)]: check(word in texts(),word)
	check("kurang" in texts() or " lagi" in texts(),"distance to the next step"); await fits("evening"); click("Mulai hari")
	# Every waiting page sends the player home.
	scene.player.position=scene.landing(8); g.d.project={"stage":"review","title":"Taman","gov":true,"cost":0,"dp":0,"price":1,"base":1}; scene.project()
	check("Pulang untuk tidur" in texts() and not "Tidur satu malam" in texts(),"waiting far from home"); scene.travel(1); scene.project(); check("Tidur satu malam" in texts(),"waiting at home")
	g.d.project={}
	# In time or too late.
	for late in [true,false]:
		scene.close(); scene.player.position=scene.landing(8 if late else 1); scene.d.hour=23; day=scene.d.day; scene.d.stress=50; scene.retire()
		check(scene.d.day==day+1 and scene.d.energy==(80 if late else 100) and scene.at_home(),"23.00 late %s"%late); await fits("night")
	# An incident that waits for tomorrow is slept off at home as well.
	scene.close(); scene.player.position=scene.landing(8); scene.d.day+=1; scene.after_incident(scene.d.day-1); check(scene.at_home(),"waited at home")
	scene.close(); scene.d.hour=21; scene.player.position=scene.landing(8); check("Pulang" in scene.goal()[1],"reminder at 21.00"); scene.d.hour=9
	g.d.story.gov=1; g.d.coach.seen.toko=1
	g.d.town.star="PT Nusa Digital"; g.d.town.left=2; check("PT Nusa Digital" in scene.goal()[1],"rival as goal"); g.d.town.star=""
	check("  /  " in scene.goal()[1],"always a distance")
	# Losing explains itself.
	var tries=0
	while tries<40:
		tries+=1; g=firm(1); g.d.seed=tries; var job=g.published(true,1.0,"laptop")
		if g.bid(g.estimate(job,job.base,95))=="": g.decide(0)
		if g.d.project.get("stage","")=="lost": break
	scene.adopt(g); scene.project(); check("poin dari" in texts(),"near miss on the page"); await fits("lost")
	g=firm(2); scene.adopt(g); scene.business(); await fits("business"); click("Berhenti di sini"); await fits("stop"); click("Ya, cukup"); check(heading()==Career.ENOUGH and "1 dari 10" in texts(),"ending page"); await fits("ending")
	click("Prestasi dan"); await fits("trophies"); check("???" in texts(),"endings stay a secret"); click("Kembali"); click("Lanjut bermain"); check(scene.d.end=="","play on")
	scene.menu(); await fits("menu")
	g=firm(); g.d.case={"stage":"exam","raid":true,"items":[{"day":1,"proof":["A","B"],"act":"x","light":false}]}; scene.adopt(g); scene.examination(); await fits("raid"); click("Suap petugas supaya"); check("dua kali lipat" in texts(),"terms of a raid"); await fits("raid bribe"); click("Rp"); check(scene.d.errand.get("kind","")=="exam","carried to the examiner"); scene.close()
	g=firm(1); g.sleep_day(); scene.adopt(g); scene.letter(); check("Ambil uangnya" in texts() and "ringan" in texts() and not "berat" in texts(),"offer page"); await fits("offer")

func run():
	patron(); warned(); bought(); nearly(); town(); steps(); endings(); await money(); await pages()
	print(checks," pace checks, ",errors," failures")
	quit(1 if errors else 0)
func _initialize(): run.call_deferred()
