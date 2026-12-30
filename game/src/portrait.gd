extends TextureRect
# The face of whoever is talking, taken from the same model that walks around.
# People without a model of their own get a coloured circle with their initial.

const HUES=["2e6d8e","8a4b2a","3f7d55","6b4a8a","a33b52","2f7d7a"]
var initial=""
var hue=Color.WHITE

# Everybody without a desk in an office. The model at the door is the same one.
const FACES={"Ibu":"32_Female","Pak Hasan":"08","Karto":"29","Yanto":"12","Mbak Yu":"29_Female","Lina":"Female_10",
	"Surya":"14","Hendra":"31","Mega":"Female_15","Tigor":"07","Ratna":"33_Female","Udin":"13","Kevin":"15",
	"Sutarjo":"29","Endah":"29_Female","Burhan":"05","Wiryo":"32","Vera":"Female_12","Parno":"13","Tania":"23_Female_Doctor","Raka":"04","Samsul":"12",
	"Gatot":"13","Darto":"07","Nurul":"Female_05","Harsono":"31","Marwan":"16","Yulia":"Female_13","Subagyo":"30","Retno":"30_Female",
	"Slamet":"11","Gunawan":"30","Sinta":"Female_12","Hadi":"32",
	"Wening Larasati":"Female_02","Galih Santosa":"16","Broto Kusumo":"08",
	"Mira":"Female_13","Joko":"02","Putri":"Female_06","Yusuf":"05","Dedi":"29","Wati":"30_Female"}

static func model_of(who:String) -> String:
	if FACES.has(who): return "res://assets/staff/Character_%s.glb"%FACES[who]
	if who.to_lower().begins_with("petugas"): return "res://assets/district/Character_17_Police.glb"
	for place in preload("res://src/office.gd").STAFF.values():
		for person in place:
			if person[0]==who: return "res://assets/staff/Character_%s.glb"%person[2]
	return ""

# Bapak wears an olive shirt; the same model in blue is somebody else.
const BAPAK=Color(1,.86,.62)
static func wash(actor:Node3D,color:Color):
	for part in actor.find_children("*","MeshInstance3D",true,false):
		for i in part.mesh.get_surface_count():
			var skin=part.get_active_material(i).duplicate()
			skin.albedo_color=color
			part.set_surface_override_material(i,skin)

func setup(who:String,side:float):
	custom_minimum_size=Vector2(side,side)
	size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	hue=Color(HUES[absi(hash(who))%HUES.size()])
	var path=model_of(who)
	if path=="":
		initial=who.left(1).to_upper()
		return
	var view=SubViewport.new()
	view.own_world_3d=true
	view.size=Vector2i(192,192)
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(view)
	var air=Environment.new()
	air.background_mode=Environment.BG_COLOR
	air.background_color=hue.lightened(.55)
	air.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color=Color("fff3e2")
	air.ambient_light_energy=.55
	var sky=WorldEnvironment.new()
	sky.environment=air
	view.add_child(sky)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-32,28,0)
	sun.light_energy=.8
	view.add_child(sun)
	var actor=(load(path) as PackedScene).instantiate()
	view.add_child(actor)
	if who=="Pak Hasan": wash(actor,BAPAK)
	# The first frame of the walk faces the camera; the rest pose does not.
	var motion:AnimationPlayer=actor.find_child("AnimationPlayer",true,false)
	motion.play("Armature")
	motion.seek(0,true)
	motion.pause()
	var eye=Camera3D.new()
	eye.fov=24
	eye.position=Vector3(.28,1.62,1.35)
	view.add_child(eye)
	eye.look_at_from_position(eye.position,Vector3(0,1.55,0))
	texture=view.get_texture()

func _draw():
	if initial=="": return
	var middle=size*.5
	draw_circle(middle,size.x*.48,hue)
	var font=get_theme_default_font()
	var points=roundi(size.x*.5)
	var wide=font.get_string_size(initial,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x
	draw_string(font,middle+Vector2(-wide*.5,points*.36),initial,HORIZONTAL_ALIGNMENT_LEFT,-1,points,Color("fffaf0"))
