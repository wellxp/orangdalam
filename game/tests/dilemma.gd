extends SceneTree
# Small choices, what they lead to, and the man who follows Hendra.
const Career=preload("res://src/career.gd")
const D=preload("res://src/dilemma.gd")
var scene
var fails=0
var n=0

func check(ok:bool,what:String):
	n+=1
	if ok: return
	fails+=1
	print("FAIL ",what)

func _initialize(): run.call_deferred()

func firm(ring=[],dirty=0):
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":9,"done":9,"rep":50,"fund":900000000,"cash":5000000,"tier":2,"day":10},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	for id in ring:
		g.known(id)
		g.d.inside.ring[id]={"owed":0,"next":999,"nephew":false,"wage":0}
	g.d.inside.dirty=dirty
	return g

func fits(what:String):
	for i in 3: await process_frame
	check(scene.list.get_combined_minimum_size().y<710,"%s fits: %d"%[what,scene.list.get_combined_minimum_size().y])

func run():
	# Every choice of every story, and every consequence.
	for id in D.STORIES:
		var story=D.STORIES[id]
		check(Career.People.PEOPLE.has(story.who),"who "+id)
		# The page calls every crooked choice here a light offence.
		for choice in story.choices: check(not choice[1].has("proof") or choice[1].get("light",false),"light "+id)
		check(not story.choices[-1][1].has("proof") and not story.choices[-1][1].has("get"),"silence is not crooked "+id)
		for index in story.choices.size():
			var g=firm(["rizal"],3); g.Insider.trace(g,"x",["A","B"],"rizal"); var fund=g.d.fund
			g.Insider.mail(g,{"type":"dilema","id":id}); var m=g.d.inside.mail[0]
			check(g.Insider.letter(g,m)[2].size()==story.choices.size() and g.Insider.answer(g,m,index)=="" and g.d.inside.mail.is_empty() and g.audit_book()=="" and g.message!="","%s %d"%[id,index])
			check(not D.ready(g,id),"once "+id)
			check((g.d.fund<fund)==story.choices[index][1].has("pay") and (g.d.fund>fund)==story.choices[index][1].has("get"),"money %s %d"%[id,index])
			for row in story.choices[index][1].get("later",[]):
				g.d.inside.mail=[]; g.Insider.mail(g,{"type":"susulan","id":id,"text":row[2],"effect":row[3]}); m=g.d.inside.mail[0]
				check(g.Insider.letter(g,m)[1]!="" and g.Insider.answer(g,m,0)=="" and g.audit_book()=="","after %s %d"%[id,index])
	# Poor companies cannot pay, and are told so.
	var g=firm(); g.d.fund=0; g.d.ledger.open[1]=0; g.Insider.mail(g,{"type":"dilema","id":"magang"}); check(g.Insider.answer(g,g.d.inside.mail[0],0)!="" and g.d.inside.mail.size()==1,"no money, no help")
	# A late bill leaves at least half, and the message names the real amount.
	for fund in [0,900,210778,900000000]:
		g=firm(); g.d.fund=fund; g.d.ledger.open[1]=fund; g.Insider.mail(g,{"type":"susulan","id":"retak","text":"x","effect":{"pay":.8}}); var words=g.Insider.letter(g,g.d.inside.mail[0])[1]; g.Insider.answer(g,g.d.inside.mail[0],0)
		check(g.d.fund*2>=fund and (g.money(fund-g.d.fund) in words)==(g.d.fund<fund) and g.audit_book()=="","late bill %d"%fund)
	# Who hears what.
	g=firm(); check(not D.ready(g,"kasur") and not D.ready(g,"foto") and D.ready(g,"contoh"),"a clean firm")
	g=firm(["rizal"],2); g.Insider.trace(g,"x",["A"]); check(D.ready(g,"kasur") and D.ready(g,"arsip") and not D.ready(g,"contoh"),"a dirty one")
	g=firm(); g.d.wins=1; for i in 40: g.d.day+=1; D.tick(g)
	check(g.d.inside.mail.is_empty(),"beginners are left alone")
	# One at a time, spread out, never the same twice.
	g=firm(); g.d.story.gov=3; g.d.skills.bangunan=1; var seen=[]; var days=[]
	for i in 200:
		g.d.day+=1; D.tick(g)
		for m in g.d.inside.mail.duplicate():
			if m.type=="dilema": seen.append(m.id); days.append(g.d.day)
			g.Insider.answer(g,m,g.Insider.letter(g,m)[2].size()-1)
	var unique={}; for id in seen: unique[id]=true
	check(seen.size()>=8 and unique.size()==seen.size(),"stories %d"%seen.size())
	for i in range(1,days.size()): check(days[i]-days[i-1]>=7,"room to breathe")
	# Nobody writes about things the player never did or does not own.
	g=firm(["rizal"],3); g.Insider.trace(g,"x",["A","B"],"rizal"); g.d.merge({"cash":0,"crew":[],"lost":1,"skills":{"barang":9,"teknologi":0,"jasa":0,"bangunan":0}},true); g.d.story.gov=0
	for id in ["retak","kasur","pekerja","berkas","murid"]: check(not D.ready(g,id),"nothing to write about: "+id)
	g.d.merge({"cash":5000000,"crew":[{"id":"x","due":99}],"lost":0},true); g.d.skills.bangunan=1; g.d.story.gov=2
	for id in ["retak","kasur","pekerja","berkas","murid"]: check(D.ready(g,id),"now it fits: "+id)
	g.d.inside.closed=["CV Tiga Saudara"]; check(not D.ready(g,"pinjaman") and not Career.News.ready("mesin_bekas",g.d),"Tigor has closed")
	g=firm(); g.d.skills.bangunan=0; g.d.inside.mail=[{"type":"dilema","id":"retak","until":14},{"type":"dilema","id":"magang","until":14}]; g.save_game("user://dilemma"); var again=Career.new(); again.load_game("user://dilemma"); check(again.d.inside.mail.size()==1 and again.d.inside.mail[0].id=="magang","taken back on loading")
	g=firm(); g.d.story.gov=3; check(Career.News.ready("dokumenter",g.d),"clean firm in the paper"); g.d.story.bribes=1; check(not Career.News.ready("dokumenter",g.d),"not with bribes")
	# Trouble on the way belongs to the kind of work.
	for job in Career.Catalog.JOBS:
		check(Career.Catalog.suits(Career.Catalog.JOBS[job].risk,job),"own risk "+job)
		for won in 40:
			g=firm(); g.d.wins=won%12; g.d.rolls=won*7; g.d.last_event=""; var trouble=g.incident(job); check(trouble=="" or Career.Catalog.suits(trouble,job),"%s in %s"%[trouble,job])
	# A private client complains for itself; no citizens, no sign at an agency.
	for job in Career.Catalog.kinds(false):
		check(g.Insider.COMPLAINT.has(job),"complaint about "+job)
		g=firm(); g.d.inside.harm=[{"day":10,"kind":job,"title":Career.Catalog.JOBS[job].title,"cost":1000,"place":7,"state":"seen","gov":false,"why":"fake","who":"raka"}]
		var hurt={"type":"harm","index":0,"list":[0],"until":14}; g.d.inside.mail=[hurt]; var page=g.Insider.letter(g,hurt)
		check(page[0]=="raka" and "rekondisi" in page[1] and not "arga" in page[1].replace("Harga",""),"the client speaks "+job); g.Insider.answer(g,hurt,1); check("Klien" in g.message,"no citizens "+job)
	# Consequences arrive.
	g=firm([],0); g.d.dilemma.later=[{"id":"retak","day":12,"text":"x","effect":{"rep":-5}}]; g.d.dilemma.next=99; g.d.day=11; D.tick(g); check(g.d.inside.mail.is_empty(),"not yet"); g.d.day=12; D.tick(g); check(g.d.inside.mail[0].type=="susulan" and g.d.dilemma.later.is_empty(),"it comes back")
	# Tidying and blame.
	g=firm(); g.d.bureau.total=4000000000; g.d.bureau.risk=30.0; D.tidy(g,1); check(g.Bureau.risk(g)==22,"calmer"); D.blame(g,"C",false); check(g.Bureau.risk(g)>=30,"it sticks"); D.tidy(g,5); check(g.Bureau.risk(g)==0,"all gone")
	# After Hendra comes Gunawan.
	g=firm(["bayu"],5); check(g.Insider.rival(g)=="hendra","Hendra first"); g.d.story.told.kabar=0; g.d.inside.war.quiet=500; g.d.inside.war.offered=true
	var kinds={}
	for i in 260:
		g.d.day+=1; g.Insider.strike(g)
		for m in g.d.inside.mail.duplicate():
			if m.type!="war": continue
			check(m.foe=="gunawan" and g.Insider.letter(g,m)[0]=="gunawan","his successor"); kinds[m.kind]=true
			if m.kind=="offer": g.Insider.answer(g,m,1)
			else: g.d.inside.mail.erase(m)
	check(kinds.has("offer") and kinds.size()>=2,"he has several ways %s"%[kinds.keys()])
	for kind in ["poach","file","offer"]:
		for index in 2:
			g=firm(["bayu"]); g.Insider.trace(g,"x",["A"],"bayu"); var m={"type":"war","foe":"gunawan","kind":kind,"who":"bayu","amount":1000000,"until":15}; g.d.inside.mail=[m]
			check(g.Insider.answer(g,m,index)=="" and not "Hendra" in g.message and g.audit_book()=="","gunawan %s %d"%[kind,index])
	# Old saves.
	var old=firm().d.duplicate(true); old.erase("dilemma"); check(Career.new().upgrade(old).dilemma.told.is_empty(),"old save")
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true
	root.size=Vector2i(1280,720)
	root.add_child(scene); await process_frame
	g=firm(["rizal"],3); g.Insider.trace(g,"x",["A","B"],"rizal"); scene.adopt(g)
	for id in D.STORIES:
		g.d.inside.mail=[]; g.Insider.mail(g,{"type":"dilema","id":id}); check(scene.letter(),"page "+id); await fits(id)
		for choice in D.STORIES[id].choices:
			for row in choice[1].get("later",[]): g.d.inside.mail=[]; g.Insider.mail(g,{"type":"susulan","id":id,"text":row[2],"effect":row[3]}); check(scene.letter(),"follow "+id); await fits("susulan "+id)
	g.d.inside.mail=[]; g.Insider.mail(g,{"type":"war","foe":"gunawan","kind":"offer","amount":40000000}); scene.letter(); await fits("gunawan")
	print("%d dilemma checks, %d failures"%[n,fails])
	quit(1 if fails>0 else 0)
