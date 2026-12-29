extends SceneTree
# The tender sites, shopping, gifts to officials, leases, the office and food.
const Career=preload("res://src/career.gd")
const Portal=preload("res://src/portal.gd")
const Shop=preload("res://src/shop.gd")
var checks=0
var errors=0
var scene

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func _initialize(): run.call_deferred()

func firm(tier=1,fund=90000000):
	var g=Career.new()
	g.d.merge({"seed":5,"name":"Arka","business":true,"jobs":3,"wins":13,"done":13,"rep":60,"fund":fund,"cash":5000000,"tier":tier},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	return g

func signed(tier=1,quality=95,kind="atk"):
	var g=firm(tier)
	var job=g.contract(false,.3,kind); g.bid(g.estimate(job,job.base,quality)); g.decide(0)
	g.d.project.stage="sign"; g.sign_contract(); g.d.project.event=""
	return g

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func heading() -> String: return scene.list.get_child(0).get_child(0).text
func names() -> Array: return scene.web.shown().map(func(row): return row.name)
func settle(): for i in 3: await process_frame

func run():
	# Every list is complete and adds up.
	for kind in Career.Catalog.JOBS:
		check(Shop.ITEMS.has(kind) and is_equal_approx(Shop.ITEMS[kind].reduce(func(sum,item): return sum+item[1],0.0),1.0),"list "+kind)
		for quality in [95,70]:
			var g=signed(1,quality,kind); var q=g.d.project; var cost=q.cost; var fund=g.d.fund; var worth=g.wealth()
			for i in g.basket(q).size(): check(g.purchase(i,g.plan(q))=="","buy %s %d"%[kind,i])
			check(q.cost==cost and q.quality==quality and g.wealth()==worth and g.d.fund-g.reserved()==fund-cost,"plan costs what was calculated: "+kind)
			check(g.deliver()=="" and g.d.fund==fund-cost and g.audit_book()=="","delivery pays the rest: "+kind)
	# Choices change cost, quality and what the client thinks.
	var g=signed(); var q=g.d.project; var profit=q.profit
	for i in 3: g.purchase(i,"hemat")
	check(q.quality==70 and q.profit>profit and q.shift<=-10 and g.purchase(0,"karya")!="","all cheap")
	g.deliver(); check(q.stage=="wait","cheap goods can pass"); var rep=g.d.rep
	for i in 5: g.sleep_day()
	check(g.d.rep==rep+3,"disappointed client %d"%(g.d.rep-rep))
	g=signed(); q=g.d.project; profit=q.profit
	for i in 3: g.purchase(i,"karya")
	check(q.quality==100 and q.profit<profit,"best goods"); g.deliver(); rep=g.d.rep
	for i in 5: g.sleep_day()
	check(g.d.rep==rep+12,"pleased client")
	g=signed(); g.d.fund=1000; check(g.purchase(0,"rani")!="" and g.d.fund==1000,"no money, no goods")
	g=signed(); g.d.project.event="stock"; check(g.purchase(0,"rani")!="","event first")
	g=signed(); q=g.d.project; g.purchase(0,"karya"); var kept=g.d.fund; g.save_game("user://portal"); var copy=Career.new(); copy.load_game("user://portal")
	check(copy.purchase(0,"rani")!="" and copy.d.fund==kept and copy.purchase(1,"rani")=="" and copy.audit_book()=="","saved half way")

	# Gifts to the buyer: more money, better odds and more traces, never certain.
	var share=[]
	for level in 3:
		var turned=0; var seen=0; var proven=0
		for s in 600:
			g=firm(); g.d.seed=s+1
			var job=g.contract(false,.3,"atk"); q=g.estimate(job,job.base,70); q.rivals=[{"name":"PT Mega Niaga","price":int(job.base*.7),"quality":100,"timely":100}]
			g.bid(q); var fund=g.d.fund; var fee=g.favour(level); g.decide(2,level)
			if g.d.fund!=fund-fee: check(false,"fee")
			turned+=int(q.stage=="sign"); proven+=int(g.d.inside.traces[0].proof.size()>=2)
		share.append([turned/6.0,proven/6.0])
		check(absf(turned/6.0-Career.FAVOURS[level].win)<6 and absf(proven/6.0-Career.exposure(level))<6,"odds as shown %d: %s"%[level,share[-1]])
	check(share[0][0]<share[1][0] and share[1][0]<share[2][0] and share[2][0]<95,"rising, never certain")
	g=firm(); var small=g.contract(false,.3,"atk"); g.bid(g.estimate(small,small.base,95)); g.d.fund=g.reserved()+1000
	check(g.decide(2,2)!="" and g.d.project.stage=="offer","not with promised money")

	# Gifts to the examiner.
	for level in 3:
		var closed=0; var later=0
		for s in 400:
			g=firm(); g.d.seed=s+1; g.d.case={"stage":"exam","items":[{"day":1,"proof":["Mutasi kas","Keterangan saksi"]}]}
			var fund=g.d.fund; var fee=g.hush(level); var cases=g.d.cases
			g.bribe_examiner(level)
			if g.d.fund!=fund-fee or not g.d.case.is_empty(): check(false,"examiner fee")
			if g.d.cases==cases: closed+=1; later+=int(g.d.audit>0)
			elif g.d.cases!=cases+1 or g.d.rep!=25 or g.d.ban!=g.d.day+7: check(false,"reported")
		check(absf(closed/4.0-Career.HUSH[level].win)<8 and later>0 and later<closed,"examiner %d closes %.0f%%"%[level,closed/4.0])
	g=firm(); g.d.case={"stage":"exam","items":[]}; g.d.fund=0; g.d.cash=0; check(g.bribe_examiner(0)!="" and g.d.case.stage=="exam","empty pockets")
	g=firm(); g.d.cases=1; g.d.seed=1
	while true:
		copy=Career.new(); copy.d=g.d.duplicate(true); copy.d.case={"stage":"exam","items":[]}; copy.bribe_examiner(0)
		if copy.d.cases==2: break
		g.d.seed+=1
	check(copy.d.end=="Harga Sebuah Keputusan" and "menyuap" in "\n".join(copy.dossier()),"second ruling ends the career")

	# Leases.
	g=firm(); g.d.cash=5000000; var worth=g.wealth()
	check(g.rent("home",1)=="" and g.home_level()==1 and g.d.home==0 and g.d.cash==4400000 and g.wealth()==worth-600000,"rent a home")
	check(g.rent("home",1)!="" and g.agenda().any(func(e): return e[0]==8 and "Sewa" in e[1]),"once, and in the calendar")
	g.d.stress=80; g.sleep_day(); check(g.d.stress==50,"sleeps better")
	for i in 6: g.sleep_day()
	check(g.d.cash==3800000 and g.d.rents.home.due==15,"paid every week")
	g.d.cash=100; for i in 7: g.sleep_day()
	check(not g.d.rents.has("home") and g.home_level()==0 and g.d.cash==100 and g.d.arrears==0,"ends without debt")
	g=firm(); check(g.rent("vehicle","mobil")=="" and g.ride()=="mobil" and g.d.vehicle=="","rent a car")
	g.d.cash=500000000; check(g.buy_vehicle("motor")=="" and g.ride()=="mobil" and g.buy_vehicle("suv")=="" and not g.d.rents.has("vehicle") and g.ride()=="suv","bought car replaces the lease")
	check(g.rent("vehicle","mobil")!="","no lease below what is owned")
	# The office.
	g=firm(1); check(g.slots()==1 and g.rent("office",1)=="" and g.slots()==2 and g.hands()==2 and g.d.fund==89500000,"rented office")
	check(g.bills(8)==500000 and g.end_rent("office")=="" and g.slots()==1,"office bill")
	worth=g.wealth(); check(g.buy_office(1)=="" and g.wealth()==worth-3000000 and g.equity()==g.wealth()-g.d.cash and g.slots()==2,"office is a business asset")
	check(g.buy_office(2)!="" and g.sell_office()=="" and g.slots()==1 and g.audit_book()=="","sold again")
	check(firm(0).rent("office",1)=="" and Career.new().rent("office",1)!="","needs a business")
	g=firm(); g.buy_office(1); g.d.end="Mulai Lagi"; g.reopen(); check(g.d.premises==0 and g.d.fund==0 and g.audit_book()=="","office goes with the business")
	# Food.
	g=firm(); g.d.energy=20; g.d.stress=30
	check(g.eat(1)=="" and g.d.energy==60 and g.d.stress==25 and g.d.hour==8 and g.d.cash==4975000,"a meal")
	check(g.eat(0)=="" and g.eat(0)=="" and g.eat(0)!="" and g.eaten()==3,"three a day"); g.sleep_day(); g.d.stress=0; check(g.eaten()==0 and g.eat(1)!="","new day, not hungry")
	var old=firm().d
	for key in ["rents","premises","meals"]: old.erase(key)
	g=Career.new(); g.d=g.upgrade(old); check(g.home_level()==0 and g.slots()==1 and g.wealth()==95000000,"old saves")

	# The sites.
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.phone(); click("Ojek"); scene.market(true); check(heading().begins_with("Buka Usaha"),"business first")
	scene.adopt(firm()); scene.market(true); await settle()
	check(scene.web.visible and names().size()>=12 and scene.web.links().size()>=3,"public site %d"%names().size())
	var before=names(); scene.market(false); check(names()!=before and not scene.web.gov,"private site"); scene.market(true); check(names()==before,"same packages again")
	var codes={}
	for row in scene.web.shown(): codes[row.code]=true
	check(codes.size()>=names().size()-1,"codes")
	scene.web.tab=1; check(scene.web.shown().all(func(r): return r.state=="open") and scene.web.shown().size()==3,"open today")
	scene.web.tab=3; check(scene.web.shown().all(func(r): return r.state=="done"),"finished"); scene.web.tab=0
	scene.web.field="jasa"; check(scene.web.shown().all(func(r): return r.field=="jasa"),"filter"); scene.web.field=""
	scene.web.words=scene.web.shown()[4].code; check(scene.web.shown().size()>=1,"search by code"); scene.web.words="tidakada"; scene.web.fill(); check(scene.web.shown().is_empty() and scene.web.links().is_empty(),"nothing found"); scene.web.words=""
	scene.web.sort_by("value"); var values=scene.web.shown().map(func(r): return r.value); var sorted_values=values.duplicate(); sorted_values.sort(); sorted_values.reverse(); check(values==sorted_values,"sort by value")
	scene.web.sort_by("name")
	for size in [1.0,1.25,1.5]:
		scene.settings.text=size; scene.rebuild_ui(); scene.market(true); await settle()
		check(scene.web.get_child(0).get_global_rect().end.x<=1280 and scene.web.get_child(0).get_global_rect().end.y<=720 and scene.web.body.get_combined_minimum_size().x<=scene.web.body.size.x+1,"site at %d%%"%(size*100))
	scene.settings.text=1.0; scene.rebuild_ui()
	# From the site to a signed contract, shopping included.
	scene.market(false); var kind=scene.game.board(false)[0]
	click(Career.Catalog.JOBS[kind].title); check(not scene.web.visible and heading()==Career.Catalog.JOBS[kind].title,"package page")
	click("Pemasok utama"); click("Ajukan"); check("Tolak" in scene.list.get_child(2).text,"request"); click("Beri uang"); await settle()
	var buyer=scene.game.Contact.speaker(scene.game,scene.d.project); check(heading()=="Beri uang ke "+Career.People.PEOPLE[buyer].name and scene.list.get_global_rect().end.y<710,"choose an amount"); click("Batal"); click("Tolak")
	scene.d.project.stage="sign"; scene.project(); click("Tanda tangan"); scene.d.project.event=""; scene.project()
	click("Belanja"); await settle(); check(heading()=="Belanja kebutuhan" and scene.list.get_global_rect().end.y<710,"shopping page")
	for i in 3:
		var row=scene.list.get_children().filter(func(n): return n is HFlowContainer)[0]
		row.get_child(0).pressed.emit()
	check(scene.game.bought(scene.d.project)==3,"three items"); click("Lanjut ke pengiriman"); check(scene.list.get_children().any(func(n): return n is Button and (n.text.begins_with("Kirim pesanan") or n.text.begins_with("Mulai pengerjaan"))),"ready to ship")
	scene.market(false); check(scene.web.shown().any(func(r): return r.state=="mine"),"own package listed"); scene.close(); check(not scene.web.visible and not scene.overlay.visible,"site closes")
	# The other pages.
	scene.adopt(firm(2,900000000)); scene.d.cash=500000000
	for step in [scene.assets,scene.premises,scene.meals,scene.offer_home.bind(1),scene.offer_vehicle.bind("suv"),scene.offer_office.bind(2),scene.business]:
		step.call(); await settle(); check(scene.scroll.get_global_rect().end.y<=720 and scene.list.get_global_rect().end.y<712,"page fits "+heading())
	scene.offer_office(1); click("Sewa"); check(scene.homestead.plate!=null and "ARKA" in scene.homestead.plate.text and heading()=="Kantor usaha","office in town")
	scene.offer_vehicle("mobil"); click("Sewa"); check(scene.homestead.car!=null and heading()=="Rumah dan kendaraan","rented car at home")
	scene.offer_home(2); click("Sewa"); check(scene.homestead.shown[0]==2,"rented home"); scene.offer_home(2); click("Berhenti"); check(scene.homestead.shown[0]==0,"moved out")
	scene.d.energy=30; scene.open_service(0); click("Makan"); click("Nasi"); check(scene.d.energy==70 and heading()=="Makan di Warung Ibu","eat at the stall")
	scene.d.case={"stage":"exam","items":[]}; scene.examination(); await settle(); check(scene.list.get_global_rect().end.y<710,"examination fits"); click("Suap petugas supaya"); var cases=scene.d.cases; scene.list.get_child(2).pressed.emit(); check(heading()=="Antar amplop","carried by hand"); scene.d.hour=20; scene.travel(scene.Errand.STOP); click("Serahkan")
	check(heading() in ["Amplop berpindah tangan","Suap dilaporkan"] and scene.d.case.is_empty() and (heading()=="Suap dilaporkan")==(scene.d.cases>cases),"examiner page "+heading())
	print(checks," portal checks, ",errors," failures")
	quit(1 if errors else 0)
