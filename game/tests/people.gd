extends SceneTree
# Relations, life events, tips and lessons.
const Career=preload("res://src/career.gd")
const Office=preload("res://src/office.gd")
var checks=0
var errors=0
var scene

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func _initialize(): run.call_deferred()

func firm():
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":12,"done":12,"rep":60,"fund":600000000,"cash":5000000,"tier":1,"day":10},true)
	g.d.story.gov=6
	return g

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func contact_count(): return People_known().size()-2
func People_known(): return Career.People.PEOPLE.keys().filter(func(id): return scene.game.acquainted(id))

func readable(name):
	for i in 3: await process_frame
	var panel=scene.scroll.get_global_rect()
	var ok=panel.position.y>=0 and panel.end.y<=720 and panel.position.x>=0 and panel.end.x<=1280
	for item in scene.list.get_children():
		var rect=item.get_global_rect()
		if rect.position.x<panel.position.x-1 or rect.end.x>panel.end.x+1: ok=false
	check(ok,"readable %s %s"%[name,panel])

func run():
	var People=Career.People.PEOPLE
	var Events=Career.News.EVENTS
	check(People.size()>=30,"at least 30 people")
	check(Events.size()+Career.EVENTS.size()+Career.Story.BEATS.size()>=50,"at least 50 events")
	print("People %d, events %d + %d projects + %d story"%[People.size(),Events.size(),Career.EVENTS.size(),Career.Story.BEATS.size()])
	var texts={}
	for id in Events:
		var event=Events[id]
		check(People.has(event.who) and event.choices.size()>=2 and not texts.has(event.text),"event "+id)
		texts[event.text]=true
		var last=event.choices[-1][2]
		check(last.get("fund",0)>=0 and last.get("cash",0)>=0 and not last.has("hours") and not last.has("proof"),"free way out "+id)
		for i in event.choices.size():
			var g=firm(); g.d.news.id=id; g.d.stress=50
			var before=g.wealth()
			var effect=event.choices[i][2]
			for who in effect.get("bond",{}): check(People.has(who),"bond "+who)
			var relation=g.relation(event.who)
			check(g.react(id,i)=="" and g.wealth()==before+effect.get("fund",0)*5+effect.get("cash",0) and g.relation(event.who)==clampi(relation+effect.get("rel",0),0,100),"effect %s %d"%[id,i])
			check(g.d.audit==0 and (g.d.inside.traces.size()==1)==effect.has("proof"),"evidence %s %d"%[id,i])
			check(g.react(id,0)!="" and g.d.news.id=="" and g.d.news.next==13,"only once "+id)
			var poor=firm(); poor.d.merge({"fund":0,"cash":0,"energy":0,"hour":23},true); poor.d.news.id=id
			check(poor.react(id,event.choices.size()-1)=="","always answerable "+id)
			if effect.get("fund",0)<0: poor.d.news={"id":id,"seen":{},"next":0}; check(poor.react(id,i)!="" and poor.d.fund==0 and poor.d.news.id==id,"refusal "+id)
	# Every event can come up, in a stable order.
	var g=firm(); g.d.stress=70; g.d.debt=1; g.d.day=200
	# Nobody complains about an office the player does not have.
	g.d.premises=0; g.d.rents.erase("office"); check(not Career.News.ready("izin_tetangga",g.d),"no office, no neighbours")
	g.d.news.id="izin_tetangga"; g.save_game("user://people"); var homeless=Career.new(); homeless.load_game("user://people"); check(homeless.d.news.id=="","taken back")
	g.d.premises=1; g.save_game("user://people"); homeless.load_game("user://people"); check(homeless.d.news.id=="izin_tetangga","kept with an office"); g.d.news.id=""
	for event in Events.values():
		for line in [event.text]+event.choices.map(func(choice): return choice[0]+choice[1]):
			check(not "bengkelmu" in line.to_lower() and (not "kantormu" in line or event.when.has("office")),"belongs to the player: "+line)
	for id in Events: check(Career.News.ready(id,g.d),"reachable "+id)
	g.d.story.told["kabar"]=0
	check(not Career.News.ready("giliran",g.d) and not Career.News.ready("jabatan_bayu",g.d) and g.meet("surya")!="","no scheme after the arrest")
	g=firm(); check(Career.News.pick(g.d)==Career.News.pick(g.d) and Career.News.pick(g.d)!="","stable pick")
	var rolls=g.d.rolls; g.sleep_day(); check(g.d.news.id!="" and g.d.rolls==rolls,"event overnight, dice untouched")
	var waiting=g.d.news.id; g.sleep_day(); check(g.d.news.id==waiting,"unanswered event waits")
	g=firm(); g.d.debt=590000000; g.d.news.id="puskesmas"; check(g.react("puskesmas",0)=="" or g.d.fund==600000000,"borrowed money"); 
	g=firm(); g.d.debt=599000000; g.d.news.id="puskesmas"; check(g.react("puskesmas",0)!="" and g.d.fund==600000000,"no gifts from loans")
	# Meeting.
	g=firm(); check(g.meet("ratih")=="" and g.relation("ratih")==31 and g.d.hour==8,"meeting"); check(g.meet("ratih")!="" and g.d.hour==8,"not twice in a day")
	check(g.meet("surya")=="" and g.relation("surya")==33,"different principles")
	g.d.day=12; check(g.meet("ratih")=="" and g.d.people.ratih.log.size()==2,"history")
	# Tips tell the truth.
	g=firm(); check(g.tip("wulan").begins_with("Perlu"),"tip needs trust"); g.bond("wulan",60); g.bond("dimas",60)
	for id in ["wulan","dimas"]:
		var words=g.tip(id); var day=g.d.day; g.d.day+=1
		for kind in g.board(id=="wulan"): check(Career.Catalog.JOBS[kind].title in words,"forecast "+kind)
		g.d.day=day
	g.bond("mega",80); g.d.market["PT Mega Niaga"].jobs=[[9,15,1],[9,12,1],[9,20,1]]; check("hari 12" in g.tip("mega") and not "PT Mega Niaga" in g.bidders(1000000),"busy rival")
	# Relations never change a result.
	g=firm(); var job=g.contract(true); var offer=g.estimate(job,job.base,95); var score=g.evaluate(offer)
	for id in People: g.bond(id,100)
	check(str(g.evaluate(offer))==str(score),"no influence on scores")
	# Lessons.
	g=firm(); check(g.lesson("karto")!="" and g.d.skills.bangunan==0,"lesson needs trust"); g.bond("karto",50)
	check(g.lesson("karto")=="" and g.d.skills.bangunan==1 and g.d.energy==90,"lesson"); check(g.lesson("karto")!="","weekly"); g.d.day+=7; g.lesson("karto"); g.d.day+=7; g.d.hour=7; g.d.energy=100; g.lesson("karto"); g.d.day+=7; check(g.lesson("karto")!="" and g.d.skills.bangunan==3,"lesson limit")
	# A proven violation costs trust.
	g=firm(); g.known("ratih"); g.known("surya"); g.d.case={"stage":"sidang","items":[],"due":1}; g.Bureau.punish(g,false); check(g.relation("ratih")==10 and g.relation("surya")==30 and g.relation("ibu")==90,"verdict")
	# Saves, old and new.
	g=firm(); g.meet("ratih"); g.d.news.id="puskesmas"; g.save_game("user://people"); var other=Career.new(); other.load_game("user://people"); check(other.relation("ratih")==31 and other.d.news.id=="puskesmas","save")
	g.d.erase("people"); g.d.erase("news"); g.save_game("user://people"); other=Career.new(); other.load_game("user://people"); check(other.relation("ratih")==25 and other.d.news.id=="","old save")
	for k in Office.STAFF:
		for person in Office.STAFF[k]: check(People.has(person[0].to_lower()),"contact for "+person[0])
	for name in Career.Catalog.FIRMS: check(People.values().any(func(p): return p.get("firm","")==name),"owner of "+name)

	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.d.merge(firm().d,true)
	for beat in Career.Story.BEATS: scene.d.story.told[beat.id]=0
	scene.d.news.id="nasi_bungkus"
	scene.phone(); click("Pesan dari Ibu"); click("Putuskan nanti"); check(scene.d.news.id=="nasi_bungkus","postpone")
	scene.phone(); click("Pesan dari Ibu"); click("Ikut patungan"); check(scene.d.news.id=="" and scene.d.cash==4940000,"answer on screen")
	click("Lanjut"); check(not scene.overlay.visible,"closed")
	scene.telling=true; scene.postponed=false; scene.d.news.id="kartu_nama"; check(scene.tell(),"event comes up by itself"); scene.telling=false
	check(contact_count()==1,"strangers are not listed"); scene.game.known("dimas"); scene.contacts(); click("Berikutnya"); click("Dimas"); click("Mengobrol"); check(scene.game.relation("dimas")==31,"call on screen")
	for id in People: scene.game.known(id)
	for size in [1.0,1.5]:
		scene.settings.text=size; scene.rebuild_ui()
		scene.phone(); await readable("phone")
		for group in 4: scene.contacts(group); await readable("contacts %d"%group)
		for id in People: scene.person_page(id); await readable(id)
		scene.game.bond("wulan",60); scene.ask_tip("wulan"); await readable("tip")
		for id in Events: scene.d.news.id=id; scene.news(); await readable(id)
	print(checks," people checks, ",errors," failures")
	quit(1 if errors else 0)
