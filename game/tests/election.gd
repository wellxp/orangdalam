extends SceneTree
# Campaigns, bought mayors, rigged tenders and objections.
const Career=preload("res://src/career.gd")
const Vote=preload("res://src/election.gd")
var scene
var fails=0
var n=0

func check(ok:bool,what:String):
	n+=1
	if ok: return
	fails+=1
	print("FAIL ",what)

func _initialize(): run.call_deferred()

func firm(id=77):
	var g=Career.new()
	g.d.merge({"seed":id,"name":"Arka","business":true,"jobs":3,"wins":12,"done":12,"rep":60,"fund":1900000000,"cash":5000000,"tier":2,"day":10},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	for field in g.d.skills: g.d.skills[field]=9
	return g

func campaign(id=77):
	var g=firm(id)
	Vote.tick(g)
	g.d.inside.mail=[]
	return g

func mayor(mine:bool,foe:bool,id="galih"):
	var g=firm()
	g.d.election.merge({"stage":"term","mayor":id,"mine":mine,"foe":foe,"until":99,"grant":11,"levy":60},true)
	return g

func vote(g): while g.d.election.stage=="campaign": g.d.day+=1; Vote.tick(g)

func click(part:String):
	for button in scene.list.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and part in button.text+button.tooltip_text: button.pressed.emit(); return
	check(false,"button "+part)

func fits(what:String):
	for i in 3: await process_frame
	check(scene.list.get_combined_minimum_size().y<710,"%s fits: %d"%[what,scene.list.get_combined_minimum_size().y])

func run():
	var g=firm(); g.d.wins=4; Vote.tick(g); check(g.d.election.stage=="","small firms are not courted")
	g=firm(); Vote.tick(g); check(g.d.election.stage=="campaign" and g.Insider.waits(g,"election"),"the campaign opens")
	check(absi(Vote.share(g,"wening")+Vote.share(g,"galih")+Vote.share(g,"broto")-100)<=1 and g.d.election.hendra in ["galih","broto"],"polls add up")
	# Open money is capped, dark money is not.
	g=campaign(); check(Vote.donate(g,"wening")=="" and Vote.donate(g,"wening")=="" and Vote.donate(g,"galih")!="","cap"); check(g.d.inside.traces.is_empty() and g.audit_book()=="","legal")
	var rise=Vote.share(g,"galih"); check(Vote.bankroll(g,"galih")=="" and Vote.share(g,"galih")>rise and g.d.inside.traces.size()==1,"dark money")
	check(Vote.bankroll(g,"wening")=="" and not g.d.election.dark.has("wening") and "Laporan Wening Larasati" in g.d.inside.traces[-1].proof,"the honest one reports it")
	# Money helps and guarantees nothing.
	var won=[0,0]; var clean=[0,0]; var foes=0
	for paid in 2:
		for i in 60:
			g=campaign(i); if paid: for k in 3: Vote.bankroll(g,"galih")
			vote(g); won[paid]+=int(g.d.election.mayor=="galih"); foes+=int(g.d.election.foe)
			if paid: check(g.d.election.mine==(g.d.election.mayor=="galih"),"a bought mayor remembers")
			g=campaign(i); if paid: Vote.donate(g,"wening"); Vote.donate(g,"wening"); Vote.dig(g)
			vote(g); clean[paid]+=int(g.d.election.mayor=="wening")
	print("Galih %s dari 60, Wening %s dari 60, kubu lawan %d dari 120"%[won,clean,foes])
	check(won[1]>won[0]+12 and won[1]<58,"dark money moves votes"); check(clean[1]>clean[0]+5,"so does honest help")
	# A friend in office.
	g=mayor(true,false); g.d.day=11; Vote.tick(g); var offer=g.d.inside.mail[0]; check(offer.type=="grant","a contract without a tender")
	check(g.Insider.answer(g,offer,0)=="" and g.d.project.stage=="sign" and g.sign_contract()=="" and g.audit_book()=="","appointed"); check(g.d.inside.traces.size()==1,"with a trace")
	g=mayor(true,false); g.d.seed=5; g.d.fund=300000000; g.d.election.grant=99; g.violate(["A","B"],1); for i in 20: g.sleep_day()
	check(g.d.case.is_empty() and g.d.audit>0,"the file stays in a drawer"); g.d.election.mine=false; g.sleep_day(); check(not g.d.case.is_empty(),"until he is gone")
	g=mayor(true,false); g.d.day=60; g.d.election.grant=99; Vote.tick(g); var bill=g.d.inside.mail[0]; check(bill.type=="levy","he wants something back")
	var fund=g.d.fund; check(g.Insider.answer(g,bill,0)=="" and fund-g.d.fund==bill.amount and g.d.election.mine,"paid"); Vote.answer(g,bill,1); check(not g.d.election.mine and g.d.election.foe,"refused")
	g=mayor(true,false); g.Insider.trace(g,"x",["A"]); Vote.fall(g); check(not g.d.election.mine and g.d.audit>0 and g.d.violations.size()==2 and g.Insider.waits(g,"downfall") and g.d.violations[-1].proof.size()==1,"his fall is yours, one proof if tidy"); g=mayor(true,false); for i in 2: g.Insider.trace(g,"x",["A","B"])
	Vote.fall(g); check(g.d.violations[-1].proof.size()==2,"a careless friend is named")
	# The other camp in office: some tenders are fixed, and can be contested.
	var fixed=0; var back=0; var lost=0
	for i in 100:
		g=mayor(false,true); g.d.seed=i; var job=g.published(true,.2,"seragam"); fixed+=int(job.has("rigged"))
		if not job.has("rigged"): continue
		g.bid(g.estimate(job,int(job.base*.9),95)); g.decide(0); if g.d.project.stage!="lost": continue
		lost+=1; check(Vote.protest(g)=="" and Vote.protest(g)!="","one objection"); back+=int(g.d.project.stage=="sign")
	print("Diatur %d dari 100, kalah %d, sanggahan diterima %d"%[fixed,lost,back])
	check(fixed>25 and fixed<55 and lost>fixed*.8 and back>lost*.3 and back<lost*.95,"rigging can be beaten sometimes")
	g=mayor(false,false); check(not range(60).any(func(i): g.d.seed=i; return g.published(true,.2,"seragam").has("rigged")),"no camp, no rigging")
	g=mayor(false,false); g.d.project={"stage":"lost","gov":true,"docs":100,"title":"x"}; Vote.protest(g); check(g.d.project.stage=="lost","a fair defeat stays")
	# Next election.
	g=mayor(false,false); g.d.day=99; Vote.tick(g); check(g.d.election.stage=="campaign" and g.d.election.round==1,"voters are asked again")
	g=firm(); g.d.fund=300000000; for i in 260: g.d.inside.mail=[] if i%9==0 else g.d.inside.mail; g.sleep_day()
	check(g.d.election.round>=2,"years go by")
	var old=firm().d.duplicate(true); old.erase("election"); check(Career.new().upgrade(old).election.round==0,"old save")
	# Pages.
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true; root.size=Vector2i(1280,720); root.add_child(scene); await process_frame
	g=campaign(); scene.adopt(g); scene.phone(); await fits("phone"); click("Pemilihan wali kota"); await fits("campaign"); click("Galih"); await fits("candidate")
	click("Dana tunai"); check(g.d.election.dark.is_empty(),"asks first"); click("Tetap lakukan"); check(g.d.election.dark.is_empty() and g.d.errand.kind=="fund","sets the cash aside"); g.d.hour=20; scene.travel(scene.Errand.STOP); click("Serahkan"); check(g.d.election.dark.galih==1,"then pays at the door")
	for type in Vote.TYPES: g.d.inside.mail=[]; g.Insider.mail(g,{"type":type,"kind":"taman","amount":1000000}); check(scene.letter(),type); await fits(type)
	g=mayor(false,true); scene.adopt(g); scene.election(); await fits("mayor")
	print("%d election checks, %d failures"%[n,fails])
	quit(1 if fails>0 else 0)
