extends Node3D

# Sidewalk patrols in world meters, kept clear of steps, lamps and parking.
const ROUTES = [
	Vector3(-10.05,-7.35,-.51), Vector3(.95,4.1,-.51),
	Vector3(9.38,10.25,-.51), Vector3(-7.15,-5.7,13.25),
	Vector3(8.95,12.05,13.32),
	Vector3(106,124,-25.2), Vector3(141,157,-25.2),
	Vector3(106,131,-48.7), Vector3(106,130,44.8)
]
const Talk=preload("res://src/talk.gd")
var traffic=preload("res://src/traffic.gd").new()
var people: Array[Dictionary] = []
var cars: Array = traffic.cars
var player: CharacterBody3D

func actor(model:Node3D, size:Vector3, start:Vector3) -> StaticBody3D:
	var body=StaticBody3D.new()
	body.collision_layer=2
	body.position=start
	var col=CollisionShape3D.new()
	var shape=BoxShape3D.new()
	shape.size=size
	col.shape=shape
	col.position.y=size.y*.5
	body.add_child(col)
	body.add_child(model)
	add_child(body)
	return body

func populate(hero:CharacterBody3D, locals:Array):
	player=hero
	for i in locals.size():
		var model=(load("res://assets/district/Character_%s.glb"%locals[i]) as PackedScene).instantiate()
		model.scale=Vector3.ONE*(.90+i%5*.035)
		var route=ROUTES[i]
		var start=Vector3(lerpf(route.x,route.y,.38),.09,route.z)
		if start.distance_to(hero.position)<.85: start.x=route.y
		var body=actor(model,Vector3(.54,1.8,.54),start)
		var walk:AnimationPlayer=model.find_child("AnimationPlayer",true,false)
		walk.get_animation("Armature").loop_mode=Animation.LOOP_LINEAR
		walk.play("Armature")
		walk.advance(0)
		walk.pause()
		people.append({"body":body,"walk":walk,"talk":Talk.attach(body,model),"route":route,"dir":1 if i%2==0 else -1,
			"speed":1.02+i%5*.065,"wait":i*.44})
	traffic.setup(self)

# Change who a local looks like, so nobody mirrors the player.
func dress(i:int,key:String):
	var person=people[i]
	if person.get("key","")==key: return
	person.key=key
	var old=person.walk.get_parent()
	while old.get_parent()!=person.body: old=old.get_parent()
	old.free()
	var model=(load("res://assets/district/Character_%s.glb"%key) as PackedScene).instantiate()
	model.scale=Vector3.ONE*(.90+i%5*.035)
	person.body.add_child(model)
	person.walk=model.find_child("AnimationPlayer",true,false)
	person.walk.get_animation("Armature").loop_mode=Animation.LOOP_LINEAR
	person.walk.play("Armature")
	person.walk.advance(0)
	person.walk.pause()
	person.talk=Talk.attach(person.body,model)

func advance(dt:float,crossings=[],anticipated=[]):
	for person in people:
		var body:StaticBody3D=person.body
		var walk:AnimationPlayer=person.walk
		var delta=player.position-body.position
		person.wait=maxf(0,person.wait-dt)
		var stopped=person.wait>0 or delta.length()<1.13
		var heading=atan2(delta.x,delta.z) if delta.length()<1.13 else person.dir*PI*.5
		body.rotation.y=lerp_angle(body.rotation.y,heading,1-exp(-dt*10))
		person.talk.goal=1.0 if delta.length()<1.13 else 0.0
		if stopped:
			if walk.is_playing():
				walk.seek(0,true)
				walk.pause()
			continue
		if not walk.is_playing(): walk.play()
		walk.speed_scale=person.speed*.58
		var target:float=person.route.y if person.dir>0 else person.route.x
		body.position.x=move_toward(body.position.x,target,dt*person.speed)
		if is_equal_approx(body.position.x,target):
			person.dir*=-1
			person.wait=1.5
	traffic.advance(dt,player.position,people,crossings,anticipated)
