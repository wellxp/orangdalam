extends SceneTree
var checks=0
var failures=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",label)

func _initialize():
	run.call_deferred()

func run():
	var scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await physics_frame
	var fixtures=scene.city.test_layout
	for key in ["StreetLight","Street_4WayIntersection","Street_TIntersection","Sidewalk_Straight_3m","Street_2Lane_noSidewalk"]:
		check(not fixtures.get(key,[]).is_empty(),"render "+key)
	for point in [Vector2(-47,2),Vector2(21,2),Vector2(-21,16),Vector2(21,-14),Vector2(-73.5,-42),Vector2(-47,42),Vector2(-28,42),Vector2(15,42)]:
		check(point in fixtures.Street_4WayIntersection,"four arms "+str(point))
	check(Vector2(-1,16) in fixtures.Street_TIntersection,"Panglima Polim junction")
	# Confirm the shared end points meet on both edges of the angled sidewalk.
	var ends=[]
	for key in scene.city.meshes:
		if not key.begins_with("Sidewalk_Straight_3m_"): continue
		var source=scene.city.meshes[key]
		for child in scene.city.get_children():
			if child is MultiMeshInstance3D and child.multimesh.mesh==source:
				for vertex in source.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					if abs(vertex.x)>1.49: ends.append(vertex)
	check(not ends.is_empty(),"fitted curb tiles")
	# A bend within the reach of a kit intersection produces jagged kerbs.
	for road in scene.city.ROADS:
		if road[1]<4: continue
		var line=scene.city.path(road[2])
		for i in range(1,line.size()-1):
			for joint in fixtures.Street_4WayIntersection:
				if Geometry2D.get_closest_point_to_segment(joint,line[i-1],line[i]).distance_to(joint)>.1 and Geometry2D.get_closest_point_to_segment(joint,line[i],line[i+1]).distance_to(joint)>.1: continue
				check(line[i].distance_to(joint)>4,"bend clear of junction %s %s"%[road[0],joint])
	var clear_lanes=true
	for point in fixtures.StreetLight:
		for road in scene.city.ROADS:
			var line=scene.city.path(road[2])
			for i in range(1,line.size()):
				var closest=Geometry2D.get_closest_point_to_segment(point,line[i-1],line[i])
				if closest.distance_to(point)<road[1]*.5+.13:
					print("Lamp too close ",point," ",road[0])
					clear_lanes=false
	check(clear_lanes,"lamp bases outside lanes")
	var street=scene.street
	var player=scene.player
	player.position=Vector3(0,.09,3.12)
	var clear=true
	var reversed=[false,false,false,false,false]
	for frame in 60*12:
		street.advance(1.0/60)
		for i in 5:
			if street.people[i].dir!= (1 if i%2==0 else -1): reversed[i]=true
		for vehicle in street.cars:
			var delta=vehicle.body.to_local(player.position)
			if abs(delta.x)<vehicle.width+.36 and abs(delta.z)<vehicle.half+.36: clear=false
	check(clear,"braking for player")
	check(street.cars[0].brake,"brake lights")
	check(street.cars[0].speed<.01,"lead vehicle stopped")
	check(street.cars[2].odometer>12,"traffic moves beyond the crossing")
	for i in 5:
		var person=street.people[i]
		check(reversed[i] and person.walk.has_animation("Armature"),"patrol %s"%i)
		player.position=person.body.position+Vector3(0,0,.85)
		check(scene.nearest()==i,"can speak to walker %s"%i)
		var old_position=person.body.position
		street.advance(.016)
		check(person.body.position==old_position,"pedestrian yields %s"%i)
	player.position=Vector3(0,.1,.55)
	var previous_x=street.cars[0].body.position.x
	for i in 120: street.advance(1.0/60)
	check(street.cars[0].body.position.x<previous_x-1,"traffic resumes")
	for x in [-8,8]:
		player.position=Vector3(x,.09,4.2)
		scene.update_camera(1.0)
		var cover=scene.veil.walls.filter(func(wall): return wall.alpha<.5)
		check(cover.size()==1 and "exterior" in cover[0].node.name and cover[0].box.get_center().z>4,"shop fades")
		for office in ["PT ARUNIKA","BALAI KOTA"]:
			check(scene.get_node("Town/"+office+" exterior").is_visible_in_tree(),"building retained")
	scene.travel(1)
	var stopped=street.cars[2].body.position
	for i in 10: await physics_frame
	check(street.cars[2].body.position==stopped,"menu pauses traffic")
	check(scene.camera.is_position_in_frustum(player.position),"travel recenters")
	print(checks," street checks, ",failures," failures")
	quit(1 if failures else 0)
