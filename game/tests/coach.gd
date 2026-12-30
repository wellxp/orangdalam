extends SceneTree
# A new player from the first step to the first payment, and what comes after.
const Career=preload("res://src/career.gd")
const Coach=preload("res://src/coach.gd")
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

func click(part:String):
	for button in scene.list.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and part in button.text+button.tooltip_text: button.pressed.emit(); return
	check(false,"button "+part)

func words() -> String: return " ".join(scene.list.find_children("*","Label",true,false).map(func(l): return l.text))

func says(id:String) -> bool: return Coach.CARDS[id][1] in words()

func fits(what:String):
	for i in 3: await process_frame
	check(scene.list.get_combined_minimum_size().y<710,"%s fits: %d"%[what,scene.list.get_combined_minimum_size().y])

func line(part:String,what:String):
	scene.update_ui()
	check(scene.coach_box.visible and part in scene.coach_text.text,"%s: %s"%[what,scene.coach_text.text])

func game_says(text:String): scene.game.record(text); scene.update_ui()

func run():
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true; root.size=Vector2i(1280,720); root.add_child(scene); await process_frame
	var g=scene.game
	check(not scene.coach_box.visible,"quiet in automatic tests")
	scene.telling=true; g.d.name="Arka"
	for beat in Career.Story.BEATS: g.d.story.told[beat.id]=0
	# The first ten minutes, one line at a time.
	line("W A S D","walking")
	for size in [1.0,1.25,1.5]:
		scene.settings.text=size; scene.rebuild_ui(); await process_frame; await process_frame; scene.update_ui(); await process_frame
		var box=scene.coach_box.get_global_rect(); check(box.position.y>0 and box.end.y<=720 and box.end.x<=1280 and not box.intersects(scene.task.get_global_rect()),"banner at %d%% %s"%[size*100,box])
	scene.settings.text=1.0; scene.rebuild_ui()
	g.d.coach.seen.jalan=true; line("Warung Ibu","where to go"); g.work(1); line("Rani","second job"); g.work(2); line("Usaha","own business")
	g.establish(500000); line("Paket ATK","first tender")
	scene.tender(false,"atk"); check(says("tender"),"price explained"); await fits("tender"); click("Pemasok utama"); check(says("tinjau"),"profit explained"); await fits("review"); scene.tender(false,"atk"); check(not says("tender"),"only once")
	var job=g.published(false,1.0,"atk"); g.bid(g.estimate(job,800000,95)); line("pesan","a reply is waiting")
	g.decide(0); scene.project(); check(says("menang") and g.d.project.stage=="sign","result explained"); await fits("result"); line("tanda tangani","sign")
	g.sign_contract(); line("Belanja","shop"); scene.shopping(); check(says("belanja"),"quality explained"); await fits("shopping")
	g.deliver(); line("belum masuk","waiting for the money")
	while g.d.wins==0: g.sleep_day()
	scene.close(); check(not scene.coach_box.visible,"done after the first payment")
	# Messages are small and leave by themselves.
	for size in [1.0,1.5]:
		scene.settings.text=size; scene.rebuild_ui()
		game_says("Kepada Ibu  •  "+"pesan yang cukup panjang ".repeat(12)); for i in 3: await process_frame
		var spot=scene.info.get_global_rect(); check(scene.info.visible and spot.size.x<=scene.NOTE_WIDE*size+1 and spot.size.y<110*size and absf(spot.get_center().x-scene.get_viewport().get_visible_rect().size.x*.5)<2,"small message %s"%spot)
		scene.age_notes(2.5); check(scene.info.visible,"time to read"); scene.menu(); scene.age_notes(20); scene.close(); check(scene.info.visible,"waits under a page")
		scene.age_notes(7); check(not scene.info.visible,"gone"); scene.update_ui(); scene.rebuild_ui(); check(not scene.info.visible,"stays gone"); game_says("Pendek"); check(scene.info.visible and scene.info.size.x<140*size,"the next one"); scene.age_notes(4)
	scene.settings.text=1.0; scene.rebuild_ui()
	# Skipping.
	g=firm(0); g.d.jobs=0; g.d.business=false; scene.adopt(g); scene.d.story.told=scene.d.story.told; scene.update_ui(); check(scene.coach_box.visible,"new career"); scene.overlay.hide(); scene.age_notes(15); scene.update_ui(); check(not scene.coach_box.visible,"a hint does not stay"); scene.d.coach.seen.jalan=true; scene.update_ui(); check(scene.coach_box.visible,"the next hint does");  scene.end_coaching(); check(not scene.coach_box.visible and Coach.card(g.d,"bank").is_empty(),"skipped")
	scene.handbook(); await fits("handbook"); click("Petunjuk di layar"); check(g.d.coach.on,"switched on again")
	for i in Coach.BOOK.size(): scene.topic(i); await fits(Coach.BOOK[i][0])
	scene.phone(); await fits("phone"); click("Buku Panduan"); scene.menu(); await fits("menu")
	# Every other card appears on its page.
	g=firm(); g.known("bayu").rel=70; g.d.inside.ring.rizal={"owed":0,"next":99,"nephew":false,"wage":0}; g.known("rizal"); g.Insider.trace(g,"x",["A"]); scene.adopt(g); scene.telling=true
	for step in [["pemerintah",func(): scene.tender(true,"seragam")],["usaha",scene.business],["bank",scene.bank],["pejabat",scene.person_page.bind("bayu")],["belakang",scene.back_door.bind(true,"seragam",1.0)],["jejak",scene.risk_page]]:
		step[1].call(); check(says(step[0]),"card "+step[0]); await fits(step[0])
	g.d.retail.own.alat={"level":2,"stock":0,"policy":0,"last":0}; scene.retail(); check(says("toko"),"card shops"); scene.line_page("alat"); check(says("monopoli"),"card monopoly"); await fits("line"); g.d.retail.own={}
	Career.Election.open(g); scene.election(); check(says("pemilihan"),"card election"); await fits("election")
	g.d.bureau.total=4000000000; g.Bureau.begin(g); scene.examination(); check(says("diperiksa"),"card examination"); await fits("examination")
	check(Coach.CARDS.keys().all(func(id): return id in ["kalah","pemasok"] or id in g.d.coach.seen or id in ["tender","tinjau","menang","belanja"]),"every card has a page")
	# Surya comes after a lost public tender, Ratih the morning after.
	for index in 2:
		g=firm(3); g.d.tier=1; Coach.tick(g); check(g.d.inside.mail.is_empty(),"nobody calls a winner")
		Coach.lost(g,{"gov":true}); Coach.tick(g); var m=g.d.inside.mail[0]; check(m.type=="surya","Surya calls"); scene.adopt(g); check(scene.letter(),"his message"); await fits("surya")
		var before=g.relation("bayu"); check(g.Insider.answer(g,m,index)=="" and (g.relation("bayu")>before)==(index==0) and g.d.inside.traces.is_empty(),"an introduction is no crime")
		Coach.tick(g); check(g.d.inside.mail[0].type=="ratih","Ratih warns"); scene.letter(); await fits("ratih"); g.d.inside.mail=[]; for i in 5: Coach.tick(g)
		check(g.d.inside.mail.is_empty(),"both only once")
		g.d.story.gov=1; check(("Bayu" in scene.goal()[1])==(index==0),"goal follows the answer: "+scene.goal()[1])
	g=firm(3); g.d.tier=1; g.d.inside.ring.bayu={"owed":0,"next":99,"nephew":false,"wage":0}; Coach.lost(g,{"gov":true}); Coach.tick(g); check(not g.Insider.waits(g,"surya") and g.Insider.waits(g,"ratih"),"no introduction to a friend")
	# Goals lead somewhere.
	g=firm(5); g.d.tier=1; g.d.story.gov=1; scene.adopt(g); check(scene.goal()[0]==26,"first shop"); g.d.coach.seen.toko=true; check("5 proyek lagi" in scene.goal()[1],"progress: "+scene.goal()[1])
	Career.Election.open(g); check("sikap" in scene.goal()[1],"election goal"); scene.objective(); check(scene.overlay.visible and not "sikap" in scene.goal()[1],"seen once")
	g.d.bureau.total=4000000000; g.d.bureau.risk=60.0; g.d.bureau.who="gatot"; check("inspektur" in scene.goal()[1],"inspector goal")
	var old=firm().d.duplicate(true); old.erase("coach"); check(Coach.step(Career.new().upgrade(old))=="","old careers are not lectured")
	print("%d coach checks, %d failures"%[n,fails])
	quit(1 if fails>0 else 0)
