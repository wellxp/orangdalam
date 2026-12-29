extends SceneTree

func _initialize(): run.call_deferred()

# Separating axes of the two oriented car boxes.
func overlap(a,b):
	var diff=a.body.position-b.body.position
	if diff.length_squared()>23: return false
	var delta=Vector2(diff.x,diff.z)
	for axis in [a.heading,a.heading.orthogonal(),b.heading,b.heading.orthogonal()]:
		var span_a=abs(axis.dot(a.heading))*a.half+abs(axis.cross(a.heading))*a.width
		var span_b=abs(axis.dot(b.heading))*b.half+abs(axis.cross(b.heading))*b.width
		if abs(delta.dot(axis))>=span_a+span_b: return false
	return true

func run():
	var scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	await physics_frame
	scene.set_physics_process(false)
	var street=scene.street
	var traffic=street.traffic
	scene.player.position=Vector3(0,.1,8)
	var hits={}
	var turns=0
	var obstacles={}
	var query=PhysicsShapeQueryParameters3D.new()
	query.collision_mask=1
	query.exclude=[scene.player.get_rid()]
	var space=scene.get_world_3d().direct_space_state
	for i in street.cars.size():
		var c=street.cars[i]
		assert(c.wheels.size()>=2 and c.rear>=0)
		query.shape=c.body.get_child(0).shape
		for n in ceili(c.route.length*4):
			var at=n*.25
			var placement=traffic.axles(c,at)
			var p=placement[0]
			var dir=placement[1]
			query.transform=Transform3D(Basis(Vector3.UP,atan2(dir.x,dir.y)),Vector3(p.x,.065+query.shape.size.y*.5,p.y))
			var hit=space.intersect_shape(query,1)
			if not hit.is_empty():
				obstacles[hit[0].collider.position]=p
	var rush="--rush" in OS.get_cmdline_user_args()
	for frame in 10800:
		if rush:
			for leg in scene.schedule.walkers:
				if absf(leg[3]-scene.minutes()-scene.fraction)<.009:
					var target=leg[1].sample_baked(0 if leg[4] else leg[1].get_baked_length())
					if leg[0].actor.position.distance_to(target)>.3: hits[leg[0].person[0]]="late arrival"
			scene.tick(1.0/60)
		street.advance(1.0/60,scene.schedule.crossings,scene.schedule.anticipated)
		for i in street.cars.size():
			var c=street.cars[i]
			for q in scene.schedule.crossings:
				var rel=c.body.to_local(q)
				if abs(rel.x)<c.width+.18 and abs(rel.z)<c.half+.18 and not hits.has(i): hits[i]=[frame,q,c.body.position]
			if abs(c.steer)>.22: turns+=1
			for j in i:
				if overlap(c,street.cars[j]) and not hits.has([i,j]): hits[[i,j]]=[frame,c.body.position]
	for c in street.cars:
		if c.odometer<c.route.length*1.5: hits[c.key]=c.odometer
	print("Traffic: ",street.cars.size()," vehicles; ",turns," steering samples; vehicle conflicts ",hits," scenery ",obstacles)
	quit(int(not hits.is_empty() or not obstacles.is_empty() or turns==0))
