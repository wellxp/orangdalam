extends SceneTree
# Everyone who can be spoken to moves a hand, and rests afterwards.
var checks=0
var errors=0
var scene

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func _initialize(): run.call_deferred()

func hand(talk) -> Vector3:
	var s=talk.skeleton
	return s.global_transform*s.get_bone_global_pose(s.find_bone("mixamorig_RightHand")).origin

func poses(talk) -> Array: return talk.bones.map(func(h): return talk.skeleton.get_bone_pose_rotation(h.bone))

# Highest hand and travelled distance over some seconds.
func watch(talk,seconds:float,paused=false) -> Array:
	var high=-9.0
	var path=0.0
	var last=hand(talk)
	for i in int(seconds*30):
		if not paused: scene._physics_process(1.0/30)
		scene._process(1.0/30)
		talk._process(1.0/30)
		scene.voice._process(1.0/30)
		var now=hand(talk)
		high=maxf(high,now.y); path+=now.distance_to(last); last=now
	return [high,path]

func run():
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	for i in 3: await physics_frame
	scene.set_process(false); scene.set_physics_process(false)
	scene.voice.set_process(false)
	# Passers-by.
	for i in 5:
		var person=scene.street.people[i]
		person.talk.set_process(false)
		scene.player.position=person.body.position+Vector3(0,.03,.95)
		var rest=hand(person.talk).y
		var seen=watch(person.talk,3)
		check(person.talk.goal==1 and seen[0]>rest+.1 and seen[1]>.3,"local %d talks %.2f %.2f"%[i,seen[0]-rest,seen[1]])
		# The page pauses the game, not the conversation. Both take turns.
		scene.open_service(2)
		var both=[0,0,0]
		for k in 200:
			scene._process(.05); person.talk._process(.05); scene.voice._process(.05)
			both[0]+=int(person.talk.weight>.9); both[1]+=int(scene.voice.weight>.9); both[2]+=int(person.talk.weight>.9 and scene.voice.weight>.9)
		check(both[0]>40 and both[1]>20 and both[2]==0,"turns with local %d %s"%[i,both])
		scene.close()
		scene.player.position=Vector3(0,.12,60)
		person.talk.goal=0
		for k in 60: scene.street.advance(1.0/30); person.talk._process(1.0/30)
		check(person.talk.weight==0 and person.talk.goal==0,"local %d stops talking"%i)
	for k in 60: scene._process(.05); scene.voice._process(.05)
	check(scene.voice.weight==0,"player rests")
	# Officials at their desks.
	scene.d.hour=9; scene.d.minute=0
	for k in scene.Office.STAFF:
		scene.sync_clock(); scene.enter_office(k)
		for w in scene.office.workers:
			if not w.visible: continue
			w.talk.set_process(false)
			w.change(w.Activity.WORK); w.sit_pose(1)
			scene.player.position=scene.Office.ORIGIN+Vector3(6.4,.05,4.2)
			watch(w.talk,1)
			var calm=hand(w.talk).y
			scene.player.position=scene.Office.ORIGIN+w.position+Vector3(0,.05,-1.0)
			var seen=watch(w.talk,3)
			check(seen[0]>calm+.1 and seen[1]>.2,"official %d/%s talks %.2f %.2f"%[k,w.name,seen[0]-calm,seen[1]])
			scene.player.position=scene.Office.ORIGIN+Vector3(6.4,.05,4.2)
			watch(w.talk,2); check(w.talk.weight==0,"official %d returns to work"%k)
		scene.exit_office()
	# Lunch guests put the bite down first.
	scene.schedule.sync(0,true); scene.d.hour=11; scene.d.minute=30
	scene.sync_clock(); scene.enter_office(0)
	check(scene.office.diners.size()>0,"guests %d"%scene.office.diners.size())
	for i in scene.office.diners:
		var guest=scene.office.diners[i]
		guest.talk.set_process(false)
		scene.player.position=scene.Office.ORIGIN+scene.office.seats[i]+Vector3(0,.05,.68)
		for k in 120: scene.office.approach(scene.player.position,1.0/30); guest.talk._process(1.0/30)
		check(guest.talk.goal==1 and guest.talk.weight==1 and is_equal_approx(fmod(guest.time,3),0),"guest %d looks up and talks"%i)
		var before=poses(guest.talk)
		for k in 20: scene.office.approach(scene.player.position,1.0/30); guest.talk._process(1.0/30)
		check(before!=poses(guest.talk),"guest %d gestures"%i)
		for k in 60: scene.office.approach(scene.player.position+Vector3(30,0,0),1.0/30); guest.talk._process(1.0/30)
		check(guest.talk.weight==0 and guest.talk.goal==0,"guest %d eats on"%i)
	scene.exit_office()
	# Long conversations must not drift away from the pose.
	var man=scene.city.get_children().filter(func(node): return node.get_script()==preload("res://src/builder.gd"))[0]
	man.set_process(false); man.talk.set_process(false)
	var start=poses(man.talk)
	man.talk.goal=1
	for k in 6000: man.talk._process(1.0/30)
	man.talk.goal=0
	for k in 60: man.talk._process(1.0/30)
	var end=poses(man.talk)
	check(range(3).all(func(i): return start[i].is_equal_approx(end[i])),"no drift after a long talk")
	# Changing clothes keeps the voice.
	scene.change_look(); check(is_instance_valid(scene.voice) and scene.voice.skeleton.is_inside_tree(),"new outfit can talk")
	print(checks," talk checks, ",errors," failures")
	quit(1 if errors else 0)
