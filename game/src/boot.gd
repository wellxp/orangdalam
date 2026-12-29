extends Node3D
# The opening: two people shake hands under a sign against bribes, and then the
# camera looks under the table. Any key skips it. The game loads meanwhile.

const Scooter=preload("res://src/scooter.gd")
const GAME="res://Main.tscn"
const NIGHT=Color("0b1a26")
const GOLD=Color("ffbf33")
const TOP=.80
# Seconds: the look down, the envelope, the wide view with the name, the end.
const DOWN=2.3
const PASS=3.3
const NAME=5.4
const END=6.9
# Middle of the view and its height, in metres.
const ABOVE=[Vector3(0,1.33,0),1.55]
const UNDER=[Vector3(0,.60,0),.95]
const WIDE=[Vector3(0,.70,0),2.75]
var settings=preload("res://src/settings.gd").new()
var sound=preload("res://src/sound.gd").new()
# Tests move the clock themselves and never leave for the game.
var test_mode=false
var clock=0.0
var leaving=false
var people=[]
var envelope:Node3D
var lamp:SpotLight3D
var glow:OmniLight3D
var air:Environment
var camera:Camera3D
var veil:ColorRect
var shade:TextureRect
var name_tag:Label
var maker:Label
var note:Label
var heard={}

func _ready():
	add_child(sound)
	settings.keep=not test_mode
	settings.load_file()
	settings.watch(get_window())
	if not test_mode: ResourceLoader.load_threaded_request(GAME)
	stage()
	captions()
	if settings.calm: clock=NAME
	show_at(clock)

func box(size:Vector3,at:Vector3,color:Color) -> MeshInstance3D:
	var node=MeshInstance3D.new()
	node.mesh=BoxMesh.new()
	node.mesh.size=size
	var skin=StandardMaterial3D.new()
	skin.albedo_color=color
	skin.roughness=.8
	node.material_override=skin
	node.position=at
	add_child(node)
	return node

func words(text:String,at:Vector3,size:float,color:Color):
	var node=Label3D.new()
	node.text=text
	node.font_size=96
	node.pixel_size=size/96.0
	node.modulate=color
	node.outline_size=0
	node.position=at
	node.shaded=true
	add_child(node)

func stage():
	air=Environment.new()
	air.background_mode=Environment.BG_COLOR
	air.background_color=NIGHT
	air.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color=Color("9db8d8")
	var world=WorldEnvironment.new()
	world.environment=air
	add_child(world)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.far=20
	add_child(camera)
	lamp=SpotLight3D.new()
	lamp.position=Vector3(0,3.6,1.6)
	lamp.spot_range=7
	lamp.spot_angle=42
	lamp.light_color=Color("fff0d4")
	lamp.shadow_enabled=true
	add_child(lamp)
	lamp.look_at(Vector3(0,.9,-.1))
	glow=OmniLight3D.new()
	glow.position=Vector3(0,.42,.75)
	glow.omni_range=1.7
	glow.light_color=Color("ffb347")
	add_child(glow)
	box(Vector3(9,5,.1),Vector3(0,2.5,-1.3),Color("5d7480"))
	box(Vector3(9,.9,.14),Vector3(0,.45,-1.27),Color("3c4d57"))
	box(Vector3(9,.1,5),Vector3(0,-.05,0),Color("4a3a30"))
	# The table, open towards the camera.
	box(Vector3(.72,.05,.95),Vector3(0,TOP-.025,-.02),Color("7a4a28"))
	for x in [-.32,.32]: box(Vector3(.05,TOP-.05,.05),Vector3(x,(TOP-.05)*.5,-.44),Color("56331b"))
	box(Vector3(.22,.004,.19),Vector3(-.20,TOP+.003,.32),Color("f4efe2"))
	for k in 4: box(Vector3(.15,.002,.008),Vector3(-.20,TOP+.006,.26+k*.03),Color("8b8f92"))
	box(Vector3(.27,.055,.03),Vector3(.17,TOP+.028,.40),Color("26292e"))
	words("KEPALA DINAS",Vector3(.17,TOP+.028,.418),.033,GOLD)
	# The sign everybody walks past.
	box(Vector3(1.24,.32,.04),Vector3(0,1.83,-1.22),Color("f4efe2"))
	box(Vector3(1.18,.26,.045),Vector3(0,1.83,-1.219),Color("1d5b4f"))
	words("KANTOR BEBAS SUAP",Vector3(0,1.83,-1.19),.105,Color("fffaf0"))
	for side in [-1,1]:
		var actor=(load("res://assets/staff/Character_%s.glb"%("05" if side<0 else "32")) as PackedScene).instantiate()
		add_child(actor)
		actor.position=Vector3(side*.655,-.27,0)
		actor.rotation.y=-side*PI*.5
		var motion:AnimationPlayer=actor.find_child("AnimationPlayer",true,false)
		motion.play("Armature")
		motion.seek(.5,true)
		motion.pause()
		Scooter.sit(actor)
		var bones:Skeleton3D=actor.find_children("*","Skeleton3D",true,false)[0]
		for lean in [["mixamorig_Spine",.24],["mixamorig_Spine1",.14],["mixamorig_Neck",-.22]]: Scooter.bend(bones,actor,bones.find_bone(lean[0]),lean[1])
		people.append({"model":actor,"bones":bones})
		box(Vector3(.46,.07,.46),Vector3(side*.76,.42,0),Color("23303a"))
		box(Vector3(.07,.62,.44),Vector3(side*1.02,.78,0),Color("23303a"))
		box(Vector3(.07,.42,.07),Vector3(side*.76,.20,0),Color("15191d"))
	envelope=Node3D.new()
	add_child(envelope)
	for part in [[Vector3(.25,.15,.022),Vector3.ZERO,"d8b27a"],[Vector3(.252,.012,.024),Vector3(0,.035,0),"a87f48"],[Vector3(.20,.05,.014),Vector3(0,.085,0),"c4574a"],[Vector3(.05,.052,.016),Vector3(0,.085,0),"f4efe2"]]:
		var piece=box(part[0],part[1],Color(part[2]))
		piece.reparent(envelope,false)

func captions():
	var layer=CanvasLayer.new()
	add_child(layer)
	shade=TextureRect.new()
	var fade=Gradient.new()
	fade.set_color(0,Color(NIGHT,0))
	fade.set_color(1,NIGHT)
	fade.add_point(.62,Color(NIGHT,.96))
	shade.texture=GradientTexture2D.new()
	shade.texture.gradient=fade
	shade.texture.fill_to=Vector2(0,1)
	shade.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.anchor_top=.56
	var column=VBoxContainer.new()
	column.alignment=BoxContainer.ALIGNMENT_END
	column.add_theme_constant_override("separation",0)
	layer.add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_bottom=-46
	name_tag=caption(column,"ORANG DALAM",84,GOLD)
	maker=caption(column,"by wellxp",30,Color("fffaf0"))
	note=caption(layer,"Tekan tombol apa saja untuk lewati",15,Color("c9d6de"))
	note.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	note.offset_top=-34
	note.offset_bottom=-10
	veil=ColorRect.new()
	veil.color=NIGHT
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func caption(parent:Node,text:String,size:int,color:Color) -> Label:
	var node=Label.new()
	node.text=text
	node.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size",size)
	node.add_theme_color_override("font_color",color)
	node.add_theme_color_override("font_outline_color",NIGHT)
	node.add_theme_constant_override("outline_size",8)
	parent.add_child(node)
	return node

func ramp(from:float,to:float) -> float: return smoothstep(from,to,clock)

func hear(key:String,at:float,sound_key:String,volume:float,pitch=1.0):
	if clock<at or heard.has(key): return
	heard[key]=true
	sound.play(sound_key,volume,pitch)

# Everything on screen follows from the clock.
func show_at(at:float):
	clock=at
	var down=ramp(DOWN,DOWN+.9)
	var wide=ramp(NAME-.5,NAME+.6)
	var middle:Vector3=ABOVE[0].lerp(UNDER[0],down).lerp(WIDE[0],wide)
	camera.size=lerpf(lerpf(ABOVE[1]-.05*ramp(0,DOWN),UNDER[1],down),WIDE[1],wide)
	camera.position=middle+Vector3(0,.25,6)
	camera.look_at(middle)
	air.ambient_light_energy=lerpf(.5,.16,down)
	lamp.light_energy=lerpf(3.0,1.0,down)+wide*1.0
	glow.light_energy=down*1.5
	# One hand for the photograph, the other for the envelope.
	var shake=sin(clock*9.0)*.022*(1-ramp(DOWN-.5,DOWN+.4))
	var grip=Vector3(0,TOP+.20+shake,.02)
	var given=ramp(PASS,PASS+1.1)
	var parcel=Vector3(lerpf(-.105,.09,given),.635+.01*sin(given*PI),lerpf(.12,.20,given))
	envelope.visible=clock>DOWN-.1
	envelope.scale=Vector3.ONE*.84
	envelope.position=parcel
	envelope.rotation.z=lerpf(.10,-.10,given)
	# The giver lets go once the other hand has closed.
	var let_go=ramp(PASS+.75,PASS+1.5)
	var reach_out=ramp(PASS-.9,PASS+.35)
	reach(people[0],"Right",grip+Vector3(-.085,0,.015),Vector3(-.5,.6,.6))
	reach(people[1],"Right",grip+Vector3(.085,0,-.015),Vector3(.5,.6,-.6))
	reach(people[0],"Left",(parcel+Vector3(-.19,.03,-.02)).lerp(Vector3(-.40,.62,.02),let_go),Vector3(-1.2,.7,-.3))
	reach(people[1],"Left",Vector3(.44,.62,.22).lerp(parcel+Vector3(.17,.03,.03),reach_out),Vector3(1.2,.7,.4))
	shade.modulate.a=wide
	name_tag.modulate.a=ramp(NAME,NAME+.5)
	maker.modulate.a=ramp(NAME+.6,NAME+1.1)
	note.modulate.a=.8*ramp(.8,1.3)*(1-ramp(NAME-.4,NAME))
	veil.modulate.a=1-ramp(.1,.7)

func point(skeleton:Skeleton3D,bone:int,toward:Vector3,tip:int):
	var pose=skeleton.get_bone_global_pose(bone)
	var now=(skeleton.get_bone_global_pose(tip).origin-pose.origin).normalized()
	var want=(toward-pose.origin).normalized()
	var turned=Quaternion(now,want)*pose.basis.get_rotation_quaternion()
	var parent=skeleton.get_bone_global_pose(skeleton.get_bone_parent(bone)).basis.get_rotation_quaternion()
	skeleton.set_bone_pose_rotation(bone,(parent.inverse()*turned).normalized())

# Bends one arm so that the wrist arrives at a place in the room.
func reach(person:Dictionary,side:String,goal:Vector3,elbow_side:Vector3):
	var skeleton:Skeleton3D=person.bones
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

func _process(dt):
	if test_mode or leaving: return
	# A long first frame may not swallow the beginning.
	show_at(minf(clock+minf(dt,.05),END))
	hear("kertas",PASS+.2,"kertas",0,.85)
	hear("nama",NAME+.1,"pintu",2,.7)
	if clock>=END: leave()

func skip():
	if leaving: return
	if clock<NAME+1.1: show_at(NAME+1.1)
	if not test_mode: leave()

func _unhandled_input(event):
	if (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton) and event.pressed and not event.is_echo(): skip()

# The name stays on screen while the city is being built.
func leave():
	leaving=true
	note.text="Menyiapkan kota…"
	note.modulate.a=.8
	while ResourceLoader.load_threaded_get_status(GAME)==ResourceLoader.THREAD_LOAD_IN_PROGRESS: await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var game=ResourceLoader.load_threaded_get(GAME)
	get_tree().change_scene_to_packed(game if game else load(GAME))
