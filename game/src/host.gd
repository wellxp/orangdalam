extends Node3D
# Whoever waits for the envelope: at the door under a porch light. A neighbour
# who saw the visit stays in sight for a while.

const Portrait=preload("res://src/portrait.gd")
const Talk=preload("res://src/talk.gd")
var actor:Node3D
var witness:Node3D
var talk
var lamp=OmniLight3D.new()
var who=""

func _ready():
	lamp.light_color=Color("ffd08a")
	lamp.omni_range=5.5
	lamp.light_energy=1.6
	lamp.hide()
	add_child(lamp)

static func figure(path:String) -> Node3D:
	var node=(load(path) as PackedScene).instantiate()
	var motion:AnimationPlayer=node.find_child("AnimationPlayer",true,false)
	motion.play("Armature")
	motion.seek(0,true)
	motion.pause()
	return node

# Appears at the door; returns true when somebody just came out.
func open(id:String,speaker:String,at:Vector3,terrace=true) -> bool:
	if who==id and actor: return false
	shut()
	who=id
	actor=Node3D.new()
	actor.position=at+(Vector3(0,.2,-1.15) if terrace else Vector3(-.75,.04,-.35))
	add_child(actor)
	var body=figure(Portrait.model_of(speaker) if Portrait.model_of(speaker)!="" else "res://assets/staff/Character_32.glb")
	actor.add_child(body)
	talk=Talk.attach(actor,body)
	lamp.position=at+Vector3(0,2.5,-.2)
	lamp.show()
	return true

# Turns to the visitor and speaks while a page is open.
func greet(point:Vector3,speaking:bool,dt:float):
	if not actor: return
	var to=point-actor.position
	if Vector2(to.x,to.z).length()>.3: actor.rotation.y=lerp_angle(actor.rotation.y,clampf(atan2(to.x,to.z),-1.0,1.0),1-exp(-dt*6))
	talk.goal=1.0 if speaking else 0.0

# Goes back inside; returns true when there was somebody.
func shut() -> bool:
	var had=actor!=null
	if had: actor.free()
	actor=null
	talk=null
	who=""
	lamp.hide()
	return had

func watch(at:Vector3,toward:Vector3):
	leave()
	witness=figure("res://assets/staff/Character_29_Female.glb")
	witness.position=at
	witness.rotation.y=atan2(toward.x-at.x,toward.z-at.z)
	add_child(witness)

func leave():
	if witness: witness.free()
	witness=null
