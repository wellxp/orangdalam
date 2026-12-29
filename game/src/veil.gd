extends RefCounted
# Buildings between the camera and the player turn see-through.

const CLEAR=.2
var walls=[]

# "extra" is something on the roof that goes with the building.
func add(node:MeshInstance3D,extra=null):
	walls.append({"node":node,"extra":extra,"box":(node.global_transform*node.get_aabb()).merge(extra.global_transform*extra.get_aabb()) if extra is MeshInstance3D else node.global_transform*node.get_aabb(),"alpha":1.0,"skins":[]})

# Does this box cover the player on screen? "toward" points to the camera.
static func hides(box:AABB,point:Vector3,toward:Vector3) -> bool:
	# Porches and awnings reach over the pavement. Standing there is in front.
	if point.z>box.end.z-minf(2.2,box.size.z*.5): return false
	box=box.grow(.35)
	for height in [.15,.9,1.7]:
		var from=Vector3(point.x,height,point.z)
		if box.intersects_segment(from,from+toward*2): return true
	return false

func update(point:Vector3,toward:Vector3,dt:float,instant:bool):
	for wall in walls:
		var goal=CLEAR if hides(wall.box,point,toward) else 1.0
		if wall.alpha==goal: continue
		wall.alpha=goal if instant else move_toward(wall.alpha,goal,dt*3.5)
		paint(wall)

func paint(wall:Dictionary):
	var node:MeshInstance3D=wall.node
	if wall.skins.is_empty():
		for i in node.mesh.get_surface_count():
			var source=node.get_active_material(i)
			var skin=source.duplicate() if source is BaseMaterial3D else StandardMaterial3D.new()
			skin.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			wall.skins.append(skin)
	if wall.extra: wall.extra.visible=wall.alpha==1
	for i in wall.skins.size():
		wall.skins[i].albedo_color.a=wall.alpha
		node.set_surface_override_material(i,wall.skins[i] if wall.alpha<1 else null)
