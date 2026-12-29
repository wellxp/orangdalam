extends MultiMeshInstance3D
# Yellow dots on the pavement, from the player to the door of an errand.

const GAP=1.5
const COUNT=26
var world
var route=PackedVector3Array()
var goal=Vector3.INF
var last=Vector3.INF

func _ready():
	var dot=CylinderMesh.new()
	dot.top_radius=.17
	dot.bottom_radius=.17
	dot.height=.03
	dot.radial_segments=14
	dot.rings=1
	var paint=StandardMaterial3D.new()
	paint.albedo_color=Color("ffc449")
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	dot.material=paint
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.mesh=dot
	multimesh.instance_count=COUNT
	multimesh.visible_instance_count=0
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb=AABB(Vector3(-200,-1,-200),Vector3(500,4,400))

func clear():
	hide()
	goal=Vector3.INF
	route=PackedVector3Array()

# The way is looked up again only when the player has left it.
func follow(from:Vector3,to:Vector3):
	show()
	if to==goal and from.distance_squared_to(last)<.25: return
	last=from
	var flat=Vector3(from.x,.12,from.z)
	var near=0
	var best=INF
	for i in route.size():
		var gap=flat.distance_squared_to(route[i])
		if gap<best:
			best=gap
			near=i
	if to!=goal or best>16:
		var curve=world.schedule.bypass(from,to)
		route=PackedVector3Array()
		if curve:
			for p in curve.tessellate_even_length(2,GAP): route.append(Vector3(p.x,.12,p.z))
		goal=to
		near=0
	var shown=0
	for i in range(near+1,mini(route.size(),near+1+COUNT)):
		if route[i].distance_squared_to(flat)<1: continue
		multimesh.set_instance_transform(shown,Transform3D(Basis(),route[i]))
		shown+=1
	multimesh.visible_instance_count=shown
