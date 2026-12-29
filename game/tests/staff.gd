extends SceneTree
var checks=0
var failures=0
var keys={}

func check(ok:bool,tag:String):
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",tag)

func _initialize(): run.call_deferred()

func run():
	var scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	scene.d.hour=10
	scene.set_physics_process(false)
	for id in scene.Office.STAFF:
		scene.enter_office(id)
		var room=scene.office
		var visited=[{},{}]
		var work_again=[false,false]
		var blocked=[false,false]
		var lowest=[10.0,10.0]
		var highest=[0.0,0.0]
		var rigs=[]
		var hand=[]
		var chair_alignment=true
		var clearance=true
		for i in 2:
			var key=room.STAFF[id][i][2]
			check(not keys.has(key),"unique "+key)
			keys[key]=true
			var rig=room.workers[i].find_children("*","Skeleton3D",true,false)[0]
			rigs.append(rig)
			hand.append(rig.find_bone("mixamorig_LeftHandIndex1"))
		# Exercise two complete counters together on the physics clock.
		for tick in 60*25:
			var visitor=room.ENTRY
			for i in 2:
				var worker=room.workers[i]
				var state=worker.activity
				visited[i][state]=true
				if state==worker.Activity.WORK:
					if visited[i].has(worker.Activity.SIT): work_again[i]=true
					var rig:Skeleton3D=rigs[i]
					var fingertip=rig.global_transform*rig.get_bone_global_pose(hand[i]).origin
					lowest[i]=minf(lowest[i],fingertip.y)
					highest[i]=maxf(highest[i],fingertip.y)
					chair_alignment=chair_alignment and abs(worker.position.z-worker.chair_body.position.z)<.07
				if state==worker.Activity.OUTBOUND and worker.waypoint==2 and not blocked[i]:
					var prev=worker.position
					var ahead=worker.position+Vector3.BACK*.76
					room.approach(room.ORIGIN+ahead,1.0/60.0)
					check(prev==worker.position and room.target==i,"yield and talk "+str(id))
					blocked[i]=true
			room.approach(room.ORIGIN+visitor,1.0/60.0)
			clearance=clearance and room.workers[0].position.distance_to(room.workers[1].position)>.7
		for i in 2:
			check(visited[i].size()==6 and work_again[i],"cycle %s/%s"%[id,i])
			check(highest[i]-lowest[i]>.012,"hands %s/%s"%[id,i])
			check(lowest[i]>.67 and highest[i]<.91,"keyboard %s/%s"%[id,i])
			check(blocked[i],"aisle %s/%s"%[id,i])
		check(chair_alignment and clearance,"separation "+str(id))
		scene.exit_office()
		await process_frame
	print(checks," staff checks, ",failures," failures")
	quit(1 if failures else 0)
