extends Node3D
# Someone standing outdoors who turns to the player and talks.

const NEAR=3.0
var home=0.0
var visitor:Node3D
var talk

func setup(key:String,at:Vector3,facing:float,who:Node3D,helmet:Mesh):
	var model=(load("res://assets/staff/Character_%s.glb"%key) as PackedScene).instantiate()
	add_child(model)
	position=at
	rotation.y=facing
	home=facing
	visitor=who
	var animator=model.find_child("AnimationPlayer",true,false)
	animator.play("Armature")
	animator.seek(0,true)
	animator.pause()
	talk=preload("res://src/talk.gd").attach(self,model)
	var hat=MeshInstance3D.new()
	hat.mesh=helmet
	hat.position=Vector3(0,1.665,-.03)
	add_child(hat)

func _process(dt):
	var to=visitor.global_position-global_position
	to.y=0
	var close=to.length()<NEAR
	talk.goal=1.0 if close else 0.0
	if not close and absf(angle_difference(rotation.y,home))<.01: return
	rotation.y=lerp_angle(rotation.y,atan2(to.x,to.z) if close else home,1-exp(-dt*6))
