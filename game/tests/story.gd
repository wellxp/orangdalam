extends SceneTree
const Career=preload("res://src/career.gd")
const Story=preload("res://src/story.gd")
var checks=0
var errors=0
var scene

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func _initialize(): run.call_deferred()

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func heading() -> String: return scene.list.get_child(0).get_child(0).text

# Play the clean route, answering each decision with the given option.
func career(answer:int,bribe=false):
	var g=Career.new()
	g.d.seed=2026
	var seen=[]
	var turn=func():
		while true:
			var beat=Story.next(g.d)
			if beat==null: break
			seen.append(beat.id)
			check(Story.body(beat,g.d)!="","text "+beat.id)
			if not beat.has("choices"): g.d.story.told[beat.id]=0
			else:
				var pick=mini(answer,beat.choices.size()-1)
				if Story.choose(g,beat,pick)!="": check(Story.choose(g,beat,beat.choices.size()-1)=="","fallback "+beat.id)
				check(Story.choose(g,beat,0)!="","once "+beat.id)
	turn.call()
	g.work(1); turn.call()
	g.work(2); turn.call()
	g.establish(500000); turn.call()
	for i in 150:
		if g.d.end!="": break
		if g.hurdle()=="": g.promote()
		var job=g.contract(false)
		if g.bid(g.estimate(job,job.base if g.d.wins==0 else int(job.base*.9),95))!="":
			g.work(2)
			if g.d.cash>0: g.transfer(g.d.cash)
			g.sleep_day(); turn.call()
			continue
		# Whoever decides may be in custody; then there is nobody to pay.
		var open=not g.Contact.behind(g,g.d.project).is_empty()
		if bribe and g.d.fund>=50000 and open: check(g.decide(2)=="","bribe")
		else: check(g.decide(0)=="","decline")
		if g.d.project.stage=="lost": g.d.project={}
		else:
			g.sign_contract()
			if g.d.project.event!="": check(g.respond(0)=="","event")
			if g.deliver()!="":
				check(bribe,"affordable delivery")
				g.cancel()
		for day in 9:
			if g.d.end!="" or g.d.project.is_empty(): break
			g.sleep_day()
			if g.d.case.get("stage","")=="exam": g.reply(1)
		turn.call()
	return [g,seen]

func run():
	var clean=career(0)
	var g=clean[0]
	print("Clean: ",clean[1]," → ",g.d.end," wins ",g.d.wins," ",Career.money(g.wealth()))
	check(g.d.end=="Miliarder Arunika","clean ending")
	check(clean[1]==["prolog","rani","usaha","nama","map","pajak","seret","mesin","hendra","saksi","kabar","pekerja","ujung"],"beat order")
	check("tanpa pernah membayar" in Story.epilogue(g.d) and "memulihkan nama" in Story.epilogue(g.d),"clean epilogue")
	var quiet=career(9)
	print("Compromised: ",quiet[1]," → ",quiet[0].d.end)
	check(not "peringatan" in quiet[1] and not "tanpa pernah" in Story.epilogue(quiet[0].d),"compromised epilogue")
	var dirty=career(1,true)
	print("Bribes: ",dirty[1]," → ",dirty[0].d.end)
	check(dirty[0].d.cases==0 and Story.headline(dirty[0].d)!="Miliarder Arunika","bribes lead to a billion, not to the clean ending")
	# A save from before the story existed keeps its progress.
	var old=Career.new()
	old.d.business=true; old.d.jobs=3; old.d.wins=4; old.d.fund=5000000
	old.d.erase("story")
	check(old.save_game("user://story_test"),"write old save")
	var loaded=Career.new()
	check(loaded.load_game("user://story_test") and loaded.d.wins==4 and loaded.d.fund==5000000,"old save kept")
	check(Story.next(loaded.d).id=="mesin","old save resumes at its chapter")
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	scene.telling=true
	scene.tell()
	check(heading()=="Siapa namamu?","name first")
	click("Mulai")
	check(scene.d.name=="Arka","default name")
	check(heading()=="Ibu" and scene.overlay.visible,"prologue page")
	click("Lanjut")
	check(not scene.overlay.visible,"returns to play")
	scene.objective(); click("Kerja")
	check(heading()=="Rani","Rani introduces herself")
	click("Lanjut")
	scene.d.business=true; scene.d.wins=5; scene.d.jobs=3; scene.d.fund=100000
	for id in ["nama","map","pajak","seret"]: scene.d.story.told[id]=0
	scene.close()
	click("Bantu Rani")
	check(heading()=="Belum bisa" and scene.d.fund==100000,"cannot overspend")
	scene.close()
	check(not scene.overlay.visible,"decision can wait")
	scene.d.fund=1000000
	scene.journal(); click("Lanjutkan percakapan"); click("Bantu Rani")
	check(scene.d.fund==250000,"loan paid")
	click("Lanjut")
	scene.journal()
	for i in 3: await process_frame
	check(scene.list.get_global_rect().end.y<700,"journal fits")
	scene.phone()
	for i in 3: await process_frame
	check(scene.list.get_global_rect().position.y>0 and scene.list.get_global_rect().end.y<720,"phone fits "+str(scene.list.get_global_rect()))
	print(checks," story checks, ",errors," failures")
	quit(1 if errors else 0)
