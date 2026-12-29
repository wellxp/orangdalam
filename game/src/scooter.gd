extends RefCounted
# The scooter from blender/motor.py, painted per owner, and how people sit on
# it. The front points to positive z.

const MODEL=preload("res://assets/district/Scooter.glb")
# Joint, bend around the left-to-right axis.
const SITTING={"mixamorig_Spine":.10,"mixamorig_LeftUpLeg":-1.36,"mixamorig_RightUpLeg":-1.36,"mixamorig_LeftLeg":1.30,"mixamorig_RightLeg":1.30,
	"mixamorig_LeftArm":-.72,"mixamorig_RightArm":-.72,"mixamorig_LeftForeArm":-.42,"mixamorig_RightForeArm":-.42}
const LOWER=-.10
const BACK=-.2
static var skins={}

static func part(name_of:String,color:Color) -> MeshInstance3D:
	var pack=MODEL.instantiate()
	var source:MeshInstance3D=pack.find_child(name_of,true,false)
	var node=MeshInstance3D.new()
	node.mesh=source.mesh
	node.position=source.position
	for i in node.mesh.get_surface_count():
		if node.mesh.surface_get_material(i).resource_name!="Paint": continue
		var key=color.to_html()
		if not skins.has(key):
			skins[key]=node.mesh.surface_get_material(i).duplicate()
			skins[key].albedo_color=color
		node.set_surface_override_material(i,skins[key])
	pack.free()
	return node

# The body first, then the wheels: traffic.gd and drive.gd count on that.
static func build(paint:Color,box=null) -> Node3D:
	var root=Node3D.new()
	var shell=part("Body",paint)
	root.add_child(shell)
	if box!=null: shell.add_child(part("Box",box))
	for wheel in ["WheelRear","WheelFront"]: root.add_child(part(wheel,paint))
	return root

static func relative(node:Node3D,ancestor:Node3D) -> Transform3D:
	var chain=Transform3D.IDENTITY
	while node!=ancestor:
		chain=node.transform*chain
		node=node.get_parent()
	return chain

# Bends one joint and returns how it stood before.
static func bend(skeleton:Skeleton3D,model:Node3D,bone:int,angle:float) -> Quaternion:
	var before=skeleton.get_bone_pose_rotation(bone)
	var facing=relative(skeleton,model).basis.orthonormalized().inverse().get_rotation_quaternion()
	var parent=skeleton.get_bone_global_pose(skeleton.get_bone_parent(bone)).basis.get_rotation_quaternion()
	skeleton.set_bone_pose_rotation(bone,parent.inverse()*Quaternion((facing*Vector3.RIGHT).normalized(),angle)*parent*before)
	return before

# Seats a character that stands still. Returns the joints to restore later.
static func sit(model:Node3D) -> Dictionary:
	var skeleton:Skeleton3D=model.find_children("*","Skeleton3D",true,false)[0]
	var before={}
	for key in SITTING:
		var bone=skeleton.find_bone(key)
		if bone>=0: before[bone]=bend(skeleton,model,bone,SITTING[key])
	return before

static func helmet(model:Node3D,color:Color) -> MeshInstance3D:
	var skeleton:Skeleton3D=model.find_children("*","Skeleton3D",true,false)[0]
	var hat=part("Helmet",color)
	hat.position=(relative(skeleton,model)*skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_Head"))).origin+Vector3(0,.125,.03)
	model.add_child(hat)
	return hat

static func rider(path:String,cap:Color) -> Node3D:
	var model=(load(path) as PackedScene).instantiate()
	var motion:AnimationPlayer=model.find_child("AnimationPlayer",true,false)
	motion.play("Armature")
	motion.seek(.5,true)
	motion.pause()
	sit(model)
	helmet(model,cap)
	model.position=Vector3(0,LOWER,BACK)
	return model
