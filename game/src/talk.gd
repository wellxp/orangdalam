extends Node
# Speech for any character: one hand and the head move on top of whatever pose
# the animation gives. It keeps going while a dialogue page pauses the game.

const HINGES={"mixamorig_RightArm":[.35,.12,2.1],"mixamorig_RightForeArm":[1.05,.35,3.7],"mixamorig_Head":[0.0,.07,4.3]}
var body:Node3D
var skeleton:Skeleton3D
var animator:AnimationPlayer
var bones=[]
var goal=0.0
var hush=false
var weight=0.0
var clock=0.0
# Seated people already hold their hands up.
var reach=1.0

# "owner_body" faces +z. "model" holds the skeleton.
static func attach(owner_body:Node3D,model:Node3D) -> Node:
	var talk=new()
	talk.body=owner_body
	talk.skeleton=model.find_children("*","Skeleton3D",true,false)[0]
	talk.animator=model.find_child("AnimationPlayer",true,false)
	for key in HINGES:
		var bone=talk.skeleton.find_bone(key)
		var pose=talk.skeleton.get_bone_pose_rotation(bone)
		talk.bones.append({"bone":bone,"swing":HINGES[key],"base":pose,"last":pose})
	talk.add_to_group("talk")
	model.add_child(talk)
	return talk

func speaking() -> bool: return goal>0 and body.is_visible_in_tree()

func _process(dt):
	var target=0.0 if hush else goal
	if animator.is_playing():
		weight=0
		return
	if weight==0 and target==0: return
	weight=move_toward(weight,target,dt*2.5)
	clock+=dt
	var facing=(skeleton.global_basis.orthonormalized().inverse()*body.global_basis.orthonormalized()).get_rotation_quaternion()
	var axis=(facing*Vector3.RIGHT).normalized()
	for hinge in bones:
		# A pose we did not write ourselves is a new one from the animation.
		var now=skeleton.get_bone_pose_rotation(hinge.bone)
		if not now.is_equal_approx(hinge.last): hinge.base=now
		var angle=-weight*(hinge.swing[0]*reach+hinge.swing[1]*sin(clock*hinge.swing[2]))
		var parent=skeleton.get_bone_global_pose(skeleton.get_bone_parent(hinge.bone)).basis.get_rotation_quaternion()
		skeleton.set_bone_pose_rotation(hinge.bone,parent.inverse()*Quaternion(axis,angle)*parent*hinge.base if weight>0 else hinge.base)
		hinge.last=skeleton.get_bone_pose_rotation(hinge.bone)
