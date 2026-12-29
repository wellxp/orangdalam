extends SceneTree
# The opening: what it shows, that it can be skipped, and that it leads on.

var count=0
var failures=0

func check(value:bool,what:String):
	count+=1
	if value: return
	failures+=1
	print("FAIL ",what)

func hand(scene,person:int,side:String) -> Vector3:
	var bones:Skeleton3D=scene.people[person].bones
	return (bones.global_transform*bones.get_bone_global_pose(bones.find_bone("mixamorig_%sHand"%side))).origin

func _initialize(): run.call_deferred()

func run():
	check(ProjectSettings.get_setting("application/run/main_scene")=="res://Boot.tscn","starts with the opening")
	check(FileAccess.file_exists("res://splash.png"),"still picture")
	var scene=load("res://Boot.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await process_frame
	check(ResourceLoader.exists(scene.GAME),"the game exists")
	check(scene.name_tag.text=="ORANG DALAM" and scene.maker.text=="by wellxp","name and maker")
	for k in 90:
		scene.show_at(k*.1)
		check(hand(scene,0,"Right").distance_to(hand(scene,1,"Right"))<.24,"handshake holds at %.1f"%scene.clock)
		check(scene.camera.position.is_finite() and scene.camera.size>.5,"camera at %.1f"%scene.clock)
	scene.show_at(1.0)
	check(not scene.envelope.visible and scene.camera.position.y>1.3,"clean above the table")
	scene.show_at(scene.PASS)
	check(scene.envelope.visible and scene.envelope.position.y<scene.TOP,"envelope under the table")
	# From the wrist to the middle of the envelope: half of it and a hand.
	check(hand(scene,0,"Left").distance_to(scene.envelope.position)<.27,"the giver holds it")
	scene.show_at(5.2)
	check(hand(scene,1,"Left").distance_to(scene.envelope.position)<.24,"the official has it")
	check(hand(scene,0,"Left").distance_to(scene.envelope.position)>.3,"the giver let go")
	scene.show_at(1.0)
	check(scene.name_tag.modulate.a==0.0,"no name yet")
	var key=InputEventKey.new()
	key.keycode=KEY_SPACE
	key.pressed=true
	scene._unhandled_input(key)
	check(scene.maker.modulate.a==1.0 and scene.name_tag.modulate.a==1.0,"a key goes straight to the name")
	print("Boot: ",count," checks, ",failures," failures")
	quit(int(failures>0))
