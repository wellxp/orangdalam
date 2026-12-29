extends SceneTree
# Shops of Pasar Baru, shops of the player, and what happens without rivals.
const Career=preload("res://src/career.gd")
const City=preload("res://src/city.gd")
const Retail=Career.Retail
const Goods=Career.Goods
var scene
var fails=0
var n=0

func check(ok:bool,what:String):
	n+=1
	if ok: return
	fails+=1
	print("FAIL ",what)

func _initialize(): run.call_deferred()

func firm(tier=2):
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":12,"done":12,"rep":60,"fund":3000000000,"cash":200000000,"tier":tier,"day":10},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	for field in g.d.skills: g.d.skills[field]=9
	return g

func fits(what:String):
	for i in 3: await process_frame
	check(scene.list.get_combined_minimum_size().y<710,"%s fits: %d"%[what,scene.list.get_combined_minimum_size().y])

func run():
	# Every kind of contract has exactly one line, every rival really sells there.
	for kind in Career.Catalog.JOBS: check(Retail.LINES.values().filter(func(line): return kind in line.kinds).size()==1,"line for "+kind)
	for line in Retail.LINES: for id in Retail.LINES[line].rivals: check(Retail.LINES[line].kinds.any(func(kind): return id in Career.Shop.SELLERS[kind]),"rival "+id)
	# Opening, growing and selling: the money adds up.
	var g=firm(); var worth=g.wealth()
	check(Retail.open(g,"alat")=="" and Retail.level(g,"alat")==1 and worth-g.wealth()==roundi(Retail.price("alat",1)*.1) and g.audit_book()=="","kiosk")
	g.d.hour=7; g.d.energy=100
	check(Retail.open(g,"alat")=="" and Retail.level(g,"alat")==2,"store")
	check(Retail.not_for_sale(g,"alat","rani")!="" and Retail.acquire(g,"alat","rani")!="","Rani does not sell")
	g.d.energy=100; g.d.hour=7; var before=Retail.share(g,"alat")
	check(Retail.acquire(g,"alat","kertas")=="" and Retail.share(g,"alat")>before and Retail.acquire(g,"alat","kertas")!="","takeover")
	g.d.energy=100; g.d.hour=7; Retail.open(g,"alat"); check(Retail.rules(g,"alat"),"monopoly %d"%Retail.share(g,"alat"))
	var normal=Retail.weekly(g,"alat"); Retail.set_policy(g,"alat",2); check(Retail.weekly(g,"alat")>normal*1.7 and Retail.greedy(g,"alat"),"greed pays")
	worth=g.wealth(); check(Retail.sell(g,"alat")=="" and g.wealth()==worth and g.d.retail.bought.is_empty() and g.audit_book()=="","sale at book value")
	g=firm(1); check(Retail.open(g,"dapur")=="","tier 1 kiosk"); g.d.hour=7; g.d.energy=100; Retail.open(g,"dapur"); check(Retail.open(g,"dapur")!="" and Retail.level(g,"dapur")==2,"wholesale needs a big firm")
	g=firm(0); check(Retail.open(g,"dapur")!="","too small for shops")
	# Income every seven days, stock refills.
	g=firm(); Retail.open(g,"mebel"); g.d.retail.own.mebel.stock=0; var rows=g.d.ledger.rows.size()
	for i in 7: g.sleep_day()
	check(g.d.ledger.rows.slice(rows).filter(func(row): return row[5]=="Laba toko mebel").size()==1 and g.d.retail.own.mebel.last>0 and g.d.retail.own.mebel.stock==Retail.LEVELS[1].stock,"weekly profit")
	# A contract served from the player's own shelves.
	g=firm(); Retail.open(g,"alat"); g.d.hour=7; g.d.energy=100; Retail.open(g,"alat"); g.d.energy=100; g.d.hour=7
	var job=g.published(false,.01,"atk"); g.bid(g.estimate(job,job.base,95)); g.decide(0); g.d.project.stage="sign"; g.sign_contract()
	var q=g.d.project; q.event=""; var profit=q.profit; var stock=g.d.retail.own.alat.stock; worth=g.wealth()
	for i in g.basket(q).size(): check(g.purchase(i,"sendiri")=="","own goods %d"%i)
	check(q.profit>profit and q.quality==95 and g.d.retail.own.alat.stock<stock and not q.has("arrive") and g.wealth()==worth and g.audit_book()=="","cheaper, good, at once")
	g=firm(); Retail.open(g,"alat"); g.d.retail.own.alat.stock=0; g.d.project=q.duplicate(true); g.d.project.basket[0].shop=""; check("Stok" in g.purchase(0,"sendiri"),"empty shelves")
	# Rivals pay more once one firm rules the line. Never above the limit.
	g=firm(); var plain=g.rivals(true,50000000,"furnitur").map(func(r): return r.price)
	g.d.retail.own.mebel={"level":3,"stock":0,"policy":0,"last":0}; g.d.retail.bought=["jati"]; var pressed=g.rivals(true,50000000,"furnitur").map(func(r): return r.price)
	for i in plain.size(): check(pressed[i]>plain[i] and pressed[i]<=50000000,"pressed %d"%i)
	# Rumours are a crime, the price inspector has three answers, silence is the mildest.
	g=firm(); Retail.open(g,"mebel"); before=Retail.share(g,"mebel"); g.d.hour=7; check(Retail.smear(g,"mebel","jati")=="" and Retail.share(g,"mebel")>before and g.d.inside.traces.size()==1,"rumour")
	for index in 3:
		g=firm(); g.d.retail.own.mebel={"level":3,"stock":0,"policy":2,"last":0}; g.d.retail.bought=["jati"]; var m={"type":"harga","line":"mebel","amount":Retail.fine(g,"mebel")}; g.Insider.mail(g,m); m=g.d.inside.mail[0]
		check(g.Insider.answer(g,m,index)=="" and g.d.inside.mail.is_empty() and (g.d.retail.own.mebel.policy==0)==(index==2) and (g.d.inside.traces.size()==1)==(index==1) and g.audit_book()=="","inspector %d"%index)
	g=firm(); g.d.retail.own.mebel={"level":3,"stock":0,"policy":2,"last":0}; g.d.retail.bought=["jati"]; g.d.rep=60; var seen=false
	for i in 210:
		g.sleep_day(); seen=seen or g.Insider.waits(g,"harga"); if not seen: g.d.retail.own.mebel.policy=2
	check(seen,"somebody notices"); check(g.audit_book()=="","book after 210 days")
	# Goods: each one does what it says.
	for id in Goods.GOODS: check(Goods.describe(id)!="" and Goods.STORES.values().filter(func(list): return id in list).size()==1,"sold once "+id)
	g=firm(); for id in ["kasur","sepatu","jas","emas"]: check(Goods.buy(g,id,"Toko")=="","buy "+id)
	check(Goods.buy(g,"kasur","Toko")!="" and Goods.buy(g,"emas","Toko")=="" and g.d.goods.have.emas==2,"one bed, more gold")
	g.d.stress=50; g.d.energy=100; check(g.effort(100)==97,"shoes"); g.sleep_day(); check(g.d.stress==50-20-4,"bed"); g.known("dimas"); var rel=g.relation("dimas"); g.meet("dimas"); check(g.relation("dimas")>=rel+5,"suit")
	worth=g.wealth(); check(Goods.sell(g,"kasur")=="" and g.wealth()==worth and g.audit_book()=="","sold at book value")
	g.d.meals={}; for i in 3: Goods.buy(g,"kopi","Kafe")
	check(Goods.buy(g,"kopi","Kafe")!="" and Goods.buy(g,"vitamin","Apotek")=="" and Goods.buy(g,"vitamin","Apotek")!="","limits")
	Goods.buy(g,"parsel","Toko"); Goods.buy(g,"parsel","Toko"); g.known("dimas"); check(Goods.give(g,"parsel","dimas")=="" and g.d.inside.traces.is_empty(),"present for a friend"); g.known("laras"); Goods.give(g,"parsel","laras"); check(g.d.inside.traces.size()==1,"present at an office")
	g.d.cash=0; check(Goods.buy(g,"mi","Toko")!="","no money")
	# Old careers.
	var old=firm().d.duplicate(true); old.erase("retail"); old.erase("goods"); old.office=20; var up=Career.new().upgrade(old); check(up.office==100 and up.retail.own.is_empty() and up.goods.have.is_empty(),"old save")
	# Pages, doors and rooms.
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true; root.size=Vector2i(1280,720); root.add_child(scene); await process_frame
	g=firm(); scene.adopt(g)
	for k in range(14,28):
		check(City.LIMIT.has_point(Vector2(City.STOPS[k].x,City.STOPS[k].z)) and City.zone(Vector2(City.STOPS[k].x,City.STOPS[k].z))=="Pasar Baru","inside "+City.NAMES[k])
		scene.travel(k); check(scene.nearest()==k and scene.overlay.visible,"door "+City.NAMES[k]); await fits(City.NAMES[k])
		if k<27: scene.enter_office(k); check(scene.office!=null,"inside "+City.NAMES[k]); await process_frame; scene.attend(k,0); check(scene.overlay.visible,"served "+City.NAMES[k]); scene.exit_office()
	for size in [1.0,1.5]:
		scene.settings.text=size; scene.rebuild_ui()
		if size==1.0:
			for line in Retail.LINES: scene.line_page(line); await fits(line)
	scene.settings.text=1.0; scene.rebuild_ui()
	for line in Retail.LINES: g.d.retail.own[line]={"level":2,"stock":0,"policy":2,"last":0}
	g.d.retail.bought=["kokoh"]; g.d.retail.own.bangunan.level=2
	scene.settle_in(); check(scene.city.boards[8].text=="TOKO BANGUNAN","the row carries the names")
	scene.retail(); await fits("shops"); scene.line_page("bangunan"); await fits("owned line"); scene.rival_page("bangunan","beton"); await fits("rival")
	for id in Goods.GOODS: g.d.goods.have[id]=1
	scene.belongings(); await fits("belongings"); scene.home(); await fits("home"); scene.business(); await fits("business"); scene.person_page("dimas"); await fits("person"); scene.person_page("bayu"); await fits("official")
	print("%d retail checks, %d failures"%[n,fails])
	quit(1 if fails>0 else 0)
