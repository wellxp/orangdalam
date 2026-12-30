extends Node3D
# A small stage: boxes, lettering and people whose hands go where they are
# told. The title animation and the story scenes are built with it.

const Scooter=preload("res://src/scooter.gd")
# Where new things are placed; the stage itself when empty.
var into:Node3D

func put(node:Node3D) -> Node3D:
	(into if into else self).add_child(node)
	return node

func box(size:Vector3,at:Vector3,color:Color) -> MeshInstance3D:
	var mesh=BoxMesh.new()
	mesh.size=size
	return solid_of(mesh,at,color)

func drum(radius:float,length:float,at:Vector3,color:Color) -> MeshInstance3D:
	var mesh=CylinderMesh.new()
	mesh.top_radius=radius
	mesh.bottom_radius=radius
	mesh.height=length
	mesh.radial_segments=20
	return solid_of(mesh,at,color)

func solid_of(mesh:Mesh,at:Vector3,color:Color) -> MeshInstance3D:
	var node=MeshInstance3D.new()
	node.mesh=mesh
	var skin=StandardMaterial3D.new()
	skin.albedo_color=color
	skin.roughness=.8
	node.material_override=skin
	node.position=at
	return put(node)

func words(text:String,at:Vector3,size:float,color:Color) -> Label3D:
	var node=Label3D.new()
	node.text=text
	node.font_size=96
	node.pixel_size=size/96.0
	node.modulate=color
	node.outline_size=0
	node.position=at
	node.shaded=true
	return put(node)

# The envelope from the title: brown paper, a red seal and a white note.
func parcel() -> Node3D:
	var node=put(Node3D.new())
	for part in [[Vector3(.25,.15,.022),Vector3.ZERO,"d8b27a"],[Vector3(.252,.012,.024),Vector3(0,.035,0),"a87f48"],[Vector3(.20,.05,.014),Vector3(0,.085,0),"c4574a"],[Vector3(.05,.052,.016),Vector3(0,.085,0),"f4efe2"]]:
		box(part[0],part[1],Color(part[2])).reparent(node,false)
	return node

func person(path:String,at:Vector3,yaw=0.0,size=1.0) -> Dictionary:
	var model=(load(path) as PackedScene).instantiate()
	put(model)
	model.position=at
	model.rotation.y=yaw
	model.scale=Vector3.ONE*size
	var motion:AnimationPlayer=model.find_child("AnimationPlayer",true,false)
	motion.play("Armature")
	var one={"model":model,"bones":model.find_children("*","Skeleton3D",true,false)[0],"motion":motion,"size":size}
	stride(one,0.0)
	motion.pause()
	return one

# One step of the walk takes a second. Zero stands still.
func stride(one:Dictionary,phase:float):
	one.motion.seek(fposmod(phase,1.0),true)
	# A child has a larger head for its height.
	if one.size<.8: one.bones.set_bone_pose_scale(one.bones.find_bone("mixamorig_Head"),Vector3.ONE*1.28)

# The walk does not touch the neck, so its own rest is kept here.
func nod(one:Dictionary,angle:float):
	var neck:int=one.bones.find_bone("mixamorig_Neck")
	if not one.has("rest"): one.rest=one.bones.get_bone_pose_rotation(neck)
	one.bones.set_bone_pose_rotation(neck,one.rest)
	Scooter.bend(one.bones,one.model,neck,angle)

func point(skeleton:Skeleton3D,bone:int,toward:Vector3,tip:int):
	var pose=skeleton.get_bone_global_pose(bone)
	var now=(skeleton.get_bone_global_pose(tip).origin-pose.origin).normalized()
	var want=(toward-pose.origin).normalized()
	var turned=Quaternion(now,want)*pose.basis.get_rotation_quaternion()
	var parent=skeleton.get_bone_global_pose(skeleton.get_bone_parent(bone)).basis.get_rotation_quaternion()
	skeleton.set_bone_pose_rotation(bone,(parent.inverse()*turned).normalized())

# Bends one arm so that the wrist arrives at a place in the room.
func reach(one:Dictionary,side:String,goal:Vector3,elbow_side:Vector3):
	var skeleton:Skeleton3D=one.bones
	var home=skeleton.global_transform.affine_inverse()
	var upper=skeleton.find_bone("mixamorig_%sArm"%side)
	var lower=skeleton.find_bone("mixamorig_%sForeArm"%side)
	var hand=skeleton.find_bone("mixamorig_%sHand"%side)
	var a=skeleton.get_bone_global_pose(upper).origin
	var b=skeleton.get_bone_global_pose(lower).origin
	var c=skeleton.get_bone_global_pose(hand).origin
	var goal_in=home*goal
	var first=a.distance_to(b)
	var second=b.distance_to(c)
	var line=goal_in-a
	var length=clampf(line.length(),absf(first-second)+.001,(first+second)*.998)
	line=line.normalized()
	var along=(first*first-second*second+length*length)/(2*length)
	var out=home*elbow_side-a
	out=(out-line*out.dot(line)).normalized()
	var elbow=a+line*along+out*sqrt(maxf(0,first*first-along*along))
	point(skeleton,upper,elbow,lower)
	point(skeleton,lower,a+line*length,hand)

# The same with a place on the stage, elbow down and away from the body.
func hold(one:Dictionary,side:String,at:Vector3):
	var model:Node3D=one.model
	var axes=model.global_basis.orthonormalized()
	var elbow=model.global_position+axes.x*(.55 if side=="Left" else -.55)*one.size+Vector3.UP*.75*one.size
	reach(one,side,(model.get_parent() as Node3D).to_global(at),elbow)

func wrist(one:Dictionary,side:String) -> Vector3:
	return (one.bones.global_transform*one.bones.get_bone_global_pose(one.bones.find_bone("mixamorig_%sHand"%side))).origin
