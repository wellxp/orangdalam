extends SceneTree
func _initialize(): run.call_deferred()

func run():
	var s=load("res://Main.tscn").instantiate()
	s.test_mode=true
	root.add_child(s)
	var staff=s.schedule
	assert(staff.roster.size()==18)
	s.tick(1.05)
	assert(s.minutes()==421)
	s.timetable()
	s._physics_process(5)
	assert(s.minutes()==421)
	s.close()
	for p in staff.roster:
		print(p.person[0]," ",p.start," ",p.arrival," ",p.leave," ",p.back," ",p.finish," ",p.home)
		for step in [[p.start-1,staff.HOME],[p.start,staff.INBOUND],[p.arrival,staff.WORK],[p.leave,staff.BREAK],[p.meal,staff.EAT],[p.end,staff.BACK],[p.back,staff.WORK],[p.finish,staff.OUTBOUND],[p.home,staff.HOME]]:
			staff.sync(step[0],false)
			assert(p.state==step[1])
			if p.state in [staff.INBOUND,staff.BREAK,staff.BACK,staff.OUTBOUND]:
				var pos=p.actor.position
				staff.advance(step[0]+.5)
				assert(p.actor.visible and pos.distance_to(p.actor.position)>.2)
	for t in range(620,870):
		staff.sync(t,true)
		for i in range(0,18,2):
			assert(staff.roster[i].state==staff.WORK or staff.roster[i+1].state==staff.WORK)
		var seats=[]
		for p in staff.roster:
			if p.state==staff.EAT:
				assert(not seats.has(p.seat))
				seats.append(p.seat)
	s.enter_office(2)
	assert(not s.office.workers[0].visible)
	s.converse(0)
	s.wait_until(600)
	assert(s.office.workers[0].visible)
	assert(s.game.spend(1,0))
	s.close()
	assert(s.minutes()==660)
	s.exit_office()
	s.travel(0)
	s.enter_office(0)
	for t in [680,745,810]:
		s.wait_until(t)
		s.office.approach(s.player.position,.1)
		assert(s.office.diners.size()==6)
		for diner in s.office.diners.values():
			assert(diner.anim.get_animation("Armature").length>=7.99)
		s.converse(3)
		assert(s.overlay.visible)
		s.close()
	s.wait_until(1110)
	assert(s.office.diners.is_empty())
	s.exit_office()
	s.tick(900)
	assert(s.minutes()==1380)
	s.sleep_day()
	assert(s.minutes()==420 and s.d.day==2)
	s.tick(43)
	var path="user://schedule_test"
	assert(s.game.save_game(path))
	var copy=s.Career.new()
	assert(copy.load_game(path) and copy.d.minute==43)
	copy.d.erase("minute")
	assert(copy.save_game(path))
	var old=s.Career.new()
	assert(old.load_game(path) and old.d.minute==0)
	print("PASS schedules")
	quit()
