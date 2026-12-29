extends Node3D
# The light of the day. Daylight until 17.00, an orange hour, night from 19.00.
# Pools of light are flat pictures on the ground; only the lamps closest to the
# player are real lights, so the night costs almost nothing.

const DAY={"sun":Color.WHITE,"power":.69,"air":Color("dceaff"),"fill":.46,"sky":Color("b8dbef")}
const GOLDEN={"sun":Color("ff9a52"),"power":.78,"air":Color("e3b7b0"),"fill":.42,"sky":Color("e9a878")}
const NIGHT={"sun":Color("8ea6ea"),"power":.20,"air":Color("6a7fc0"),"fill":.34,"sky":Color("0c1424")}
const WARM=Color("ffc37a")
const NEAR=4
var sun:DirectionalLight3D
var air:Environment
var panes=[]
var spots:Array[Vector2]=[]
var glow:MultiMeshInstance3D
var lamps=[]
var beams=[]
var own_beam:MeshInstance3D
var paint:StandardMaterial3D
var beam_paint:StandardMaterial3D
var dark=0.0
var seen=-1.0

# 0 by day, 1 at night.
static func darkness(minute:float) -> float:
	if minute<720: return 1.0-smoothstep(300,390,minute)
	return smoothstep(1035,1140,minute)

# How orange the light is: strongest around 17.45.
static func amber(minute:float) -> float:
	if minute<720: return .5*(1.0-clampf(absf(minute-375)/60.0,0,1))
	return 1.0-clampf(absf(minute-1065)/75.0,0,1)

static func disc(color:Color) -> StandardMaterial3D:
	var fade=Gradient.new()
	fade.set_color(0,Color.WHITE)
	fade.set_color(1,Color.BLACK)
	fade.add_point(.35,Color(.42,.42,.42))
	var picture=GradientTexture2D.new()
	picture.gradient=fade
	picture.fill=GradientTexture2D.FILL_RADIAL
	picture.fill_from=Vector2(.5,.5)
	picture.fill_to=Vector2(1,.5)
	picture.width=128
	picture.height=128
	var skin=StandardMaterial3D.new()
	skin.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	skin.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	skin.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	skin.albedo_texture=picture
	skin.albedo_color=color
	return skin

func setup(light:DirectionalLight3D,environment:Environment,city):
	sun=light
	air=environment
	panes=city.kampung.panes
	spots=city.lanterns
	paint=disc(WARM)
	beam_paint=disc(Color("fff0c8"))
	glow=MultiMeshInstance3D.new()
	var many=MultiMesh.new()
	many.transform_format=MultiMesh.TRANSFORM_3D
	var sheet=PlaneMesh.new()
	sheet.size=Vector2(8.5,8.5)
	many.mesh=sheet
	many.instance_count=spots.size()
	for i in spots.size(): many.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(spots[i].x,.17,spots[i].y)))
	glow.multimesh=many
	glow.material_override=paint
	glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glow)
	for i in NEAR:
		var lamp=OmniLight3D.new()
		lamp.light_color=WARM
		lamp.omni_range=7.5
		lamp.omni_attenuation=1.2
		lamp.hide()
		add_child(lamp)
		lamps.append(lamp)
	own_beam=beam()
	add_child(own_beam)

func beam() -> MeshInstance3D:
	var node=MeshInstance3D.new()
	node.mesh=PlaneMesh.new()
	node.mesh.size=Vector2(2.7,7.5)
	node.material_override=beam_paint
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.hide()
	return node

# Headlights lie on the road in front of every vehicle.
func fit_beams(cars:Array):
	for car in cars:
		var node=beam()
		node.position=Vector3(0,.09,car.half+3.1)
		car.body.add_child(node)
		beams.append(node)

func update(minute:float,indoors:bool,point:Vector3,drive=null):
	if indoors: minute=720.0
	if absf(minute-seen)>.2:
		seen=minute
		dark=darkness(minute)
		var warm=amber(minute)
		sun.light_color=DAY.sun.lerp(NIGHT.sun,dark).lerp(GOLDEN.sun,warm*.8)
		sun.light_energy=lerpf(lerpf(DAY.power,NIGHT.power,dark),GOLDEN.power,warm*.6)
		air.ambient_light_color=DAY.air.lerp(NIGHT.air,dark).lerp(GOLDEN.air,warm*.6)
		air.ambient_light_energy=lerpf(DAY.fill,NIGHT.fill,dark)
		air.background_color=DAY.sky.lerp(NIGHT.sky,dark).lerp(GOLDEN.sky,warm*.6)
		var lit=clampf((dark-.12)/.5,0,1)
		for pane in panes: pane.emission_energy_multiplier=lit*1.15
		paint.albedo_color=WARM*lit*.62
		beam_paint.albedo_color=Color("fff0c8")*lit*.5
		glow.visible=lit>0
		for node in beams: node.visible=lit>0
	own_beam.visible=dark>.12 and drive!=null and drive.active
	if own_beam.visible:
		var way=Vector3(sin(drive.heading),0,cos(drive.heading))
		own_beam.position=drive.body.position*Vector3(1,0,1)+way*4.6+Vector3.UP*.14
		own_beam.rotation.y=drive.heading
	if dark<=.12 or indoors:
		for lamp in lamps: lamp.hide()
		return
	var here=Vector2(point.x,point.z)
	var close=spots.filter(func(at): return at.distance_squared_to(here)<400)
	close.sort_custom(func(a,b): return a.distance_squared_to(here)<b.distance_squared_to(here))
	for i in NEAR:
		lamps[i].visible=i<close.size()
		if i>=close.size(): continue
		lamps[i].position=Vector3(close[i].x,3.1,close[i].y)
		# Fades out before another lamp takes its place.
		lamps[i].light_energy=1.5*dark*clampf((20-close[i].distance_to(here))/8.0,0,1)
