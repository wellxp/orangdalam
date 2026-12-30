extends SceneTree
# Business tiers, loans, arrears, liquidation and the three endings.
const Career=preload("res://src/career.gd")
var checks=0
var errors=0
var scene

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func _initialize(): run.call_deferred()

func firm(wins=3,rep=30,fund=5000000):
	var g=Career.new()
	g.d.merge({"seed":77,"business":true,"jobs":3,"wins":wins,"done":wins,"rep":rep,"fund":fund},true)
	return g

func rest(g,days):
	for i in days: g.sleep_day()

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func heading() -> String: return scene.list.get_child(0).get_child(0).text

func run():
	# Tiers.
	var g=firm(3,30,20000000)
	check(g.contract(false).base==5000000,"first tier cap")
	check(g.hurdle()=="" and g.promote()=="" and g.d.tier==1 and g.d.hour==8,"promotion")
	check(g.contract(false).base==6400000,"second tier contracts")
	for sample in [[2,30,5000000],[3,24,5000000],[3,30,1999999]]:
		g=firm(sample[0],sample[1],sample[2])
		check(g.hurdle()!="" and g.promote()!="" and g.d.tier==0,"requirement "+str(sample))
	g=firm(10,60,50000000); g.d.tier=1
	check(g.promote()=="" and g.promote()!="" and g.d.tier==2,"top tier")
	g=firm(12,60); g.d.erase("tier"); g.save_game("user://finance")
	var old=Career.new(); old.load_game("user://finance")
	check(old.d.tier==2 and old.d.loan=={},"old save keeps its contracts")
	# T11: the loan is offset by the debt, and buying an asset makes no profit.
	g=firm()
	var worth=g.wealth()
	check(g.borrow(1000001)!="" and g.borrow(1000000)=="" and g.borrow(1000)!="","one loan within the limit")
	check(g.wealth()==worth and g.d.debt==1000000 and g.d.fund==6000000,"loan is not income")
	g.d.fund-=80000; g.d.gift=true
	check(g.wealth()==worth,"asset is not income")
	check(g.installment()==270000,"installment")
	rest(g,6); check(g.d.debt==1000000,"not due yet")
	rest(g,1); check(g.d.debt==750000 and g.wealth()==worth-20000,"first installment")
	rest(g,21); check(g.d.debt==0 and g.d.loan.is_empty() and g.wealth()==worth-80000,"loan repaid")
	g=firm(); g.borrow(500000); check(g.repay()=="" and g.d.debt==0 and g.d.fund==5000000,"early repayment")
	g=firm(0); check(g.borrow(1000)!="","no loan before the first project")
	# Uneven amounts still end at zero.
	g=firm(); g.borrow(999999); rest(g,28)
	check(g.d.debt==0 and g.d.fund==5000000-79996,"remainder %d"%g.d.fund)
	# Saving mid loan does not repeat an installment.
	g=firm(); g.borrow(1000000); rest(g,6); g.save_game("user://finance")
	for i in 2:
		old=Career.new(); old.load_game("user://finance"); old.sleep_day()
		check(old.d.debt==750000 and old.d.loan.left==3,"installment once")
	# Arrears.
	g=firm(); g.borrow(1000000); g.d.fund=100000
	rest(g,7)
	check(g.d.arrears==270000 and g.d.debt==1020000 and g.d.fund==100000 and g.d.rep==25,"missed installment")
	check("tunggakan" in g.bid(g.estimate(g.contract(false),800000,95)),"arrears close tenders")
	check(g.pay_arrears()=="" and g.d.arrears==170000 and g.d.debt==920000 and g.d.fund==0,"partial payment")
	check(g.pay_arrears()!="","empty business account")
	g.d.cash=200000; g.transfer(200000); g.pay_arrears()
	check(g.d.arrears==0 and g.d.overdue==0 and g.d.debt==750000 and g.d.loan.left==3,"arrears cleared")
	g=firm(); g.borrow(1000000); g.d.fund=0; rest(g,7)
	check(g.restructure()=="" and g.d.arrears==0 and g.d.debt==1020000 and g.d.loan.rest==1020000 and g.d.loan.interest==30600,"new schedule")
	rest(g,7); check(g.restructure()!="","only one new schedule")
	# Liquidation needs 14 days of arrears and negative equity.
	g=firm(); g.borrow(1000000); g.d.fund=0
	rest(g,20); check(not g.bankrupt() and g.liquidate()!="","too early")
	rest(g,1); check(g.bankrupt(),"bankrupt")
	var solvent=firm(); solvent.d.merge(g.d.duplicate(true),true); solvent.d.fund=9000000
	check(not solvent.bankrupt(),"positive equity")
	g.d.name="Arka"; g.d.cash=300000; g.d.integrity=66
	check(g.liquidate()=="" and g.d.end=="Mulai Lagi","liquidation")
	g.reopen()
	check(g.d.end=="" and not g.d.business and g.d.debt==0 and g.d.arrears==0 and g.d.cash==300000 and g.d.name=="Arka" and g.d.wins==3 and g.d.integrity==66 and g.d.restarts==1,"new page keeps the person")
	check(g.establish(200000)=="","can open again")
	# Story gifts cannot be paid with borrowed money.
	var Story=Career.Story
	for beat in Story.BEATS:
		if beat.id!="pekerja": continue
		g=firm(12,60,19000000); g.d.tier=1; g.borrow(6250000)
		check(Story.choose(g,beat,0)!="" and g.d.fund==25250000,"borrowed money is not a gift")
		g.repay(); g.d.fund+=2000000; check(Story.choose(g,beat,0)=="" and g.d.fund==1000000,"own money is")
	# T12: one ending, in order.
	g=firm(20,80,1500000000); g.d.bureau.total=1000000000; g.Bureau.begin(g); g.d.cases=1
	g.sleep_day(); check(g.d.end=="","open case delays the ending")
	g.Bureau.punish(g,false); check(g.d.end=="Harga Sebuah Keputusan","legal ending first")
	g=firm(20,80,1500000000); g.sleep_day()
	check(g.d.end=="Miliarder Arunika","wealth ending")
	g.proceed(); g.sleep_day(); check(g.d.end=="" and g.d.crowned,"play continues")
	g=firm(20,80,1500000000); g.d.tier=2; g.borrow(500000000); g.d.fund=900000000; g.sleep_day()
	check(g.d.end=="","borrowed money does not count")
	# Interface.
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.d.merge(firm(3,30,5000000).d,true)
	check("tingkat" in scene.goal()[1],"promotion mission")
	scene.objective(); click("Naik ke"); await fits("business")
	check(scene.d.tier==1,"promotion button")
	click("Pinjaman"); await fits("offer"); click("Pinjam Rp25.000.000"); await fits("terms"); click("Setujui")
	check(scene.d.debt==25000000 and heading()=="Pinjaman berjalan","loan page")
	scene.bank(); await fits("bank")
	scene.d.fund=0
	for i in 7: scene.sleep_day()
	check(heading()=="Tagihan menunggak" and "tunggakan" in scene.goal()[1],"arrears page")
	scene.purchase(); check(not scene.d.gift and heading()=="Belum bisa","no optional spending")
	for i in 14: scene.sleep_day()
	check(heading()=="Tagihan menunggak","bankruptcy notice"); await fits("arrears")
	click("Likuidasi"); await fits("liquidation"); click("Ya, tutup")
	check(heading()=="Mulai Lagi","ending page"); await fits("ending")
	click("Buka lembaran"); check(scene.d.end=="" and "usaha baru" in scene.goal()[1],"starts again")
	scene.business(); check(heading()=="Buka Usaha","registration page")
	scene.d.end="Miliarder Arunika"; scene.ending(); await fits("rich"); click("Lanjut mengejar")
	check(scene.d.end=="" and not scene.overlay.visible,"continue button")
	print(checks," finance checks, ",errors," failures")
	quit(1 if errors else 0)

func fits(name):
	for i in 3: await process_frame
	var rect=scene.list.get_global_rect()
	check(rect.position.y>10 and rect.end.y<710,"page fits "+name)
