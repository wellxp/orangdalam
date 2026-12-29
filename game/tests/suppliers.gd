extends SceneTree
# Who sells what, credit, bargaining, padded invoices and imposed shops.
const Career=preload("res://src/career.gd")
const Shop=preload("res://src/shop.gd")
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

func signed(kind:String,gov=false,g=firm()):
	var job=g.contract(gov,.1,kind)
	g.bid(g.estimate(job,job.base,95))
	g.d.project.stage="sign"
	g.sign_contract()
	g.d.project.event=""
	return g

func click(part:String):
	for button in scene.list.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and part in button.text+button.tooltip_text: button.pressed.emit(); return
	check(false,"button "+part)

func fits(what:String):
	for i in 3: await process_frame
	check(scene.list.get_combined_minimum_size().y<710,"%s fits: %d"%[what,scene.list.get_combined_minimum_size().y])

func run():
	# Every kind has its own sellers, a careful one and a cheap one.
	var firsts={}
	for kind in Career.Catalog.JOBS:
		var list=Shop.SELLERS[kind]
		check(list.size()>=3 and list.all(func(id): return Shop.SHOPS.has(id)),"sellers of "+kind)
		check(Shop.SHOPS[list[0]].quality==95 and Shop.SHOPS[list[0]].factor==1.0 and Shop.SHOPS[list[1]].quality==70,"plans of "+kind)
		firsts[list[0]]=true
	check(firsts.size()>=9,"no single shop sells everything: %d"%firsts.size())
	var g=signed("laptop"); check(g.purchase(0,"rani")!="" and g.purchase(0,"datakom")=="","Rani sells no laptops")
	# Slow suppliers hold the delivery.
	g=signed("furnitur"); g.purchase(0,"selaras"); check(g.deliver()!="" and g.d.project.arrive>g.d.day,"goods on their way")
	g.d.day=g.d.project.arrive; check(g.deliver()=="","delivered after arrival")
	# Credit.
	g=signed("atk"); check(Shop.no_credit(g,"rani")!="","no credit for strangers")
	Shop.account(g,"rani").buys=3; g.d.project.tempo=["rani"]; var fund=g.d.fund; var worth=g.wealth(); var free=g.d.fund-g.reserved()
	check(g.purchase(0,"rani")=="" and g.d.fund==fund and Shop.debts(g)>0,"pay later")
	check(g.wealth()==worth and g.d.fund-g.reserved()==free,"a debt is no profit")
	check(g.agenda().any(func(row): return "Tempo" in row[1]),"on the calendar")
	var due=Shop.debts(g); g.d.day+=14; Shop.tick(g); check(g.d.fund==fund-due and Shop.debts(g)==0 and g.audit_book()=="","paid on time")
	g=signed("atk"); Shop.account(g,"rani").buys=3; g.d.project.tempo=["rani"]; g.purchase(0,"rani"); g.d.day+=14; g.d.fund=0; Shop.tick(g)
	check(Shop.account(g,"rani").blocked and g.purchase(1,"rani")!="","unpaid suppliers stop serving"); g.d.fund=900000000; Shop.tick(g); check(not Shop.account(g,"rani").blocked,"until they are paid")
	# Bargaining, loyalty and Hendra.
	var won=0
	for i in 60:
		g=signed("atk"); g.d.seed=i; var ask=g.price_at(g.d.project,0,"rani"); Shop.haggle(g,g.d.project,"rani"); won+=int(g.price_at(g.d.project,0,"rani")<ask)
	check(won>10 and won<35,"bargaining %d"%won); check(Shop.haggle(g,g.d.project,"rani")!="","once per contract")
	g=signed("furnitur"); var strange=Shop.mood(g,g.d.project,"selaras"); g.d.story.told.hendra=1; check(Shop.mood(g,g.d.project,"selaras")<strange,"Hendra looks after his friends")
	# Refurbished goods.
	g=signed("laptop",true); for i in 3: g.purchase(i,"rekondisi")
	check(g.d.project.fake and g.d.inside.traces.size()==1 and g.deliver()=="" and g.d.inside.harm.size()==1,"old goods sold as new hurt somebody")
	# Padded invoices hide bribe money, for a while.
	g=signed("furnitur"); g.Insider.trace(g,"x",["Mutasi kas"]); check(Shop.nota(g,g.d.project,"selaras")!="","buy something first"); g.purchase(0,"selaras"); fund=g.d.fund
	check(Shop.nota(g,g.d.project,"selaras")=="" and Shop.hidden(g)==0 and g.d.fund<fund and g.audit_book()=="","cash movement covered"); check(g.d.inside.traces.size()==1,"but the invoice exists")
	g.d.day=Shop.account(g,"selaras").next; Shop.tick(g); check(g.Insider.waits(g,"vendor"),"the supplier wants a share")
	g=signed("furnitur"); g.Insider.trace(g,"x",["Mutasi kas"]); g.purchase(0,"jati"); Shop.nota(g,g.d.project,"jati"); check(Shop.hidden(g)==1,"an honest one refuses")
	# Imposed shops.
	var imposed=0
	for i in 60:
		g=firm(["bayu"]); g.d.seed=i; signed("penerangan",true,g); imposed+=int(g.d.project.has("imposed"))
	check(imposed>5 and imposed<28,"imposed %d"%imposed)
	for obey in [true,false]:
		g=firm(["bayu"]); g.d.inside.ring.bayu.owed=1000000; signed("penerangan",true,g); g.d.project.imposed={"who":"bayu"}; var rel=g.relation("bayu")
		if obey: check(g.purchase(0,"titipan")=="","bought there")
		g.deliver(); check((g.relation("bayu")>rel)==obey and (g.d.inside.ring.bayu.owed==0)==obey,"obeyed %s"%obey)
	g=signed("penerangan",true); check(g.purchase(0,"titipan")!="","nobody else knows that shop")
	var old=firm().d.duplicate(true); old.erase("suppliers"); check(Career.new().upgrade(old).suppliers.owed.is_empty(),"old save")
	# Pages.
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true; root.size=Vector2i(1280,720); root.add_child(scene); await process_frame
	for kind in ["atk","penerangan","laptop","katering"]:
		g=firm(["bayu"]); signed(kind,kind=="penerangan",g); if kind=="penerangan": g.d.project.imposed={"who":"bayu"}
		scene.adopt(g); scene.shopping(); await fits("shopping "+kind)
		click("Pemasok"); await fits("suppliers "+kind)
	g=signed("laptop"); scene.adopt(g); scene.shopping(); click("Cahaya Rekondisi"); check(not g.d.project.has("fake"),"asks first"); click("Tetap lakukan"); check(g.d.project.has("fake"),"then does it")
	g=signed("furnitur"); g.Insider.trace(g,"x",["Mutasi kas"]); g.purchase(0,"selaras"); Shop.account(g,"selaras").buys=5; scene.adopt(g); scene.supplier_page("selaras"); await fits("supplier"); click("Bayar tempo"); check("selaras" in g.d.project.tempo,"credit switched on")
	g.Insider.mail(g,{"type":"vendor","shop":"selaras","amount":1000000}); check(scene.letter(),"letter"); await fits("letter")
	print("%d supplier checks, %d failures"%[n,fails])
	quit(1 if fails>0 else 0)
