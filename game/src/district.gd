extends Node3D

# Each prop export contains one mesh. Batch identical meshes at their ground centers.
func batch(asset:String, centers:Array, width:float, depth=0.0, solid=false):
	var source=(load("res://assets/district/"+asset+".glb") as PackedScene).instantiate()
	var model=source.find_children("*","MeshInstance3D",true,false)[0]
	var mesh:Mesh=model.mesh
	var bounds=mesh.get_aabb()
	var scale_factor=width/bounds.size.x
	var factors=Vector3.ONE*scale_factor
	if depth>0: factors.z=depth/bounds.size.z
	var foot=bounds.get_center()
	foot.y=bounds.position.y
	var node=MultiMeshInstance3D.new()
	node.name=asset
	var instances=MultiMesh.new()
	instances.transform_format=MultiMesh.TRANSFORM_3D
	instances.mesh=mesh
	instances.instance_count=centers.size()
	for i in centers.size():
		instances.set_instance_transform(i,Transform3D(Basis.from_scale(factors),centers[i]-foot*factors))
		if solid:
			var size=bounds.size*factors
			get_parent().obstacle(centers[i]+Vector3.UP*size.y*.5,size)
	node.multimesh=instances
	if bounds.size.y*scale_factor<.1: node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	source.free()

func _ready():
	batch("NormalCar1",[Vector3(-10,.03,-10.25)],4.15,0,true)
	batch("Taxi",[Vector3(10,.03,-10.25)],4.32,0,true)
	batch("Prop_ACUnit",[Vector3(-9.25,5.04,7.7),Vector3(-8.22,5.04,7.7)],.92)
	batch("Prop_Bollard",[Vector3(-2,.07,4.48),Vector3(2,.07,4.48),Vector3(-2,.07,13.52),Vector3(2,.07,13.52)],.21,0,true)
	batch("Prop_ManholeCover",[Vector3(-12,.047,1),Vector3(12,.047,3),Vector3(-11,.047,15)],.71)
	batch("Prop_Planter_Single",[Vector3(-15,.055,5.25),Vector3(15,.055,5.25)],1.22,0,true)
	batch("coffee_machine",[Vector3(-13.2,1.52,-1.45)],.39)
	batch("paper_stack",[Vector3(8.22,1.52,-1.45),Vector3(8.78,1.52,-1.45),Vector3(9.34,1.52,-1.45)],.39)
