extends SceneTree
# A bribe goes to whoever decides about that contract, never always to one man.

const Career=preload("res://src/career.gd")
const Contact=preload("res://src/contact.gd")
const Portal=preload("res://src/portal.gd")
var scene
var count=0
var failures=0

func check(value:bool,what:String):
	count+=1
	if value: return
	failures+=1
	print("FAIL ",what)

func firm(fund=900000000) -> Career:
	var g=Career.new()
	g.d.merge({"seed":5,"name":"Arka","business":true,"tier":1,"fund":fund,"wins":6,"done":6,"rep":60,"day":12,"hour":9,"energy":100},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	for field in g.d.skills: g.d.skills[field]=5
	return g

func offered(g,gov:bool,kind:String) -> Dictionary:
	var job=g.contract(gov,.3,kind)
	var error=g.bid(g.estimate(job,job.base,95))
	check(error=="","bid "+kind+" "+error)
	return g.d.project

func heading() -> String: return scene.overlay.find_children("*","Label",true,false)[0].text
func texts() -> Array: return scene.overlay.find_children("*","Button",true,false).map(func(b): return b.text+str(b.get_meta("full",""))+"".join(b.find_children("*","Label",true,false).map(func(l): return l.text)))
func click(start:String):
	for b in scene.overlay.find_children("*","Button",true,false):
		if (b.text.begins_with(start) or b.find_children("*","Label",true,false).any(func(l): return l.text.begins_with(start))) and not b.is_queued_for_deletion():
			b.pressed.emit()
			return
	check(false,"button "+start+" "+str(texts()))

func _initialize(): run.call_deferred()

func run():
	var People=Career.People.PEOPLE
	for client in Portal.CLIENTS: check(Contact.FIRMS.has(client),"somebody at "+client)
	for k in Portal.AGENCIES: check(Contact.OFFICES[k].size()==2 and Contact.CASHIERS.has(k),"two people at "+Portal.AGENCIES[k])
	for id in Contact.all():
		check(People.has(id) and Contact.ASK.has(id) and Career.Errand.GREETINGS.has(id),"words of "+id)
		check(Contact.all().count(id)==1 and id!="surya","one place for "+id)
	# Public work: the people of that office, for every kind.
	for kind in Career.Catalog.kinds(true):
		var g=firm(); var q=offered(g,true,kind)
		check(Contact.behind(g,q)==Contact.OFFICES[g.Insider.office(kind)],"office of "+kind)
		check(Contact.request(g,q)[0] in Contact.behind(g,q),"writes about "+kind)
	# Private work: other clients, other people.
	var met={}
	for day in 40:
		var g=firm(); g.d.day=10+day
		met[Contact.speaker(g,offered(g,false,"atk"))]=true
	check(met.size()==6,"six private buyers, met %s"%[met.keys()])
	# The money goes to that person, in the book and in the traces.
	var g=firm(); var q=offered(g,true,"taman"); var fund=g.d.fund; var asked=q.price
	check(g.decide(2,1,"burhan")=="" and g.d.fund==fund-Contact.cost(roundi(asked*.05/1000)*1000,"burhan"),"a head costs more")
	check(g.d.ledger.rows[-1][3]=="Burhan" and g.d.inside.traces[-1].who=="burhan" and g.audit_book()=="","in the book")
	check(g.d.people.burhan.paid==1 and g.relation("burhan")==16,"he remembers")
	check(g.favour(2,"burhan")>g.favour(2,"bayu"),"price")
	# Honest people sometimes hand it back: no money lost, a report made.
	var back=0
	for s in 300:
		g=firm(); g.d.seed=s; q=offered(g,true,"kebersihan"); fund=g.d.fund
		g.decide(2,1,"maya")
		if g.d.fund==fund:
			back+=1
			check(g.d.inside.traces[-1].proof==["Laporan Maya"] and q.report.contains("menolak"),"a report")
	check(absf(back/3.0-Contact.refusal(firm(),"maya"))<9,"refusal as shown %d"%back)
	check(Contact.refusal(firm(),"bayu")==0 and Contact.refusal(firm(),"vera")==0,"others never refuse")
	g=firm(); g.known("maya").rel=80; check(Contact.refusal(g,"maya")<Contact.refusal(firm(),"maya"),"friends refuse less")
	# Reporting is remembered; whoever is locked up is gone.
	g=firm(); q=offered(g,true,"taman"); g.decide(1)
	check(g.d.people.bayu.told==0 if g.d.people.has("bayu") and g.d.people.bayu.has("told") else g.d.people.burhan.told==1,"reported")
	check(Contact.request(g,q)[2] in Contact.TOLD,"and says so")
	g=firm(); q=offered(g,true,"taman"); g.Insider.jail(g,"burhan"); check(Contact.behind(g,q)==["bayu"],"one is held")
	g.Insider.jail(g,"bayu"); check(g.decide(2)!="" and g.d.fund>0 and Contact.request(g,q)[0]=="","nobody left to pay")
	check(g.decide(0)=="","the tender goes on")
	# The desk that holds up a payment belongs to the same office.
	g=firm(); check(Contact.cashier(g,g.contract(true,.3,"seragam"))=="agus" and Contact.cashier(g,g.contract(true,.3,"taman"))=="bayu","who pays out")
	# An envelope for Surya from an older save still arrives somewhere.
	g=firm(); q=offered(g,false,"atk"); check(g.decide(2,1,"surya")=="" and g.audit_book()=="","older errand")
	# On screen.
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	for id in Contact.all()+Contact.CASHIERS.values(): check(scene.doors.has(id),"a home for "+id)
	g=firm(); offered(g,true,"seragam"); scene.adopt(g); scene.project(); await process_frame
	check(heading().begins_with("Sutarjo"),"the head writes: "+heading())
	click("Beri uang"); check(heading()=="Siapa yang kamu dekati?","choose the person")
	for i in 3: await process_frame
	check(scene.list.get_global_rect().end.y<710,"fits")
	click("Sari"); check(heading()=="Beri uang ke Sari","amounts for Sari"); click("Batal")
	click("Sutarjo"); check(heading()=="Beri uang ke Sutarjo","amounts for the head"); click("Rp")
	check(g.d.errand.who=="sutarjo" and heading()=="Antar amplop","carried to his home")
	scene.close(); g.d.hour=20; scene.travel(102)
	check(heading()=="Rumah Sutarjo","at his door"); click("Masuk ke rumah"); scene.converse(0); check(heading().begins_with("Sutarjo"),"in his living room"); click("Serahkan"); check(g.d.people.sutarjo.paid==1,"handed over")
	g=firm(); offered(g,false,"atk"); scene.adopt(g); scene.project(); click("Beri uang")
	check(heading()=="Beri uang ke "+People[Contact.speaker(g,g.d.project)].name,"a private client has one buyer")
	print("Contact: ",count," checks, ",failures," failures")
	quit(int(failures>0))
