extends Node
# Riding the player's own motorbike or car through the city. The vehicle is the
# same body that stands at home; it stays where the player leaves it.

const Scooter=preload("res://src/scooter.gd")
# Clear of the lane, the tree pit and the wall.
const BIKE=Vector3(-4.6,.05,-.97)
const TOP={"":10.0,"motor":10.5,"mobil":13.0,"suv":13.5}
const REACH=2.7
var world
var body:StaticBody3D
var active=false
var motor=true
var heading=0.0
var speed=0.0
var wheels=[]
var foot:Shape3D
var pose={}
var skeleton:Skeleton3D
var hat:MeshInstance3D

static func bike(delivery:bool) -> Node3D: return Scooter.build(Color("2b6cb0") if delivery else Color("b3342d"),Color("e6a51e") if delivery else null)

func label() -> String: return world.Career.VEHICLES[world.game.ride()].name.to_lower()

func near() -> bool:
	if active or world.office or not is_instance_valid(world.homestead.ride): return false
	var gap=world.homestead.ride.position-world.player.position
	gap.y=0
	return gap.length()<REACH

func enter() -> bool:
	if active or world.office or world.d.end!="" or not is_instance_valid(world.homestead.ride): return false
	body=world.homestead.ride
	var kind=world.game.ride()
	motor=world.Career.VEHICLES[kind].model==""
	active=true
	speed=0
	heading=body.rotation.y+PI*.5
	wheels=body.get_child(0).get_children().slice(1) if motor else body.get_child(0).get_children().filter(func(part): return not str(part.name).ends_with("_Body"))
	body.get_child(1).disabled=true
	var player=world.player
	player.position=Vector3(body.position.x,.1,body.position.z)
	var hit=player.get_node("Collider")
	pose={"shape":hit.shape,"at":hit.position}
	foot=BoxShape3D.new()
	foot.size=Vector3(.62,1.1,1.7) if motor else Vector3(1.75,1.1,3.95)
	hit.shape=foot
	hit.position=Vector3(0,.8,0)
	hit.rotation.y=heading
	var model=player.get_node("Model")
	model.visible=motor
	if motor: sit(model)
	world.sound.play("pintu")
	follow(0)
	return true

func sit(model:Node3D):
	world.walk.play()
	world.walk.seek(.5,true)
	world.walk.pause()
	skeleton=model.find_children("*","Skeleton3D",true,false)[0]
	pose.merge(Scooter.sit(model))
	hat=Scooter.helmet(model,Color("e9e6df"))
	model.position.y=Scooter.LOWER

# Where the driver can step out. Vector3.INF when hemmed in.
func beside() -> Vector3:
	var player=world.player
	var side=Vector3(cos(heading),0,-sin(heading))
	var front=Vector3(sin(heading),0,cos(heading))
	var out=.85 if motor else 1.45
	var hit=player.get_node("Collider")
	hit.shape=pose.shape
	hit.position=pose.at
	hit.rotation.y=0
	for offset in [side*out,-side*out,-front*(1.4 if motor else 2.7),front*(1.4 if motor else 2.7),side*(out+.5),-side*(out+.5)]:
		var spot=Transform3D(player.basis,Vector3(player.position.x,.15,player.position.z)+offset)
		if not player.test_move(spot,Vector3.ZERO,null,.001,true): return spot.origin
	hit.shape=foot
	hit.position=Vector3(0,.8,0)
	hit.rotation.y=heading
	return Vector3.INF

func leave() -> bool:
	if not active: return true
	var spot=beside()
	if spot==Vector3.INF: return false
	stop(spot)
	return true

func stop(spot:Vector3):
	active=false
	speed=0
	world.sound.engine("")
	body.get_child(1).disabled=false
	var player=world.player
	var hit=player.get_node("Collider")
	hit.shape=pose.shape
	hit.position=pose.at
	hit.rotation.y=0
	player.position=spot
	player.velocity=Vector3.ZERO
	var model=player.get_node("Model")
	model.visible=true
	model.position.y=0
	if is_instance_valid(hat): hat.free()
	if motor:
		model.position.z=0
		model.position.x=0
		for key in pose:
			if key is int: skeleton.set_bone_pose_rotation(key,pose[key])
		world.walk.seek(.5,true)

# Leave without looking for room: the player is going somewhere else anyway.
func drop():
	if active: stop(world.landing(1))
	world.homestead.bring_home()

func on_road(p:Vector3) -> bool: return world.city.on_bridge(Vector2(p.x,p.z))

func advance(dt:float,wish:Vector3):
	var player=world.player
	var hit=player.get_node("Collider")
	var top=TOP[world.game.ride()]
	if not on_road(player.position): top=minf(top,6.0)
	if wish.length()>.1:
		var goal=atan2(wish.x,wish.z)
		var off=absf(angle_difference(heading,goal))
		# Slow down for a sharp turn, then swing round.
		var rate=(3.8 if motor else 3.2)*clampf(1.25-speed/26.0,.7,1.2)
		var next=rotate_toward(heading,goal,rate*dt)
		var stuck=player.test_move(player.transform,Vector3.ZERO,null,.001,true)
		hit.rotation.y=next
		if not stuck and player.test_move(player.transform,Vector3.ZERO,null,.001,true):
			hit.rotation.y=heading
			# No room to turn: back away from what is in front.
			speed=move_toward(speed,-2.6,dt*9)
		else:
			heading=next
			speed=move_toward(speed,top*clampf(1.15-off/1.5,.16,1.0),dt*(26.0 if speed>top*clampf(1.15-off/1.5,.16,1.0) else 6.5))
	else: speed=move_toward(speed,0,dt*8)
	var front=Vector3(sin(heading),0,cos(heading))
	var before=player.position
	player.velocity=front*speed
	player.move_and_slide()
	player.position.y=.1
	var limit=world.City.LIMIT.grow(-1.5)
	player.position.x=clampf(player.position.x,limit.position.x,limit.end.x)
	player.position.z=clampf(player.position.z,limit.position.y,limit.end.y)
	var travel=(player.position-before).dot(front)
	# A wall takes the speed away.
	if absf(travel)<absf(speed)*dt*.5: speed=move_toward(speed,travel/maxf(dt,.001),dt*30)
	world.sound.engine("mesin_motor" if motor else "mesin_mobil",speed/TOP[world.game.ride()])
	follow(travel)

func follow(travel:float):
	body.position=Vector3(world.player.position.x,.05,world.player.position.z)
	body.rotation.y=heading-PI*.5
	world.player.get_node("Model").rotation.y=heading
	if motor: world.player.get_node("Model").position=Vector3(sin(heading),0,cos(heading))*Scooter.BACK+Vector3.UP*Scooter.LOWER
	for wheel in wheels: wheel.rotation.x=fmod(wheel.rotation.x+travel/maxf(.2,wheel.position.y),TAU)

# Traffic brakes for the whole vehicle, not only for its middle.
func corners() -> Array:
	if not active: return []
	var front=Vector3(sin(heading),0,cos(heading))
	var side=Vector3(front.z,0,-front.x)*(.1 if motor else .35)
	var length=.6 if motor else 1.5
	return [world.player.position+front*length+side,world.player.position+front*length-side,world.player.position-front*length+side,world.player.position-front*length-side]
