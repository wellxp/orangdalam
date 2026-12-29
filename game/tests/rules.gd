extends SceneTree
# Rules from the PRD: competitors, inspection, penalties, events, stress,
# examinations, saves and time.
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

func start():
	var g=Career.new()
	g.d.seed=77
	g.work(1); g.work(2); g.establish(500000)
	return g

func signed(g,gov=false,quality=95,wins=0,event=""):
	g.d.wins=wins; g.d.done=wins; g.d.rep=20; g.d.fund=5000000; g.d.energy=100; g.d.hour=7
	var job=g.contract(gov)
	check(g.bid(g.estimate(job,int(job.base*.9),quality))=="","bid")
	g.decide(0)
	g.d.project.stage="sign"
	g.sign_contract()
	g.d.project.event=event

func click(prefix):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func run():
	var g=start()
	var job=g.contract(false)
	check(job.rivals.size()==3 and job.rivals==g.contract(false).rivals,"rivals fixed on publication")
	var q=g.estimate(job,800000,95)
	var outcome=g.evaluate(q)
	check(outcome.ranking.size()==4 and outcome.win,"tutorial can be won")
	check(not g.evaluate(g.estimate(job,800000,70)).win,"cheap supplier loses first tender")
	check("Pembeda terbesar" in g.explain(outcome),"explains the result")
	# Interference is stored next to the normal result.
	g.bid(q); g.d.project.roll=0; g.decide(2)
	check(g.d.project.normal==g.d.project.final and g.d.stress>=15,"false promise keeps result")
	# Same seed, same rolls after loading.
	g.save_game("user://rules")
	var a=Career.new(); var b=Career.new()
	a.load_game("user://rules"); b.load_game("user://rules")
	check(a.roll(1000)==b.roll(1000) and a.roll(1000)==b.roll(1000),"rolls survive loading")
	# Inspection and rework.
	g=start(); signed(g,true,70,3)
	check(g.deliver()=="" and g.d.project.stage=="fix","inspection fails below requirement")
	g.d.energy=100
	var fund=g.d.fund
	check(g.repair()=="" and g.d.project.stage=="wait" and g.d.fund==fund-g.repair_cost(),"rework")
	# Late delivery.
	g=start(); signed(g,false,95,1)
	for i in 5: g.sleep_day()
	g.deliver()
	q=g.d.project
	check(q.penalty==roundi(q.price*.001)*2,"penalty for two days")
	fund=g.d.fund
	var wealth=g.wealth()
	while not g.d.project.is_empty(): g.sleep_day()
	check(g.d.fund==fund+q.price-q.dp-q.penalty and g.taxes()==q.tax and g.d.rep==15 and g.d.late==1 and g.wealth()==wealth,"late settlement")
	check(g.punctual()==50.0,"punctuality record")
	# Events.
	for kind in ["stock","discount","rain"]:
		for i in Career.EVENTS[kind][2].size():
			g=start(); signed(g,false,95,1,kind)
			var before=[g.d.project.cost,g.d.project.quality,g.d.day,g.d.hour]
			check(g.deliver()!="","event blocks delivery")
			check(g.respond(i)=="" and g.respond(i)!="","event once "+kind)
			var after=[g.d.project.cost,g.d.project.quality,g.d.day,g.d.hour]
			check(before!=after or (kind=="discount" and i==0),"event effect %s %d"%[kind,i])
			g.d.energy=100; g.d.hour=7
			check(g.deliver()=="","deliver after event")
	g=start(); signed(g,false,95,3)
	g.deliver()
	while g.d.project.get("event","")=="" and not g.d.project.is_empty(): g.sleep_day()
	check(g.d.project.event=="overdue","payment overdue")
	var due=g.d.project.due
	g.respond(1)
	check(g.d.project.due==due-1,"reminder letter")
	# Cancelling.
	g=start(); signed(g)
	fund=g.d.fund
	var dp=g.d.project.dp
	check(g.cancel()=="" and g.d.fund==fund-dp and g.d.rep==10 and g.d.project.is_empty(),"cancel")
	# Stress.
	g=start(); g.d.stress=80; g.d.energy=100
	g.work(1)
	check(g.d.energy==81 and g.d.stress==86,"stress raises effort")
	g.sleep_day()
	check(g.d.stress==66,"sleep lowers stress")
	g.d.hour=22
	check("23.00" in g.work(1),"explains the day limit")
	# Two pieces of proof, for one violation.
	for sample in [[["A"],["B"],0],[["A","B"],[],1]]:
		g=start(); g.d.rep=50
		g.violate(sample[0],1); g.violate(sample[1],1)
		for i in 6: g.sleep_day()
		g.reply(1); g.sleep_day(); g.sleep_day()
		check(g.d.cases==sample[2] and g.d.case.is_empty(),"proof rule %d"%sample[2])
		check((g.barrier()!="")==(sample[2]==1 or g.d.wins<1),"sanction")
	g=start(); g.d.rep=50; g.d.wins=1
	g.violate(["A"],1); for i in 6: g.sleep_day()
	g.d.rep=50; g.reply(2)
	check(g.d.cases==1 and g.d.rep==40 and "Sanksi" in g.barrier(),"confession")
	for i in 7: g.sleep_day()
	check(g.barrier()=="","access restored after seven days")
	# Damaged save: use the backup and keep the damaged file.
	g=start(); g.save_game("user://rules"); g.d.cash=1; g.save_game("user://rules")
	var f=FileAccess.open("user://rules.sav",FileAccess.WRITE); f.store_string("rusak"); f.close()
	a=Career.new()
	check(a.load_game("user://rules") and a.d.cash==175000,"backup loads")
	check(FileAccess.file_exists("user://rules.sav.rusak"),"damaged file kept")
	a.save_game("user://rules")
	check(Career.new().read("user://rules.bak").cash==175000,"valid backup kept")
	# Interface.
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	for i in 60: await physics_frame
	var slow=scene.minutes()+scene.fraction
	scene.set_pace(2)
	for i in 60: await physics_frame
	var fast=scene.minutes()+scene.fraction-slow
	check(absf(fast/(slow-420)-4)<.6,"4x clock %.2f"%(fast/(slow-420)))
	scene.save_manual()
	scene.d.cash=5
	scene.load_manual()
	check(scene.d.cash==500000 and scene.game.d==scene.d and scene.speed_index==0,"manual slot")
	scene.game.violate(["Mutasi kas","Keterangan saksi"],1)
	for i in 6: scene.game.sleep_day()
	scene.case_status(); click("Serahkan")
	check(scene.d.case.stage=="ruling","examination page")
	scene.d.business=true
	for stage in [["stock","ship"],["overdue","wait"],["","ship"],["","fix"]]:
		var made=scene.game.estimate(scene.game.contract(false),800000,95)
		made.merge({"stage":stage[1],"event":stage[0],"deadline":3,"due":9,"report":""})
		scene.d.project=made
		scene.project()
		for i in 3: await process_frame
		check(scene.list.get_global_rect().end.y<710,"page fits "+str(stage))
	scene.d.project={}; scene.tender(false)
	for i in 3: await process_frame
	check(scene.list.get_global_rect().size.y<680 and scene.bar.get_parent().get_rect().end.x<=1280,"tender and bar fit")
	scene.menu()
	for i in 3: await process_frame
	check(scene.list.get_global_rect().end.y<710,"menu fits")
	print(checks," rules checks, ",errors," failures")
	quit(1 if errors else 0)
