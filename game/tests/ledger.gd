extends SceneTree
# The book of transactions and the sounds that follow it.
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

func booked(g,label): check(g.audit_book()=="",label+" "+g.audit_book())

func open(g):
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	return g

func firm(cash=5000000,fund=600000000):
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":12,"done":12,"rep":80,"fund":fund,"cash":cash,"tier":2},true)
	return open(g)

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func run():
	# T02 again, this time read from the book. FR-06 gives the balances.
	var g=Career.new(); g.d.seed=5
	g.work(1); g.work(2); g.establish(500000)
	var job=g.contract(false); g.bid(g.estimate(job,800000,95)); g.decide(0); g.d.project.stage="sign"; g.sign_contract(); g.d.project.event=""; g.deliver()
	while not g.d.project.is_empty(): g.sleep_day()
	var business=g.d.ledger.rows.filter(func(row): return Career.BUSINESS in [row[Career.FROM],row[Career.TO]])
	check(business.map(func(row): return row[Career.FUND])==[500000,490000,730000,150000,710000],"FR-06 balances %s"%[business.map(func(row): return row[Career.FUND])])
	check(g.d.cash==175000 and g.d.fund==710000,"T02"); booked(g,"T02")
	check(business.slice(1).all(func(row): return row[Career.PROJECT].begins_with("P001 ")),"project number")
	var sum=g.totals(Career.BUSINESS); check(sum.in-sum.out==210000 and sum.moved==500000,"profit without transfers")
	# Every other way money moves.
	g=firm(900000000); g.transfer(1000); g.withdraw(500); g.buy_home(1); g.buy_home(2); g.buy_vehicle("motor"); g.buy_vehicle("suv"); g.sell_home(); g.sell_vehicle(); check(g.d.ledger.rows.size()==8,"personal rows"); booked(g,"assets")
	g=firm(); g.borrow(100000000); g.hire("mira"); for i in 31: g.sleep_day()
	booked(g,"loan and wages"); var kinds=g.d.ledger.rows.map(func(row): return row[Career.WHAT])
	check("Gaji" in kinds and "Bunga" in kinds and "Angsuran pokok" in kinds,"wage and interest rows"); g.dismiss("mira"); g.repay(); booked(g,"repaid")
	g=firm(0,0); g.d.arrears=500; g.d.debt=500; g.d.cash=1000; open(g); g.transfer(800); g.pay_arrears(); booked(g,"arrears")
	g=firm(); g.d.end="Mulai Lagi"; g.reopen(); check(g.d.fund==0 and g.d.ledger.rows[-1][Career.WHAT]=="Likuidasi","liquidation"); booked(g,"liquidation")
	for id in Career.News.EVENTS:
		for i in Career.News.EVENTS[id].choices.size(): g=firm(); g.d.news.id=id; g.react(id,i); booked(g,id)
	for beat in Career.Story.BEATS:
		if beat.has("choices"):
			for i in beat.choices.size(): g=firm(); Career.Story.choose(g,beat,i); booked(g,beat.id)
	g=firm(); job=g.contract(false,.3); g.bid(g.estimate(job,job.base,95)); g.decide(2); g.d.project.stage="sign"; g.sign_contract(); g.cancel(); booked(g,"bribe and cancel")
	# Late payment, repair and penalty.
	g=firm(); job=g.contract(false,.3); g.bid(g.estimate(job,job.base,70)); g.decide(0); g.d.project.stage="sign"; g.sign_contract(); g.d.project.event=""; g.d.day+=6; g.d.project.quality=50; g.deliver(); g.d.energy=100; g.d.hour=7; g.repair()
	for i in 12: g.sleep_day()
	booked(g,"repair and penalty"); kinds=g.d.ledger.rows.map(func(row): return row[Career.WHAT]); check("Perbaikan" in kinds and "Penalti terlambat" in kinds and "Pelunasan" in kinds,"repair rows %s"%[kinds])
	# The replay notices tampering.
	g.d.fund+=1; check(g.audit_book()!="","unbooked money"); g.d.fund-=1; g.d.ledger.rows[0][Career.AMOUNT]+=1; check(g.audit_book()!="","changed row")
	# Saves: a big book stays quick, an old one opens with present balances.
	g=firm()
	for i in 3000: g.move("Klien swasta",Career.BUSINESS,1000,"Pelunasan",{"no":"P001 Alat tulis kantor"})
	var start=Time.get_ticks_msec(); g.save_game("user://ledger"); var took=Time.get_ticks_msec()-start
	print("3000 rows: %d KB, %d ms"%[FileAccess.get_file_as_bytes("user://ledger.sav").size()/1024,took]); check(took<120,"save time")
	var other=Career.new(); other.load_game("user://ledger"); booked(other,"loaded")
	g.d.erase("ledger"); g.save_game("user://ledger"); other=Career.new(); other.load_game("user://ledger"); booked(other,"old save"); check(other.d.ledger.open==[g.d.cash,g.d.fund],"opening balance")

	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	for key in scene.sound.EFFECTS+["kota","kantor","malam","siang","jangkrik"]: check(load(scene.sound.FOLDER%key) is AudioStreamWAV,"sound "+key)
	for key in ["kota","kantor","malam","siang","jangkrik"]: check(load(scene.sound.FOLDER%key).loop_mode==AudioStreamWAV.LOOP_FORWARD,"loop "+key)
	scene.d.merge(firm().d,true); scene.listen()
	var heard=func(key,label): check(key in scene.sound.played,"%s, got %s"%[label,scene.sound.played]); scene.sound.played.clear()
	scene.sound.played.clear()
	scene.bank(); scene.sound.played.clear()
	click("Tarik laba"); check(not "masuk" in scene.sound.played and not "keluar" in scene.sound.played,"own transfer is quiet"); heard.call("klik","click")
	scene.game.work(1); scene.update_ui(); heard.call("masuk","income")
	scene.purchase(); heard.call("keluar","spending")
	job=scene.game.contract(false,.3); scene.game.bid(scene.game.estimate(job,job.base,95)); scene.update_ui(); heard.call("keluar","bid")
	scene.d.project.stage="sign"; scene.update_ui(); heard.call("menang","won"); scene.d.project.stage="lost"; scene.update_ui(); heard.call("kalah","lost")
	scene.d.project={}; scene.d.day+=1; scene.update_ui(); heard.call("pagi","morning")
	scene.d.case={"stage":"exam","due":9,"items":[]}; scene.update_ui(); heard.call("awas","examination"); scene.d.case={}
	scene.update_ui(); check(scene.sound.played.is_empty(),"nothing happened, no sound")
	scene.d.news.id="nasi_bungkus"; scene.news(); heard.call("pesan","message"); scene.d.news.id=""
	scene.close(); scene.d.hour=9; scene.update_ui(); check(scene.sound.theme=="kota" and scene.sound.ambience=="siang","day")
	scene.d.hour=20; scene.update_ui(); check(scene.sound.theme=="malam" and scene.sound.ambience=="jangkrik","night"); scene.d.hour=9
	scene.enter_office(4); heard.call("pintu","door"); check(scene.sound.theme=="kantor" and scene.sound.ambience=="","office"); scene.exit_office()
	scene.sound.played.clear(); for i in 20: scene.sound.walked(.13)
	check(scene.sound.played==["langkah1","langkah2"],"footsteps %s"%[scene.sound.played])
	scene.sound.played.clear(); scene.adopt(firm(1,1)); check(not "keluar" in scene.sound.played and not "masuk" in scene.sound.played,"loading is quiet")
	scene.settings_page(); click("Musik"); click("Musik"); check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Musik")) and not AudioServer.is_bus_mute(0),"music alone is muted")
	# The book on screen.
	g=firm(); g.d.wins=12
	for n in 9:
		job=g.contract(false,.3); g.d.tried={}; g.bid(g.estimate(job,job.base,95)); g.decide(0); g.d.project.stage="sign"; g.sign_contract(); g.d.project={}
	g.work(1); scene.adopt(g)
	for size in [1.0,1.5]:
		scene.settings.text=size; scene.rebuild_ui()
		for view in [scene.bank,scene.book,scene.book.bind(Career.BUSINESS,1),scene.book.bind(Career.PERSONAL),scene.book_projects,scene.settings_page]:
			view.call()
			for i in 3: await process_frame
			var panel=scene.scroll.get_global_rect()
			var ok=panel.position.y>=0 and panel.end.y<=720
			for item in scene.list.get_children(): if item.get_global_rect().end.x>panel.end.x+1: ok=false
			check(ok,"readable book %s"%panel)
	scene.bank(); click("Buku kas"); click("Lebih lama"); click("Lebih baru"); click("Per proyek"); click("P009"); click("Kembali"); click("Lebih lama"); click("P003"); click("Kembali"); click("Kembali"); click("Lihat uang pribadi"); click("Kembali")
	check(scene.list.get_child(0).get_child(0).text=="BankKu  /  Bank Arunika","navigation")
	print(checks," ledger checks, ",errors," failures")
	quit(1 if errors else 0)
