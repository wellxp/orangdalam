extends SceneTree
# Taxes, bonds, stage payments, retention and slow payment.
const Career=preload("res://src/career.gd")
const Terms=preload("res://src/terms.gd")
var scene
var fails=0
var n=0

func check(ok:bool,what:String):
	n+=1
	if ok: return
	fails+=1
	print("FAIL ",what)

func _initialize(): run.call_deferred()

func firm(wins=12):
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":wins,"done":wins,"rep":60,"fund":900000000,"cash":5000000,"tier":2,"day":10},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	for field in g.d.skills: g.d.skills[field]=9
	return g

# A signed contract of a given kind and size, without an incident.
func signed(g,gov:bool,kind:String,price:int):
	var job=g.contract(gov,1.0,kind)
	job.base=price
	job.fee=0 if gov else int(price/80)
	var q=g.estimate(job,price,95)
	check(g.bid(q)=="","bid "+kind)
	g.decide(0); g.d.project.stage="sign"
	check(g.sign_contract()=="","sign "+kind)
	g.d.project.event=""
	return g.d.project

func rows(g) -> Array: return g.d.ledger.rows.map(func(row): return row[Career.WHAT])
func amount(g,what:String) -> int: return g.d.ledger.rows.filter(func(row): return row[Career.WHAT]==what).reduce(func(sum,row): return sum+row[Career.AMOUNT],0)

# Sleeps until the front project is paid and answers nothing.
func paid(g,q):
	for i in 60:
		if not q in g.active(): return
		g.sleep_day()
	check(false,"paid")

func click(prefix:String):
	for item in scene.list.find_children("*","Button",true,false):
		if str(item.get_meta("full",item.text)).begins_with(prefix) and not item.disabled:
			item.pressed.emit()
			return
	check(false,"button "+prefix)
func heading() -> String: return scene.list.get_child(0).get_child(0).text
func words() -> String:
	var all=""
	for node in scene.list.find_children("*","",true,false): if "text" in node: all+=str(node.get_meta("full",node.text))+"\n"
	return all

func run():
	# The figures themselves.
	for sample in [[40000000,true,0.0],[50000000,true,.5],[200000000,true,.5],[200000001,true,.3],[40000000,false,.3]]: check(Terms.advance(sample[0],sample[1])==sample[2],"advance %s"%[sample])
	check(Terms.bond(200000000,200000000)==0 and Terms.bond(300000000,300000000)==15000000 and Terms.bond(210000000,300000000)==15000000,"bond")
	check(Terms.levy(100000000,20000000,false,0)==500000,"small firm")
	check(Terms.levy(100000000,20000000,true,1)==2200000 and Terms.levy(100000000,20000000,true,9600000000)==3300000 and Terms.levy(100000000,-5,true,1)==0,"large firm")
	check(Terms.due(1)==45 and Terms.due(30)==45 and Terms.due(31)==75,"due day")
	# The first contract stays a lesson.
	var g=firm(0); var job=g.contract(false); var q=g.estimate(job,job.base,95)
	check(not q.terms and q.tax==0 and q.fee==int(job.base/80) and g.contract(true).fee==0,"first contract")
	# Private work: tax waits for the due day.
	g=firm(); var worth=g.wealth(); q=signed(g,false,"atk",40000000); g.deliver(); check(g.wealth()==worth+q.profit,"accepted work adds its profit after tax")
	worth=g.wealth(); paid(g,q); check(g.wealth()==worth and g.taxes()==200000 and g.d.tax.due==45,"tax owed %s"%[g.d.tax])
	check(g.agenda().any(func(entry): return entry==[45,"Pajak −Rp200.000"]) and g.bills(45)-g.bills(44)==200000,"tax in the calendar")
	while g.d.day<45: g.sleep_day()
	check(g.taxes()==0 and amount(g,"PPh")==200000 and g.d.tax.due==0 and g.d.arrears==0,"tax collected"); check(g.audit_book()=="","book")
	g=firm(); g.d.tax={"due":11,"income":700000,"vat":300000}; g.d.fund=0; worth=g.wealth(); g.sleep_day(); check(g.d.arrears==1000000 and g.d.debt==1000000 and g.taxes()==0 and g.wealth()==worth,"unpaid tax becomes arrears")
	g=firm(); g.d.tax={"due":45,"income":700000,"vat":300000}; check(g.pay_tax()=="" and g.taxes()==0 and g.pay_tax()!="","paid early")
	# Public goods above 200 million: advance, bond, tax withheld.
	g=firm(); worth=g.wealth(); var fund=g.d.fund; q=signed(g,true,"seragam",300000000)
	check(q.dp==90000000 and q.held==15000000 and g.d.fund==fund+75000000 and g.wealth()==worth,"advance and bond")
	g.deliver(); check(q.held==0 and amount(g,"Jaminan kembali")==15000000 and q.retain==0,"bond returned")
	worth=g.wealth(); paid(g,q); check(g.taxes()==0 and amount(g,"PPh dipotong")==1500000 and g.wealth()==worth and "Uang muka" in rows(g),"tax withheld")
	# Cancelling loses the bond.
	g=firm(); worth=g.wealth(); q=signed(g,true,"seragam",300000000); check(g.cancel()=="" and g.wealth()==worth-15000000 and g.audit_book()=="","bond lost")
	# The bond has to be affordable.
	g=firm(); job=g.contract(true,1.0,"seragam"); job.base=300000000; q=g.estimate(job,300000000,95); g.d.fund=q.cost-q.dp+q.bond-1; check(g.bid(q)!="","bond counted in the bid"); g.d.fund+=1; check(g.bid(q)=="" and g.reserved()==g.d.fund,"bond reserved")
	# Construction: stage payment and retention.
	for quality in [95,80]:
		g=firm(); q=signed(g,true,"renovasi",300000000); q.quality=maxi(quality,q.need); worth=g.wealth(); g.deliver()
		while q.stage=="work": g.sleep_day()
		check(amount(g,"Termin 50%")==105000000 and q.dp==195000000,"stage payment")
		worth=g.wealth(); paid(g,q)
		check(g.d.retained.size()==1 and g.d.retained[0].amount==15000000 and g.wealth()==worth,"retention held")
		check(g.agenda().any(func(entry): return entry[1].begins_with("Retensi")),"retention in the calendar")
		g.save_game("user://terms"); var other=Career.new(); other.load_game("user://terms"); check(other.d.retained==g.d.retained and other.wealth()==g.wealth(),"saved")
		for i in Terms.UPKEEP: g.sleep_day()
		check(g.d.retained.is_empty() and amount(g,"Retensi kembali")==15000000 and amount(g,"Perbaikan garansi") in [0,7500000] and g.audit_book()=="","retention released")
	# Turnover above 4.8 billion: tax on profit and VAT in trust.
	g=firm(); g.d.turnover=4790000000; q=signed(g,false,"atk",40000000); g.deliver(); paid(g,q); check(g.d.large and g.d.tax.vat==0,"grown up")
	g.d.tax={"due":0,"income":0,"vat":0}; q=signed(g,false,"atk",40000000); g.deliver(); worth=g.wealth(); paid(g,q)
	check(g.d.tax.vat==4400000 and g.d.tax.income==q.tax and q.tax>200000 and g.wealth()==worth,"VAT in trust")
	q=signed(g,true,"seragam",60000000); g.deliver(); paid(g,q); check(g.d.tax.vat==4400000,"agencies pay VAT themselves")
	# Slow payment, both kinds and every answer.
	for gov in [true,false]:
		var slow=0; var tries=60
		for s in tries:
			g=firm(); g.d.seed=s; g.d.level=2
			q=signed(g,gov,"seragam" if gov else "atk",40000000); g.deliver()
			while q.get("event","")=="" and q in g.active(): g.sleep_day()
			if q.get("event","")=="": continue
			slow+=1
			var choice=s%3; var due=q.due; worth=g.wealth(); var pay=q.price
			check(due-g.d.day==q.slip and q.slip>=2 and q.slip<=Terms.LATE[gov][2][1],"slip %d"%q.slip)
			g.d.hour=7; check(g.respond(choice)=="" and g.respond(choice)!="","answer")
			if choice==0: check(q.due==due,"wait")
			if choice==1: check(q.due<due and q.due>g.d.day,"chased")
			if choice==2: check(q.due==g.d.day+1 and g.wealth()<worth and (g.d.story.bribes==1 and g.d.audit==0 and not g.d.inside.traces[0].light if gov else q.price==pay-800000),"paid for speed")
			paid(g,q); check(g.d.wins==13 and g.audit_book()=="","settled once")
		var odds=Terms.LATE[gov][2][0]
		check(absf(100.0*slow/tries-odds)<18,"slow %s %d of %d"%[gov,slow,tries])
	# Contracts from before these rules are paid the old way.
	g=firm(); q=signed(g,true,"seragam",300000000)
	for key in ["terms","tax","bond","retain","held"]: q.erase(key)
	g.deliver(); paid(g,q); check(g.taxes()==0 and not "PPh dipotong" in rows(g),"old contract")
	var past=Career.new(); for key in ["tax","turnover","year","large","retained"]: past.d.erase(key)
	past.save_game("user://terms"); g=Career.new(); g.load_game("user://terms"); check(g.taxes()==0 and g.d.retained.is_empty(),"old save")
	# Pages.
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true; root.add_child(scene); await process_frame
	g=firm(); g.d.tax={"due":45,"income":700000,"vat":300000}; scene.adopt(g)
	scene.business(); await fits("business"); click("Pajak"); check(heading()=="Pajak" and "Rp700.000" in words(),"tax page"); await fits("tax")
	click("Bayar sekarang"); check(scene.game.taxes()==0,"paid on the page")
	g=firm(); scene.adopt(g); job=g.contract(true,1.0,"renovasi"); job.base=300000000; job.share=1.0
	scene.confirm_bid(g.estimate(job,300000000,95)); await fits("review"); for part in ["Jaminan","Retensi","Pajak","tidak dipungut"]: check(part in words(),"review "+part)
	q=signed(g,true,"seragam",300000000); g.deliver(); q.event="papers"; q.reason=0; q.slip=6; q.due=g.d.day+6
	scene.project(); await fits("papers"); click("Beri uang pelicin"); check(heading()=="Ini melanggar hukum" and scene.d.story.bribes==0,"warned"); click("Batal"); check(q.event=="papers","still open")
	click("Datangi"); check(q.event=="","visited"); scene.project(); await fits("waiting"); check("PPh" in words(),"net amount shown")
	print("terms: ",n," checks, ",fails," failures")
	quit(1 if fails else 0)

func fits(what:String):
	for i in 3: await process_frame
	check(scene.list.size.y<640,"%s fits %d"%[what,scene.list.size.y])
