extends "res://src/puppet.gd"
# How the career began: Bapak's print shop, the tender, the door left ajar, the
# seizure, and what Ibu asks ten years later. Everything on stage follows from
# the shot and its clock. The envelope shot comes back at the first bribe, with
# the player on the other side of the door.

signal finished(answer:int)

const Portrait=preload("res://src/portrait.gd")
const Story=preload("res://src/story.gd")
const NIGHT=Color("0b1a26")
const GOLD=Color("ffbf33")
const PAPER=Color("fffaf0")
# Far from the town and from the rooms of the offices.
const PLACE=Vector3(240,0,-200)
enum {SHOP,HALL,DOOR,STREET,STALL}
# Seconds. The shop lasts until Bapak has the folder, the stall until an answer.
const LENGTH={HALL:9.5,DOOR:9.5,STREET:12.5}
const GIVEN=7.0
const ASK=9.0
const IDLE=9.0
const TOP_BAR=54.0
const LOW_BAR=124.0
const PASS=3.2
# Middle of the view, its height in metres between the dark bars, and where the camera stands.
const VIEW={SHOP:[Vector3(0,.95,-.7),6.0,Vector3(3,11,14)],HALL:[Vector3(.35,1.42,-.9),4.8,Vector3(3,6.5,14)],
	DOOR:[Vector3(0,1.08,0),2.15,Vector3(0,.5,8)],STREET:[Vector3(.4,1.45,1.4),5.4,Vector3(4,6,14)],STALL:[Vector3(0,1.12,0),2.3,Vector3(.6,2.2,8)]}
# Start of the line, who says it ("" tells), and the words.
const LINES={
	SHOP:[[.5,"","Sepuluh tahun lalu, percetakan Bapak."],[4.0,"Bapak","“Nak, tolong bawakan map tender itu ke sini.”"]],
	HALL:[[.4,"","Balai Kota, seminggu kemudian. Harga Bapak paling rendah."],[4.6,"Panitia","“Pemenangnya, CV Cakrawala.”"]],
	DOOR:[[.5,"","Sebelum pulang, kamu mengintip dari celah pintu."],[5.2,"","Kamu tidak kenal kedua orang itu. Tapi kamu ingat amplopnya."]],
	STREET:[[.5,"","Modal Bapak habis untuk tender itu. Mesinnya disita."],[7.0,"Ibu","“Bapak kalah bukan karena salah hitung.”"]],
	STALL:[[.5,"","Sekarang, warung Ibu. Kamu 18 tahun, tabunganmu Rp500.000."],[4.4,"Ibu","“Ini bekalmu. Biar Bapak juga ikut melihat kamu berangkat.”"],[ASK,"Ibu","“Kalau sudah besar nanti, kamu mau jadi seperti apa?”"]]}
const HANDED=[[.0,"Bapak","“Kalau ini menang, kita renovasi rumah. Kamu dapat kamar sendiri.”"]]
const AGAIN=[[.5,"","Sepuluh tahun lalu kamu melihat ini dari celah pintu."],[5.2,"","Sekarang kamu yang memegang amplopnya."]]
const TITLES=["Kerja jujur","Pengumuman","Celah pintu","Disita","Pertanyaan Ibu"]

# Tests move the clock themselves.
var test_mode=false
var game
var calm=false
# The model of whoever takes the envelope; empty for the opening itself.
var taker=""
var shot=-1
var clock=0.0
var given=-1.0
var idle=0.0
var paces=0.0
var over=false
var chosen=false
var saw_door=false
var stages=[]
var cast={}
var things={}
var heard={}
var camera:Camera3D
var air:Environment
var key_light:DirectionalLight3D
var veil:ColorRect
var speaker:Label
var line:Label
var hint:Label
var tools:HBoxContainer
var answers:VBoxContainer

func setup(world,receiver=""):
	game=world
	calm=game.settings.calm
	taker=receiver
	position=PLACE
	air=Environment.new()
	air.background_mode=Environment.BG_COLOR
	air.background_color=NIGHT
	air.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.far=60
	camera.environment=air
	add_child(camera)
	key_light=DirectionalLight3D.new()
	key_light.rotation_degrees=Vector3(-52,-34,0)
	key_light.shadow_enabled=true
	key_light.directional_shadow_max_distance=40
	add_child(key_light)
	for i in 5:
		var stage=Node3D.new()
		stage.position.x=i*60.0
		stage.hide()
		add_child(stage)
		stages.append(stage)
	if taker!="":
		into=stages[DOOR]
		doorway()
	else:
		for i in 5:
			into=stages[i]
			[print_shop,town_hall,doorway,pavement,food_stall][i].call()
	into=null
	captions()
	camera.make_current()
	go(SHOP if taker=="" else DOOR)

func you() -> String: return "res://assets/district/Character_%s.glb"%(game.d.look if game.d.look in game.LOOKS else game.LOOKS[0])

func father(at:Vector3,yaw:float) -> Dictionary:
	var one=person(Portrait.model_of("Pak Hasan"),at,yaw)
	Portrait.wash(one.model,Portrait.BAPAK)
	return one

func lamp(at:Vector3,color:String,energy:float,distance:float) -> OmniLight3D:
	var node=OmniLight3D.new()
	node.position=at
	node.light_color=Color(color)
	node.light_energy=energy
	node.omni_range=distance
	return put(node)

func folder() -> Node3D:
	var node=put(Node3D.new())
	box(Vector3(.30,.035,.23),Vector3.ZERO,Color("c9893a")).reparent(node,false)
	box(Vector3(.27,.012,.20),Vector3(0,.022,0),PAPER).reparent(node,false)
	return node

# Two rollers and a sheet of paper that keeps coming out.
func press(at:Vector3,color:String) -> Dictionary:
	var node=put(Node3D.new())
	node.position=at
	var before=into
	into=node
	box(Vector3(1.9,.72,.95),Vector3(0,.36,0),Color(color))
	box(Vector3(.16,.75,1.0),Vector3(-.85,1.05,0),Color(color).darkened(.25))
	box(Vector3(.16,.75,1.0),Vector3(.45,1.05,0),Color(color).darkened(.25))
	box(Vector3(.9,.05,.8),Vector3(1.3,.70,0),Color("8b9096"))
	box(Vector3(.62,.16,.6),Vector3(1.38,.80,0),PAPER)
	box(Vector3(.2,.2,.04),Vector3(-.2,.45,.49),Color("d9432f"))
	var rollers=[]
	for k in 2:
		var roller=drum(.19 if k else .24,1.14,Vector3(-.2,.98+.42*k,0),Color("aeb6bd"))
		roller.rotation.z=PI*.5
		# A dark stripe shows that it turns.
		box(Vector3(.05,1.10,.05),Vector3(.17 if k else .22,0,0),Color("2b3238")).reparent(roller,false)
		rollers.append(roller)
	var sheet=box(Vector3(.55,.012,.6),Vector3(.7,1.0,0),PAPER)
	into=before
	return {"node":node,"rollers":rollers,"sheet":sheet}

func run_press(machine:Dictionary,at:float):
	for k in 2: machine.rollers[k].rotation.x=at*(4.0 if k else -4.0)
	var way=fposmod(at*.9,1.0)
	machine.sheet.position=Vector3(lerpf(.3,1.38,way),lerpf(1.18,.90,way*way),0)

func room(wide:float,deep:float,high:float,wall:String,floor_color:String,skirt:String):
	box(Vector3(wide,.1,deep),Vector3(0,-.05,0),Color(floor_color))
	box(Vector3(wide,high,.12),Vector3(0,high*.5,-deep*.5),Color(wall))
	box(Vector3(.12,high,deep),Vector3(-wide*.5,high*.5,0),Color(wall).darkened(.08))
	box(Vector3(wide,.5,.16),Vector3(0,.25,-deep*.5+.02),Color(skirt))
	box(Vector3(60,.02,60),Vector3(0,-.12,0),NIGHT)

func print_shop():
	room(11,6.4,2.9,"d9c7a2","8a6a4b","6d5138")
	words("PERCETAKAN HASAN",Vector3(-.6,2.35,-3.10),.36,Color("8c3b1f"))
	things.presses=[press(Vector3(-3.4,0,-2.1),"3f6f78"),press(Vector3(-.5,0,-2.1),"4e7a5b")]
	for x in [-5.0,2.0]:
		for k in 3: box(Vector3(.6,.18,.5),Vector3(x,.09+k*.19,-2.6+k*.03),[PAPER,Color("e8d9b5"),Color("dfe7ea")][k])
	# Bapak's table.
	box(Vector3(1.5,.06,.75),Vector3(3.9,.76,-1.75),Color("7a4a28"))
	for x in [3.22,4.58]: box(Vector3(.07,.76,.6),Vector3(x,.38,-1.75),Color("56331b"))
	box(Vector3(.34,.02,.26),Vector3(3.6,.80,-1.7),PAPER)
	drum(.05,.11,Vector3(4.3,.845,-1.65),Color("d9432f"))
	box(Vector3(1.5,1.0,.05),Vector3(3.9,1.75,-3.12),Color("f0d79c"))
	for k in 6: box(Vector3(.36,.4,.02),Vector3(3.4+(k%3)*.5,1.98-(k/3)*.46,-3.08),[PAPER,Color("c4574a"),Color("3f7d8a")][k%3])
	lamp(Vector3(-2,2.7,.2),"ffe6c0",.8,6)
	lamp(Vector3(3.4,2.6,-.4),"ffe6c0",.9,5)
	cast.father=father(Vector3(3.3,0,-.75),-.9)
	cast.child=person(you(),Vector3(-4.2,0,1.3),PI*.5,.66)
	things.folder=folder()

func town_hall():
	room(10,5.6,3.4,"cdd8d6","7d8a8c","4f6a70")
	box(Vector3(3.5,1.75,.06),Vector3(-.9,2.05,-2.70),Color("1f4d46"))
	words("HASIL TENDER BUKU SEKOLAH",Vector3(-.9,2.72,-2.66),.17,GOLD)
	things.rows=[]
	for k in 2:
		var row=box(Vector3(3.2,.46,.03),Vector3(-.9,2.30-k*.56,-2.655),Color("2c6157"))
		things.rows.append(row)
		words(["Percetakan Hasan","CV Cakrawala"][k],Vector3(-1.62,2.30-k*.56,-2.62),.17,PAPER)
		words(["Rp182.000.000","Rp241.000.000"][k],Vector3(.02,2.30-k*.56,-2.62),.17,PAPER)
	things.stamp=words("MENANG",Vector3(-.75,1.42,-2.61),.20,GOLD)
	box(Vector3(.62,1.05,.42),Vector3(1.75,.52,-1.55),Color("7a4a28"))
	box(Vector3(.70,.05,.50),Vector3(1.75,1.07,-1.55),Color("56331b"))
	box(Vector3(.05,2.6,.05),Vector3(3.3,1.3,-2.3),Color("c9a24a"))
	for k in 2: box(Vector3(.62,.36,.03),Vector3(3.62,2.35-k*.36,-2.3),Color("c8322b") if k==0 else PAPER)
	lamp(Vector3(0,3.0,.5),"f3f6ff",.6,7)
	cast.clerk=person("res://assets/staff/Character_05.glb",Vector3(1.75,0,-2.05))
	cast.winner=person(Portrait.model_of("Hendra"),Vector3(3.6,0,.1),-PI*.5)
	cast.loser=father(Vector3(-1.2,0,.75),PI-.35)
	cast.son=person(you(),Vector3(-1.95,0,.85),PI-.25,.66)
	for k in 2: cast["guest%d"%k]=person("res://assets/staff/Character_%s.glb"%["02","30_Female"][k],Vector3(.2+k*.85,0,1.0+k*.12),PI+.2)

func doorway():
	box(Vector3(7,.1,8),Vector3(0,-.05,0),Color("5a463a"))
	box(Vector3(7,3.6,.1),Vector3(0,1.8,-1.5),Color("7f9198"))
	box(Vector3(7,.8,.14),Vector3(0,.4,-1.47),Color("4c5f68"))
	box(Vector3(.9,.62,.04),Vector3(0,1.92,-1.43),Color("c9a24a"))
	box(Vector3(.8,.52,.05),Vector3(0,1.92,-1.425),Color("28475a"))
	lamp(Vector3(0,2.35,.15),"ffd9a0",2.4,3.4)
	# The wall in front stays dark; the door stands ajar.
	for side in [-1,1]: box(Vector3(3,3.6,.16),Vector3(side*2.42,1.8,1.25),Color("16222b"))
	box(Vector3(2,1.0,.16),Vector3(0,2.65,1.25),Color("16222b"))
	for side in [-1,1]: box(Vector3(.07,2.2,.2),Vector3(side*.93,1.1,1.25),Color("33241a"))
	box(Vector3(.85,2.12,.05),Vector3(1.02,1.06,1.66),Color("3b2a1e")).rotation.y=PI*.5
	var from=you() if taker!="" else Portrait.model_of("Hendra")
	var to=taker if taker!="" else Portrait.model_of("Surya")
	cast.giver=person(from,Vector3(-.60,0,0),PI*.5)
	cast.taker=person(to,Vector3(.60,0,0),-PI*.5)
	cast.watcher=person(you(),Vector3(-.60,0,1.95),PI+.25 if taker=="" else PI-.25,.62)
	things.envelope=parcel()

func pavement():
	box(Vector3(26,.1,3.4),Vector3(0,-.05,1.5),Color("b9b3a6"))
	box(Vector3(26,.1,9),Vector3(0,-.17,7.7),Color("4a4f55"))
	box(Vector3(26,.14,.18),Vector3(0,-.04,3.22),Color("d8d3c6"))
	for k in 5: box(Vector3(1.6,.01,.12),Vector3(-7+k*3.6,-.11,6.6),Color("e8e4d8"))
	# Three shop houses of the town, side by side.
	var x=-5.2
	for lot in shophouses():
		var house=MeshInstance3D.new()
		house.mesh=lot.node.mesh
		put(house)
		house.position=Vector3(x+lot.w*.5,.0,0)
		if things.has("front") and not things.has("sign_x"): things.sign_x=house.position.x
		things.front=true
		x+=lot.w+.02
	var middle:float=things.get("sign_x",0.0)
	things.board=put(Node3D.new())
	things.board.position=Vector3(middle,3.12,.22)
	box(Vector3(3.3,.6,.07),Vector3.ZERO,Color("8c3b1f")).reparent(things.board,false)
	words("PERCETAKAN HASAN",Vector3(0,0,.045),.30,PAPER).reparent(things.board,false)
	# The door is open and the shop behind it is dark.
	box(Vector3(1.5,2.3,.06),Vector3(middle,1.2,.10),Color("12181d"))
	# A flatbed lorry waits.
	for part in [[Vector3(3.2,.14,1.6),Vector3(4.3,.62,4.4),"6b4a2f"],[Vector3(1.2,1.5,1.6),Vector3(6.55,1.05,4.4),"2f5f8a"],[Vector3(.05,.6,1.4),Vector3(7.17,1.4,4.4),"9fc4d4"],[Vector3(.7,.5,.05),Vector3(6.65,1.4,5.22),"9fc4d4"],[Vector3(3.2,.35,.05),Vector3(4.3,.86,3.62),"7d5a3a"]]: box(part[0],part[1],Color(part[2]))
	for wheel in [Vector3(3.5,.30,5.15),Vector3(6.4,.30,5.15),Vector3(3.5,.30,3.65),Vector3(6.4,.30,3.65)]: drum(.36,.22,wheel,Color("1b1f23")).rotation.x=PI*.5
	things.loaded=press(Vector3(4.9,.70,4.4),"4e7a5b")
	things.loaded.node.scale=Vector3.ONE*.62
	things.taken=press(Vector3(0,0,0),"3f6f78")
	things.taken.node.scale=Vector3.ONE*.62
	cast.front_man=person("res://assets/staff/Character_12.glb",Vector3.ZERO)
	cast.back_man=person("res://assets/staff/Character_15.glb",Vector3.ZERO)
	cast.silent=father(Vector3(-2.7,-.36,2.55),.25)
	Scooter.sit(cast.silent.model)
	var bones=cast.silent.bones
	for lean in [["mixamorig_Spine",.30],["mixamorig_Spine1",.16],["mixamorig_Neck",.28]]: Scooter.bend(bones,cast.silent.model,bones.find_bone(lean[0]),lean[1])
	box(Vector3(.62,.42,.5),Vector3(-2.72,.21,2.38),Color("c79a5f"))
	cast.mother=person(Portrait.model_of("Ibu"),Vector3(-3.55,0,2.0),.55)
	cast.beside=person(you(),Vector3(-1.95,0,2.45),-.5,.66)
	things.dropped=folder()
	things.dropped.position=Vector3(-2.35,.03,2.98)
	things.dropped.rotation.y=.5

# Ordinary shop houses from the town. Their mesh is shared, not copied.
func shophouses() -> Array:
	var found=game.city.kampung.lots.filter(func(lot): return lot.kind=="ruko" and lot.w>3.3)
	return found.slice(0,3)

func food_stall():
	room(8,3.6,3.2,"d8b98a","7a5236","8a3d22")
	for level in 2:
		box(Vector3(2.6,.05,.34),Vector3(-.2,1.62+level*.52,-1.55),Color("6d4326"))
		for k in 6: drum(.10,.26,Vector3(-1.25+k*.42,1.78+level*.52,-1.55),[Color("d9a441"),Color("c4574a"),Color("5f8f58"),Color("e9dcc0")][(k+level)%4])
	words("WARUNG IBU",Vector3(-2.55,2.05,-1.72),.22,Color("8a3d22"))
	box(Vector3(1.0,1.0,.05),Vector3(1.95,1.9,-1.72),Color("56331b"))
	box(Vector3(.88,.88,.06),Vector3(1.95,1.9,-1.715),Color("f3a765"))
	# Table with a cloth.
	box(Vector3(1.35,.05,.85),Vector3(0,.80,0),Color("c8472f"))
	box(Vector3(1.35,.20,.02),Vector3(0,.70,.425),Color("b43c27"))
	for k in 5: box(Vector3(.12,.012,.86),Vector3(-.54+k*.27,.822,0),Color("f4e6cc"))
	for x in [-.58,.58]: box(Vector3(.06,.78,.06),Vector3(x,.39,-.3),Color("56331b"))
	drum(.045,.13,Vector3(.40,.89,-.28),Color("d8e6e8"))
	lamp(Vector3(-.2,2.6,.9),"ffe2b8",.9,4.6)
	cast.ibu=person(Portrait.model_of("Ibu"),Vector3(.92,0,-.12),-PI*.5+.25)
	cast.grown=person(you(),Vector3(-.95,0,-.05),PI*.5-.2)
	# Rice in brown paper, folded to a point.
	things.rice=put(Node3D.new())
	var wrap=CylinderMesh.new()
	wrap.top_radius=.035
	wrap.bottom_radius=.14
	wrap.height=.13
	wrap.radial_segments=4
	solid_of(wrap,Vector3.ZERO,Color("b98a55")).reparent(things.rice,false)
	box(Vector3(.21,.012,.02),Vector3(0,.0,.0),Color("c8322b")).reparent(things.rice,false)
	things.photo=put(Node3D.new())
	box(Vector3(.27,.33,.02),Vector3.ZERO,Color("6b4423")).reparent(things.photo,false)
	var face=Portrait.new()
	things.photo.add_child(face)
	face.hide()
	face.setup("Pak Hasan",10)
	var picture=Sprite3D.new()
	picture.texture=face.texture
	picture.pixel_size=.23/192.0
	picture.position.z=.012
	things.photo.add_child(picture)

func captions():
	var layer=CanvasLayer.new()
	layer.layer=5
	add_child(layer)
	var size:float=game.settings.text
	veil=ColorRect.new()
	veil.color=NIGHT
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Two dark bars, like a film.
	for top in [true,false]:
		var bar=ColorRect.new()
		bar.color=NIGHT
		bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.add_child(bar)
		bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
		if top: bar.offset_bottom=TOP_BAR*size
		else: bar.offset_top=-LOW_BAR*size
	var column=VBoxContainer.new()
	column.alignment=BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation",2)
	column.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	column.offset_top=-120*size
	column.offset_bottom=-24*size
	column.offset_left=40
	column.offset_right=-40
	speaker=text(column,17*size,GOLD)
	line=text(column,25*size,PAPER)
	hint=text(layer,15*size,Color("c9d6de"))
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top=-28*size
	hint.offset_bottom=-6*size
	tools=HBoxContainer.new()
	tools.alignment=BoxContainer.ALIGNMENT_END
	tools.add_theme_constant_override("separation",8)
	layer.add_child(tools)
	for item in [["Lanjut  [Spasi]",onward],["Lewati cerita  [Esc]",skip]]:
		var b=Button.new()
		b.text=item[0]
		b.flat=true
		b.focus_mode=Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size",roundi(15*size))
		b.add_theme_color_override("font_color",Color("c9d6de"))
		b.pressed.connect(item[1])
		tools.add_child(b)
	tools.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT,Control.PRESET_MODE_MINSIZE,8)
	tools.grow_horizontal=Control.GROW_DIRECTION_BEGIN
	answers=VBoxContainer.new()
	answers.add_theme_constant_override("separation",8)
	answers.custom_minimum_size.x=460*size
	layer.add_child(answers)
	for i in Story.VOWS.size():
		var b=game.button(answers,"%d   %s"%[i+1,Story.VOWS[i][0]],answer.bind(i))
		b.focus_mode=Control.FOCUS_ALL
	answers.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM,Control.PRESET_MODE_MINSIZE)
	answers.grow_vertical=Control.GROW_DIRECTION_BEGIN
	answers.offset_bottom=-134*size
	answers.offset_top=answers.offset_bottom-answers.get_combined_minimum_size().y
	answers.hide()

func text(parent:Node,size:float,color:Color) -> Label:
	var node=Label.new()
	node.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_font_size_override("font_size",roundi(size))
	node.add_theme_color_override("font_color",color)
	node.add_theme_color_override("font_outline_color",NIGHT)
	node.add_theme_constant_override("outline_size",6)
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node

func go(index:int):
	shot=index
	clock=0
	for i in stages.size(): stages[i].visible=i==index
	if index==DOOR: saw_door=true
	# Memories are paler than the present, and the hallway is dark.
	var now=index==STALL
	air.adjustment_enabled=true
	air.adjustment_saturation=1.0 if now or taker!="" else .72
	air.ambient_light_color=Color("fff0dc") if index in [SHOP,STALL] else Color("c6d4e6")
	air.ambient_light_energy={SHOP:.42,HALL:.5,DOOR:.22,STREET:.42,STALL:.42}[index]
	key_light.light_energy={SHOP:.45,HALL:.4,DOOR:.0,STREET:.75,STALL:.35}[index]
	key_light.light_color=Color("ffe0bd") if index!=STREET else Color("dfe6ee")
	air.background_color=Color("aab8c0") if index==STREET else NIGHT
	game.sound.engine("mesin_motor" if index==SHOP else "",0.0)
	show_shot()

# ---- What is on stage at the present moment.
func ramp(from:float,to:float) -> float: return smoothstep(from,to,clock)

func show_shot():
	var view=VIEW[shot]
	var middle:Vector3=view[0]
	var height:float=view[1]
	match shot:
		SHOP: play_shop()
		HALL: play_hall()
		DOOR:
			play_door()
			if not calm: height-=.2*ramp(0,LENGTH[DOOR])
		STREET:
			play_street()
			# Closer to the two who are left behind.
			var near=ramp(5.6,8.2)
			middle=middle.lerp(Vector3(-2.6,.95,2.2),near)
			height=lerpf(height,2.9,near)
		STALL: play_stall()
	var stage=stages[shot]
	camera.position=stage.position+middle+view[2]
	camera.look_at(stage.to_global(middle))
	# The bars cover more below than above.
	var window=get_viewport().get_visible_rect().size.y
	camera.size=height*window/(window-(TOP_BAR+LOW_BAR)*game.settings.text)
	camera.position-=camera.basis.y*camera.size*(LOW_BAR-TOP_BAR)*.5*game.settings.text/window
	var longest=GIVEN if shot==SHOP else LENGTH.get(shot,1e9)
	var left=longest-(given if shot==SHOP and given>=0 else (0.0 if shot==SHOP else clock))
	veil.modulate.a=0.0 if calm else maxf(1-ramp(.0,.6),1-smoothstep(0,.5,left))
	say(shot)

func say(index:int):
	var script=HANDED if index==SHOP and given>=0 else (AGAIN if taker!="" else LINES[index])
	var at=given if index==SHOP and given>=0 else clock
	var spoken=["",""]
	for row in script:
		if at>=row[0]: spoken=[row[1],row[2]]
	speaker.text=spoken[0]
	speaker.visible=spoken[0]!=""
	line.text=spoken[1]
	hint.text="W A S D atau tombol panah: bawa map ke Bapak" if index==SHOP and given<0 and clock>4.0 else ""
	answers.visible=index==STALL and clock>=ASK and not over
	tools.get_child(0).visible=not (index==STALL and clock>=ASK)

func play_shop():
	for machine in things.presses: run_press(machine,clock)
	stride(cast.child,paces)
	stride(cast.father,0)
	var child:Node3D=cast.child.model
	var ahead=child.basis.orthonormalized().z
	var mine=child.position+ahead*.30+Vector3(0,.72,0)
	var man:Node3D=cast.father.model
	if given<0:
		things.folder.position=mine
		things.folder.rotation.y=child.rotation.y
		for side in ["Left","Right"]: hold(cast.child,side,mine+child.basis.orthonormalized().x*(.12 if side=="Left" else -.12)+ahead*-.06)
		return
	var across=smoothstep(.2,1.2,given)
	var front=man.basis.z
	var his=man.position+front*.34+Vector3(0,1.08,0)
	things.folder.position=mine.lerp(his,across)
	things.folder.rotation.y=lerp_angle(child.rotation.y,man.rotation.y,across)
	for side in ["Left","Right"]:
		var out=man.basis.x*(.14 if side=="Left" else -.14)
		hold(cast.father,side,things.folder.position+out-front*.06)
		if across<.6: hold(cast.child,side,things.folder.position-ahead*.10+child.basis.orthonormalized().x*(.12 if side=="Left" else -.12))

func play_hall():
	for key in ["clerk","loser","son","guest0","guest1"]: stride(cast[key],0)
	var won=ramp(4.4,4.8)
	things.stamp.modulate.a=won
	things.stamp.outline_modulate.a=won
	things.rows[1].material_override.albedo_color=Color("2c6157").lerp(Color("a8741a"),won)
	# The winner was already on his way.
	var way=ramp(4.6,7.4)
	var man:Node3D=cast.winner.model
	man.position=Vector3(3.6,0,.1).lerp(Vector3(2.45,0,-1.35),way)
	stride(cast.winner,way*2.0 if way<1 else 0.0)
	man.rotation.y=lerp_angle(-2.45,-2.2,way)
	hold(cast.clerk,"Right",Vector3(1.60,1.16,-1.62))
	var shake=ramp(7.2,7.8)
	var grip=Vector3(2.16,1.12+.02*sin(clock*9)*shake,-1.62)
	hold(cast.clerk,"Left",Vector3(1.95,1.12,-1.62).lerp(grip,shake))
	if shake>0: hold(cast.winner,"Right",man.position+Vector3(-.1,.9,-.1).lerp(grip-man.position,shake))
	# Bapak looks down, and the child looks up at him.
	nod(cast.loser,.38*ramp(5.2,6.8))
	cast.son.model.rotation.y=PI-.25+1.2*ramp(6.0,7.2)

func play_door():
	for key in ["giver","taker","watcher"]: stride(cast[key],0)
	var over_by=ramp(PASS,PASS+1.4)
	var parcel_at=Vector3(lerpf(-.17,.15,over_by),1.13+.02*sin(over_by*PI),.14)
	# Then it disappears inside a jacket.
	var away_by=ramp(PASS+2.0,PASS+3.0)
	parcel_at=parcel_at.lerp(Vector3(.50,1.16,.13),away_by)
	var envelope:Node3D=things.envelope
	envelope.position=parcel_at
	envelope.rotation.z=lerpf(.12,-.10,over_by)
	envelope.scale=Vector3.ONE*.8*(1-.95*ramp(PASS+2.6,PASS+3.0))
	envelope.visible=clock<PASS+3.0
	var let_go=ramp(PASS+1.1,PASS+1.9)
	hold(cast.giver,"Right",(parcel_at+Vector3(-.17,0,0)).lerp(Vector3(-.46,.86,.24),let_go))
	hold(cast.taker,"Left",Vector3(.48,.86,.24).lerp(parcel_at+Vector3(.17*(1-away_by),0,0),ramp(PASS-.5,PASS+.7)))

func play_street():
	var way=ramp(.4,6.0)
	var door:float=things.get("sign_x",0.0)
	var at=Vector3(door,.55,.95).lerp(Vector3(2.2,.55,3.75),way)
	things.taken.node.position=at
	var step=way*5.0 if way>0 and way<1 else 0.0
	var ahead=(Vector3(2.2,0,3.75)-Vector3(door,0,.95)).normalized()
	things.taken.node.rotation.y=atan2(-ahead.z,ahead.x)
	for k in 2:
		var man=cast[["front_man","back_man"][k]]
		var side=1 if k==0 else -1
		man.model.position=Vector3(at.x,0,at.z)+ahead*side*.98
		# One walks backwards.
		man.model.rotation.y=atan2(-ahead.x*side,-ahead.z*side)
		stride(man,step*(-1 if k==0 else 1))
		for hand in [-1,1]: hold(man,"Left" if hand*side>0 else "Right",at+ahead*side*.66+Vector3(ahead.z,0,-ahead.x)*hand*-.22+Vector3(0,.12,0))
	# The sign tilts on one screw, then falls.
	var tilt=ramp(2.6,3.2)
	var fall=clampf((clock-4.0)/.75,0,1)
	things.board.rotation.z=-.30*tilt+.30*fall
	things.board.position=Vector3(door,lerpf(3.12-.12*tilt,.34,fall*fall),.24+.28*fall)
	things.board.rotation.x=-.22*fall
	for key in ["mother","beside"]: stride(cast[key],0)
	hold(cast.silent,"Left",Vector3(-2.44,.62,2.92))
	hold(cast.silent,"Right",Vector3(-2.80,.62,2.98))
	hold(cast.mother,"Left",Vector3(-2.98,1.08,2.38))

func play_stall():
	for key in ["ibu","grown"]: stride(cast[key],0)
	var rice=ramp(1.6,2.8)
	var photo=ramp(4.6,6.0)
	things.rice.position=Vector3(.48,1.14,.10).lerp(Vector3(-.28,.89,.12),rice)
	things.photo.position=Vector3(.52,1.12,.16).lerp(Vector3(.12,.99,-.05),photo)
	things.photo.rotation=Vector3(-.12*photo,lerpf(-.5,.0,photo),0)
	things.photo.visible=clock>3.4
	hold(cast.ibu,"Right",Vector3(.70,.95,.22).lerp(things.rice.position+Vector3(.16,.02,0),1-ramp(2.9,3.6)))
	hold(cast.ibu,"Left",(things.photo.position+Vector3(.17,-.05,.0)).lerp(Vector3(.62,.86,-.16),ramp(6.2,7.0)) if clock>3.4 else Vector3(.74,.95,-.25))
	nod(cast.grown,.30*photo*(1-ramp(8.2,ASK)))

# ---- Time, input and the way out.
func _process(dt):
	if test_mode or over: return
	if game.away: return
	advance(minf(dt,.05))

func hear(id:String,at:float,effect:String,volume:float,pitch=1.0):
	if clock<at or heard.has(id): return
	heard[id]=true
	game.sound.play(effect,volume,pitch)

func advance(dt:float,push=null):
	clock+=dt
	match shot:
		SHOP:
			walk_child(dt,push if push!=null else steer())
			if given>=GIVEN: return go(HALL)
		HALL: hear("menang",4.6,"awas",-7)
		DOOR: hear("amplop",PASS+.3,"kertas",-1,.85)
		STREET: hear("papan",4.7,"pintu",0,.6)
		STALL:
			hear("foto",5.9,"klik",-6,.7)
			# A key pressed to hurry the story along may not answer by accident.
			if clock>=ASK+1.0 and not chosen:
				chosen=true
				answers.get_child(0).grab_focus()
	if LENGTH.has(shot) and clock>=LENGTH[shot]:
		if taker!="": return done(-1)
		return go(shot+1)
	show_shot()

# The keys as a direction on the floor of the shop, seen from the camera.
func steer() -> Vector3:
	var axis=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	axis+=Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
	var way=camera.basis.x*axis.x+camera.basis.z*axis.y
	way.y=0
	return way.normalized()

func walk_child(dt:float,way:Vector3):
	if given>=0:
		given+=dt
		return
	var child:Node3D=cast.child.model
	var goal:Vector3=cast.father.model.position+cast.father.model.basis.z*.72
	idle=0.0 if way!=Vector3.ZERO else idle+dt
	# Whoever only watches still sees the folder arrive.
	if idle>IDLE: way=(goal-child.position).normalized()
	if way!=Vector3.ZERO:
		child.position+=way*2.3*dt
		child.position.x=clampf(child.position.x,-5.0,4.9)
		child.position.z=clampf(child.position.z,-1.15,2.7)
		child.rotation.y=lerp_angle(child.rotation.y,atan2(way.x,way.z),minf(1,dt*12))
		paces+=dt*2.1
		game.sound.walked(2.3*dt)
	else: paces=0.0
	var man:Vector3=cast.father.model.position
	if child.position.distance_to(man)<.95:
		child.position=man+(child.position-man).normalized()*.80
		child.rotation.y=atan2(man.x-child.position.x,man.z-child.position.z)
		cast.father.model.rotation.y=child.rotation.y+PI
		paces=0.0
		given=0.0
		game.sound.play("kertas",-3)

func onward():
	if over: return
	if taker!="": return done(-1)
	if shot<STALL: go(shot+1)
	elif clock<ASK:
		clock=ASK-.01
		show_shot()

# The first time straight to Ibu's question, the second time without an answer.
func skip():
	if over: return
	if taker!="": return done(-1)
	if shot==STALL and clock>=ASK-.02: return done(-1)
	go(STALL)
	clock=ASK-.01
	show_shot()

func answer(index:int):
	if over: return
	game.sound.play("klik")
	done(index)

func done(index:int):
	over=true
	game.sound.engine("")
	finished.emit(index)

func _unhandled_input(event):
	if over or not event.is_pressed() or event.is_echo(): return
	var fn:Callable
	if event is InputEventKey:
		if event.keycode==KEY_ESCAPE: fn=skip
		elif event.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]: fn=onward
		elif event.keycode==KEY_F11: fn=game.toggle_screen
		elif answers.visible and event.keycode>=KEY_1 and event.keycode<=KEY_3: fn=answer.bind(event.keycode-KEY_1)
	elif event is InputEventJoypadButton:
		if event.button_index==JOY_BUTTON_START: fn=skip
		elif event.button_index==JOY_BUTTON_A: fn=onward
	if not fn.is_valid(): return
	# The stage may be gone afterwards, and the town may not see the same key.
	get_viewport().set_input_as_handled()
	fn.call()
