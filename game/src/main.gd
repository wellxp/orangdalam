extends Node3D

const Career=preload("res://src/career.gd")
const Story=preload("res://src/story.gd")
const LOCALS=["Female_04","03","Female_09","10","17_Police","10","Female_04","03","Female_09"]
const Office=preload("res://src/office.gd")
const Store=preload("res://src/store.gd")
const Residence=preload("res://src/residence.gd")
var office:Office
var schedule=preload("res://src/schedule.gd").new()
var fraction=0.0
var indoor_zoom=12.4
const Catalog=preload("res://src/catalog.gd")
const City=preload("res://src/city.gd")
const SPOTS=City.STOPS
const TITLES=City.NAMES
var city=City.new()
var atlas=preload("res://src/atlas.gd").new()
const INK=Color("122c3c")
const PAPER=Color("fff4d9")
const GOLD=Color("ffc449")
const OFFSET=Vector3(2,26,19)
var street=preload("res://src/street_life.gd").new()
var test_mode=false
# Story pages open between activities. Dismissing an open decision with X or
# Esc postpones it until the next day; it stays available under Cerita.
var telling=true
var postponed=false
const SPEEDS=[1,2,4]
var speed_index=0
var voice
var web=preload("res://src/web.gd").new()
var turn=0.0
var veil=preload("res://src/veil.gd").new()
var pace:Button
const Icon=preload("res://src/hud_icon.gd")
var readings={}
var stain:PanelContainer
var tiles={}
var keycap
var hint_text
var game=Career.new()
var settings=preload("res://src/settings.gd").new()
var records=preload("res://src/records.gd").new()
# Tests skip the page between two days unless they ask for it.
var reporting=true
var evening={}
var asking={}
var dusk=preload("res://src/dusk.gd").new()
var host=preload("res://src/host.gd").new()
# Story scenes on their own stage, while one is running. Tests ask for them.
var staging=true
var scene:Node3D
# The title screen, while it is open.
var front:Control
var room:CenterContainer
var homestead=preload("res://src/homestead.gd").new()
var drive=preload("res://src/drive.gd").new()
const Errand=Career.Errand
var trail=preload("res://src/trail.gd").new()
var porch:Label3D
var doors={}
# Buildings the business can buy or lease.
const Lots=preload("res://src/lots.gd")
var plots=[]
# The window is hidden or another program is in front.
var away=false
var honked=0
var scroll:ScrollContainer
const LOOKS=["01","03","10","Female_04","Female_09"]
var d
var layer
var bar
var task
var hint
var address
var last_address=Vector2.INF
var overlay
var list
var info
var scars:Node3D
# Messages leave by themselves. The diary in the bank keeps the latest ones.
const NOTE_WIDE=380.0
const COACH_TIME=14.0
var noted=""
var note_left=0.0
var coach_line=""
var coach_left=0.0
var coach_box
var coach_text
var walked=0.0
var marker
var step=0.0
@onready var walk: AnimationPlayer = $Player/Model.find_child("AnimationPlayer",true,false)
var zoom=12.5
# The widest view shows most of the city. Z goes there and back.
const NEAR=7.0
const FAR=140.0
const CITY_VIEW=105.0
var street_zoom=12.5
var quote
var sound=preload("res://src/sound.gd").new()
var heard={}
@onready var player=$Player
@onready var camera=$Camera

func _ready():
	settings.keep=not test_mode
	records.keep=not test_mode
	if test_mode:
		# Without a screen the window is square; tests measure the design size.
		if DisplayServer.get_name()=="headless": get_window().size=Vector2i(1280,720)
		telling=false
		reporting=false
		staging=false
	else:
		game.load_game()
		settings.load_file()
		records.load_file()
	d=game.d
	player.position=d.pos
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("b8dbef")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dceaff")
	env.ambient_light_energy=0.46
	var world=WorldEnvironment.new()
	world.environment=env
	add_child(world)
	camera.size=zoom
	camera.position=player.position+OFFSET
	camera.look_at(player.position)
	add_child(preload("res://src/district.gd").new())
	add_child(city)
	obstacle(Vector3(37,-0.45,20),Vector3(310,1,260))
	for i in range(5):
		var p=SPOTS[i]
		obstacle(Vector3(p.x,2,p.z-5.1),Vector3(8.55,5,6.2))
		for side in [-1,1]:
			obstacle(Vector3(p.x+side*3.5,0.7,p.z-1.55),Vector3(0.8,1.4,0.8))
		if i==0 or i==2:
			for sign_x in [-1,1]:
				obstacle(Vector3(p.x+sign_x*2.25,.82,-1.45),Vector3(2.55,1.5,.82))
	for side in [-1,1]:
		obstacle(Vector3(side*1.32,.4,8.55),Vector3(1.33,.8,5.99))
	for x in [-17,-5,5,17]:
		for z in [-.42,13.5]:
			obstacle(Vector3(x,1,z),Vector3(.22,2,.22))
	for x in [-5.5,5.5,-16.7,16.7]:
		obstacle(Vector3(x,1,-4),Vector3(1.1,2,6))
	for p in [Vector3(-2.36,.65,-.71),Vector3(13.1,.65,-.45),Vector3(-10.5,.65,12.65)]:
		obstacle(p,Vector3(1.9,1,.65))
	for x in [-17,-14,14,17]:
		for z in [7,10]: obstacle(Vector3(x,1,z),Vector3(.68,2,.68))
	# A legacy save may be inside a newly parked vehicle.
	var probe=player.transform
	probe.origin.y=.15
	if player.test_move(probe,Vector3.ZERO,null,.001,true):
		player.position=landing(1)
		camera.position=player.position+OFFSET
	for node in $Town.find_children("* exterior","MeshInstance3D",true,false)+city.hiders: veil.add(node,find_child("Prop_ACUnit",true,false) if node.name=="PT ARUNIKA exterior" else city.caps.get(node))
	add_child(street)
	street.populate(player,LOCALS)
	add_child(dusk)
	dusk.setup($Sun,env,city)
	dusk.fit_beams(street.cars)
	add_child(host)
	add_child(schedule)
	schedule.prepare(self)
	player.collision_mask=3
	add_child(homestead)
	drive.world=self
	add_child(drive)
	settle_in()
	find_doors()
	find_market()
	trail.world=self
	add_child(trail)
	porch=city.name_board("Rumah","a33226",Vector3.ZERO)
	porch.pixel_size=.009
	scars=Node3D.new()
	add_child(scars)
	marker=Label3D.new()
	marker.text="!"
	marker.font_size=96
	marker.outline_size=24
	marker.modulate=GOLD
	marker.outline_modulate=INK
	marker.pixel_size=.012
	marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	marker.no_depth_test=true
	add_child(marker)
	add_child(sound)
	if not test_mode: get_tree().auto_accept_quit=false
	settings.apply()
	sound.mood(false,d.hour)
	make_ui()
	if test_mode: begin()
	else: title()

# Leave the title screen for the career that is loaded.
func begin():
	drop_front()
	if enterable(d.get("office",-1)) and d.end=="": enter_office(d.office)
	update_ui()
	if d.end!="": ending()
	else: tell()

func title():
	drop_front()
	front=preload("res://src/front.gd").new()
	$HUD.add_child(front)
	$HUD.move_child(front,0)
	front.setup(self)
	player.hide()
	hide_status()
	overlay.hide()

func drop_front():
	if not front: return
	$HUD.remove_child(front)
	front.queue_free()
	front=null
	player.show()
	rebuild_ui()
	update_camera(1.0)

# Only pages may cover the title screen.
func hide_status():
	for child in layer.get_children():
		if not child in [overlay,atlas,web]: child.hide()
	marker.hide()
	porch.hide()

func new_career():
	if d.name=="": return begin()
	page("Mulai karier baru?","Progres %s, hari %d, akan diganti. Simpan dulu ke slot kalau masih ingin melanjutkannya nanti."%[d.name,d.day])
	option("Batal",close,true)
	option("Simpan ke slot dulu",slots_page.bind(true))
	option("Ya, mulai baru",restart)

const CREDITS="Musik, efek suara, dan bangunan kampung dibuat khusus untuk game ini.\nModel kantor: valsekamerplant (CC0).\nBangunan kota dan mobil: Quaternius (CC0).\nTokoh, pohon, dan tanaman: Elbolilloduro.\nSebagian tekstur tanaman dibuat dengan gambar dari Textures.com."

func credits():
	page("Kredit","Semua tokoh, lembaga, dan perusahaan di game ini rekaan.\n\n"+CREDITS)
	label(list,"Dibuat dengan Godot Engine. Hak cipta 2014 sampai sekarang milik kontributor Godot Engine, 2007–2014 Juan Linietsky dan Ariel Manzur.",14).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	option("Lisensi Godot dan komponennya",licences,false,"buku")
	option("Kembali",menu,true)

func licences():
	page("Lisensi","Teks asli berbahasa Inggris.")
	var parts=[Engine.get_license_text()]
	for part in Engine.get_copyright_info():
		var owners=[]
		for piece in part.parts: owners.append("© "+", ".join(piece.copyright)+"  ("+piece.license+")")
		parts.append(part.name+"\n"+"\n".join(owners))
	var texts=Engine.get_license_info()
	for key in texts: parts.append(key+"\n"+texts[key])
	option("Kembali",credits,true)
	for text in parts: label(list,text,12).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

# Show the character, home and car that belong to the current career.
func settle_in():
	if drive.active: drive.drop()
	dress(d.look)
	homestead.refresh(game.home_level(),Career.VEHICLES[game.ride()].model,game.ride())
	homestead.nameplate(game.office_level(),d.name)
	city.kampung.name_lots(lot_names())
	city.rename_row(d.retail.own.keys().map(func(line): return Career.Retail.LINES[line].name))

func lot_names() -> Dictionary:
	var names={}
	for id in d.lots: names[id]=Lots.title(d.lots[id])
	return names

func dress(key:String):
	if not key in LOOKS: key=LOOKS[0]
	var old=$Player/Model
	if old.get_meta("key","")!=key:
		var facing=old.rotation
		player.remove_child(old)
		old.free()
		var model=(load("res://assets/district/Character_%s.glb"%key) as PackedScene).instantiate()
		model.name="Model"
		model.rotation=facing
		model.set_meta("key",key)
		player.add_child(model)
		var highlight=ShaderMaterial.new()
		highlight.shader=preload("res://src/occluded.gdshader")
		for surface in model.find_children("*","MeshInstance3D",true,false): surface.material_overlay=highlight
		walk=model.find_child("AnimationPlayer",true,false)
		walk.get_animation("Armature").loop_mode=Animation.LOOP_LINEAR
		walk.play("Armature")
		walk.advance(0)
		walk.pause()
		voice=preload("res://src/talk.gd").attach(model,model)
	for i in LOCALS.size(): street.dress(i,LOOKS[0] if LOCALS[i]==key else LOCALS[i])

func obstacle(pos,size):
	var body=StaticBody3D.new()
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=size
	body.add_child(col)
	add_child(body)
	body.position=pos
	return body

# While a page is open, the player and the nearest speaker take turns.
func _process(dt):
	age_notes(dt)
	var partner=null
	for other in get_tree().get_nodes_in_group("talk"):
		if other==voice: continue
		other.hush=false
		if not overlay.visible or atlas.visible or web.visible or not other.speaking(): continue
		if partner==null or gap(other)<gap(partner): partner=other
	voice.goal=0.0
	if partner==null or gap(partner)>3.2:
		turn=0
		return
	turn+=dt
	var mine=fmod(turn,5.0)>3.2
	voice.goal=1.0 if mine else 0.0
	partner.hush=mine
	if walk.is_playing(): walk.pause()
	var to=partner.body.global_position-player.global_position
	$Player/Model.rotation.y=lerp_angle($Player/Model.rotation.y,atan2(to.x,to.z),1-exp(-dt*8))

func gap(other) -> float: return other.body.global_position.distance_to(player.global_position)

func _physics_process(dt):
	if front: return show_off(dt)
	if scene: return
	light_up()
	host.greet(player.position,overlay.visible,dt)
	if overlay.visible: return
	# Nobody is watching: time stands still.
	if not test_mode and (away or not DisplayServer.window_can_draw()): return
	if d.hour>=23 and d.end=="": return retire()
	for i in SPEEDS[speed_index]:
		tick(dt)
		if overlay.visible: return
		if i>0 and not office: street.advance(dt,schedule.crossings,schedule.anticipated+drive.corners())
	var axis=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	axis+=Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
	var dir=(camera.basis.x*axis.x+camera.basis.z*axis.y)
	dir.y=0
	dir=dir.normalized()
	if drive.active:
		if walk.is_playing(): walk.pause()
		drive.advance(dt,dir)
		complain()
		street.advance(dt,schedule.crossings,schedule.anticipated+drive.corners())
		update_camera(dt)
		camera.size=lerpf(camera.size,zoom+3.5,1-exp(-dt*3))
		refresh_exterior_hud()
		return
	if dir!=Vector3.ZERO and coaching() and not d.coach.seen.has("jalan"):
		walked+=dt
		if walked>1.5:
			d.coach.seen.jalan=true
			refresh_coach()
	var speed=7.3 if Input.is_key_pressed(KEY_SHIFT) else 4.2
	player.velocity=dir*speed+Vector3.DOWN*2
	player.move_and_slide()
	if not office:
		player.position.x=clampf(player.position.x,City.LIMIT.position.x,City.LIMIT.end.x)
		player.position.z=clampf(player.position.z,City.LIMIT.position.y,City.LIMIT.end.y)
	if dir.length()>0:
		$Player/Model.rotation.y=lerp_angle($Player/Model.rotation.y,atan2(dir.x,dir.z),min(1,dt*16))
	complain()
	step+=dt*speed*2.4
	var moving=player.get_real_velocity().slide(Vector3.UP).length()
	if moving>.2:
		if not walk.is_playing(): walk.play()
		walk.speed_scale=clampf(moving*.38,.7,2.6)
		sound.walked(moving*dt)
	elif walk.is_playing():
		walk.seek(.5,true)
		walk.pause()
	if office:
		guide(office.approach(player.position,dt))
		update_camera(dt)
		return
	street.advance(dt,schedule.crossings,schedule.anticipated)
	update_camera(dt)
	camera.size=lerpf(camera.size,zoom,1-exp(-dt*8))
	refresh_exterior_hud()
	marker.position.y=3.85+.14*sin(step*.4)

func light_up(): dusk.update(minutes()+fraction,office!=null,player.position,drive)

# The town behind the title screen lives, but the career does not move.
func show_off(dt):
	if away and not test_mode: return
	street.advance(dt,schedule.crossings,schedule.anticipated)
	var at=front.look(dt)
	dusk.update(front.MINUTE,false,at)
	camera.size=17
	# The street stays right of the menu.
	camera.position=at+OFFSET-camera.basis.x*5.0
	camera.look_at(camera.position-OFFSET)

# Who opens the door for the envelope, and when.
func answer_door():
	var home_now=Errand.active(game) and not office and not drive.active and player.position.distance_to(spot(Errand.STOP))<7
	if home_now:
		var hours=absence(d.errand.who)
		home_now=minutes()<hours[0] or minutes()>=hours[1]
	if home_now:
		if host.open(d.errand.who,host_name(d.errand),spot(Errand.STOP)): sound.play("pintu",-4)
	elif host.shut() and not office: sound.play("pintu",-4)
	if host.witness and (office or player.position.distance_to(host.witness.position)>14): host.leave()

func host_name(e:Dictionary) -> String: return Career.Election.name_of(d.election.mayor) if e.who=="wali" and d.election.mayor!="" else e.label.left(1).to_upper()+e.label.substr(1)

# A driver who has waited long enough for the player sounds the horn.
func complain():
	if street.traffic.honks==honked: return
	honked=street.traffic.honks
	sound.play("klakson",-3,randf_range(.92,1.08))

func refresh_exterior_hud():
	answer_door()
	var near=nearest()
	var lot=lot_near() if near<0 else {}
	if drive.active: guide("F   •   Turun"+("        E  "+title_of(near) if near>=0 else ""))
	elif near<0 and drive.near(): guide("F   •   Naik "+drive.label())
	elif not lot.is_empty(): guide("E   •   "+(Lots.title(d.lots[lot.id]) if d.lots.has(lot.id) else "%s dijual atau disewakan   •   Rp%s"%[lot.kind.capitalize(),Career.Portal.short(lot.price)]))
	elif near<0 and Errand.active(game): guide("Ikuti titik kuning   •   %s   •   %d m"%[Errand.home_name(d.errand),ceili(player.position.distance_to(spot(Errand.STOP))/5.0)*5])
	else: guide("E   •   "+title_of(near)+("        F  Naik "+drive.label() if drive.near() else "") if near>=0 else ("WASD  Jalan     Shift  Lari     Tab  Ponsel" if d.day==1 else ""))
	if Errand.active(game): trail.follow(player.position,spot(Errand.STOP))
	var loc=Vector2(player.position.x,player.position.z)
	if loc.distance_squared_to(last_address)>.4:
		last_address=loc
		var quarter=City.zone(loc)
		address.text=(quarter+"  •  " if quarter!="" else "")+city.street_name(loc)

func update_camera(dt):
	if office:
		var local_pos=player.position-Office.ORIGIN
		var weight=clampf((12.4-indoor_zoom)/5.4,0,1)
		var focus_in=Office.ORIGIN+Vector3(local_pos.x*weight*.85,.62,local_pos.z*weight*.8)
		var offset_in=Vector3(0,16,15)
		camera.position=camera.position.lerp(focus_in+offset_in,1-exp(-dt*12))
		camera.look_at(camera.position-offset_in)
		camera.size=lerpf(camera.size,indoor_zoom,1-exp(-dt*10))
		return
	var p=player.position
	if dt>=1.0: camera.size=zoom
	var focus=camera.position+camera.basis.z*(-camera.position.y/camera.basis.z.y)
	var target=centre_view(Vector3(p.x,0,p.z))
	focus=target if settings.calm or dt>=1.0 else focus.lerp(target,1-exp(-dt*10))
	# From farther away the lens stays above the roofs at the edge of the view.
	var away_by=maxf(1.0,camera.size/22.0)
	camera.position=focus+OFFSET*away_by
	camera.look_at(focus)
	# One shadow map is enough from far away, and costs a quarter.
	$Sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if camera.size<=30 else DirectionalLight3D.SHADOW_ORTHOGONAL
	$Sun.directional_shadow_max_distance=48.0 if camera.size<=22 else OFFSET.length()*away_by+16+camera.size*.4
	var bigger=clampf(camera.size/17.0,1.0,4.5)
	if not is_equal_approx(bigger,marker.scale.x): marker.scale=Vector3.ONE*bigger
	city.grow_signs(camera.size)
	veil.update(p,OFFSET,dt,settings.calm or dt>=1.0)

# Zoomed out, the view slides over the city instead of past its edge.
func centre_view(p:Vector3) -> Vector3:
	if camera.size<=24: return p
	var window=get_viewport().get_visible_rect().size
	var half=Vector2(camera.size*window.x/maxf(1,window.y),camera.size/.81)*.5
	var land=City.LIMIT.grow(12)
	var inside=land.grow_individual(-minf(half.x,land.size.x*.5),-minf(half.y,land.size.y*.5),-minf(half.x,land.size.x*.5),-minf(half.y,land.size.y*.5))
	var held=Vector3(clampf(p.x,inside.position.x,inside.end.x),0,clampf(p.z,inside.position.y,inside.end.y))
	return p.lerp(held,clampf((camera.size-24)/16.0,0,1))

func zoom_by(factor:float):
	if office: indoor_zoom=clampf(indoor_zoom*factor,7,13)
	else: zoom=clampf(zoom*factor,NEAR,FAR)

func toggle_city():
	if office: return
	if zoom>=40: zoom=street_zoom
	else:
		street_zoom=zoom
		zoom=CITY_VIEW

# The closest building for sale, or of the player, within reach of its door.
func lot_near() -> Dictionary:
	if office: return {}
	var best={}
	var gap=1.75
	for lot in plots:
		var away_from=Vector2(lot.at.x-player.position.x,lot.at.z-player.position.z).length()
		if away_from<gap:
			gap=away_from
			best=lot
	return best

func nearest():
	if office: return -1
	if Errand.active(game) and player.position.distance_to(spot(Errand.STOP))<2.8: return Errand.STOP
	if game.office_level()>0 and player.position.distance_to(spot(Store.OWN))<2.65: return Store.OWN
	for i in range(5,SPOTS.size()):
		if player.position.distance_to(SPOTS[i])<2.65: return i
	for i in range(5):
		if player.position.distance_to(SPOTS[i])<2.55 or player.position.distance_to(street.people[i].body.position)<1.45: return i
	return -1

func _unhandled_input(event):
	if scene: return
	if event is InputEventMouseButton and event.pressed and not overlay.visible:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP: zoom_by(1/1.1)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom_by(1.1)
	# Two fingers on a trackpad: pinch, or slide up and down.
	if not overlay.visible and not front:
		if event is InputEventMagnifyGesture: zoom_by(1/maxf(.2,event.factor))
		if event is InputEventPanGesture: zoom_by(1+clampf(event.delta.y*.04,-.3,.3))
	if event is InputEventKey and event.pressed and not overlay.visible and not front:
		if event.keycode in [KEY_EQUAL,KEY_PLUS,KEY_KP_ADD]: zoom_by(1/1.15)
		if event.keycode in [KEY_MINUS,KEY_KP_SUBTRACT]: zoom_by(1.15)
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode==KEY_F11: return toggle_screen()
	if front:
		if event.keycode==KEY_ESCAPE and overlay.visible: close()
		return
	if event.keycode==KEY_G:
		if atlas.visible: close()
		elif not overlay.visible: open_map()
		return
	if event.keycode==KEY_ESCAPE:
		if overlay.visible: close()
		else: menu()
	elif not overlay.visible:
		if event.keycode==KEY_J: timetable()
		elif event.keycode==KEY_F: mount()
		elif event.keycode==KEY_T: change_pace()
		elif event.keycode==KEY_Z: toggle_city()
		elif event.keycode==KEY_E:
			if office:
				office.approach(player.position,0)
				if office.target==2: exit_office()
				elif office.target>=0: converse(office.target)
			elif nearest()>=0:
				var place=nearest()
				if drive.leave(): visit(place)
				else: show_note("Belum ada ruang untuk turun.")
			elif not lot_near().is_empty():
				var lot=lot_near()
				if drive.leave(): lot_page(lot)
				else: show_note("Belum ada ruang untuk turun.")
		if event.keycode==KEY_TAB or event.keycode==KEY_P: phone()
		if event.keycode==KEY_M: menu()

# Closing the window: stop the sound first, then leave.
func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT: away=true
	if what==NOTIFICATION_APPLICATION_FOCUS_IN: away=false
	if what!=NOTIFICATION_WM_CLOSE_REQUEST or test_mode: return
	sound.release()
	await get_tree().create_timer(.15).timeout
	get_tree().quit()

# Sounds follow what happened to the career, wherever it was caused.
func listen():
	var now={"rows":d.ledger.rows.size(),"day":d.day,"stage":d.project.get("stage",""),"bids":d.ledger.projects,"case":d.case.get("stage",""),"end":d.end,"game":game}
	var before=heard
	heard=now
	if before.is_empty() or not is_same(before.game,game): return
	var money=0
	for row in d.ledger.rows.slice(before.rows):
		if row[Career.TO] in [Career.PERSONAL,Career.BUSINESS]: money+=row[Career.AMOUNT]
		if row[Career.FROM] in [Career.PERSONAL,Career.BUSINESS]: money-=row[Career.AMOUNT]
	if now.end!="" and before.end=="": sound.play("menang" if now.end in ["Miliarder Arunika","Triliuner Arunika"] else "awas")
	elif now.case=="exam" and before.case!="exam": sound.play("awas")
	elif now.bids==before.bids and now.stage!=before.stage and now.stage in ["sign","lost"]: sound.play("menang" if now.stage=="sign" else "kalah")
	elif money>0: sound.play("masuk")
	elif money<0: sound.play("keluar")
	elif now.day!=before.day: sound.play("pagi")

func style(color):
	var st=StyleBoxFlat.new()
	st.bg_color=color
	st.set_corner_radius_all(12)
	st.content_margin_left=18
	st.content_margin_right=18
	st.content_margin_top=11
	st.content_margin_bottom=11
	st.shadow_size=3
	st.shadow_color=Color(0,0,0,.22)
	return st

func label(parent,t,n=18,color=INK):
	var l=Label.new()
	l.text=t
	l.add_theme_color_override("font_color",color)
	l.add_theme_font_size_override("font_size",roundi(n*settings.text))
	parent.add_child(l)
	return l

func button(parent,t,fn,primary=false):
	var b=Button.new()
	b.text=t
	b.add_theme_stylebox_override("normal",style(GOLD if primary else PAPER))
	b.add_theme_stylebox_override("hover",style(Color("ffde83")))
	b.add_theme_stylebox_override("pressed",style(Color("efa533")))
	for k in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: b.add_theme_color_override(k,INK)
	b.add_theme_font_size_override("font_size",roundi(17*settings.text))
	b.focus_mode=Control.FOCUS_NONE
	if settings.text>1 and parent==list: b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(func(): sound.play("klik");fn.call())
	parent.add_child(b)
	return b

# Building blocks of the pages: cards with a number, rows with an icon.
func grid(columns:int) -> GridContainer:
	var box=GridContainer.new()
	box.columns=columns
	for gap in ["h_separation","v_separation"]: box.add_theme_constant_override(gap,8)
	list.add_child(box)
	box.child_entered_tree.connect(func(node): node.size_flags_horizontal=Control.SIZE_EXPAND_FILL)
	return box

# items: icon, value, caption and, for a gauge, a level from 0 to 100.
func facts(items:Array,columns=0):
	var box=grid(columns if columns>0 else mini(3,items.size()))
	for item in items:
		var card=PanelContainer.new()
		var back=style(Color("fffaf0"))
		back.shadow_size=0
		for side in ["left","right"]: back.set("content_margin_"+side,10)
		for side in ["top","bottom"]: back.set("content_margin_"+side,7)
		card.add_theme_stylebox_override("panel",back)
		box.add_child(card)
		var column=VBoxContainer.new()
		column.add_theme_constant_override("separation",2)
		card.add_child(column)
		var head=HBoxContainer.new()
		column.add_child(head)
		head.add_child(Icon.new(item[0],Color("17675a"),17*settings.text))
		label(head,item[2],13,Color("566a78"))
		label(column,item[1],17)
		if item.size()>3:
			var bad=item[3]>=(60 if item[0]=="audit" else 80) if item[0] in ["stres","audit"] else (item[3]<25 and item[0]!="kekayaan")
			column.add_child(meter(item[3],Color("d9574a") if bad else Color("d99a2b" if item[0]=="stres" or (item[0]=="audit" and item[3]>=30) else "2f9e63"),Color("e5dcc6")))

func meter(level:int,color:Color,back:Color) -> ProgressBar:
	var gauge=ProgressBar.new()
	gauge.show_percentage=false
	gauge.custom_minimum_size=Vector2(46,8)*settings.text
	gauge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for part in [["background",back],["fill",color]]:
		var paint=StyleBoxFlat.new()
		paint.bg_color=part[1]
		paint.set_corner_radius_all(4)
		gauge.add_theme_stylebox_override(part[0],paint)
	gauge.value=level
	return gauge

# Icon and left-aligned title, with the detail at the right edge.
func face(b:Button,key:String,detail="") -> Button:
	beside(b,key)
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	if detail!="":
		var note=label(b,detail,14,Color("4d6272") if b.get_theme_stylebox("normal").bg_color!=GOLD else INK)
		note.mouse_filter=Control.MOUSE_FILTER_IGNORE
		note.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		note.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		note.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		note.offset_right=-16*settings.text
	return b

func choice(key:String,title:String,detail:String,fn:Callable,primary=false) -> Button: return option(title+("  •  "+detail if detail!="" else ""),fn,primary,key)

# A dark strip with a row inside.
func chip(parent) -> PanelContainer:
	var panel=PanelContainer.new()
	var back=style(INK)
	back.content_margin_left=14
	back.content_margin_right=14
	panel.add_theme_stylebox_override("panel",back)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	panel.add_child(row)
	parent.add_child(panel)
	return panel

# One fact in the status strip: an icon and a number, with a gauge for 0 to 100.
func reading(row,key:String,tip:String):
	var cell=HBoxContainer.new()
	cell.add_theme_constant_override("separation",5)
	cell.tooltip_text=tip
	cell.mouse_filter=Control.MOUSE_FILTER_STOP
	row.add_child(cell)
	cell.add_child(Icon.new("uang" if key=="korupsi" else key,GOLD,19*settings.text))
	var gauge=null
	if key in ["energi","stres","audit"]:
		gauge=meter(0,Color.WHITE,Color("3a5363"))
		gauge.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		cell.add_child(gauge)
	var value=label(cell,"",16,PAPER)
	readings[key]=[cell,value,gauge]

# Icon above a short name.
func tile(row,key:String,caption:String,fn:Callable,tip:String):
	var b=button(row,caption,fn,key=="ponsel")
	b.tooltip_text=tip
	b.custom_minimum_size=Vector2(64,58)*settings.text
	b.add_theme_font_size_override("font_size",roundi(13*settings.text))
	for state in ["normal","hover","pressed"]:
		var back=b.get_theme_stylebox(state)
		back.content_margin_left=4
		back.content_margin_right=4
		back.content_margin_top=33*settings.text
		back.content_margin_bottom=5*settings.text
	var icon=Icon.new(key,INK,25*settings.text,"top")
	b.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return icon

# Icon at the left inside an ordinary button.
func beside(b:Button,key:String):
	for state in ["normal","hover","pressed"]: b.get_theme_stylebox(state).content_margin_left=42*settings.text
	var icon=Icon.new(key,INK,20*settings.text,"left")
	b.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

# What the E key does here. Nothing to do means nothing on screen.
func guide(value:String):
	var act=value.substr(1,7)=="   •   "
	keycap.visible=act
	keycap.text=value.left(1) if act else ""
	hint_text.text=value.substr(8) if act else value
	hint.visible=value!=""

func make_ui():
	layer=Control.new()
	$HUD.add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var top=HBoxContainer.new()
	layer.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE,Control.PRESET_MODE_MINSIZE,18)
	top.add_theme_constant_override("separation",8)
	bar=chip(top)
	bar.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	var facts=bar.get_child(0)
	facts.add_theme_constant_override("separation",roundi(14*settings.text))
	readings={}
	for item in [["hari","Hari ke berapa"],["jam","Jam. Pukul 23.00 kamu beristirahat otomatis"],["energi","Energi. Pulih dengan makan, istirahat dan tidur"],["stres","Stres. Di atas 80 pekerjaan makan lebih banyak energi"],["uang","Uang pribadi"],["usaha","Kas usaha"]]: reading(facts,item[0],item[1])
	# The two numbers of the dark side, once there is something to count.
	stain=chip(layer)
	stain.mouse_filter=Control.MOUSE_FILTER_STOP
	stain.tooltip_text="Klik untuk melihat total korupsi dan risiko inspeksi"
	stain.gui_input.connect(func(event): if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and not overlay.visible: risk_page())
	reading(stain.get_child(0),"korupsi","Total korupsi: laba dari semua proyek yang dimenangkan atau dijalankan lewat suap")
	reading(stain.get_child(0),"audit","Risiko inspeksi. Di 100% Komisi Integritas datang")
	pace=button(top,"1×",change_pace)
	pace.tooltip_text="Kecepatan waktu  [T]"
	var lens=VBoxContainer.new()
	layer.add_child(lens)
	for item in [["+","Perbesar  [+]",zoom_by.bind(1/1.35)],["−","Perkecil  [−]",zoom_by.bind(1.35)],["Kota","Lihat kota, lalu kembali  [Z]",toggle_city]]:
		var b=button(lens,item[0],item[2])
		b.tooltip_text=item[1]
		b.focus_mode=Control.FOCUS_NONE
	lens.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT,Control.PRESET_MODE_MINSIZE,18)
	lens.grow_horizontal=Control.GROW_DIRECTION_BEGIN
	pace.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	beside(pace,"cepat")
	if settings.text>1:
		# Larger text needs a second row.
		var above=top
		top=HBoxContainer.new()
		layer.add_child(top)
		top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE,Control.PRESET_MODE_MINSIZE,18)
		top.position.y=18+above.get_combined_minimum_size().y+8
		top.add_theme_constant_override("separation",8)
	else:
		var gap=Control.new()
		gap.mouse_filter=Control.MOUSE_FILTER_IGNORE
		top.add_child(gap)
		gap.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	tiles={}
	for item in [["peta","Peta",open_map,"Peta kota dan ojek gratis  [G]"],["tender","Tender",tenders,"Cari tender dan lihat proyek aktif"],["usaha","Usaha",business,"Tingkat usaha, staf dan kantor"],["bank","Bank",bank,"Transaksi, setoran dan pinjaman"],["ponsel","Ponsel",phone,"Pesan, kalender dan aplikasi  [P]"],["menu","Menu",menu,"Simpan, pengaturan dan bantuan  [Esc]"]]: tiles[item[0]]=tile(top,item[0],item[1],item[2],item[3])
	# Below the first row, or below the buttons when large text gives them a row.
	stain.position=Vector2(18,18+bar.get_combined_minimum_size().y+8) if settings.text==1 else Vector2(18,top.position.y+top.get_combined_minimum_size().y+8)
	var bottom=HBoxContainer.new()
	layer.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE,Control.PRESET_MODE_MINSIZE,18)
	bottom.grow_vertical=Control.GROW_DIRECTION_BEGIN
	bottom.add_theme_constant_override("separation",10)
	task=button(bottom,"Misi",objective,true)
	task.tooltip_text="Langkah berikutnya. Klik untuk langsung ke sana"
	beside(task,"misi")
	hint=chip(bottom if settings.text==1 else layer)
	keycap=label(hint.get_child(0),"E",16)
	var cap=style(GOLD)
	cap.set_corner_radius_all(6)
	cap.shadow_size=0
	for side in ["left","right"]: cap.set("content_margin_"+side,9)
	for side in ["top","bottom"]: cap.set("content_margin_"+side,0)
	keycap.add_theme_stylebox_override("normal",cap)
	hint_text=label(hint.get_child(0),"",16,PAPER)
	var spacer=Control.new()
	spacer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	bottom.add_child(spacer)
	var place=chip(bottom)
	place.get_child(0).add_child(Icon.new("lokasi",GOLD,20*settings.text))
	address=label(place.get_child(0),"",16,PAPER)
	if settings.text>1:
		hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		hint.grow_vertical=Control.GROW_DIRECTION_BEGIN
		hint.position=Vector2(18,-18-bottom.get_combined_minimum_size().y-8-hint.get_combined_minimum_size().y)+Vector2(0,get_viewport().get_visible_rect().size.y)
	coach_box=chip(layer)
	coach_box.get_child(0).add_child(Icon.new("misi",GOLD,16*settings.text))
	coach_text=label(coach_box.get_child(0),"",14,PAPER)
	coach_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	coach_text.custom_minimum_size.x=300*settings.text
	var skip=Button.new()
	skip.text="Lewati"
	skip.flat=true
	skip.focus_mode=Control.FOCUS_NONE
	skip.add_theme_font_size_override("font_size",roundi(13*settings.text))
	skip.add_theme_color_override("font_color",GOLD)
	skip.pressed.connect(end_coaching)
	coach_box.get_child(0).add_child(skip)
	skip.tooltip_text="Matikan petunjuk. Buku Panduan tetap ada di ponsel"
	coach_box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	coach_box.grow_vertical=Control.GROW_DIRECTION_BEGIN
	coach_box.hide()
	guide("")
	info=label(layer,"",14,PAPER)
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	info.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	info.max_lines_visible=3
	info.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	info.position.y=89 if settings.text==1 else 34+2*top.get_combined_minimum_size().y+16
	info.set_meta("top",info.position.y)
	info.add_theme_stylebox_override("normal",style(Color("14685c")))
	info.hide()
	overlay=ColorRect.new()
	overlay.color=Color(.02,.07,.12,.58)
	layer.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center=CenterContainer.new()
	room=center
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel=PanelContainer.new()
	center.add_child(panel)
	panel.add_theme_stylebox_override("panel",style(Color("f6e4bc")))
	list=VBoxContainer.new()
	scroll=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	scroll.add_child(list)
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list.minimum_size_changed.connect(fit_page)
	list.custom_minimum_size.x=510*settings.text
	list.add_theme_constant_override("separation",8)
	overlay.hide()
	layer.add_child(atlas)
	atlas.hide()
	layer.add_child(web)
	web.hide()

# Long pages scroll instead of running off the screen.
func fit_page():
	var room=get_viewport().get_visible_rect().size.y-72
	scroll.custom_minimum_size.y=minf(list.get_combined_minimum_size().y,room)

# Text size changes every control, so build the interface again.
func rebuild_ui():
	var pace_before=speed_index
	layer.remove_child(atlas)
	layer.remove_child(web)
	$HUD.remove_child(layer)
	layer.queue_free()
	last_address=Vector2.INF
	make_ui()
	set_pace(pace_before)
	place_note()
	if not office: refresh_exterior_hud()
	update_ui()

func change_pace():
	set_pace((speed_index+1)%SPEEDS.size())

func set_pace(index:int):
	speed_index=index
	pace.text="%d×"%SPEEDS[index]

func open_map():
	web.hide()
	overlay.show()
	overlay.get_child(0).hide()
	for person in street.people: person.walk.speed_scale=0
	walk.speed_scale=0
	atlas.open_map()

func goal():
	if d.end!="": return [-1,"Lihat epilog"]
	if Errand.active(game): return [Errand.STOP,"Antar amplop  /  "+Errand.home_name(d.errand),errand_page]
	if d.hour>=21 and not at_home(): return [1,"Pulang dan tidur  /  sebelum 23.00"]
	if d.arrears>0: return [-1,"Bayar tunggakan  /  "+Career.money(d.arrears)]
	if not d.case.is_empty(): return [-1,"%s  /  sampai hari %d"%[Career.Bureau.NAMES[d.case.stage],d.case.due],case_status]
	if Career.Bureau.risk(game)>=50: return [-1,"Urus inspektur  /  risiko %d%%"%Career.Bureau.risk(game),risk_page]
	var due=game.urgent()
	if due!=null: return [-1,"Proyek aktif  /  "+due.title]
	if d.business and game.active().size()>=game.slots(): return [-1,"Menunggu pelunasan  /  "+d.project.title]
	if not d.business:
		if not d.jobs&1: return [0,"Antar pesanan Ibu"]
		if not d.jobs&2: return [2,"Bantu Rani di percetakan"]
		return [-1,"Buka usaha pertamamu" if d.restarts==0 else "Buka usaha baru"]
	if d.wins==0: return [3,"Ajukan penawaran ATK"]
	if game.hurdle()=="": return [-1,"Naikkan tingkat usaha"]
	if d.story.gov==0 and game.barrier()=="": return [4,"Coba tender pemerintah"]
	if d.election.stage=="campaign" and d.coach.seen.get("sikap",0)!=d.election.round: return [-1,"Tentukan sikap di pemilihan",election]
	if d.coach.met=="yes" and d.inside.ring.is_empty() and d.inside.dirty==0 and game.reachable("bayu")=="": return [-1,"Dekati Bayu  /  relasi %d dari 60"%game.relation("bayu") if game.relation("bayu")<60 else "Ajak Bayu kerja sama",person_page.bind("bayu")]
	if Career.Retail.count(game)==0 and d.tier>=1 and d.fund-game.reserved()>=30000000 and not d.coach.seen.has("toko"): return [26,"Buka toko pertamamu"]
	if d.town.star!="": return [3,"Kalahkan %s  /  %d kali lagi"%[d.town.star,d.town.left]]
	if d.tier<Career.TIERS.size()-1:
		var step=Career.TIERS[d.tier+1]
		if d.wins<step.wins: return [3,"Cari tender  /  %d proyek lagi untuk naik tingkat"%(step.wins-d.wins)]
		if d.rep<step.rep: return [3,"Cari tender  /  reputasi %d dari %d"%[d.rep,step.rep]]
	var target=Career.Goals.next(game)
	return [3,"Cari tender berikutnya" if target.is_empty() else "%s  /  %s"%[target[2],Career.Goals.gap(game,target)]]

func refresh_bar():
	readings.hari[1].text="Hari %d"%d.day
	readings.jam[1].text="%02d.%02d"%[d.hour,d.minute]
	for key in ["energi","stres"]:
		var level=d.energy if key=="energi" else d.stress
		var bad=level<25 if key=="energi" else level>=80
		readings[key][1].text=str(level)
		readings[key][2].value=level
		readings[key][2].get_theme_stylebox("fill").bg_color=Color("ef6a5b") if bad else Color("6fcf8a" if key=="energi" else "e9b44c")
	for item in [["uang",d.cash,"Uang pribadi"],["usaha",d.fund,"Kas usaha"]]:
		readings[item[0]][1].text=Career.money(item[1]) if absi(item[1])<1000000 else "Rp"+Career.Portal.short(item[1])
		readings[item[0]][0].tooltip_text=item[2]+"  "+Career.money(item[1])
	readings.usaha[0].visible=d.business
	var warm=Career.Bureau.risk(game)
	stain.visible=d.bureau.total>0 or not d.case.is_empty()
	info.position.y=maxf(info.get_meta("top"),stain.position.y+stain.get_combined_minimum_size().y+10 if stain.visible else 0.0)
	readings.korupsi[1].text="Total korupsi Rp"+Career.Portal.short(d.bureau.total)
	readings.audit[1].text=Career.Bureau.NAMES[d.case.stage] if not d.case.is_empty() else "Risiko inspeksi %d%%"%warm
	readings.audit[2].value=100 if not d.case.is_empty() else warm
	readings.audit[2].get_theme_stylebox("fill").bg_color=Color("ef6a5b") if warm>=50 or not d.case.is_empty() else Color("e9b44c")

# Small red marks on the buttons that want attention.
# Work done badly on purpose stands in front of the office that paid for it,
# until somebody repairs it.
func refresh_scars():
	var broken={}
	for scar in d.inside.harm: if scar.state in ["seen","left"] and scar.get("gov",true): broken[int(scar.place)]=true
	if broken.keys()==scars.get_meta("shown",[]): return
	scars.set_meta("shown",broken.keys())
	for child in scars.get_children(): child.queue_free()
	for place in broken:
		var stand=Node3D.new()
		stand.position=SPOTS[place]*Vector3(1,0,1)+Vector3(1.9,0,0)
		scars.add_child(stand)
		for part in [[Vector3(-.75,.5,0),Vector3(.09,1,.09),"5b4a3a"],[Vector3(.75,.5,0),Vector3(.09,1,.09),"5b4a3a"],[Vector3(0,.85,0),Vector3(1.8,.26,.07),"d8432f"],[Vector3(0,.42,0),Vector3(1.8,.18,.07),"f4efe2"]]:
			var box=MeshInstance3D.new()
			box.mesh=BoxMesh.new()
			box.mesh.size=part[1]
			box.position=part[0]
			var paint=StandardMaterial3D.new()
			paint.albedo_color=Color(part[2])
			box.material_override=paint
			stand.add_child(box)
		var sign=Label3D.new()
		sign.text="RUSAK"
		sign.font_size=64
		sign.pixel_size=.0052
		sign.outline_size=14
		sign.outline_modulate=Color("7c1f14")
		sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sign.position=Vector3(0,1.45,0)
		stand.add_child(sign)

func refresh_marks():
	refresh_scars()
	var waiting=waiting_messages()
	tiles.ponsel.mark(str(waiting) if waiting else "")
	tiles.bank.mark("!" if d.arrears>0 else "")
	tiles.tender.mark(str(game.active().size()) if not game.active().is_empty() else "")
	tiles.usaha.mark("!" if d.business and game.hurdle()=="" else "")

func waiting_messages() -> int: return d.inside.mail.size()+int(d.news.id!="")+int(Story.next(d)!=null)+int(game.active().any(func(q): return q.stage=="offer"))

func update_ui():
	if not Errand.valid(game): Errand.drop(game)
	sync_clock()
	listen()
	sound.mood(office!=null,d.hour)
	task.text=goal()[1].replace("  /  ","  •  ")
	refresh_marks()
	marker.visible=not office and goal()[0]>=0
	if marker.visible: marker.position=spot(goal()[0])
	porch.visible=Errand.active(game) and not office
	if porch.visible:
		porch.text=Errand.home_name(d.errand).to_upper()
		porch.position=spot(Errand.STOP)+Vector3(0,5.6,-.4)
	else: trail.clear()
	refresh_coach()
	if game.message!=noted: note(game.message)
	d.pos=world_position()
	if office: d.office=office.location
	else: d.erase("office")
	light_up()
	if front: return hide_status()
	if not test_mode and not game.save_game(): note("Gagal menyimpan")

# A short line at the top. A longer one gets more time to be read.
func note(text:String):
	noted=text
	note_left=0.0 if text=="" else clampf(2.0+text.length()*.045,3.0,7.0)
	place_note()

func place_note():
	info.text=noted
	var font=info.get_theme_font("font")
	var wide=font.get_string_size(noted,HORIZONTAL_ALIGNMENT_LEFT,-1,info.get_theme_font_size("font_size")).x+info.get_theme_stylebox("normal").get_minimum_size().x+2
	info.custom_minimum_size.x=minf(wide,NOTE_WIDE*settings.text)
	info.size=Vector2(info.custom_minimum_size.x,0)
	info.reset_size()
	info.position.x=(get_viewport().get_visible_rect().size.x-info.custom_minimum_size.x)*.5
	info.modulate.a=clampf(note_left/.5,0,1)
	info.visible=note_left>0

# Reading time only runs while nothing covers the town.
func age_notes(dt:float):
	if overlay.visible or front or scene or away and not test_mode: return
	if note_left>0:
		note_left=maxf(0,note_left-dt)
		info.modulate.a=clampf(note_left/.5,0,1)
		info.visible=note_left>0
	if coach_left>0 and coach_box.visible:
		coach_left=maxf(0,coach_left-dt)
		coach_box.modulate.a=clampf(coach_left/.5,0,1)
		coach_box.visible=coach_left>0

func page(title,body):
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	web.hide()
	atlas.hide()
	overlay.get_child(0).show()
	list.custom_minimum_size.x=510*settings.text
	scroll.get_parent().add_theme_stylebox_override("panel",style(Color("f6e4bc")))
	overlay.show()
	scroll.scroll_vertical=0
	if not front:
		for person in street.people: person.walk.speed_scale=0
	walk.speed_scale=0
	center_page()
	var row=HBoxContainer.new()
	list.add_child(row)
	var heading=label(row,title,25)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button(row,"X",close)
	var l=label(list,body)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.visible=body!=""
	update_ui()

func center_page():
	room.offset_left=0
	overlay.color=Color(.02,.07,.12,.58)

# Moves the page to the right and lifts the shade, so the scene stays visible.
func step_aside():
	room.offset_left=maxf(0,get_viewport().get_visible_rect().size.x-list.custom_minimum_size.x-140*settings.text)
	overlay.color=Color(.02,.07,.12,.22)

# The first word of a choice picks its icon.
const SIGNS=[["kembali","kembali"],["batal","tolak"],["mundur","kembali"],["selesai","kembali"],["lepas","tolak"],["tolak","tolak"],["berhent","tolak"],["ya,","lunas"],["tidur","tidur"],["istirahat","istirahat"],["pulang","rumah"],["rumah","rumah"],
	["masuk","pintu"],["pergi","lokasi"],["peta","peta"],["ojek","lokasi"],["naik","modal"],["beli kebutuhan","toko"],["belanja","toko"],["beli semua","toko"],["beli","uang"],["sewa","hari"],["jual","jual"],["bank","bank"],["setor","modal"],["bayar","uang"],["lunasi","lunas"],["pinjam","pinjaman"],["jadwal","hari"],["likuidasi","jual"],
	["lihat tender","tender"],["situs","tender"],["tender","tender"],["bursa","tender"],["proyek","tender"],["lihat proyek","tender"],["semua proyek","tender"],["buka proyek","tender"],["lanjut ke pengiriman","kirim"],["kirim","kirim"],["mulai pengerjaan","kirim"],["angkut","kirim"],["ambil stok","kirim"],["cari sendiri","kirim"],["perbaiki","pengaturan"],["serahkan ke","staf"],["rekrut","staf"],["staf","staf"],["bicara","staf"],["kenal","staf"],
	["kerja","usaha"],["pesan dari","ponsel"],["setujui","lunas"],["mundur","kembali"],["ambil pekerjaan","usaha"],["kelola","usaha"],["daftar","usaha"],["usaha","usaha"],["makan","makan"],["laporkan","audit"],["status","audit"],["periksa","audit"],["beri uang","uang"],["beri jam","jamtangan"],["beli jam","jamtangan"],["tanda","buku"],["siapkan","buku"],["cerita","buku"],["ajukan","tender"],["rani ","toko"],["hemat ","toko"],["modal","uang"],
	["simpan dan","pintu"],["simpan","simpan"],["muat","buku"],["pengaturan","pengaturan"],["ukuran","pengaturan"],["volume","suara"],["musik","suara"],["gerakan","pengaturan"],["ganti","staf"],["mulai baru","lanjut"],["menu","menu"],["slot","simpan"],["lihat uang","uang"],["lihat kas","usaha"],["per proyek","tender"],["lebih","buku"]]

static func sign_for(title:String) -> String:
	var low=title.to_lower()+" "
	for pair in SIGNS: if low.begins_with(pair[0]): return pair[1]
	return "lanjut"

# "Title  •  detail": the detail moves to the right edge when both fit on a line.
func option(t,fn,primary=false,key=""):
	var title=t.get_slice("  •  ",0)
	var detail=t.substr(title.length()+5) if title.length()<t.length() else ""
	var font=get_tree().root.get_theme_default_font()
	var room=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(17*settings.text)).x+font.get_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(14*settings.text)).x
	if detail!="" and room>list.custom_minimum_size.x-84*settings.text:
		title=t
		detail=""
	var b=button(list,title,fn,primary)
	if room>list.custom_minimum_size.x-84*settings.text: b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.set_meta("full",t)
	return face(b,key if key!="" else sign_for(t),detail)

# Explanations stay out of automatic tests, like the story does.
func coaching() -> bool: return telling and d.coach.on and not front

func refresh_coach():
	var line=Career.Coach.step(d) if coaching() else ""
	# The next step brings it back; until then the yellow button says the same.
	if line!=coach_line:
		coach_line=line
		coach_left=COACH_TIME
	coach_box.visible=line!="" and coach_left>0
	if not coach_box.visible: return
	coach_box.modulate.a=clampf(coach_left/.5,0,1)
	coach_text.text=line
	coach_box.reset_size()
	var rows=1 if settings.text==1 else 2
	coach_box.position=Vector2(18,get_viewport().get_visible_rect().size.y-18-rows*(task.get_combined_minimum_size().y+8)-coach_box.get_combined_minimum_size().y)

func end_coaching():
	d.coach.on=false
	refresh_coach()

# A short word from somebody who knows, once, under the page it belongs to.
func explain(id:String):
	if not coaching(): return
	var card=Career.Coach.card(d,id)
	if card.is_empty(): return
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	list.add_child(row)
	var picture=preload("res://src/portrait.gd").new()
	picture.setup(card[0],48*settings.text)
	row.add_child(picture)
	var bubble=PanelContainer.new()
	var back=style(Color("dff0e6"))
	back.shadow_size=0
	bubble.add_theme_stylebox_override("panel",back)
	bubble.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(bubble)
	var words=label(bubble,card[0]+"   "+card[1],15)
	words.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func handbook():
	page("Buku Panduan","Semua yang perlu kamu tahu, satu halaman per topik.")
	var pair=grid(2)
	for i in Career.Coach.BOOK.size(): face(button(pair,Career.Coach.BOOK[i][0],topic.bind(i)),Career.Coach.BOOK[i][1])
	option("Petunjuk di layar  •  "+("aktif" if d.coach.on else "mati"),func(): d.coach.on=not d.coach.on; refresh_coach(); handbook(),false,"misi")
	option("Kembali",phone,true)

func topic(i:int):
	page(Career.Coach.BOOK[i][0],Career.Coach.BOOK[i][2])
	if i<Career.Coach.BOOK.size()-1: option("Berikutnya  •  "+Career.Coach.BOOK[i+1][0],topic.bind(i+1))
	option("Kembali",handbook,true)

func close():
	atlas.hide()
	web.hide()
	overlay.get_child(0).show()
	overlay.hide()
	update_ui()
	if front: front.refresh()
	tell()

# Returns true when a story page is shown.
func tell(force=false) -> bool:
	if front: return false
	if not telling and not force: return false
	if d.name=="":
		introduce()
		return true
	if scene: return true
	# Careers from before the scene keep the page they already read.
	if staging and not d.story.has("vow") and not d.story.told.has("prolog"):
		play_scene("",func(answer):
			d.story.door=scene.saw_door
			Story.vow(game,answer))
		return true
	if d.case.get("stage","")=="exam" and d.errand.get("kind","")!="law" and not force and not postponed:
		examination()
		return true
	if postponed and not force: return false
	var beat=Story.next(d)
	if beat==null: return letter() or news()
	speech(beat.who,Story.body(beat,d))
	sound.play("kertas" if beat.id=="map" else "pesan")
	if beat.has("choices"):
		postponed=true
		for i in beat.choices.size():
			if beat.choices[i][2].has("evidence"): risky(beat.choices[i][0],["Transfer dari Hendra","Buku catatan Hendra"],false,answer.bind(beat,i),tell.bind(true))
			else: option(beat.choices[i][0],answer.bind(beat,i),i==0)
	else:
		d.story.told[beat.id]=0
		update_ui()
		option("Lanjut",close,true)
	return true

# The town waits behind the stage. "then" gets the answer before the stage goes.
func play_scene(taker:String,then:Callable):
	overlay.hide()
	scene=preload("res://src/opening.gd").new()
	scene.test_mode=test_mode
	add_child(scene)
	scene.setup(self,taker)
	$HUD.hide()
	$Sun.hide()
	scene.finished.connect(func(answer):
		then.call(answer)
		drop_scene()
		if taker=="": close(),CONNECT_ONE_SHOT)

func drop_scene():
	if not scene: return
	sound.engine("")
	remove_child(scene)
	scene.queue_free()
	scene=null
	camera.make_current()
	$HUD.show()
	$Sun.show()
	update_camera(1.0)

func field_style(field:LineEdit):
	var box=StyleBoxFlat.new()
	box.bg_color=Color("fffaf0")
	box.border_color=Color("b9ab8c")
	box.set_border_width_all(2)
	box.set_corner_radius_all(8)
	box.set_content_margin_all(8)
	for state in ["normal","focus"]: field.add_theme_stylebox_override(state,box)
	for shade in ["font_color","caret_color","font_selected_color"]: field.add_theme_color_override(shade,Color("17324a"))
	field.add_theme_color_override("selection_color",Color("ffd98a"))

func introduce():
	page("Siapa namamu?","Nama ini dipakai Ibu, Rani dan orang-orang di Kota Arunika.")
	var field=LineEdit.new()
	field.text="Arka"
	field.max_length=16
	field.custom_minimum_size.y=42
	field.add_theme_font_size_override("font_size",roundi(18*settings.text))
	field_style(field)
	list.add_child(field)
	var accept=func():
		var value=field.text.strip_edges()
		d.name=value if value!="" else "Arka"
		close()
	field.text_submitted.connect(func(_text): accept.call())
	option("Mulai",accept,true)
	# A new career starts at the normal level. The player can change it here.
	if d.day==1 and d.jobs==0 and d.name=="": d.level=1
	# Lambdas copy plain variables, so the two texts travel in an array.
	var shown=[]
	shown.append(option("Kesulitan: %s  •  ganti"%Career.LEVELS[d.level].name,func():
		d.level=(d.level+1)%3
		shown[0].text="Kesulitan: "+Career.LEVELS[d.level].name
		shown[0].set_meta("full",shown[0].text)
		shown[1].text=Career.LEVELS[d.level].note))
	shown.append(label(list,Career.LEVELS[d.level].note,14))
	option("Ganti tampilan karakter",change_look)
	field.grab_focus()
	field.select_all()

# The player answers an examination before any finding is made.
# A choice that breaks the law says so on the button and once more afterwards.
func risky(title:String,proof:Array,light:bool,fn:Callable,back:Callable):
	var b=option(title,func():
		page("Ini melanggar hukum",title.get_slice("  •  ",0)+" meninggalkan jejak: "+proof[0]+".\n"+suspicion())
		dark_facts()
		if d.cases>0 and not light: label(list,"Satu putusan bersalah lagi dan usahamu dibekukan.",16,Color("a33226"))
		option("Batal",back,true)
		option("Tetap lakukan",fn,false,"audit"),false,"audit")
	label(list,"Melanggar hukum  •  "+("ringan" if light else "berat"),13,Color("a33226"))
	return b

# Someone talking: a portrait and a speech bubble in place of plain text.
func speech(title:String,text:String):
	page(title,text)
	var words=list.get_child(1)
	list.remove_child(words)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	list.add_child(row)
	var picture=preload("res://src/portrait.gd").new()
	picture.setup(title.get_slice(",",0).get_slice("  /  ",0),84*settings.text)
	row.add_child(picture)
	var bubble=PanelContainer.new()
	var back=style(Color("fffaf0"))
	back.shadow_size=0
	back.corner_radius_top_left=3
	bubble.add_theme_stylebox_override("panel",back)
	bubble.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(bubble)
	bubble.add_child(words)

func dark_facts(): facts([["uang","Rp"+Career.Portal.short(d.bureau.total),"Total korupsi"],["audit","%d%%"%Career.Bureau.risk(game),"Risiko inspeksi",Career.Bureau.risk(game)],["integritas","%d dari 2"%d.cases,"Putusan bersalah"]])

# Everybody who can still make it go away, one line each.
func visit_options(back:Callable):
	for id in Career.Bureau.reachable(game):
		var person=Career.People.PEOPLE[id]
		if Career.Bureau.tried(game,id): label(list,"%s sudah menolak uangmu."%person.name,15,Color("a33226"))
		else: option("Datangi %s, %s  •  mulai Rp%s"%[person.name,person.job.get_slice(",",0).get_slice(" ",0).to_lower(),Career.Portal.short(Career.Bureau.price(game,id))],visit_page.bind(id,back),false,"staf")

# What an envelope for one of them costs, and what is known about them.
func visit_page(id:String,back:Callable):
	var B=Career.Bureau
	var person=Career.People.PEOPLE[id]
	var again=visit_page.bind(id,back)
	var known=d.bureau.known.has(id)
	speech(person.name+"  /  "+person.job,"Ia "+B.nature(id) if known else "Wataknya belum kamu tahu. Yang jujur akan menolak, dan itu memperburuk keadaan.")
	facts([["uang","Rp"+Career.Portal.short(maxi(d.cash,Career.Insider.spare(game))),"Uang yang bisa dibawa"],["audit","%d%%"%B.odds(game,id) if known else "?","Peluang diterima"],["integritas",str(d.integrity),"Integritas",d.integrity]])
	if not known: option("Cari tahu wataknya  •  %s  •  1 jam"%Career.money(B.study_cost(game)),func(): result(B.study(game,id),again),true,"suara")
	if not known or not B.honest(id):
		for level in 2:
			var fee=B.price(game,id,level==1)
			option("%s  •  %s  •  peluang %s"%["Bawa uang ke rumahnya" if level==0 else "Bawa dua kali lipat",Career.money(fee),"%d%%"%B.odds(game,id,level==1) if known else "?"],carry.bind({"kind":"law","who":id,"label":person.name,"level":level,"amount":fee,"until":d.day+3},again),false,"uang")
	label(list,"Uang dibawa tunai ke rumahnya. Kalau diterima, semua perbuatan lama ditutup. Kalau ditolak, uangmu utuh, tetapi keadaan memburuk.",14).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	option("Kembali",back)

# Total and risk on one page, and what can still be done about them.
func risk_page():
	if not d.case.is_empty(): return case_status()
	var B=Career.Bureau
	var warm=B.risk(game)
	var open=B.open(game)
	var words="Yang belum ditutup baru Rp%s. Di bawah Rp1 miliar tidak ada yang memeriksa."%Career.Portal.short(open)
	if not B.safe(game):
		var speed=B.drift(game)
		words="Yang bisa diperkarakan Rp%s. "%Career.Portal.short(open)+("Risiko naik sekitar %s%% per hari. Berhenti main kotor %d hari, dan ia mulai turun."%[("%.1f"%speed).replace(".",","),B.QUIET] if speed>0 else "Kamu sedang tenang, jadi risiko turun 1% per hari.")
		if Career.Election.protected(game): words+=" Wali kotamu menahan berkasnya."
		if d.bureau.total>=B.GIANT: words+="\nDi atas Rp100 miliar, inspektur biasa tidak cukup. Hanya ketuanya yang bisa menghentikan."
	page("Korupsi dan inspeksi",words)
	dark_facts()
	explain("jejak")
	if warm>=B.NEAR: visit_options(risk_page)
	elif not B.safe(game): label(list,"Di 50% kamu akan tahu siapa inspekturnya, dan bisa mendatanginya.",15).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	option("Riwayat perbuatan  •  %d"%Career.Insider.open_items(game).size(),deeds,false,"buku")
	option("Kembali",close,true)

func deeds():
	var items=Career.Insider.open_items(game)
	page("Riwayat perbuatan","Yang masih diingat orang dalam 120 hari terakhir." if not items.is_empty() else "Tidak ada yang tercatat.")
	for item in items.slice(-8): label(list,"Hari %d  •  %s"%[item.day,item.act],15).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	option("Kembali",risk_page,true)

# An inspection: pay, face it, or confess.
func examination():
	postponed=true
	var B=Career.Bureau
	page("Inspeksi","Komisi Integritas membuka pembukuanmu. Yang diperkarakan Rp%s.\nTanpa jawaban sampai hari %d, berkasmu otomatis diserahkan ke jaksa."%[Career.Portal.short(B.open(game)),d.case.due])
	dark_facts()
	explain("diperiksa")
	visit_options(examination)
	option("Serahkan dokumen  •  ke jaksa, bersalah −10%",respond_case.bind(0),true)
	option("Akui  •  denda Rp%s, selesai hari ini"%Career.Portal.short(int(B.open(game)*B.FINE*.6)),respond_case.bind(2))
	if Career.Insider.can_talk(game): option("Buka semua nama  •  jadi saksi pelapor",respond_case.bind(4),false,"suara")
	option("Nanti saja",close,false,"kembali")

func respond_case(choice:int):
	postponed=false
	result(game.reply(choice),func():
		if d.end!="": ending()
		else: case_status())

func case_status():
	if d.case.is_empty():
		page("Perkara",game.message if d.day<d.ban else "Tidak ada perkara yang berjalan.")
		option("Kembali",close,true)
		return
	if d.case.stage=="exam": return examination()
	var B=Career.Bureau
	var prosecutor=d.case.stage=="jaksa"
	page(B.NAMES[d.case.stage],"%s Kontrak yang berjalan tetap jalan, tetapi tender pemerintah ditutup.\nKalau dinyatakan bersalah: denda sekitar Rp%s, reputasi −35, dan tender pemerintah ditutup %d hari."%["Jaksa memutuskan hari %d. Kalau tidak dihentikan, perkaramu masuk sidang."%d.case.due if prosecutor else "Putusan hakim keluar hari %d."%d.case.due,Career.Portal.short(int(B.open(game)*B.FINE)),B.BAN])
	facts([["uang","Rp"+Career.Portal.short(B.open(game)),"Diperkarakan"],["audit","%d%%"%B.guilt(game),"Peluang bersalah",B.guilt(game)],["integritas","%d dari 2"%d.cases,"Putusan bersalah"]])
	if Story.answered(d)>=0: label(list,"Ibu   "+Story.recall(d,3),16).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	visit_options(case_status)
	if d.case.get("lawyer",false): label(list,"Pengacaramu sedang bekerja.",15,Color("1c7d47"))
	else: option("Sewa pengacara  •  %s  •  peluang bersalah −%d%%"%[Career.money(B.lawyer_cost(game)),B.LAWYER],func(): result(B.lawyer(game),case_status),false,"buku")
	option("Kembali",close,true)

func news() -> bool:
	var id=d.news.id
	if id=="" or d.end!="": return false
	var event=Career.News.EVENTS[id]
	var person=Career.People.PEOPLE[event.who]
	speech(person.name+"  /  "+person.job,event.text)
	sound.play("pesan")
	postponed=true
	for i in event.choices.size():
		var effect=event.choices[i][2]
		if effect.has("proof"): risky(game.news_label(id,i),effect.proof,effect.get("light",false),react.bind(id,i),news)
		else: option(game.news_label(id,i),react.bind(id,i))
	option("Putuskan nanti",close)
	return true

# What insiders, investigators, staff and the people who got hurt have to say.
func open_letters() -> Array:
	var carried=Errand.letter_of(game,d.errand)
	return d.inside.mail.filter(func(m): return carried==null or not is_same(m,carried))

func letter() -> bool:
	var open=open_letters()
	if open.is_empty() or d.end!="": return false
	var m=open[0]
	var words=Career.Insider.letter(game,m)
	var person=Career.People.PEOPLE.get(words[0],{})
	speech(words[3] if words.size()>3 else person.name+"  /  "+person.job if not person.is_empty() else Career.CREW[m.staff].name+"  /  Stafmu",words[1])
	sound.play("awas" if m.type in ["gossip","press","betray","stage","plea","war"] else "pesan")
	postponed=true
	for i in words[2].size():
		var row=words[2][i]
		if row[1]!=null: risky(row[0],row[1],m.type in ["press","dilema","modal"] or (m.type=="tagih" and i==0),reply_letter.bind(m,i),letter)
		else: option(row[0],reply_letter.bind(m,i),words[2].size()==1)
	if words[2].size()>1: option("Putuskan nanti  •  sampai hari %d"%m.until,close)
	return true

func reply_letter(m:Dictionary,index:int):
	if index==0 and Errand.by_hand(m): return carry(Errand.for_letter(game,m),letter)
	var error=Career.Insider.answer(game,m,index)
	if error!="":
		page("Belum bisa",error)
		option("Kembali",letter,true)
		return
	postponed=false
	update_ui()
	if m.type in ["gossip","betray","stage","susulan","kota","buku"]: return close()
	page("Keputusanmu",game.message)
	option("Lanjut",letter if m in d.inside.mail else close,true)

# The campaign, or the mayor it produced.
func election():
	var e=d.election
	var Vote=Career.Election
	if e.stage=="term":
		page("Wali kota "+Vote.name_of(e.mayor),("Kamu membiayainya. Paket datang tanpa tender dan kasusmu ditahan di laci. Kalau ia pergi, semuanya terbuka." if e.mine else ("Kubu lawan berkuasa. Kalau kalah tender tanpa alasan, ajukan sanggahan." if e.foe else ("Pemerintahannya bersih. Pembayaran lebih cepat, jejak lebih mudah ditemukan." if Vote.PEOPLE[e.mayor].honest else "Ia tidak berutang kepadamu.")))+"\nPemilihan berikutnya hari %d."%e.until)
		option("Kembali",phone,true)
		return
	page("Pemilihan wali kota","Pemungutan suara hari %d. Survei bisa meleset."%e.vote+("\nHendra membiayai %s."%Vote.name_of(e.hendra) if e.hendra!="" else ""))
	d.coach.seen.sikap=e.round
	explain("pemilihan")
	for id in Vote.PEOPLE: choice("suara",Vote.name_of(id),"%d%%  •  %s"%[Vote.share(game,id),Vote.PEOPLE[id].trait],candidate.bind(id))
	if e.hendra!="" and not e.dug: option("Bongkar dana Hendra bersama Lina  •  3 jam  •  20 energi",func(): result(Vote.dig(game),election),false,"audit")
	option("Kembali",phone,true)

func candidate(id:String):
	var Vote=Career.Election
	var back=candidate.bind(id)
	var after=func(): page(Vote.name_of(id),game.message); option("Lanjut",election,true)
	page(Vote.name_of(id),"Survei %d%%. Dikenal %s."%[Vote.share(game,id),Vote.PEOPLE[id].trait]+("\nDana darimu: %d kali."%d.election.dark[id] if d.election.dark.has(id) else ""))
	option("Sumbangan resmi  •  %s  •  sisa %d kali"%[Career.money(Vote.gift(game)),Vote.official_left(game)],func(): result(Vote.donate(game,id),after),false,"uang")
	risky("Dana tunai tanpa catatan  •  "+Career.money(Vote.envelope(game)),["Mutasi kas","Catatan tim sukses"],false,carry.bind({"kind":"fund","who":"wali","label":Career.Election.name_of(id),"id":id,"amount":Vote.envelope(game),"until":mini(d.day+3,d.election.vote-1)},back),back)
	option("Kembali",election,true)

# The back door of one tender.
func back_door(gov:bool,kind:String,share:float):
	var job=game.published(gov,share,kind)
	var id=Career.Insider.helper(game,kind) if gov else ""
	page("Jalan belakang",job.title+("\nOrang dalammu di kantor ini: "+Career.Insider.name_of(id)+"." if id!="" else "")+"\nPilih satu cara. Setiap bantuan akan ditagih.")
	explain("belakang")
	for mode in ["leak","steer","markup","turn"]:
		var info=Career.Insider.MODES[mode]
		var why=Career.Insider.refused(game,mode,job)
		if mode in Career.Insider.modes(game,kind,gov): label(list,info.name+"  •  sudah diatur",15)
		elif why=="":
			var cost=Career.Insider.fee(game,mode,job)
			risky(info.name+"  •  "+(Career.money(cost)+"  •  " if cost>0 else "")+info.detail,[info.proof,info.second],false,carry.bind({"kind":"turn","who":"hendra","label":"Hendra","gov":gov,"job":kind,"share":share,"amount":cost,"until":d.day},back_door.bind(gov,kind,share)) if mode=="turn" else func(): result(Career.Insider.use(game,mode,job),back_door.bind(gov,kind,share)),back_door.bind(gov,kind,share))
		elif mode!="turn" and id!="": label(list,"%s  •  %s"%[info.name,why],14,Color("6b5f50")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		elif mode=="turn" and d.wins>=5 and game.reachable("hendra")=="": label(list,"Arisan Hendra  •  "+why,14)
	if "leak" in Career.Insider.modes(game,kind,gov): label(list,Career.Insider.whisper(game,job),15).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	option("Kembali ke paket",tender.bind(gov,kind,share),true)

func has_back_door(gov:bool,kind:String) -> bool:
	return (gov and Career.Insider.helper(game,kind)!="") or (d.wins>=5 and game.reachable("hendra")=="" and (d.story.told.get("hendra",0)==1 or game.relation("hendra")>=40))

# Working under another firm's name, for a day.
func borrow_name(gov:bool,kind:String,why:String):
	var job=game.published(gov,1.0,kind)
	page("Belum memenuhi syarat",why)
	var info=Career.Insider.MODES.flag
	if d.wins>=3 and d.case.is_empty(): risky(info.name+"  •  "+Career.money(Career.Insider.fee(game,"flag",job))+"  •  "+info.detail,[info.proof,info.second],false,func(): result(Career.Insider.use(game,"flag",job),tender.bind(gov,kind)),borrow_name.bind(gov,kind,why))
	option("Kembali",market.bind(gov),true)

func react(id:String,index:int):
	var changes=[]
	var error=game.react(id,index,changes)
	if error!="":
		page("Belum bisa",error)
		option("Kembali",news,true)
		return
	postponed=false
	var event=Career.News.EVENTS[id]
	speech(Career.People.PEOPLE[event.who].name,event.choices[index][1]+("\n\n"+"  •  ".join(changes) if changes else ""))
	option("Lanjut",close,true)

func contacts(group=0):
	page("ChatKita  /  "+Career.People.GROUPS[group],"Relasi membuka kabar dan pelajaran. Relasi saja tidak menambah nilai tender.\nKontak bertambah saat kamu bertemu orang baru.")
	messages()
	var filled=[]
	for id in Career.People.PEOPLE:
		var person=Career.People.PEOPLE[id]
		if not game.acquainted(id): continue
		if not person.group in filled: filled.append(person.group)
		if person.group==group: option("%s  •  %s  •  %d"%[person.name,person.job,game.relation(id)],person_page.bind(id),false,"staf")
	for step in range(1,Career.People.GROUPS.size()):
		var next=(group+step)%Career.People.GROUPS.size()
		if not next in filled: continue
		option("Berikutnya  •  "+Career.People.GROUPS[next],contacts.bind(next),true)
		break
	option("Kembali",phone)

func person_page(id:String):
	var person=Career.People.PEOPLE[id]
	var value=game.relation(id)
	var gone=game.reachable(id)
	page(person.name+"  /  "+person.job,"Relasi %d/100, %s\nWatak: %s\nKepentingan: %s"%[value,Career.People.feeling(value),Career.People.character(person.honest) if value>=40 else "belum kamu kenal (relasi 40)",person.wants if value>=30 else "belum kamu kenal (relasi 30)"])
	if gone!="": label(list,gone,16).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	else:
		option("Mengobrol  •  1 jam",func(): result(game.meet(id),person_page.bind(id)),true)
		if person.has("news") or person.has("firm"): option("Tanya kabar tender" if value>=60 else "Tanya kabar tender  •  perlu relasi 60",ask_tip.bind(id))
		gift_options(id)
		if Career.Insider.OFFICERS.has(id): insider_options(id)
		if person.has("teach"): option("Belajar %s  •  %s"%[Career.Catalog.FIELDS[person.teach].to_lower(),"2 jam • %d energi"%game.effort(10) if value>=70 else "perlu relasi 70"],func(): result(game.lesson(id),person_page.bind(id)))
	if d.people.has(id):
		for line in d.people[id].log.slice(0,3): label(list,line,15).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	option("Kembali",contacts.bind(person.group))

func insider_options(id:String):
	var back=person_page.bind(id)
	var after=func(): page(Career.People.PEOPLE[id].name,game.message); option("Lanjut",back,true)
	if d.inside.ring.has(id):
		label(list,"Orang dalammu  •  utang budi %s%s"%[Career.money(d.inside.ring[id].owed),"  •  keponakannya kamu gaji" if d.inside.ring[id].nephew else ""],15,Color("a33226"))
		label(list,Career.Insider.nature(id).about+("" if Career.Insider.unwilling(game,id)=="" else " "+Career.Insider.unwilling(game,id)),14).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		option("Akhiri kerja sama  •  "+Career.money(Career.Insider.price_of_leaving(game)),carry.bind({"kind":"leave","who":id,"label":Career.People.PEOPLE[id].name,"amount":Career.Insider.price_of_leaving(game),"until":d.day+3},back),false,"tolak")
		return
	if not d.business or d.wins<1: return
	explain("pejabat")
	risky("Jamu makan  •  "+Career.money(Career.Insider.TREAT[d.tier])+"  •  1 jam",["Nota jamuan"],true,func(): result(Career.Insider.treat(game,id),after),back)
	if game.relation(id)>=60: risky("Ajak kerja sama dari dalam  •  1 jam",["Laporan "+Career.People.PEOPLE[id].name],false,func(): result(Career.Insider.recruit(game,id),after),back)

# ---- Bribes are carried to somebody's home.
# Officials live where their walk to work begins; the others get a residence
# near the part of town they belong to. Nobody lives in a shop.
var residences=[]
func find_doors():
	doors={}
	var used=[]
	for p in schedule.roster:
		var at=p.route.sample_baked(0)*Vector3(1,0,1)
		for id in Career.Insider.OFFICERS.keys()+["dimas"]:
			if Career.People.PEOPLE[id].name!=p.person[0]: continue
			doors[id]=at
			for site in city.kampung.sites:
				if Vector2(site.x-at.x,site.front+1-at.z).length()<.6 and not owned(site): used.append([id,site])
	# Nobody shares a house with an employee or lives in front of a shop.
	var taken=schedule.roster.map(func(p): return p.route.sample_baked(0))+Array(SPOTS)+homestead.DOORS.values()
	taken=taken.map(func(at): return Vector2(at.x,at.z))
	for id in Errand.LODGERS:
		var wish=Errand.LODGERS[id].near
		var best=null
		var least=INF
		for site in city.kampung.sites:
			var cell=Vector2i(roundi(site.x*2),roundi((site.front+.9)*2))
			var at=Vector2(site.x,site.front+.9)
			if site.w<5.5 or site.d<4.5 or owned(site) or not City.LIMIT.grow(-2).has_point(at): continue
			# A real house has a garden, and rather no shop next door.
			var cost=at.distance_to(wish)+(10.0 if site.w<7.5 and id in Errand.GRAND else 0.0)+maxf(0,7.0-site.d)*7
			for other in city.kampung.sites:
				if other.shops and other!=site and absf(other.front-site.front)<1 and absf(other.x-site.x)<(other.w+site.w)*.5+1: cost+=8
			# No pole or tree right in front of the gate.
			if city.trunks.any(func(trunk): return absf(trunk.x-site.x)<1.3 and absf(trunk.y-at.y)<2.2): cost+=12
			if cost>=least or taken.any(func(other): return other.distance_to(at)<9): continue
			if schedule.grid.is_point_solid(cell) or schedule.grid.get_point_path(Vector2i(0,1),cell).size()<2: continue
			best=site
			least=cost
		if best==null: continue
		taken.append(Vector2(best.x,best.front+.9))
		doors[id]=Vector3(roundi(best.x*2)*.5,0,roundi((best.front+.9)*2)*.5)
		used.append([id,best])
	for pair in used:
		var site=pair[1]
		var name_of={"wali":"Rumah Dinas Wali Kota","petugas":"Rumah Dinas"}.get(pair[0],"")
		var person=Career.People.PEOPLE.get(pair[0],{})
		veil.add(city.kampung.settle(site,name_of if name_of!="" else "Kel. "+person.name,pair[0] in Errand.GRAND,person.get("group",2)==2))
		residences.append(site)
		# The gang between two houses is part of the garden now.
		if not site.has("body"):
			site.body=obstacle(Vector3(site.x,2,site.front-site.d*.5),Vector3(site.w,4,site.d))
			var rect=Rect2i(Vector2i(roundi((site.x-site.w*.5)*2),roundi((site.front-site.d)*2)),Vector2i(roundi(site.w*2),roundi(site.d*2))).intersection(schedule.grid.region)
			site.cells=[]
			for x in range(rect.position.x,rect.end.x):
				for y in range(rect.position.y,rect.end.y):
					if not schedule.grid.is_point_solid(Vector2i(x,y)): site.cells.append(Vector2i(x,y))
			for cell in site.cells: schedule.grid.set_point_solid(cell)

func owned(site:Dictionary) -> bool: return site.lots.any(func(lot): return d.lots.has(lot.id))

# Another career may hold a building where a residence stands.
func make_room():
	if not residences.any(owned): return
	for site in residences:
		veil.walls=veil.walls.filter(func(wall): return wall.node!=site.villa)
		city.kampung.unsettle(site)
		if site.has("body"):
			site.body.free()
			site.erase("body")
			for cell in site.cells: schedule.grid.set_point_solid(cell,false)
	residences=[]
	find_doors()
	find_market()

# Every ordinary building with a door on the street where nobody of the story
# lives and no stop is in front of it.
func find_market():
	plots=[]
	var taken=doors.values()+Array(SPOTS)+homestead.DOORS.values()+schedule.roster.map(func(p): return p.route.sample_baked(0))
	for lot in city.kampung.lots:
		if taken.any(func(at): return Vector2(at.x-lot.at.x,at.z-lot.at.z).length()<3.2): continue
		var cell=Vector2i(roundi(lot.at.x*2),roundi(lot.at.z*2))
		if not schedule.grid.is_in_boundsv(cell) or schedule.grid.is_point_solid(cell) or schedule.grid.get_id_path(Vector2i(0,1),cell).is_empty(): continue
		var p=Vector2(lot.at.x,lot.at.z)
		# Stand on the walking grid, clear of poles and trees.
		lot.at=Vector3(cell.x*.5,0,cell.y*.5)
		lot.zone=City.zone(p)
		lot.address=city.street_name(p)
		lot.price=Lots.price(lot.kind,lot.w*lot.d,lot.floors,lot.zone)
		lot.x=p.x
		lot.z=p.y
		plots.append(lot)

# When the person is home today: [leaves, returns] in minutes.
func absence(who:String) -> Array:
	if Errand.LODGERS.has(who): return [0,0] if Errand.LODGERS[who].get("always",false) else [Errand.MORNING,Errand.EVENING]
	for p in schedule.roster:
		if p.person[0]==Career.People.PEOPLE[who].name: return [p.start,p.home]
	return [0,0]

func carry(e:Dictionary,back:Callable):
	if Errand.active(game):
		page("Satu amplop dulu","Kamu masih membawa %s untuk %s."%[Career.money(d.errand.amount),d.errand.label])
		option("Lihat tujuan",errand_page,true,"lokasi")
		option("Kembali",back)
		return
	var error=Errand.start(game,e.duplicate(true))
	if error!="":
		page("Belum bisa",error)
		option("Kembali",back,true)
		return
	postponed=false
	errand_page()

func home_note(e:Dictionary) -> String:
	var away_from=absence(e.who)
	if away_from[1]==0: return "Ia ada di rumah sepanjang hari."
	return "Ia ada di rumah mulai pukul %s."%schedule.clock(away_from[1])

func errand_page():
	if not Errand.active(game): return close()
	var e=d.errand
	page("Antar amplop","Uang seperti ini tidak dikirim lewat bank. Bawa sendiri ke rumah %s.\n%s"%[e.label,home_note(e)])
	facts([["uang",Career.money(e.amount),"Uang tunai"],["lokasi","%d m"%roundi(world_position().distance_to(spot(Errand.STOP))),"Jarak"],["hari","hari ini" if e.until<=d.day else "hari %d"%e.until,"Paling lambat"]])
	label(list,"Tetangga bisa melihatmu. Malam lebih sepi, dan kendaraan di depan rumah mudah diingat.",14).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	option("Berangkat sendiri  •  ikuti titik kuning",close,true,"lokasi")
	option("Naik ojek  •  risiko terlihat +10%",func():
		d.errand.ride=true
		travel(Errand.STOP))
	option("Urungkan  •  uangnya kembali",cancel_errand,false,"tolak")

func cancel_errand():
	Errand.drop(game)
	page("Diurungkan",game.message+(" Permintaannya masih menunggu jawaban." if not d.inside.mail.is_empty() else ""))
	option("Lanjut",close,true)

# A vehicle left in front of the house is easy to remember.
func parked_here() -> bool: return drive.body!=null and drive.body.visible and drive.body.global_position.distance_to(spot(Errand.STOP))<12

func doorstep():
	if not Errand.active(game): return close()
	var e=d.errand
	var hours=absence(e.who)
	if minutes()>=hours[0] and minutes()<hours[1]:
		page(Errand.home_name(e),"Pintunya terkunci. Tetangga bilang ia baru pulang sekitar pukul %s."%schedule.clock(hours[1]))
		option("Tunggu sampai "+schedule.clock(hours[1]),wait_here.bind(hours[1]),true)
		option("Kembali nanti",close)
		step_aside()
		return
	answer_door()
	page(Errand.home_name(e),"%s membuka pagar. Urusan seperti ini dibicarakan di dalam."%host_name(e))
	facts([["uang",Career.money(e.amount),"Di dalam amplop"],["audit","%d%%"%Errand.risk(game,parked_here()),"Risiko terlihat",Errand.risk(game,parked_here())]])
	label(list,Errand.reasons(game,parked_here()),14).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	option("Masuk ke rumah",enter_office.bind(Errand.STOP),true,"pintu")
	if d.hour<Errand.NIGHT: option("Tunggu sampai 19.00  •  lebih sepi",wait_here.bind(Errand.NIGHT*60),false,"hari")
	option("Kembali nanti",close)
	option("Urungkan  •  uangnya kembali",cancel_errand,false,"tolak")
	step_aside()

# In the living room, face to face.
func give():
	var who=host_name(guest)
	var person=Career.People.PEOPLE.get(guest.who,{})
	var heading=who+("  /  "+person.job if not person.is_empty() else "")
	if not Errand.active(game):
		speech(heading,"“Sudah, ya. Pulangnya jangan lewat depan pos ronda.”")
		option("Pamit",exit_office,true,"pintu")
		option("Tutup",close)
		look_past()
		return
	speech(heading,Errand.GREETINGS.get(guest.who,"“Duduk dulu. Di sini tidak ada yang mendengar.”"))
	facts([["uang",Career.money(d.errand.amount),"Di dalam amplop"],["audit","%d%%"%Errand.risk(game,parked_here()),"Risiko terlihat",Errand.risk(game,parked_here())]])
	option("Serahkan amplopnya",hand_over,true,"uang")
	option("Nanti dulu",close)
	option("Urungkan  •  uangnya kembali",cancel_errand,false,"tolak")
	look_past()

# The page covers the right side, so the room moves to the left.
func look_past():
	step_aside()
	if office is Residence: camera.position.x=Office.ORIGIN.x+3.6

# Out through the gate first; whatever the envelope was for comes after that.
func leave_home(next:Callable):
	if office and office.location==Errand.STOP:
		var before=telling
		telling=false
		exit_office()
		telling=before
	next.call()

func wait_here(until:int):
	wait_until(until)
	answer_door()
	light_up()
	doorstep()

func hand_over():
	var label_of=d.errand.label
	var door=spot(Errand.STOP)
	var taker=preload("res://src/portrait.gd").model_of(host_name(d.errand))
	var outcome=Errand.hand_over(game,parked_here())
	if outcome.error!="":
		page("Belum bisa",outcome.error)
		option("Kembali",close,true)
		return
	postponed=false
	if d.end!="": return ending()
	if office is Residence and outcome.end=="paid": office.lay_down()
	var first=outcome.end=="paid" and Story.answered(d)>=0 and not d.story.has("echo")
	if first: d.story.echo=d.day
	if first and staging and d.story.get("door",false): return play_scene(taker if taker!="" else "res://assets/staff/Character_32.glb",func(_answer): handed.call_deferred(outcome,label_of,door,true))
	handed(outcome,label_of,door,first)

func handed(outcome:Dictionary,label_of:String,door:Vector3,first:bool):
	page({"paid":"Amplop berpindah tangan","returned":"Amplop dikembalikan"}[outcome.end],game.message)
	if outcome.seen or outcome.end=="paid": label(list,"Tirai rumah sebelah bergerak. Kunjunganmu akan diingat." if outcome.seen else "Jalanan sepi. Tidak ada yang melihatmu masuk ke rumah %s."%label_of,15,Color("a33226") if outcome.seen else Color("1c7d47")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if first: label(list,Story.recall(d,2),16).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	option("Pamit" if office else "Lanjut",leave_home.bind({"offer":project,"grease":after_incident,"law":case_status if not d.case.is_empty() else risk_page}.get(outcome.kind,close)),true)
	look_past()
	if outcome.seen:
		# Whoever moved the curtain now stands in the street.
		var side=4.2 if office or door.x<player.position.x+2 else -4.2
		if office: guest.seen=door+Vector3(-side,.1,.9)
		else: host.watch(door+Vector3(-side,.1,.9),door)
		sound.play("awas",-6)

func ask_tip(id:String):
	page(Career.People.PEOPLE[id].name,game.tip(id))
	option("Kembali",person_page.bind(id),true)

func answer(beat:Dictionary,index:int):
	var error=Story.choose(game,beat,index)
	if error!="":
		page("Belum bisa",error)
		option("Kembali",tell.bind(true),true)
		return
	postponed=false
	speech(beat.who,beat.choices[index][1])
	option("Lanjut",close,true)

func journal():
	var number=Story.chapter(d)
	page("Cerita  /  "+d.name,Story.CHAPTERS[number]+"\n"+Story.aim(d))
	var lines=[]
	for beat in Story.BEATS:
		if beat.has("choices") and d.story.told.has(beat.id): lines.append(beat.who+"   •   "+beat.choices[d.story.told[beat.id]][0].get_slice("  •  ",0))
	if not lines.is_empty(): label(list,"Keputusanmu\n"+"\n".join(lines),16)
	var beat=Story.next(d)
	if beat!=null: option("Lanjutkan percakapan   •   "+beat.who,tell.bind(true),true)
	option("Kembali",close,beat==null)

func result(error,success=close):
	if error=="":
		success.call()
	else:
		page("Belum bisa",error)
		option("Rumah • Istirahat",home)
		option("Bank",bank)

func world_position() -> Vector3:
	return spot(office.location)+Vector3.UP*.12 if office else player.position

# The company office is not a stop on the map: it moves when the player moves.
func spot(k:int) -> Vector3:
	if k==Store.HOUSE: return SPOTS[1]
	if k==Errand.STOP: return doors.get(d.errand.get("who",guest.get("who","")),SPOTS[1])
	if k!=Store.OWN: return SPOTS[k]
	var door=homestead.DOORS[maxi(1,game.office_level())]
	return Vector3(door.x,0,door.z+.1)

func title_of(k:int) -> String:
	if k==Store.HOUSE: return Career.HOMES[game.home_level()].name
	if k==Errand.STOP: return Errand.home_name(d.errand if Errand.active(game) else guest)
	return TITLES[k] if k!=Store.OWN else "Kantor "+(d.name if d.name!="" else "Arka")

func enterable(k:int) -> bool:
	return (k==Errand.STOP and Errand.active(game)) or k==0 or k==Store.HOUSE or Office.STAFF.has(k) or Store.CLERKS.has(k) or Store.TINT.has(k) or (k==Store.OWN and game.office_level()>0)

# Whose living room the player stands in, also after the envelope is gone.
var guest={}
func enter_office(k:int):
	if office or not enterable(k) or d.end!="": return
	if drive.active: drive.drop()
	sound.play("pintu")
	if k==Errand.STOP: guest=d.errand.duplicate()
	office=Residence.new() if k==Errand.STOP else preload("res://src/canteen.gd").new() if k==0 else (Office.new() if Office.STAFF.has(k) else Store.new())
	office.position=Office.ORIGIN
	add_child(office)
	if k==Errand.STOP: office.receive(host_name(guest),title_of(k),guest.who in Errand.GRAND,Career.People.PEOPLE.get(guest.who,{}).get("honest",40))
	elif k==Store.HOUSE: office.furnish(k,title_of(k),game.home_level(),[d.wins])
	elif office is Store: office.furnish(k,title_of(k),game.office_level(),d.crew.map(func(member): return [member.id,Career.CREW[member.id].name,Career.ROLES[Career.CREW[member.id].role]]))
	else: office.arrange(k)
	sync_clock()
	street.process_mode=Node.PROCESS_MODE_DISABLED
	player.position=Office.ORIGIN+Office.ENTRY
	player.velocity=Vector3.ZERO
	$Player/Model.rotation.y=PI
	indoor_zoom=12.4
	address.text=title_of(k)
	guide(office.approach(player.position,1))
	update_camera(1.0)
	close()

func exit_office():
	if not office: return
	sound.play("pintu")
	player.position=landing(office.location)
	player.velocity=Vector3.ZERO
	$Player/Model.rotation.y=0
	remove_child(office)
	office.queue_free()
	office=null
	if guest.has("seen"): host.watch(guest.seen,player.position)
	guest={}
	street.process_mode=Node.PROCESS_MODE_INHERIT
	last_address=Vector2.INF
	refresh_exterior_hud()
	update_camera(1.0)
	close()

# Clerks, cars on display and the player's own staff.
func attend(k:int,index:int):
	if k==Store.HOUSE: return home()
	if index>=3: return offer_vehicle(office.display[index-3][0],close)
	if k==Store.WHOLESALE: return wholesaler()
	if k==Store.DEALER: return dealer()
	if Career.Goods.STORES.has(k): return shop_page(k)
	if k==26: return retail()
	for member in d.crew:
		if Career.CREW[member.id].name==office.crew(index)[0]:
			page(office.crew(index)[0]+"  /  "+office.crew(index)[1],Career.effect(member.id)+"\nGaji berikutnya hari %d."%member.due)
			option("Proyek aktif",tenders,true)
			option("Staf",crew)
			option("Selesai",close)
			return

# Goods for a contract, sold in the shop itself.
func counter_sale(shop:String,primary=true) -> bool:
	var q=game.shopping_for() if d.business else null
	if q==null or not shop in Career.Shop.sellers(game,q): return false
	option("Beli kebutuhan %s  •  %d dari %d barang  •  diskon 3%%"%[q.title,game.bought(q),game.basket(q).size()],func(): game.focus(q); shopping(shop),primary)
	return true

func wholesaler():
	page("Grosir Hemat","Barang murah dalam jumlah besar. Mutu 70, jadi periksa syarat kontrakmu dahulu.")
	if not counter_sale("hemat"): label(list,"Tidak ada kontrak yang barangnya dijual di sini.",16)
	option("Selesai",close)

func dealer():
	page("Arunika Motor","Kendaraanmu: %s\nUang pribadi %s\nKendaraan yang dibeli atau disewa langsung diantar ke rumah."%[holding("vehicle"),Career.money(d.cash)])
	for id in Career.VEHICLES:
		var item=Career.VEHICLES[id]
		if item.price>Career.VEHICLES[d.vehicle].price: choice("mobil",item.name,"beli %s  •  sewa %s"%[Career.Portal.short(item.price-Career.vehicle_value(d.vehicle)),Career.Portal.short(item.rent)],offer_vehicle.bind(id,dealer))
	if d.vehicle!="": option("Jual kendaraan  •  +"+Career.money(Career.vehicle_value(d.vehicle)),confirm_sale.bind(false))
	option("Selesai",close,true)

# ---- Shops of Pasar Baru
func shop_page(k:int):
	var Goods=Career.Goods
	page(TITLES[k],Goods.ABOUT[k])
	facts([["energi","%d/100"%d.energy,"Energi",d.energy],["stres","%d/100"%d.stress,"Stres",d.stress],["uang",Career.money(d.cash),"Uang pribadi"]])
	if Goods.SUPPLIER.has(k): counter_sale(Goods.SUPPLIER[k])
	for id in Goods.STORES[k]:
		var item=Goods.GOODS[id]
		if item.kind=="keep" and d.goods.have.has(id): label(list,item.name+"  •  sudah kamu punya",15,Color("1c7d47"))
		else: choice("toko" if item.kind!="eat" else "makan",item.name+"  •  "+Career.money(Goods.price(game,id)),Goods.describe(id),func(): result(Goods.buy(game,id,TITLES[k]),shop_page.bind(k)))
	if k==24 and d.goods.have.has("emas"): choice("jual","Jual 10 gram emas","+"+Career.money(Goods.resale(game,"emas")),func(): result(Goods.sell(game,"emas"),shop_page.bind(k)))
	option("Selesai",close,true)

func belongings(from=0):
	var Goods=Career.Goods
	page("Barangku","Belum ada. Toko-toko di Pasar Baru menjual hampir semua kebutuhan." if d.goods.have.is_empty() else "Pilih barang untuk menjualnya kembali.")
	facts([["tidur","−%d"%Goods.total(game,"calm"),"Stres tiap malam"],["energi","%d%%"%Goods.total(game,"lift"),"Hemat energi"],["staf","+%d"%Goods.total(game,"charm"),"Relasi per obrolan"]])
	var box=grid(3)
	var ids=d.goods.have.keys()
	for id in ids.slice(from,from+18):
		var item=Goods.GOODS[id]
		var b=button(box,item.name+("  × %d"%d.goods.have[id] if d.goods.have[id]>1 else ""),sell_good.bind(id))
		b.tooltip_text=Goods.describe(id)
	if ids.size()>18: option("Lainnya",belongings.bind(from+18 if from+18<ids.size() else 0))
	option("Kembali",home,true)

func sell_good(id:String):
	var Goods=Career.Goods
	page(Goods.GOODS[id].name,Goods.describe(id).capitalize()+"." if Goods.GOODS[id].kind!="gift" else "Berikan lewat ChatKita, di halaman orangnya.")
	option("Simpan",belongings,true)
	if Goods.resale(game,id)>0: option("Jual  •  +"+Career.money(Goods.resale(game,id)),func(): result(Goods.sell(game,id),belongings),false,"jual")

func gift_options(id:String):
	var back=person_page.bind(id)
	for item in ["parsel","bunga"]:
		if not d.goods.have.has(item): continue
		var hand=func(): result(Career.Goods.give(game,item,id),back)
		var name=Career.Goods.GOODS[item].name
		if Career.People.PEOPLE[id].group==2: risky("Beri "+name.to_lower(),["Nota pembelian"],true,hand,back)
		else: option("Beri %s  •  relasi +%d"%[name.to_lower(),Career.Goods.GOODS[item].bond],hand,false,"toko")
		return

# ---- The player's own shops
func retail():
	if d.end!="": return ending()
	if not d.business: return business()
	var Retail=Career.Retail
	var sum=0
	var top=0
	for line in d.retail.own:
		sum+=Retail.weekly(game,line)
		top=maxi(top,Retail.share(game,line))
	page("Toko milikku","Laba masuk setiap tujuh hari. Proyekmu mengambil barang dari toko sendiri dengan harga modal.")
	facts([["toko","%d dari 9"%Retail.count(game),"Toko"],["modal",Career.money(sum),"Perkiraan laba per minggu"],["usaha",Career.money(d.fund-game.reserved()),"Kas bebas"]])
	explain("toko")
	if d.tier<1: label(list,"Perlu usaha berkembang untuk membuka toko.",15,Color("a33226"))
	var box=grid(3)
	for line in Retail.LINES:
		var item=Retail.LINES[line]
		var step=Retail.level(game,line)
		var b=button(box,item.name+"\n"+("%s  •  %d%% pasar"%[Retail.LEVELS[step].name,Retail.share(game,line)] if step>0 else "buka Rp"+Career.Portal.short(Retail.price(line,1))),line_page.bind(line),step>0)
		beside(b,item.icon)
	if top>=Retail.RULE: label(list,"Kamu memonopoli %d bidang."%d.retail.own.keys().filter(func(line): return Retail.rules(game,line)).size(),15,Color("1c7d47"))
	option("Selesai" if office or not d.business else "Kembali",close if office else business,true)

func line_page(line:String):
	var Retail=Career.Retail
	var item=Retail.LINES[line]
	var step=Retail.level(game,line)
	var back=line_page.bind(line)
	page(item.name,"Memasok: "+", ".join(item.kinds.map(func(kind): return Catalog.JOBS[kind].title.to_lower()))+".")
	if step>0:
		facts([["toko","%d%%"%Retail.share(game,line),"Pangsa pasar",Retail.share(game,line)],["modal",Career.money(Retail.weekly(game,line)),"Laba per minggu"],["kirim",Career.money(d.retail.own[line].stock),"Stok untuk proyek"]])
		var row=grid(3)
		for i in 3: button(row,Retail.POLICY[i].name,func(): Retail.set_policy(game,line,i); back.call(),d.retail.own[line].policy==i)
		if Retail.greedy(game,line): label(list,"Monopoli dengan harga tinggi. Laba hampir dua kali lipat, tetapi warga mengeluh dan Komisi bisa datang.",14,Color("a33226")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		elif Retail.rules(game,line): label(list,"Monopoli. Pesaing tendermu membeli barang darimu, jadi tawaran mereka lebih mahal 8%.",14,Color("1c7d47")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if step<3:
		var next=Retail.LEVELS[step+1]
		var error=Retail.closed(game,line)
		if error!="": label(list,"%s: %s"%[next.name,error.to_lower()],15,Color("a33226"))
		else: choice("toko",("Buka " if step==0 else "Perbesar jadi ")+next.name.to_lower()+"  •  "+Career.money(Retail.upgrade_price(game,line)),"hemat %d%%, nilai tender +%s"%[roundi(100-next.rate*100),str(2.5*(step+1)).trim_suffix(".0").replace(".",",")],func(): result(Retail.open(game,line),func(): settle_in(); back.call()),step==0)
	for id in item.rivals:
		var name=Career.Shop.SHOPS[id].name
		if id in d.retail.bought: label(list,name+"  •  milikmu",15,Color("1c7d47"))
		else: choice("staf",name,"pesaing"+(", pelanggannya menjauh" if d.retail.smear.get(id,0)>d.day else ""),rival_page.bind(line,id))
	if step>0:
		explain("monopoli")
		choice("jual","Jual toko","+"+Career.money(Retail.resale(game,line)),func():
			page("Jual "+item.name.to_lower()+"?","Kamu menerima %s. Pesaing yang sudah kamu beli ikut terjual."%Career.money(Retail.resale(game,line)))
			option("Batal",back,true)
			option("Ya, jual",func(): result(Retail.sell(game,line),func(): settle_in(); retail())))
	option("Kembali",retail)

func rival_page(line:String,id:String):
	var Retail=Career.Retail
	var back=rival_page.bind(line,id)
	var done=line_page.bind(line)
	var blocked=Retail.not_for_sale(game,line,id)
	page(Career.Shop.SHOPS[id].name,("Pemiliknya Hendra, jadi harganya lebih mahal.\n" if Career.Shop.SHOPS[id].get("owner","")=="hendra" else "")+(blocked if blocked!="" else "Kalau kamu membelinya, pelanggannya jadi milikmu dan harga belanjamu di sana turun 15%."))
	if blocked=="": choice("modal","Beli usahanya",Career.money(Retail.takeover_price(line,id)),func(): result(Retail.acquire(game,line,id),done),true)
	if Retail.level(game,line)>0: risky("Sebar kabar bohong  •  "+Career.money(Retail.smear_cost(line)),["Mutasi kas","Keterangan pemilik "+Career.Shop.SHOPS[id].name],false,func(): result(Retail.smear(game,line,id),done),back)
	option("Kembali",done,blocked!="")

func workplace():
	page(title_of(Store.OWN),Career.OFFICES[game.office_level()].name)
	facts([["kantor","%d"%game.desks(),"Meja"],["tender","%d dari %d"%[game.active().size(),game.slots()],"Proyek aktif"],["staf","%d orang"%d.crew.size(),"Staf"]])
	option("Proyek aktif",tenders,true)
	option("Kelola usaha",business)
	option("Sewa atau jual kantor",premises)
	option("Selesai",close)

func converse(index:int):
	var k=office.location
	if k==Errand.STOP: return give()
	if office is Store: return attend(k,index)
	if k==0:
		var diner=office.diners[index-3].profile
		game.known(diner.person[0].to_lower())
		page(diner.person[0]+"  /  "+TITLES[diner.office],"“Saya sedang makan siang. Sampai jumpa di kantor pukul "+schedule.clock(diner.back)+", ya.”")
		option("Selamat makan!",close,true)
		return
	var p=schedule.roster[(k-2)*2+index]
	if p.state!=schedule.WORK:
		var next=p.arrival if minutes()<p.arrival or minutes()>=p.finish else p.back
		page(p.person[0]+"  /  "+p.state,"Ada di kantor "+("besok " if minutes()>=p.finish else "")+"pukul "+schedule.clock(next)+".")
		if next>minutes(): option("Tunggu sampai "+schedule.clock(next),wait_until.bind(next),true)
		option("Jadwal pegawai",timetable.bind(floori((k-2)/3.0)))
		option("Layanan cepat",open_service.bind(k))
		return
	var person=Office.STAFF[k][index]
	if person[0].to_lower() in d.inside.jailed:
		page(person[0]+"  /  "+person[1],"Mejanya disegel. "+game.reachable(person[0].to_lower()))
		option("Layanan cepat",open_service.bind(k))
		option("Selesai",close,true)
		return
	game.known(person[0].to_lower())
	var heading=person[0]+"  /  "+person[1]
	if index==0:
		var welcome={
			2:"Pesanan cetak sudah siap. Bisa bantu saya mengemasnya?",
			3:"Saya menangani penawaran swasta di PT Arunika. Mau melihat paket yang dibuka hari ini?",
			4:"Selamat datang di Balai Kota. Saya bisa membantu Anda mengikuti tender pemerintah.",
			5:"Ada permintaan pemberian di luar kontrak? Saya bisa menerima laporan saat penawaran masih aktif.",
			6:"Kami sedang mencari pemasok perlengkapan sekolah. Mari periksa persyaratannya.",
			7:"Saya menangani pengadaan alat kesehatan untuk puskesmas.",
			8:"Ada paket perawatan jalan kota. Saya bisa menunjukkan syarat dan pagunya.",
			9:"Saya bisa membantu Anda memeriksa saldo atau menyetor modal ke rekening usaha.",
			10:"Saya bisa membantu Anda mendaftarkan usaha dan memeriksa statusnya."
		}
		page(heading,welcome[k])
		var actions={2:"Ambil pekerjaan",3:"Lihat tender swasta",4:"Lihat tender pemerintah",5:"Layanan pengaduan",6:"Tender pendidikan",7:"Tender kesehatan",8:"Tender pekerjaan umum",9:"Layanan teller",10:"Layanan perizinan"}
		option(actions[k],market.bind(k==4) if k in [3,4] else open_service.bind(k),true)
	elif k==2 or k==3:
		page(heading,"Ada proyek yang perlu ditangani?" if not d.project.is_empty() else "Belum ada kontrak aktif. Saya bisa membantu Anda mencari pekerjaan." )
		if not d.project.is_empty(): option("Buka proyek",project,true)
		elif k==2: option("Pesanan cetak",open_service.bind(2),true)
		else: option("Bursa tender",tenders,true)
	elif k==5:
		page(heading,"Integritas %d/100  •  Putusan bersalah %d/2\nTolak permintaan ilegal atau laporkan sebelum menentukan sikap. Dua putusan bersalah mengakhiri karier."%[d.integrity,d.cases])
		if not d.case.is_empty(): option("Status perkara",case_status,true)
		if game.seek("offer"): option("Tinjau permintaan",project,true)
		else: option("Periksa transaksi",bank,true)
	elif k==9:
		page(heading,"Kekayaan bersih Anda %s. Saldo pribadi %s dan rekening usaha %s."%[Career.money(game.wealth()),Career.money(d.cash),Career.money(d.fund)])
		option("Mutasi rekening",bank,true)
	elif k==10:
		page(heading,"Usaha Anda sudah terdaftar. Saya bisa membantu Anda mengelola staf dan modal." if d.business else "Biaya pendaftaran Rp50.000. Siapkan modal awal, satu jam dan lima energi.")
		option("Kelola usaha" if d.business else "Daftar usaha",business,true)
	else:
		var eligible=d.business and game.barrier()==""
		var desk_info={4:"Verifikasi pengadaan pemerintah",6:"Berkas pengadaan sekolah",7:"Berkas alat kesehatan",8:"Berkas perawatan jalan"}
		page(heading,desk_info[k]+"\n"+("Persyaratan terpenuhi." if eligible else (game.barrier() if d.business else "Perlu usaha terdaftar."))+"\nProyek lunas %d  •  Reputasi %d"%[d.wins,d.rep])
		if eligible: option("Lanjut ke pengadaan",open_service.bind(k),true)
		elif not d.business: option("Daftarkan usaha",business,true)
		else: option("Cari tender swasta",market.bind(false),true)
	option("Kenal lebih dekat  •  relasi %d"%game.relation(person[0].to_lower()),person_page.bind(person[0].to_lower()))
	option("Selesai",close)

func visit(k):
	open_service(k)
	if k!=Errand.STOP and enterable(k) and d.end=="" and not office:
		var enter=option("Masuk  •  "+title_of(k),enter_office.bind(k),true)
		list.move_child(enter,1)

func open_service(k):
	if d.end!="": return ending()
	if k==Errand.STOP: return doorstep()
	if k==5:
		page("Komisi Integritas","Integritas %d/100  •  Putusan bersalah %d/2\nLaporkan permintaan pemberian saat penawaran masih aktif. Pemeriksaan laporan memerlukan satu jam."%[d.integrity,d.cases])
		if not d.case.is_empty(): option("Status perkara",case_status,true)
		if game.seek("offer"): option("Laporkan permintaan • 1 jam",decide.bind(1),true)
		elif not d.project.is_empty(): option("Lihat status proyek",tenders)
		else: option("Lihat riwayat transaksi",bank)
		return
	if k in [6,7,8]:
		var names=Catalog.SERVICES[k].map(func(kind): return Catalog.JOBS[kind].title)
		page(TITLES[k],", ".join(names)+"\nTender pemerintah • Minimal 1 proyek lunas dan reputasi 10.\nReputasi saat ini %d  •  Lunas %d"%[d.rep,d.wins])
		option("Lihat tender",market.bind(true,Catalog.SERVICES[k]),true)
		return
	if k==11: return depot()
	if k==Store.WHOLESALE: return wholesaler()
	if k==Store.DEALER: return dealer()
	if Career.Goods.STORES.has(k): return shop_page(k)
	if k in [26,27]: return retail()
	if k==Store.OWN: return workplace()
	if k==9: return bank()
	if k==10: return business()
	if k==1: return home()
	if k>=3:
		if not d.business: return business()
		page(TITLES[k],"Lelang pemerintah diumumkan di situs e-Proyek." if k==4 else "Pekerjaan swasta diumumkan di situs BizMarket.")
		if not d.project.is_empty(): option("Lihat proyek aktif",tenders)
		option("Lihat tender",market.bind(k==4),true)
		return
	var n=1 if k==0 else 2
	page(TITLES[k],Story.shop(k,d))
	option("Kerja %d jam  •  %d energi  •  +%s"%[n*2,game.effort(n*15),Career.money(75000*n)],func(): result(game.work(n)),true)
	if k==0: option("Makan",meals)
	if k==2: counter_sale("rani",false)
	option("Pulang",home)

# The industrial quarter: honest work, missing stock and two builders.
func depot():
	var short_of=game.seek_event("stock")
	page("Gudang Karya","Kawasan industri di tepi sungai. Truk bongkar muat sejak pagi."+("\nStok untuk %s ada di rak belakang."%short_of.title if not short_of.is_empty() else ""))
	if not short_of.is_empty(): option("Ambil stok sendiri  •  2 jam  •  %d energi  •  tanpa biaya tambahan"%game.effort(10),func(): result(game.fetch_stock(),func(): game.focus(short_of); project()),true)
	option("Angkut barang 4 jam  •  %d energi  •  +%s"%[game.effort(30),Career.money(150000)],func(): result(game.work(2,false),depot),short_of.is_empty())
	counter_sale("karya",false)
	for id in ["karto","hadi"]:
		var person=Career.People.PEOPLE[id]
		option("Bicara dengan %s  •  %s"%[person.name,person.job],greet.bind(id))
	option("Pulang",home)

func greet(id:String):
	var fresh=not game.acquainted(id)
	game.known(id)
	if fresh: game.bond(id,0,"Bertemu di Gudang Karya")
	person_page(id)

func objective():
	if d.end!="": return ending()
	if Errand.active(game): return errand_page()
	if d.arrears>0: return loan()
	if handle(): return
	if d.business and game.active().size()>=game.slots(): return tenders()
	if goal().size()>2: return goal()[2].call()
	if goal()[0]==-1: return business()
	travel(goal()[0])

# Map icons and mission targets stay on their original coordinates.
# Set passengers down behind the curb, outside the eastbound lane.
func landing(k:int) -> Vector3:
	return spot(k)+Vector3(0,.12,-.92 if k<3 else 0.0)

func travel(k):
	if office: exit_office()
	drive.drop()
	player.position=landing(k)
	update_camera(1.0)
	refresh_exterior_hud()
	visit(k)

func show_note(value:String):
	game.message=value
	update_ui()

func mount():
	if drive.active:
		if not drive.leave(): show_note("Belum ada ruang untuk turun.")
	elif overlay.visible or drive.near():
		close()
		if not overlay.visible: drive.enter()
	if not overlay.visible: refresh_exterior_hud()

# The home screen. Two markets, two icons: public tenders and private ones.
func phone():
	page("Ponsel  /  Beranda","")
	facts([["reputasi",str(d.rep),"Reputasi",d.rep],["integritas",str(d.integrity),"Integritas",d.integrity],["stres",str(d.stress),"Stres",d.stress]])
	if d.cases>0: label(list,"Catatan hukum: %d dari 2 putusan bersalah. Satu lagi mengakhiri karier."%d.cases,14,Color("a33226")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	messages()
	var grid=GridContainer.new()
	grid.columns=3
	for gap in ["h_separation","v_separation"]: grid.add_theme_constant_override(gap,8)
	list.add_child(grid)
	var waiting=waiting_messages()
	app(grid,"ChatKita",contacts,str(waiting) if waiting else "")
	app(grid,"e-Proyek",market.bind(true),"" if d.business and game.barrier()=="" else "×")
	app(grid,"BizMarket",market.bind(false),"" if d.business else "×")
	app(grid,"BankKu",bank,"!" if d.arrears>0 else "")
	app(grid,"CompanyOS",business)
	app(grid,"Kalender",calendar)
	if d.election.stage!="": option("Pemilihan wali kota  •  "+("hari %d"%d.election.vote if d.election.stage=="campaign" else Career.Election.name_of(d.election.mayor)),election,false,"suara")
	if not d.business: label(list,"e-Proyek dan BizMarket terbuka setelah usahamu terdaftar.",15)
	elif game.barrier()!="": label(list,"e-Proyek terkunci: "+game.barrier(),15).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	option("Ojek Arunika  •  perjalanan cepat gratis",ride,true)
	option("Rumah dan kendaraan",assets)
	option("Cerita  •  "+Story.CHAPTERS[Story.chapter(d)].get_slice("  •  ",1),journal)
	option("Buku Panduan  •  cara bermain",handbook,false,"buku")

func app(grid:GridContainer,key:String,fn:Callable,badge=""):
	var tile=button(grid,"",fn)
	tile.custom_minimum_size=Vector2(0,88*settings.text)
	tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var icon=preload("res://src/app_icon.gd").new()
	icon.key=key
	icon.badge=badge
	icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	tile.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_top=9*settings.text
	icon.offset_bottom=-31*settings.text
	var name_tag=label(tile,key,16)
	name_tag.mouse_filter=Control.MOUSE_FILTER_IGNORE
	name_tag.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	name_tag.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	name_tag.grow_vertical=Control.GROW_DIRECTION_BEGIN
	name_tag.offset_bottom=-3

# Conversations that wait for an answer.
func messages():
	if Errand.active(game): option("Antar amplop  •  "+Errand.home_name(d.errand),errand_page,true,"lokasi")
	if not open_letters().is_empty(): option("Pesan penting",letter,true,"audit")
	if d.news.id!="": option("Pesan dari "+Career.People.PEOPLE[Career.News.EVENTS[d.news.id].who].name,news,true)
	var beat=Story.next(d)
	if beat!=null: option("Pesan dari "+beat.who.get_slice(",",0),tell.bind(true),true)
	if game.seek("offer"): option("Pesan tentang penawaranmu",handle,true)

func ride():
	page("Ojek Arunika","Pilih tujuan untuk perjalanan cepat gratis.")
	for k in range(5): option(TITLES[k],travel.bind(k),false,"lokasi")
	option("Peta kota  •  semua tempat",open_map,true)
	option("Kembali",phone)

static func event_sign(text:String) -> String:
	for pair in [["Hasil","tender"],["Tenggat","jam"],["Inspeksi","audit"],["Pelunasan","uang"],["Angsuran","pinjaman"],["Gaji","staf"],["Sewa","rumah"],["Batas","pinjaman"],["Pajak","buku"],["Retensi","kantor"],["Putusan","audit"],["Tender","tender"]]:
		if text.begins_with(pair[0]): return pair[1]
	return "hari"

# Four weeks from the start of this one, with a sign on every day that matters.
func month(entries:Array):
	var sheet=GridContainer.new()
	sheet.columns=7
	for gap in ["h_separation","v_separation"]: sheet.add_theme_constant_override(gap,5)
	list.add_child(sheet)
	var first=floori((d.day-1)/7.0)*7+1
	for day in range(first,first+28):
		var today=day==d.day
		var here=entries.filter(func(entry): return entry[0]==day or today and entry[0]<day)
		var cell=PanelContainer.new()
		var back=style(GOLD if today else (Color("fffaf0") if day>d.day else Color("eadbb8")))
		back.shadow_size=0
		back.set_corner_radius_all(7)
		for side in ["left","right"]: back.set("content_margin_"+side,7)
		for side in ["top","bottom"]: back.set("content_margin_"+side,4)
		cell.add_theme_stylebox_override("panel",back)
		cell.custom_minimum_size=Vector2(68,40)*settings.text
		cell.tooltip_text="\n".join(here.map(func(entry): return entry[1]))
		sheet.add_child(cell)
		var row=HBoxContainer.new()
		row.add_theme_constant_override("separation",3)
		row.mouse_filter=Control.MOUSE_FILTER_IGNORE
		cell.add_child(row)
		var number=label(row,str(day),14,INK if day>=d.day else Color("8a7f66"))
		number.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		for entry in here.slice(0,2): row.add_child(Icon.new(event_sign(entry[1]),Color("a33226") if entry[0]<=d.day else Color("17675a"),15*settings.text))

func calendar():
	var list_of=game.agenda()
	page("Kalender","Hari ini hari %d. Tender yang terbit hari ini tutup pukul 23.00."%d.day)
	month(list_of)
	if list_of.is_empty(): label(list,"Belum ada tenggat atau pembayaran.",16)
	for entry in list_of.slice(0,5):
		var left=entry[0]-d.day
		var row=HBoxContainer.new()
		row.add_theme_constant_override("separation",10)
		list.add_child(row)
		var tint=Color("a33226") if left<=0 else INK
		row.add_child(Icon.new(event_sign(entry[1]),tint,20*settings.text))
		var what=label(row,entry[1],15,tint)
		what.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		what.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		label(row,"lewat %d hari"%-left if left<0 else ("hari ini" if left==0 else ("besok" if left==1 else "%d hari lagi"%left)),14,tint)
	if list_of.size()>5: label(list,"dan %d lagi"%(list_of.size()-5),14,Color("566a78"))
	option("Jadwal pegawai  [J]",timetable)
	option("Kembali",phone,true)

func home():
	page("Rumah",("Stres tinggi: kerja butuh energi 25% lebih.\n" if d.stress>=80 else "")+("Tidur hanya bisa di rumah. Pulang sebelum pukul 23.00 supaya energimu penuh besok." if at_home() else "Kamu sedang di luar. Tidur dan istirahat hanya bisa di rumah."))
	facts([["energi","%d/100"%d.energy,"Energi",d.energy],["stres","%d/100"%d.stress,"Stres",d.stress]])
	if not at_home(): choice("tidur","Pulang naik ojek","gratis, lalu tidur",travel.bind(1),true)
	else: choice("tidur","Tidur sampai besok","energi penuh  •  stres −%d"%(Career.HOMES[game.home_level()].calm+Career.Goods.total(game,"calm")),sleep_day,true)
	if at_home(): choice("istirahat","Istirahat satu jam","+%d energi"%Career.HOMES[game.home_level()].rest,rest)
	if not office:
		choice("pintu","Masuk rumah",Career.HOMES[game.home_level()].name.to_lower(),enter_office.bind(Store.HOUSE))
		choice("mobil","Naik "+drive.label(),"tombol F",func(): drive.drop(); mount())
	choice("rumah","Rumah dan kendaraan","beli, sewa, jual",assets)
	choice("toko","Barangku","%d barang"%d.goods.have.size(),belongings)
	choice("bank","Bank","saldo dan transaksi",bank)

func assets():
	page("Rumah dan kendaraan","")
	facts([["rumah",Career.offer("home",game.home_level()).name,tenure("home")],["mobil",Career.offer("vehicle",game.ride()).name,tenure("vehicle")],["uang",Career.money(d.cash),"Uang pribadi"],["usaha",Career.money(game.spare()),"Laba yang bisa ditarik"]],2)
	for level in range(d.home+1,Career.HOMES.size()): choice("rumah",Career.HOMES[level].name,"beli %s  •  sewa %s"%[Career.Portal.short(Career.HOMES[level].price-Career.home_value(d.home)),Career.Portal.short(Career.HOMES[level].rent)],offer_home.bind(level))
	choice("mobil","Arunika Motor","beli atau sewa kendaraan",func(): travel(Store.DEALER); visit(Store.DEALER))
	if d.rents.has("vehicle"): choice("kembali","Berhenti menyewa",Career.VEHICLES[d.rents.vehicle.id].name.to_lower(),func(): result(game.end_rent("vehicle"),moved))
	if homestead.car: choice("mobil","Lihat mobil","di belakang rumah",visit_car)
	if d.home>0: choice("jual","Jual rumah","+"+Career.money(Career.home_value(d.home)),confirm_sale.bind(true))
	if d.vehicle!="": choice("jual","Jual kendaraan","+"+Career.money(Career.vehicle_value(d.vehicle)),confirm_sale.bind(false))
	choice("kantor","Kantor usaha",Career.OFFICES[game.office_level()].name.to_lower(),premises)
	choice("bank","Bank","tarik laba",bank)
	choice("kembali","Kembali","",home)

func tenure(kind:String) -> String:
	var id={"home":game.home_level(),"vehicle":game.ride(),"office":game.office_level()}[kind]
	if d.rents.has(kind) and d.rents[kind].id==id: return "Sewa, bayar hari %d"%d.rents[kind].due
	return "Milik sendiri" if Career.offer(kind,id).price>0 else {"home":"Tempat tinggal","vehicle":"Kendaraan","office":"Kantor"}[kind]

# "Rumah sendiri", with how it is held.
func holding(kind:String) -> String:
	var id={"home":game.home_level(),"vehicle":game.ride(),"office":game.office_level()}[kind]
	var name_of=Career.offer(kind,id).name
	if d.rents.has(kind) and d.rents[kind].id==id: return "%s (sewa, bayar hari %d)"%[name_of,d.rents[kind].due]
	return name_of+(" (milik sendiri)" if Career.offer(kind,id).price>0 else "")

# After a deal in the showroom the car is at home, and so is the player.
func arrival(back:Callable) -> Callable: return back if back==premises else assets

# Rent, or stop renting, on the page of one offer.
func lease(kind:String,id,back:Callable):
	var item=Career.offer(kind,id)
	if d.rents.has(kind) and d.rents[kind].id==id: option("Berhenti menyewa",func(): result(game.end_rent(kind),moved.bind(arrival(back))))
	else: option("Sewa  •  %s per minggu"%Career.money(item.rent),func(): result(game.rent(kind,id),moved.bind(arrival(back))))
	option("Kembali",back)

func offer_home(level:int):
	var item=Career.HOMES[level]
	page(item.name,"")
	facts([["uang",Career.money(item.price),"Harga"],["jual",Career.money(Career.home_value(level)),"Nilai jual kembali"],["tidur","−%d stres"%item.calm,"Tidur"],["istirahat","+%d energi"%item.rest,"Istirahat 1 jam"]],2)
	if d.home>0: label(list,"Rumah lamamu ditukar senilai %s."%Career.money(Career.home_value(d.home)),14)
	label(list,"Uang sewa dibayar di muka setiap 7 hari dan tidak kembali.",14)
	option("Beli  •  "+Career.money(item.price-Career.home_value(d.home)),func(): result(game.buy_home(level),moved),true)
	lease("home",level,assets)

func offer_vehicle(id:String,back:Callable=assets):
	var item=Career.VEHICLES[id]
	page(item.name,"")
	facts([["uang",Career.money(item.price),"Harga"],["jual",Career.money(Career.vehicle_value(id)),"Nilai jual kembali"],["jam","%d jam"%item.hours,"Waktu mengirim"],["energi",str(item.energy),"Energi mengirim"]],2)
	if d.vehicle!="": label(list,"Kendaraan lamamu ditukar senilai %s."%Career.money(Career.vehicle_value(d.vehicle)),14)
	label(list,"Uang sewa dibayar di muka setiap 7 hari dan tidak kembali.",14)
	option("Beli  •  "+Career.money(item.price-Career.vehicle_value(d.vehicle)),func(): result(game.buy_vehicle(id),moved),true)
	lease("vehicle",id,back)

# ---- Buildings of the business
func estates():
	if d.end!="": return ending()
	if not d.business: return business()
	page("Properti","Beli atau sewa bangunan di mana saja di kota, beri nama, lalu jadikan usaha. Hasilnya masuk setiap tujuh hari.")
	var sum=0
	for lot in d.lots.values(): sum+=Lots.weekly(lot)-(0 if lot.own else lot.rent)
	facts([["rumah","%d dari %d"%[Lots.count(game),Lots.LIMIT[d.tier]],"Properti"],["modal",Career.money(sum),"Perkiraan hasil per minggu"],["usaha",Career.money(maxi(0,d.fund-game.reserved())),"Kas bebas"]])
	for id in d.lots:
		var lot=d.lots[id]
		choice("rumah" if lot.kind=="rumah" else "toko",Lots.title(lot).capitalize() if lot.name=="" else lot.name,"%s  •  %s"%[Lots.USES[lot.use].name.to_lower(),"milik sendiri" if lot.own else "sewa, bayar hari %d"%lot.due],own_lot.bind(id))
	choice("lokasi","Cari ruko","kafe, laundry",listings.bind("ruko",0))
	choice("lokasi","Cari rumah","kontrakan, kos, warung",listings.bind("rumah",0))
	choice("kembali","Kembali","",business,true)

const SHEET=6
func listings(kind:String,sheet:int):
	var offers=plots.filter(func(lot): return lot.kind==kind and not d.lots.has(lot.id))
	offers.sort_custom(func(a,b): return a.price<b.price if a.price!=b.price else a.id<b.id)
	# Several buildings in one street at one price are one line.
	var seen={}
	var total=offers.size()
	offers=offers.filter(func(lot):
		var line=[lot.address,lot.zone,lot.price]
		if seen.has(line): seen[line]+=1; return false
		seen[line]=1
		return true)
	page("Ruko di pasaran" if kind=="ruko" else "Rumah di pasaran","%d bangunan, dari yang termurah. Datangi dulu sebelum membayar."%total)
	for lot in offers.slice(sheet*SHEET,(sheet+1)*SHEET):
		choice("lokasi",lot.address,"%sRp%s  •  sewa Rp%s"%["%d unit  •  "%seen[[lot.address,lot.zone,lot.price]] if seen[[lot.address,lot.zone,lot.price]]>1 else "",Career.Portal.short(lot.price),Career.Portal.short(Lots.rent(lot.price))],travel_to.bind(lot))
	var row=grid(2)
	if sheet>0: button(row,"‹  Lebih murah",listings.bind(kind,sheet-1))
	if (sheet+1)*SHEET<offers.size(): button(row,"Lebih mahal  ›",listings.bind(kind,sheet+1))
	choice("kembali","Kembali","",estates,true)

func travel_to(lot:Dictionary):
	if office: exit_office()
	drive.drop()
	player.position=Vector3(lot.at.x,.12,lot.at.z)
	update_camera(1.0)
	refresh_exterior_hud()
	lot_page(lot)

func lot_page(lot:Dictionary):
	if d.end!="": return ending()
	if d.lots.has(lot.id): return own_lot(lot.id)
	if not d.business:
		page(lot.kind.capitalize()+" ini dijual","Properti dibeli atas nama usaha. Daftarkan usahamu dahulu di Bank Arunika atau lewat menu Usaha.")
		option("Tutup",close,true)
		return
	page("%s, %s"%[lot.kind.capitalize(),lot.address],"%d m², %d lantai%s. Dibayar dari kas usaha."%[roundi(lot.w*lot.d*lot.floors),lot.floors,", "+lot.zone if lot.zone!="" else ""])
	facts([["uang",Career.money(lot.price),"Harga beli"],["hari",Career.money(Lots.rent(lot.price)),"Sewa per minggu"],["usaha",Career.money(maxi(0,d.fund-game.reserved())),"Kas bebas"]])
	var error=Lots.closed(game)
	if error!="": label(list,error,15,Color("a33226")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	else:
		choice("rumah","Beli",Career.money(lot.price)+", bisa dijual lagi 95%",func(): result(Lots.take(game,lot,true),name_lot.bind(lot.id)),true)
		choice("hari","Sewa",Career.money(Lots.rent(lot.price))+" di muka setiap 7 hari",func(): result(Lots.take(game,lot,false),name_lot.bind(lot.id)))
	option("Tutup",close)
	step_aside()

func name_lot(id:String):
	settle_in()
	var lot=d.lots[id]
	page("Beri nama","Nama ini terpasang di papan bangunan dan terlihat di peta.")
	var field=LineEdit.new()
	field.text=lot.name if lot.name!="" else ("Ruko " if lot.kind=="ruko" else "Rumah ")+(d.name if d.name!="" else "Arka")
	field.max_length=Lots.LETTERS
	field.custom_minimum_size.y=42
	field.add_theme_font_size_override("font_size",roundi(18*settings.text))
	field_style(field)
	list.add_child(field)
	var accept=func():
		Lots.christen(game,id,field.text)
		settle_in()
		own_lot(id)
	field.text_submitted.connect(func(_text): accept.call())
	option("Simpan nama",accept,true)
	field.grab_focus()
	field.select_all()

func own_lot(id:String):
	if not d.lots.has(id): return estates()
	var lot=d.lots[id]
	var back=own_lot.bind(id)
	page(Lots.title(lot).capitalize() if lot.name=="" else lot.name,"%s di %s. %s."%[lot.kind.capitalize(),lot.address,"Milik usahamu" if lot.own else "Disewa, bayar %s pada hari %d"%[Career.money(lot.rent),lot.due]])
	facts([["toko",Lots.USES[lot.use].name,"Dipakai untuk"],["modal",Career.money(Lots.weekly(lot)-(0 if lot.own else lot.rent)),"Perkiraan per minggu"],["buku",Career.money(lot.last),"Hasil terakhir"]])
	var row=grid(3)
	for use in Lots.USES:
		if use=="" or not lot.kind in Lots.USES[use].kinds or (use=="sewa" and not lot.own): continue
		var cost=Lots.setup(lot,use)
		var b=button(row,Lots.USES[use].name+"\n"+("dipakai sekarang" if use==lot.use else ("tanpa modal" if cost==0 else "modal Rp"+Career.Portal.short(cost))),func(): result(Lots.put_to_use(game,id,use),back),use==lot.use)
		b.tooltip_text="Sekitar %s per minggu, %s"%[Career.money(Lots.round_to(lot.price*Lots.USES[use].rent,1000)),Lots.USES[use].note]
	choice("buku","Ganti nama","",name_lot.bind(id))
	if not lot.own: choice("rumah","Beli bangunan ini",Career.money(lot.price),func(): result(Lots.buy_leased(game,id),back))
	if Vector2(player.position.x-lot.x,player.position.z-lot.z).length()>6 or office: choice("lokasi","Pergi ke sana","naik ojek gratis",func(): travel_to({"id":id,"at":Vector3(lot.x,0,lot.z)}))
	choice("jual","Jual" if lot.own else "Berhenti menyewa","+"+Career.money(Lots.resale(lot)) if lot.own else "kunci dikembalikan",func():
		page("Lepaskan "+Lots.title(lot)+"?","Kamu menerima %s."%Career.money(Lots.resale(lot)) if lot.own else "Uang sewa dan modal usaha yang sudah dibayar tidak kembali.")
		option("Batal",back,true)
		option("Ya, lepaskan",func(): result(Lots.leave(game,id),func(): settle_in(); estates())))
	choice("kembali","Semua properti","",estates)
	option("Tutup",close,true)

func premises():
	if not d.business: return business()
	page("Kantor usaha","Setiap meja menambah satu slot proyek, sebatas tingkat usahamu, dan satu tenaga untuk tender pemerintah.")
	facts([["kantor",Career.OFFICES[game.office_level()].name,tenure("office")],["usaha",Career.money(maxi(0,d.fund-game.reserved())),"Kas bebas"]])
	if game.office_level()>0 and not office: option("Pergi ke kantor",go_to_work,true)
	for level in range(d.premises+1,Career.OFFICES.size()):
		var item=Career.OFFICES[level]
		choice("kantor",item.name,"%d meja  •  beli %s  •  sewa %s"%[item.desks,Career.Portal.short(item.price-Career.office_value(d.premises)),Career.Portal.short(item.rent)],offer_office.bind(level))
	if d.premises>0: choice("jual","Jual kantor","+"+Career.money(Career.office_value(d.premises)),func(): result(game.sell_office(),moved.bind(premises)))
	choice("kembali","Kembali","",business)

func go_to_work():
	travel(Store.OWN)
	enter_office(Store.OWN)

func offer_office(level:int):
	var item=Career.OFFICES[level]
	page(item.name,"Dibayar dari kas usaha dan dihitung sebagai aset usaha.")
	facts([["uang",Career.money(item.price),"Harga"],["jual",Career.money(Career.office_value(level)),"Nilai jual kembali"],["kantor","%d meja"%item.desks,"Kapasitas"]])
	label(list,"Uang sewa dibayar di muka setiap 7 hari dan tidak kembali.",14)
	option("Beli  •  "+Career.money(item.price-Career.office_value(d.premises)),func(): result(game.buy_office(level),moved.bind(premises)),true)
	lease("office",level,premises)

# Food at Warung Ibu.
func meals():
	page("Makan di Warung Ibu","Sudah makan %d dari 3 kali hari ini."%game.eaten())
	facts([["energi","%d/100"%d.energy,"Energi",d.energy],["stres","%d/100"%d.stress,"Stres",d.stress],["uang",Career.money(d.cash),"Uang pribadi"]])
	for i in Career.MEALS.size():
		var meal=Career.MEALS[i]
		option("%s  •  %s  •  +%d energi  •  −%d stres%s"%[meal.name,Career.money(meal.price),meal.energy,meal.stress,"  •  %d jam"%meal.hours if meal.hours>0 else ""],func(): result(game.eat(i),meals),i==1,"makan")
	option("Kembali",open_service.bind(0))

func confirm_sale(house:bool):
	page("Jual rumah?" if house else "Jual kendaraan?","Kamu menerima %s dan kembali memakai %s."%[Career.money(Career.home_value(d.home) if house else Career.vehicle_value(d.vehicle)),"kontrakan Ibu" if house else "motor pinjaman"])
	option("Batal",assets,true)
	option("Ya, jual",func(): result(game.sell_home() if house else game.sell_vehicle(),moved))

func moved(back:Callable=assets):
	# The dealer delivers to the door, and an office that was given up is left.
	if office is Store:
		var place=office.location
		exit_office()
		if place==Store.DEALER: player.position=landing(1)
	# Never build the car around the player.
	if not office and player.position.distance_to(homestead.PARKING)<3.6: player.position=landing(1)
	settle_in()
	back.call()

func visit_car():
	if office: exit_office()
	drive.drop()
	for spot in [Vector3(-3.1,.07,0),Vector3(3.1,.07,0),Vector3(-3.6,.07,.4),Vector3(3.6,.07,.4)]:
		player.position=homestead.PARKING+spot
		if not player.test_move(player.transform,Vector3.ZERO,null,.001,true): break
	update_camera(1.0)
	refresh_exterior_hud()
	close()

func change_look():
	d.look=LOOKS[(LOOKS.find(d.look)+1)%LOOKS.size()]
	dress(d.look)

# Sleep belongs to the home: inside it, or at its door.
func at_home() -> bool:
	if office: return office.location==Store.HOUSE
	return not drive.active and minf(player.position.distance_to(landing(1)),player.position.distance_to(homestead.PARKING))<6

func bedtime(primary=false):
	if at_home(): option("Tidur satu malam",sleep_day,primary,"tidur")
	else: option("Pulang untuk tidur  •  naik ojek, gratis",travel.bind(1),primary,"rumah")

func rest():
	if not at_home(): return home()
	if game.spend(1,0): d.energy=min(100,d.energy+Career.HOMES[game.home_level()].rest)
	else: return sleep_day()
	home()

# The day ends at 23.00, once the last action is done. Whoever is still out
# comes home too late to sleep well.
func retire():
	var late=not at_home()
	if office: exit_office()
	drive.drop()
	player.position=landing(1)
	player.velocity=Vector3.ZERO
	night()
	if late:
		d.energy=80
		game.strain(5)
	update_camera(1.0)
	refresh_exterior_hud()
	# Matters that cannot wait come before the morning note.
	if d.end!="" or overdue_news() or d.case.get("stage","")=="exam": return morning()
	report("Kamu baru pulang pukul 23.00. Tidurmu kurang: energi 80, stres +5." if late else "Pukul 23.00 kamu tertidur.")

func night():
	fraction=0
	postponed=false
	set_pace(0)
	evening=Career.Evening.note(game)
	game.sleep_day()

func sleep_day():
	night()
	if not reporting or d.end!="" or overdue_news() or d.case.get("stage","")=="exam": return morning()
	report()

# Today's result, the distance to the next step, and what waits tomorrow.
func report(note=""):
	var gain=game.wealth()-evening.wealth
	var passed=Career.Goals.tick(game)
	var fresh=records.check(game)
	page("Hari %d selesai"%evening.day,note)
	var step=Career.Goals.next(game)
	var cards=[["uang",("+" if gain>0 else "")+Career.money(gain),"Hasil hari ini"],["energi","%d  •  stres %d"%[d.energy,d.stress],"Energi",d.energy]]
	if not step.is_empty(): cards.insert(1,["tender",Career.Goals.gap(game,step),step[2],clampi(roundi(100.0*Career.Goals.value(game,step[0])/step[1]),0,100)])
	facts(cards)
	for item in passed.slice(-2): label(list,"%s tercapai. %s"%[item[2],item[3]],16,Color("1c7d47")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if not fresh.is_empty(): label(list,"Prestasi baru: "+", ".join(fresh)+".",16,Color("1c7d47")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	for line in evening.rows: label(list,line,14,Color("6b6453")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label(list,Career.Evening.tomorrow(game),17).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if not passed.is_empty() or not fresh.is_empty(): sound.play("menang")
	option("Mulai hari %d"%d.day,morning,true)

func morning():
	if d.end!="": return ending()
	if telling and d.case.get("stage","")=="exam": return examination()
	if overdue_news(): return loan()
	if handle(): return
	if not d.project.is_empty(): return tenders()
	close()

# steps: percentages of "whole" as buttons, or [] for parts of what there is.
func amount(start:int,most:int,steps:Array=[]):
	var box=preload("res://src/money_field.gd").new()
	list.add_child(box)
	box.setup(start,most,most)
	box.field.custom_minimum_size.y=38*settings.text
	box.field.add_theme_font_size_override("font_size",roundi((19 if not steps.is_empty() else 17)*settings.text))
	field_style(box.field)
	if steps.is_empty():
		for part in [["¼",.25],["½",.5],["Semua",1.0]]:
			var quick=button(box.row,part[0],func(): box.set_value(floori(most*part[1])))
			quick.focus_mode=Control.FOCUS_NONE
	for step in steps:
		var tweak=button(box.row,("+" if step>0 else "−")+"%d%%"%absi(step),func(): box.nudge(step))
		tweak.focus_mode=Control.FOCUS_NONE
		if step<0: box.row.move_child(tweak,box.field.get_index())
	return box

func business():
	if d.end!="": return ending()
	if not d.business:
		page("Buka Usaha","Uang pribadi "+Career.money(d.cash)+"\nBiaya Rp50.000 • 1 jam • 5 energi\nBerapa modal yang ingin kamu setorkan?")
		var cap=amount(min(500000,max(0,d.cash-50000)),maxi(0,d.cash-50000))
		option("Daftar usaha",func(): result(game.establish(int(cap.value)),business),true)
		return
	var hurdle=game.hurdle()
	page("CompanyOS  /  Usaha saya",Career.TIERS[d.tier].name+"  •  Kontrak hingga "+Career.money(Career.TIERS[d.tier].cap)+("\nMenuju "+Career.TIERS[d.tier+1].name+": "+(hurdle if hurdle!="" else "syarat terpenuhi") if d.tier<Career.TIERS.size()-1 else ""))
	facts([["usaha","Rp"+Career.Portal.short(d.fund) if absi(d.fund)>=1000000 else Career.money(d.fund),"Kas usaha" if d.debt==0 else "Utang Rp"+Career.Portal.short(d.debt)],["tender","%d dari %d"%[game.active().size(),game.slots()],"Proyek aktif"],["lunas",str(d.wins),"Proyek lunas"],["reputasi",str(d.rep),"Reputasi",d.rep],["integritas",str(d.integrity),"Integritas",d.integrity],["audit","%d dari 2"%d.cases,"Putusan bersalah"]])
	if game.can_stop(): option("Berhenti di sini  •  akhir cerita",stop_prompt)
	if hurdle=="": option("Naik ke "+Career.TIERS[d.tier+1].name+"  •  1 jam",func(): result(game.promote(),business),true)
	var box=grid(3)
	var items=[["tender","Tender",tenders],["bank","Tambah modal",bank],["pinjaman","Pinjaman",loan],["staf","Staf  •  %d"%d.crew.size(),crew],["kantor","Kantor  •  %d meja"%game.desks(),premises]]
	items.append(["buku","Pajak",tax_page])
	items.append(["toko","Toko  •  %d"%Career.Retail.count(game),retail])
	items.append(["rumah","Properti  •  %d"%Lots.count(game),estates])
	explain("usaha")
	if d.bureau.total>0 or not Career.Insider.open_items(game).is_empty(): items.append(["audit","Risiko  •  %d%%"%Career.Bureau.risk(game),risk_page])
	items.append(["jamtangan","Jam tangan  •  80 rb",purchase] if not d.gift else ["rumah","Rumah",home])
	for item in items: tile(box,item[0],item[1],item[2],Career.OFFICES[game.office_level()].name if item[0]=="kantor" else "")

func tax_page():
	page("Pajak","PPN atas kontrak swasta masuk ke kasmu, tetapi itu titipan negara. Jangan ikut dibelanjakan." if d.large else "Usaha kecil membayar 0,5% dari nilai proyek. Untuk kontrak pemerintah, pajak langsung dipotong saat pencairan.")
	facts([["buku",Career.money(d.tax.income),"PPh terutang"],["bank",Career.money(d.tax.vat),"Titipan PPN"],["hari","Hari %d"%d.tax.due if d.tax.due>0 else "–","Jatuh tempo"],["usaha",Career.money(d.fund),"Kas usaha"],["modal","Rp"+Career.Portal.short(d.turnover),"Omzet tahun ini"],["kantor",Career.money(d.retained.reduce(func(sum,item): return sum+item.amount,0)),"Retensi ditahan"]])
	if not d.large: label(list,"Setelah omzet lewat Rp4,8 miliar, pajak dihitung dari laba dan kamu wajib memungut PPN.",14).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if game.taxes()>0: option("Bayar sekarang  •  "+Career.money(game.taxes()),func(): result(game.pay_tax(),tax_page),true,"bank")
	option("Kembali",business)

const WORK={"offer":"tanggapi pesan","review":"hasil besok","sign":"siap tanda tangan","lost":"belum menang","ship":"perlu dikirim","fix":"perlu diperbaiki","work":"dikerjakan","wait":"menunggu pelunasan"}

# Open the first project that needs a decision.
func handle() -> bool:
	var q=game.urgent()
	if q==null: return false
	open_project(q)
	return true

func open_project(q:Dictionary):
	game.focus(q)
	project()

func crew():
	var total=0
	for member in d.crew: total+=Career.CREW[member.id].wage
	page("Staf","Perekrutan dibuka mulai Usaha berkembang." if d.tier<1 else "Slot tambahan butuh staf operasional atau meja kantor.")
	facts([["staf",Career.money(total),"Gaji per 30 hari"],["usaha",Career.money(d.fund),"Kas usaha"],["tender","%d dari %d"%[game.slots(),Career.TIERS[d.tier].slots],"Slot proyek"]])
	for id in Career.CREW:
		var who=Career.CREW[id]
		var state="bekerja  •  beban %d/%d"%[game.workload(id),who.cap] if game.hired(id) else Career.money(who.wage)+" / 30 hari"
		option("%s  •  %s  •  %s"%[who.name,Career.ROLES[who.role],state],member_page.bind(id),game.hired(id),"staf")
	option("Kembali",business)

func member_page(id:String):
	var who=Career.CREW[id]
	page(who.name+"  /  "+Career.ROLES[who.role],Career.effect(id)+".")
	facts([["reputasi","%d/100"%who.skill,"Skill",who.skill],["tender","%d dari %d proyek"%[game.workload(id),who.cap],"Beban"],["uang",Career.money(who.wage),"Gaji per 30 hari"]])
	if game.hired(id):
		for member in d.crew:
			if member.id==id:
				label(list,"Gajian berikutnya hari %d."%member.due,16)
				option("Kembali",crew,true)
				option("Berhentikan  •  bayar gaji berjalan "+Career.money(game.earned(member)),func(): result(game.dismiss(id),crew))
	else:
		option("Rekrut  •  1 jam",func(): result(game.hire(id),crew),true)
		option("Kembali",crew)

func purchase():
	var cost=80000
	if d.arrears>0: return result("Belanja ditutup selama ada tunggakan.")
	if d.fund<cost: return result("Kas tidak cukup.")
	game.move(Career.BUSINESS,"Toko",cost,"Jam tangan")
	d.gift=true
	game.record("Belanja −"+Career.money(cost))
	business()

func bank():
	page("BankKu  /  Bank Arunika","")
	var wealth=game.wealth()
	facts([["uang",Career.money(d.cash),"Uang pribadi"],["usaha",Career.money(d.fund),"Kas usaha"],["kekayaan",Career.money(wealth),"Kekayaan dari Rp1 triliun" if d.crowned else "Kekayaan dari Rp1 miliar",clampi(int(wealth/(1e10 if d.crowned else 1e7)),0,100)]])
	if d.business: explain("bank")
	if d.business and d.end=="":
		var cap=amount(d.cash if d.cash>0 else game.spare(),maxi(maxi(0,d.cash),game.spare()))
		var pair=grid(2)
		face(button(pair,"Setor ke usaha",func(): result(game.transfer(int(cap.value)),bank),true),"modal")
		face(button(pair,"Tarik laba",func(): result(game.withdraw(int(cap.value)),bank)),"pinjaman")
		label(list,"Laba yang bisa ditarik "+Career.money(game.spare()),14)
		choice("bank","Pinjaman","tunggakan "+Career.money(d.arrears) if d.arrears>0 else ("sisa "+Career.money(d.debt) if d.debt>0 else ""),loan)
	choice("buku","Buku kas","%d transaksi"%d.ledger.rows.size(),book)
	choice("hari","Catatan kejadian","keputusan dan peristiwa",diary)
	# The latest movements, coloured by direction.
	for row in d.ledger.rows.slice(-4 if d.ledger.rows.size()>4 else 0):
		var line=HBoxContainer.new()
		list.add_child(line)
		var what=label(line,"H%d   %s"%[row[Career.DAY],row[Career.WHAT]],14)
		what.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		what.clip_text=true
		var own=[Career.PERSONAL,Career.BUSINESS]
		var gain=row[Career.TO] in own
		var loss=row[Career.FROM] in own
		label(line,("" if gain and loss else ("+" if gain else "−"))+Career.money(row[Career.AMOUNT]),14,INK if gain and loss else Color("17713f" if gain else "b03a2e"))

func diary():
	page("Catatan kejadian","" if not d.history.is_empty() else "Belum ada catatan.")
	for line in d.history.slice(0,14): label(list,line,15).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	choice("kembali","Kembali","",bank)

# The book of one account, newest first, six rows a page.
func book(account=Career.BUSINESS,sheet=0,project_no=""):
	var rows=d.ledger.rows.filter(func(row): return account in [row[Career.FROM],row[Career.TO]] and (project_no=="" or row[Career.PROJECT]==project_no))
	rows.reverse()
	var sum=game.totals(account,d.day-29)
	var net=0
	for row in rows: net+=row[Career.AMOUNT] if row[Career.TO]==account else -row[Career.AMOUNT]
	page("Buku kas  /  "+(account if project_no=="" else project_no),"Selisih uang masuk dan keluar proyek ini: %s"%Career.money(net) if project_no!="" else "30 hari terakhir")
	if project_no=="": facts([["modal",Career.money(sum.in),"Masuk"],["pinjaman",Career.money(sum.out),"Keluar"],["bank",Career.money(sum.moved),"Antar rekening"]])
	var sheets=maxi(1,ceili(rows.size()/6.0))
	if rows.is_empty(): label(list,"Belum ada transaksi.",16)
	for row in rows.slice(sheet*6,sheet*6+6):
		var incoming=row[Career.TO]==account
		var other=row[Career.FROM] if incoming else row[Career.TO]
		var line=HBoxContainer.new()
		list.add_child(line)
		var what=label(line,"H%d   %s\n%s %s%s"%[row[Career.DAY],row[Career.WHAT],"dari" if incoming else "ke",other,"  •  "+row[Career.PROJECT] if row[Career.PROJECT]!="" and project_no=="" else ""],14)
		what.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		what.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		var sums=label(line,"%s%s\nsaldo %s"%["+" if incoming else "−",Career.money(row[Career.AMOUNT]),Career.money(row[Career.CASH] if account==Career.PERSONAL else row[Career.FUND])],14,Color("17713f") if incoming else Color("b03a2e"))
		sums.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	if sheet+1<sheets: option("Lebih lama  •  halaman %d / %d"%[sheet+1,sheets],book.bind(account,sheet+1,project_no))
	if sheet>0: option("Lebih baru",book.bind(account,sheet-1,project_no))
	if project_no=="":
		var other_account=Career.PERSONAL if account==Career.BUSINESS else Career.BUSINESS
		option("Lihat "+other_account.to_lower(),book.bind(other_account))
		if d.ledger.rows.any(func(row): return row[Career.PROJECT]!=""): option("Per proyek",book_projects)
		option("Kembali",bank,true)
	else: option("Kembali",book_projects,true)

func book_projects(sheet=0):
	var sums={}
	for row in d.ledger.rows:
		if row[Career.PROJECT]=="": continue
		sums[row[Career.PROJECT]]=sums.get(row[Career.PROJECT],0)+(row[Career.AMOUNT] if row[Career.TO]==Career.BUSINESS else -row[Career.AMOUNT])
	var names=sums.keys()
	names.reverse()
	page("Buku kas  /  Per proyek","Selisih uang masuk dan keluar. Proyek yang belum lunas masih terlihat minus.")
	for no in names.slice(sheet*6,sheet*6+6): option("%s  •  %s"%[no,Career.money(sums[no])],book.bind(Career.BUSINESS,0,no))
	if (sheet+1)*6<names.size(): option("Lebih lama",book_projects.bind(sheet+1))
	if sheet>0: option("Lebih baru",book_projects.bind(sheet-1))
	option("Kembali",book,true)

func overdue_news() -> bool:
	return d.arrears>0 and (d.overdue==d.day or (game.bankrupt() and d.day-d.overdue==14))

func loan():
	if d.end!="": return ending()
	if d.arrears>0:
		var days=d.day-d.overdue
		page("Tagihan menunggak","Tender dan belanja usaha ditutup sampai tunggakan lunas."+("\nUtang usaha sudah melebihi asetnya. Kamu boleh melikuidasi usaha atau terus bekerja." if game.bankrupt() else ""))
		facts([["hari",Career.money(d.arrears),"Menunggak %d hari"%days],["pinjaman",Career.money(d.debt),"Total utang"],["usaha",Career.money(d.fund),"Kas usaha"]])
		option("Bayar dari kas usaha  •  "+Career.money(mini(d.arrears,d.fund)),func(): result(game.pay_arrears(),loan),true)
		option("Setor uang pribadi",bank)
		if game.estate()>0: option("Jual rumah atau kendaraan",assets)
		if d.premises>0: option("Jual kantor",premises)
		if Lots.count(game)>0: option("Jual properti",estates)
		option("Kerja harian di percetakan",travel.bind(2))
		if not d.project.is_empty(): option("Lihat proyek aktif",tenders)
		if not d.loan.get("revised",false): option("Jadwal ulang  •  bunga 3%  •  reputasi −10",func(): result(game.restructure(),loan))
		if game.bankrupt(): option("Likuidasi usaha",liquidation)
	elif not d.loan.is_empty():
		page("Pinjaman berjalan","")
		facts([["pinjaman",Career.money(d.debt),"Sisa pokok"],["hari",Career.money(game.installment()),"Angsuran hari %d"%d.loan.due],["buku",str(d.loan.left),"Sisa angsuran"],["usaha",Career.money(d.fund),"Kas usaha"]],2)
		option("Kembali",bank,true)
		option("Lunasi sekarang  •  "+Career.money(d.debt)+"  •  tanpa sisa bunga",func(): result(game.repay(),loan))
	else:
		var credit=Career.TIERS[d.tier].credit
		var refusal=game.refusal()
		page("Pinjaman usaha","%s  •  Plafon %s\nEmpat angsuran mingguan, bunga 2%% dari pinjaman per angsuran.%s"%[Career.TIERS[d.tier].name,Career.money(credit),"\n"+refusal if refusal!="" else ""])
		if refusal=="":
			for share in [4,2,1]: option("Pinjam "+Career.money(credit/share),confirm_loan.bind(credit/share))
		option("Kembali",bank,true)

func confirm_loan(principal:int):
	var plan=Career.terms(principal,d.day)
	page("Tinjau pinjaman","Jatuh tempo hari %d, %d, %d dan %d."%[plan.due,plan.due+7,plan.due+14,plan.due+21])
	facts([["pinjaman",Career.money(principal),"Dana diterima"],["hari",Career.money(plan.part+plan.interest),"Angsuran per 7 hari"],["modal",Career.money(plan.total-principal),"Total bunga"],["uang",Career.money(plan.total),"Total dibayar"]],2)
	option("Batal",loan,true)
	option("Setujui pinjaman  •  1 jam",func(): result(game.borrow(principal),loan))

func liquidation():
	page("Likuidasi usaha?","Kas, kontrak dan aset usaha dipakai menutup utang. Tabungan pribadi %s, cerita dan pengalamanmu tetap ada."%Career.money(d.cash))
	option("Lanjut bekerja",loan,true)
	option("Ya, tutup usaha",func(): result(game.liquidate(),ending))

func tenders():
	if d.end!="": return ending()
	if not d.business: return business()
	var jobs=game.active()
	var free=game.slots()-jobs.size()
	if jobs.size()==1 and game.slots()==1: return open_project(jobs[0])
	page("Bursa tender" if jobs.is_empty() else "Proyek aktif  %d/%d"%[jobs.size(),game.slots()],"Swasta memberi DP 30%. Pemerintah memberi DP mulai kontrak Rp50 juta, dan pencairannya sering molor. Pemerintah perlu satu proyek lunas dan reputasi 10." if jobs.is_empty() else "")
	if not jobs.is_empty(): facts([["usaha",Career.money(d.fund),"Kas usaha"],["tender",Career.money(game.reserved()),"Dicadangkan"],["hari",Career.money(game.bills(d.day+7)),"Tagihan 7 hari"]])
	for q in jobs:
		var state="cair hari %d"%q.due if q.stage=="wait" and q.get("event","")=="" else ("inspeksi hari %d"%q.ready if q.stage=="work" else WORK[q.stage])
		option("%s  •  %s"%[q.title,state],open_project.bind(q),not Career.waiting(q),"tender")
	if not jobs.is_empty(): bedtime()
	if free<=0: return
	option("Situs BizMarket  •  swasta",market.bind(false),true)
	option("Situs e-Proyek  •  pemerintah",market.bind(true))

const SHARES={1.0:"penuh",.5:"separuh",.3:"sepertiga"}

# The tender sites. Anyone with a business may browse, whatever is still closed.
func market(gov:bool,pool:Array=[]):
	if d.end!="": return ending()
	if not d.business: return business()
	overlay.show()
	overlay.get_child(0).hide()
	atlas.hide()
	for person in street.people: person.walk.speed_scale=0
	walk.speed_scale=0
	web.open(self,gov,pool)
	update_ui()

# What keeps the player from bidding on this site today.
func site_notice(gov:bool) -> String:
	if gov and game.barrier()!="": return "Kamu belum bisa menawar di e-Proyek. "+game.barrier()
	if d.arrears>0: return "Kamu belum bisa menawar. Lunasi tunggakan melalui Bank."
	if game.active().size()>=game.slots(): return "Semua slot proyekmu terpakai (%d/%d). Selesaikan proyek, atau tambah staf operasional dan kantor."%[game.active().size(),game.slots()]
	return ""

func open_package(row:Dictionary):
	if row.state=="mine": return open_project(row.project)
	if row.lock!="": return borrow_name(row.gov,row.kind,"Bidang ini "+row.lock+". Selesaikan proyek yang lebih sederhana di bidang yang sama.")
	if row.gov and d.day<d.ban and d.case.is_empty() and d.wins>0 and d.rep>=10 and not game.borrowed(): return borrow_name(true,row.kind,game.barrier())
	tender(row.gov,row.kind)

# Package pages look like part of the site.
func paper():
	list.custom_minimum_size.x=minf(700*settings.text,1150)
	scroll.get_parent().add_theme_stylebox_override("panel",style(Color.WHITE))

# share: how much of the free capital the contract may use.
func tender(gov,kind="",share=1.0):
	if not d.business: return business()
	if game.active().size()>=game.slots(): return tenders()
	if gov and game.barrier()!="": return result(game.barrier())
	var job=game.published(gov,share,kind)
	job.share=share
	var info=Catalog.JOBS[job.kind]
	page(job.title,"%s. %s.\nTutup hari ini pukul 23.00. Denda terlambat 0,1%% per hari, risiko %s."%[Catalog.FIELDS[job.field],payment(gov,job.base),Catalog.RISKS[info.risk]])
	facts([["uang",Career.money(Career.Insider.limit(job)),"Pagu"],["buku",Career.money(job.fee) if job.fee>0 else "Gratis","Biaya daftar"],["reputasi",str(job.need),"Syarat mutu"],["hari","%d hari"%job.days,"Tenggat"],["pengaturan","%d hari"%job.work if job.work>0 else "Langsung","Pengerjaan"],["lunas","%d proyek"%d.skills[job.field],"Pengalamanmu"]])
	if Career.Town.note(game,job.kind)!="": label(list,Career.Town.note(game,job.kind),15,Color("1c7d47") if Career.Town.ease_of(game,job.kind)>0 else Color("a33226"))
	if job.rivals.any(func(firm): return firm.name==d.town.star): label(list,"%s sedang naik daun. Mutunya lebih tinggi dan harganya lebih tajam."%d.town.star,15,Color("a33226")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if job.get("rush",false): label(list,"Orang dalam mencairkan uang muka 30%, jadi kontraknya lebih besar.",15,Color("a33226"))
	if game.drill()>0: label(list,"Pelajaran dari kekalahan: nilaimu +%s."%Career.points(game.drill()),15,Color("1c7d47"))
	label(list,"Pesaing: "+", ".join(job.rivals.map(func(firm): return firm.name)),14).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if gov:
		var done=game.papers(job.kind)
		label(list,"Dokumen %d dari %d%s\nTenaga tersedia %d, dibutuhkan %d"%[done,Career.PAPERS.size(),"  •  lengkap" if done==Career.PAPERS.size() else "  •  kurang "+", ".join(Career.PAPERS.slice(done)).to_lower(),game.hands(),Career.needed(job.base)],16)
		if done<Career.PAPERS.size(): option("Siapkan %s  •  1 jam  •  %d energi"%[Career.PAPERS[done].to_lower(),game.effort(5)],func(): result(game.prepare(job.kind),tender.bind(gov,job.kind,share)))
	paper()
	explain("pemerintah" if gov else "tender")
	if has_back_door(gov,job.kind): option("Jalan belakang"+("  •  "+Career.Insider.name_of(Career.Insider.helper(game,job.kind)) if gov and Career.Insider.helper(game,job.kind)!="" else "  •  Hendra")+("  •  %d diatur"%job.modes.size() if job.has("modes") else ""),back_door.bind(gov,job.kind,share),false,"audit")
	var ceiling=Career.Insider.limit(job)
	# Coming back from another page keeps the price that was being weighed.
	var same=asking.get("key",[])==[d.day,job.kind,gov,share,ceiling]
	var price=amount(asking.price if same else ceiling,ceiling,[-5,-1,1,5])
	var outlook=label(list,"",15)
	var weigh=func():
		asking={"key":[d.day,job.kind,gov,share,ceiling],"price":price.value}
		var profit=game.estimate(job,price.value,95).profit
		outlook.text="%d%% dari pagu  •  %s %s dengan pemasok utama"%[roundi(100.0*price.value/ceiling),"laba" if profit>=0 else "rugi",Career.money(absi(profit))]
		outlook.add_theme_color_override("font_color",Color("1c7d47") if profit>0 else Color("a33226"))
	price.changed.connect(weigh)
	weigh.call()
	for quality in [95,70]:
		var q=game.estimate(job,job.base,quality)
		var title=Career.Shop.SHOPS[Career.Shop.plan(quality,job.kind)].name.trim_prefix("Toko ").trim_prefix("Grosir ")
		option("%s  •  %s, mutu %d%s  •  biaya %s"%["Pemasok utama" if quality==95 else "Pemasok murah",title,quality,"" if quality>=job.need else " (di bawah syarat)",Career.money(q.cost)],func(): confirm_bid(game.estimate(job,int(price.value),quality)),quality==95)
	# A value fixed this morning can be too much for what is left in the till.
	if game.slots()>1 or share<1 or d.fund-game.reserved()<job.base*(job.ratio-.3)+job.fee:
		var sizes=SHARES.keys()
		var following=sizes[(sizes.find(share)+1)%sizes.size()]
		option("Modal dipakai: %s  •  ganti ke %s"%[SHARES[share],SHARES[following]],tender.bind(gov,job.kind,following))

func payment(gov:bool,price:int) -> String:
	if not gov: return "DP 30%, sisanya paling cepat 3 hari setelah diterima"
	var part=roundi(Career.Terms.advance(price,true)*100)
	return ("DP %d%%, sisanya"%part if part>0 else "Tanpa DP, dibayar")+" paling cepat 7 hari setelah diterima"

func confirm_bid(q):
	var bill=game.bills(d.day+q.get("work",0)+(7 if q.gov else 3))
	var low=d.fund-game.reserved()-q.fee+q.dp-q.cost-q.bond
	var warning=""
	if bill>0: warning="\nTagihan %s jatuh tempo sebelum pelunasan. Sisa kas %s."%[Career.money(bill),Career.money(low-bill)]
	for role in ["bid","buy"]:
		if q[role]!="": warning+="\n%s membantu: %s."%[Career.CREW[q[role]].name,Career.effect(q[role]).to_lower()]
	if q.gov: warning+="\nNilai dokumen %d  •  Nilai kapasitas %d."%[q.docs,q.cap]
	if q.tax>0: warning+="\nPajak penghasilan %s sudah dihitung."%Career.money(q.tax)
	if q.bond>0: warning+="\nJaminan %s ditahan bank sampai serah terima."%Career.money(q.bond)
	if q.retain>0: warning+="\nRetensi %s ditahan %d hari setelah lunas."%[Career.money(q.retain),Career.Terms.UPKEEP]
	page("Tinjau penawaran",("Biaya pendaftaran hangus jika kalah atau mundur." if q.fee>0 else "Pendaftaran tidak dipungut biaya.")+warning)
	facts([["uang",Career.money(q.price),"Harga tawaran"],["modal",Career.money(q.profit),"Potensi laba"],["pinjaman",Career.money(q.dp),"Uang muka (DP)"],["usaha",Career.money(low),"Kas setelah kirim"]],2)
	explain("tinjau")
	var own=Career.Retail.level(game,Career.Retail.line_of(q.get("kind","")))
	if own>0: label(list,"Barang dari tokomu sendiri bisa menghemat sekitar %s lagi."%Career.money(roundi(q.cost*(1-Career.Retail.LEVELS[own].rate)*.9)),14,Color("1c7d47"))
	option("Ajukan sekarang",func(): result(game.bid(q),project),true)
	paper()
	option("Ubah",tender.bind(q.gov,q.get("kind",""),q.get("share",1.0)))

func abandon():
	d.project={}
	game.gather()
	game.record("Penawaran ditutup.")
	close()

func project():
	var q=d.project
	match q.get("stage"):
		"offer":
			var message=Career.Contact.request(game,q)
			var decides=Career.Contact.behind(game,q)
			(speech if message[0]!="" else page).call(message[1],message[2]+"\n"+suspicion())
			for i in range(2 if decides.is_empty() else 4):
				option(["Tolak dan lanjut","Laporkan  •  1 jam","Beri uang  •  pilih jumlah","Beri jam tangan"][i],bribe if i==2 else decide.bind(i),i==0)
			option("Mundur",abandon)
		"review":
			page("Laporan diterima","Hasil akan keluar besok.")
			bedtime(true)
		"sign","lost":
			var close_call=q.stage=="lost" and q.has("near")
			page("Tender dimenangkan" if q.stage=="sign" else ("Nyaris menang" if close_call and q.near.gap<=3 else "Belum menang"),("Kurang %s poin dari %s. %s\n\n"%[Career.points(q.near.gap),q.near.name,q.near.tip] if close_call else "")+q.report+"\n"+("Bobot: harga 30%, mutu 20%, pengalaman 15%, dokumen 15%, reputasi 10%, kapasitas 10%." if q.gov else "Bobot: harga 40%, mutu 35%, ketepatan waktu 25%."))
			explain("menang" if q.stage=="sign" else "kalah")
			if q.stage=="sign": option("Tanda tangan  •  "+("DP "+Career.money(q.dp) if q.dp>0 else "tanpa DP")+("  •  jaminan "+Career.money(q.bond) if q.get("bond",0)>0 else ""),func(): result(game.sign_contract(),project),true)
			if Career.Election.can_protest(q) and d.wins>=5: option("Ajukan sanggahan  •  2 jam  •  10 energi",func(): result(game.Election.protest(game),project),false,"suara")
			option("Lepas dan tutup",abandon)
		"ship":
			if q.get("event","")!="": return incident()
			var left=q.get("deadline",d.day)-d.day
			page("Kirim pesanan",q.title+("\nBarang dari pemasok tiba hari %d."%q.arrive if q.get("arrive",0)>d.day else ""))
			facts([["uang",Career.money(q.cost-q.get("paid",0)),"Sisa biaya"],["reputasi","%d, syarat %d"%[q.quality,q.get("need",70)],"Mutu"],["hari","%d hari lagi"%left if left>0 else ("Hari ini" if left==0 else "Lewat %d hari"%-left),"Tenggat"],["jam","%d jam"%Career.VEHICLES[game.ride()].hours,"Kirim sendiri"],["energi",str(game.effort(Career.VEHICLES[game.ride()].energy)),"Butuh energi"],["usaha",Career.money(d.fund),"Kas usaha"]])
			var helper=q.get("ops","") if q.get("ops","")!="" else game.available("ops")
			var ready=game.bought(q)==game.basket(q).size()
			if not ready: option("Belanja kebutuhan  •  %d dari %d barang"%[game.bought(q),game.basket(q).size()],shopping,helper=="")
			if helper!="": option("Serahkan ke "+Career.CREW[helper].name+"  •  tanpa waktu dan energi",func(): result(game.deliver(true),project),true)
			option((("Kirim pesanan" if ready else "Beli semua dan kirim") if q.get("work",0)==0 else ("Mulai pengerjaan" if ready else "Beli semua dan mulai"))+(" sendiri" if helper!="" else ""),func(): result(game.deliver(),project),helper=="" and ready)
			if Career.Insider.can_thin(game,q): risky("Kurangi mutu barang  •  hemat "+Career.money(roundi(q.cost*Career.Insider.THIN)),[Career.Insider.MODES.thin.proof,Career.Insider.MODES.thin.second],false,func(): result(Career.Insider.thin(game),project),project)
			option("Bank",bank)
			option("Batalkan kontrak  •  reputasi −10",cancel_prompt)
		"fix":
			page("Inspeksi gagal",q.title)
			facts([["reputasi","%d, syarat %d"%[q.quality,q.need],"Mutu kiriman"],["uang",Career.money(game.repair_cost()),"Biaya perbaikan"],["jam","3 jam  •  %d energi"%game.effort(15),"Kalau sendiri"]])
			var helper=q.get("ops","") if q.get("ops","")!="" else game.available("ops")
			if helper!="": option("Serahkan ke "+Career.CREW[helper].name+"  •  tanpa waktu dan energi",func(): result(game.repair(true),project),true)
			option("Perbaiki dan inspeksi ulang",func(): result(game.repair(),project),helper=="")
			option("Bank",bank)
			option("Batalkan kontrak  •  reputasi −10",cancel_prompt)
		"work":
			page("Pengerjaan berlangsung",q.title)
			facts([["jam","Hari %d"%d.day,"Sekarang"],["audit","Hari %d"%q.ready,"Inspeksi"],["hari","Hari %d"%q.deadline,"Tenggat"]])
			bedtime(true)
			if game.slots()>1: option("Semua proyek dan tender",tenders)
			option("Ambil pekerjaan",travel.bind(2))
		"wait":
			if q.get("event","")!="": return incident()
			page("Menunggu pelunasan",q.title+"\nInspeksi lolos."+("  Denda "+Career.money(q.penalty)+"." if q.get("penalty",0)>0 else "")+("\nPPh %s dipotong."%Career.money(q.tax) if q.gov and q.get("tax",0)>0 else "")+("\nRetensi %s ditahan %d hari."%[Career.money(q.retain),Career.Terms.UPKEEP] if q.get("retain",0)>0 else ""))
			facts([["uang",Career.money(game.incoming(q)),"Akan diterima"],["hari","Hari %d"%q.due,"Jatuh tempo"],["jam","Hari %d"%d.day,"Sekarang"]])
			bedtime(true)
			if game.slots()>1: option("Semua proyek dan tender",tenders)
			option("Ambil pekerjaan",travel.bind(2))
		_: tenders()

func incident():
	var q=d.project
	var info_event=Career.EVENTS[q.event]
	var talk=info_event[1]
	if q.has("reason") and q.event in ["papers","slow"]: talk=Career.Terms.REASONS[q.gov][q.reason]+"\n%s mundur ke hari %d."%[Career.money(game.incoming(q)),q.due]
	page(info_event[0],talk)
	var today=d.day
	for i in info_event[2].size():
		if q.event=="papers" and i==2:
			var desk=Career.Contact.cashier(game,q)
			risky("Beri uang pelicin  •  "+Career.money(Career.grease(q))+"  •  cair besok",["Mutasi kas","Keterangan staf"],false,carry.bind({"kind":"grease","who":desk if desk!="" else "petugas","label":Career.People.PEOPLE[desk].name if desk!="" else "petugas pencairan","no":q.no,"amount":Career.grease(q),"until":d.day+2},incident),incident)
			continue
		var cost=game.event_cost(q.event) if i==0 else 0
		option(info_event[2][i]+("  •  +"+Career.money(cost) if cost>0 else ""),func(): result(game.respond(i),after_incident.bind(today)),i==0)
	if q.event=="stock": option("Cari sendiri di Gudang Karya  •  2 jam  •  tanpa biaya tambahan",travel.bind(11))

func after_incident(since=0):
	# Waiting for tomorrow is also a night at home.
	if since>0 and d.day>since and not at_home():
		if office: exit_office()
		drive.drop()
		player.position=landing(1)
		player.velocity=Vector3.ZERO
		update_camera(1.0)
		refresh_exterior_hud()
		show_note("Kamu pulang, tidur, dan menunggu sampai pagi.")
	if d.end!="": return ending()
	if overdue_news(): return loan()
	project()

func cancel_prompt():
	page("Batalkan kontrak?","Uang yang sudah diterima "+Career.money(d.project.dp)+" dikembalikan"+(", jaminan %s hangus"%Career.money(d.project.held) if d.project.get("held",0)>0 else "")+" dan reputasi turun 10. Biaya yang sudah keluar hangus.")
	option("Kembali",project,true)
	option("Ya, batalkan",func(): result(game.cancel()))

func decide(n,level=0): result(game.decide(n,level),project)

# Said before every bribe, so an inspection never comes out of nowhere.
func suspicion() -> String:
	var warm=Career.Bureau.risk(game)
	if Career.Bureau.safe(game): return "Yang belum ditutup masih di bawah Rp1 miliar, jadi tidak ada yang memeriksa."
	return "Risiko inspeksi %d%%. %s"%[warm,"Tiap suap menaikkannya." if warm<50 else ("Inspekturnya sudah memegang namamu. Temui ia dulu lewat Usaha, Risiko." if warm<90 else "Sedikit lagi Komisi datang. Temui inspekturnya sekarang.")]

# Whose door to knock on: the purchasing desk or the head of the office.
func bribe():
	var q=d.project
	var ids=Career.Contact.behind(game,q)
	if ids.size()==1: return bribe_to(ids[0])
	page("Siapa yang kamu dekati?",Career.Contact.agency(game,q)+"\nKepala dinas lebih mahal, tetapi lebih berpengaruh.")
	for id in ids:
		var no=Career.Contact.refusal(game,id)
		choice("staf",Career.Contact.title(id).replace("  /  ",", "),"mulai Rp%s%s"%[Career.Portal.short(game.favour(0,id)),"  •  bisa menolak %d%%"%no if no>0 else ""],bribe_to.bind(id))
	option("Batal",project,true)

# How much to offer. The odds are shown, and none of them is certain.
func bribe_to(id:String):
	var person=Career.People.PEOPLE[id]
	var no=Career.Contact.refusal(game,id)
	page("Beri uang ke "+person.name,"%s\nKas bebas %s\nKalau berhasil, kamu menang dan nilai kontraknya dinaikkan diam-diam. Tidak pernah pasti. Integritas −20.\n%s%s"%[person.job,Career.money(maxi(0,d.fund-game.reserved())),"Peluang ia menolak dan melapor: %d%%.\n"%no if no>0 else "",suspicion()])
	for level in 3: option("%s  •  peluang berhasil %d%%%s"%[Career.money(game.favour(level,id)),roundi(Career.Contact.win(Career.FAVOURS[level].win,id)*(100-no)/100.0),"  •  kontrak +%d%%"%roundi(Career.FAVOURS[level].lift*100) if level>0 else ""],carry.bind({"kind":"offer","who":id,"label":person.name,"level":level,"amount":game.favour(level,id),"until":d.day+2},project))
	option("Batal",bribe if Career.Contact.behind(game,d.project).size()>1 else project,true)

# Shopping for a contract, item by item.
func shopping(only=""):
	var q=d.project
	if q.get("stage")!="ship" or q.get("event","")!="": return project()
	var goods=game.basket(q)
	var direct=only!=""
	var Shop=Career.Shop
	page("Belanja kebutuhan" if only=="" else Shop.SHOPS[only].name,q.title+"\nMutu jauh di bawah janji membuat reputasi hanya naik 3."+("\nHarga sudah dipotong 3% karena kamu datang langsung." if direct else ""))
	facts([["reputasi","%d, syarat %d"%[q.quality,q.get("need",70)],"Mutu, janjimu %d"%q.get("promise",95)],["modal",Career.money(q.profit),"Perkiraan laba"],["usaha",Career.money(d.fund),"Kas usaha"]])
	paper()
	list.custom_minimum_size.x=minf((1000 if Shop.sellers(game,q).size()<5 else 1150)*settings.text,1150)
	for i in goods.size():
		var item=goods[i]
		label(list,"%s  •  %d %s"%[item.name,item.count,item.unit],17)
		if item.shop!="":
			label(list,"Sudah dibeli di "+Shop.SHOPS[item.shop].name,15,Color("1c7d47"))
			continue
		var row=HFlowContainer.new()
		list.add_child(row)
		for shop in Shop.sellers(game,q) if only=="" else [only]:
			var place=Shop.SHOPS[shop]
			var buy=func(): result(game.purchase(i,shop,direct),shopping.bind(only))
			if place.get("fake",false) and not q.has("fake"): buy=ask_fake.bind(i,shop)
			button(row,"%s  •  mutu %d%s\n%s%s"%[place.name,Career.Shop.grade(game,q,shop),"  •  %d hari"%place.days if place.get("days",0)>0 else "",Career.money(game.price_at(q,i,shop,direct)),"  •  tempo" if Shop.on_credit(game,q,shop,game.price_at(q,i,shop,direct)) else ""],buy,shop==game.plan(q)).add_theme_font_size_override("font_size",roundi(14*settings.text))
	if q.has("imposed") and not q.imposed.get("paid",false): label(list,"%s ingin kamu belanja di CV Titipan."%Career.Insider.name_of(q.imposed.who),14,Color("a33226"))
	explain("belanja")
	if only=="": option("Pemasok  •  tawar harga, tempo, nota",suppliers,false,"staf")
	if game.bought(q)==goods.size(): option("Lanjut ke pengiriman",project,true)
	else: option("Kembali",project if only=="" else close)

func ask_fake(index:int,shop:String):
	page("Ini melanggar hukum","Barang bekas dari %s dikemas seperti baru. Lolos pemeriksaan, tetapi cepat rusak di tangan pemakainya."%Career.Shop.SHOPS[shop].name)
	option("Batal",shopping,true)
	option("Tetap lakukan",func(): result(game.purchase(index,shop),shopping),false,"audit")

func suppliers():
	var q=d.project
	if q.get("stage")!="ship": return project()
	page("Pemasok","Langganan mendapat harga lebih baik dan boleh membayar belakangan.\nUtang ke pemasok %s dari batas %s."%[Career.money(Career.Shop.debts(game)),Career.money(Career.Shop.credit_limit(game))])
	explain("pemasok")
	for id in Career.Shop.sellers(game,q):
		if id=="sendiri": continue
		var book=Career.Shop.account(game,id)
		choice("staf",Career.Shop.SHOPS[id].name,"menunggu dibayar" if book.blocked else ("%d kali belanja"%book.buys if book.buys>0 else "belum kenal"),supplier_page.bind(id))
	option("Kembali",shopping,true)

func supplier_page(id:String):
	var q=d.project
	var Shop=Career.Shop
	var place=Shop.SHOPS[id]
	var back=supplier_page.bind(id)
	var after=func(): page(place.name,game.message); option("Lanjut",back,true)
	var book=Shop.account(game,id)
	page(place.name,"Mutu %d.%s%s\nWatak: %s."%[place.quality," Barang tiba dalam %d hari dan kadang molor."%place.days if place.get("days",0)>0 else " Barang langsung tersedia.","\nPemiliknya Hendra." if place.get("owner","")=="hendra" and d.wins>=5 else "",("belum kamu kenal" if book.buys<2 else ("mudah diajak bicara" if place.honest<50 else "lurus dan rapi"))])
	if not q.get("deal",{}).has(id): option("Tawar harga  •  1 jam  •  peluang %d%%"%mini(75,35+book.buys*4),func(): result(Shop.haggle(game,q,id),after))
	else: label(list,"Harga kontrak ini "+("turun 5%." if q.deal[id]<1 else "tidak turun."),15)
	var why=Shop.no_credit(game,id)
	if why!="": label(list,"Bayar tempo: "+why+".",15)
	else: option("Bayar tempo %d hari  •  %s"%[place.credit,"aktif" if id in q.get("tempo",[]) else "tidak aktif"],func():
		if not q.has("tempo"): q.tempo=[]
		if id in q.tempo: q.tempo.erase(id)
		else: q.tempo.append(id)
		supplier_page(id),false,"uang")
	option("Kembali",suppliers,true)

func ending():
	var title=Story.headline(d)
	var fresh=records.check(game)
	var first=not d.get("counted",false) and records.finish(game,title)
	d.counted=true
	page(title,"Hari %d • %d proyek lunas • %d putusan bersalah\nKekayaan bersih %s\n"%[d.day,d.wins,d.cases,Career.money(game.wealth())]+Story.epilogue(d))
	if d.end=="Harga Sebuah Keputusan":
		for line in game.dossier(): label(list,line,16).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label(list,("Akhir cerita baru. " if first else "")+"Kamu sudah menemukan %d dari %d akhir cerita."%[records.endings.size(),records.ENDINGS.size()]+("" if fresh.is_empty() else " Prestasi baru: "+", ".join(fresh)+"."),16,Color("1c7d47")).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if d.end=="Mulai Lagi": option("Buka lembaran baru",func(): d.counted=false; game.reopen(); set_pace(0); close(),true)
	if d.end in ["Miliarder Arunika","Triliuner Arunika",Career.ENOUGH]: option({"Miliarder Arunika":"Lanjut mengejar Rp1 triliun"}.get(d.end,"Lanjut bermain"),func(): d.counted=false; game.proceed(); close(),true)
	option("Prestasi dan akhir cerita",trophies)
	option("Riwayat",bank)
	option("Mulai baru",reset_prompt)

# Kept on this device, across careers.
func trophies():
	page("Prestasi  %d/%d"%[records.found.size(),records.LIST.size()],"Akhir cerita %d dari %d: %s."%[records.endings.size(),records.ENDINGS.size(),", ".join(records.ENDINGS.map(func(name): return name if records.endings.has(name) else "???"))]+("\nMiliarder tercepat: hari %d."%records.best if records.best>0 else ""))
	list.custom_minimum_size.x=minf(1000*settings.text,1150)
	var box=grid(3)
	for id in records.LIST:
		var got=records.found.has(id)
		var cell=button(box,("✓  " if got else "")+records.LIST[id][0]+"\n"+records.LIST[id][1],func(): pass)
		if not got: cell.modulate=Color(1,1,1,.62)
		cell.mouse_filter=Control.MOUSE_FILTER_IGNORE
		cell.focus_mode=Control.FOCUS_NONE
		cell.add_theme_font_size_override("font_size",roundi(14*settings.text))
	option("Kembali",ending if d.end!="" else menu,true)

func stop_prompt():
	page("Berhenti di sini?","Kekayaanmu %s, dan tidak ada urusan yang menggantung. Ini salah satu akhir cerita. Kamu tetap boleh melanjutkan sesudahnya."%Career.money(game.wealth()))
	option("Belum, lanjut mengejar Rp1 miliar",business,true)
	option("Ya, cukup sampai sini",func(): result(game.stop(),ending))

func menu():
	if front: return close()
	page("Orang Dalam   /   "+ProjectSettings.get_setting("application/config/version","0.42"),"Dari warung Ibu ke Rp1 triliun. Progres tersimpan otomatis di perangkat.")
	facts([["lokasi","WASD / panah","Jalan"],["cepat","Shift","Lari"],["mobil","F","Naik atau turun"],["pintu","E","Pakai atau bicara"],["peta","G","Peta"],["ponsel","P","Ponsel"],["jam","T","Kecepatan waktu"],["lokasi","Roda, + −","Zoom"],["peta","Z","Lihat kota"]])
	option("Kembali",close,true)
	option("Simpan ke slot",slots_page.bind(true))
	option("Muat dari slot",slots_page.bind(false))
	var pair=grid(3)
	face(button(pair,"Buku Panduan",handbook),"buku")
	face(button(pair,"Pengaturan",settings_page),"pengaturan")
	face(button(pair,"Prestasi  %d/%d"%[records.found.size(),records.LIST.size()],trophies),"reputasi")
	option("Mulai baru",reset_prompt)
	option("Simpan dan keluar",func(): update_ui();get_tree().quit())

func reset_prompt():
	page("Mulai dari awal?","Progres aktif akan diganti.")
	option("Batal",close,true)
	option("Ya, mulai lagi",restart)

# Slot 1 keeps the file name used before there were three slots.
func manual_path(slot=1) -> String: return ("user://test_manual" if test_mode else "user://manual")+("" if slot==1 else str(slot))

func slot_info(slot:int) -> String:
	for ext in [".sav",".bak"]:
		var saved=game.read(manual_path(slot)+ext)
		if saved==null: continue
		var other=Career.new()
		other.d=other.upgrade(saved)
		return "%s  •  hari %d  •  %s"%[other.d.name if other.d.name!="" else "Tanpa nama",other.d.day,Career.money(other.wealth())]
	return ""

func slots_page(saving:bool):
	page("Simpan ke slot" if saving else "Muat dari slot","Simpanan otomatis tetap berjalan terpisah dari tiga slot ini.")
	for slot in [1,2,3]:
		var used=slot_info(slot)
		if saving: option("Slot %d  •  %s"%[slot,used if used!="" else "kosong"],save_manual.bind(slot) if used=="" else overwrite_prompt.bind(slot,used))
		elif used!="": option("Slot %d  •  %s"%[slot,used],load_prompt.bind(slot,used))
		else: label(list,"Slot %d  •  kosong"%slot,16)
	option("Kembali",new_career if front and saving else menu,true)

func overwrite_prompt(slot:int,used:String):
	page("Timpa slot %d?"%slot,used+"\nIsi slot ini akan diganti dengan progres sekarang.")
	option("Batal",slots_page.bind(true),true)
	option("Ya, timpa",save_manual.bind(slot))

func save_manual(slot=1):
	update_ui()
	var ok=game.save_game(manual_path(slot))
	page("Slot %d"%slot,"Tersimpan: hari %d, pukul %02d.%02d."%[d.day,d.hour,d.minute] if ok else "Gagal menyimpan. Periksa ruang penyimpanan.")
	option("Kembali",close,true)

func load_prompt(slot:int,used:String):
	page("Muat slot %d?"%slot,used+"\nProgres sekarang akan diganti.")
	option("Batal",slots_page.bind(false),true)
	option("Ya, muat",load_manual.bind(slot))

func load_manual(slot=1):
	var other=Career.new()
	if not other.load_game(manual_path(slot)): return result("Simpanan slot ini tidak dapat dibaca.")
	adopt(other)

func settings_page():
	page("Pengaturan","Pengaturan ini berlaku untuk semua simpanan di perangkat ini.")
	option("Ukuran teks  •  %d%%"%roundi(settings.text*100),change_text)
	option("Layar penuh  •  "+("aktif" if settings.full else "tidak aktif")+"  •  F11",func(): toggle_screen(); settings_page())
	option("Volume suara  •  "+("mati" if settings.volume<=0 else "%d%%"%roundi(settings.volume*100)),change_volume)
	option("Musik  •  "+("mati" if settings.music<=0 else "%d%%"%roundi(settings.music*100)),change_music)
	option("Gerakan kamera  •  "+("dikurangi" if settings.calm else "normal"),change_calm)
	option("Kesulitan  •  "+Career.LEVELS[d.level].name.to_lower(),change_level)
	option("Ganti tampilan karakter",change_look)
	option("Kembali",menu,true)

func change_level():
	d.level=(d.level+1)%3
	d.living=0
	settings_page()
	label(list,Career.LEVELS[d.level].note+" Berlaku untuk karier ini.",14)

func change_text():
	settings.text={1.0:1.25,1.25:1.5}.get(settings.text,1.0)
	settings.save_file()
	rebuild_ui()
	settings_page()

func toggle_screen():
	settings.full=not settings.full
	settings.save_file()

func change_volume():
	settings.volume=0.0 if settings.volume>=1 else settings.volume+.25
	settings.save_file()
	settings_page()

func change_music():
	settings.music=0.0 if settings.music>=1 else settings.music+.25
	settings.save_file()
	settings_page()

func change_calm():
	settings.calm=not settings.calm
	settings.save_file()
	settings_page()

func restart(): adopt(Career.new())

# Switch the running world to another career.
func adopt(career):
	drop_scene()
	drop_front()
	host.shut()
	host.leave()
	var place=career.d.get("office",-1)
	if office:
		telling=false
		exit_office()
		telling=not test_mode
	game=career
	note("")
	coach_line=""
	guest={}
	fraction=0
	postponed=false
	set_pace(0)
	d=game.d
	make_room()
	player.position=d.pos
	settle_in()
	player.velocity=Vector3.ZERO
	last_address=Vector2.INF
	update_camera(1.0)
	if d.end!="": return ending()
	if enterable(place): return enter_office(place)
	close()

func minutes() -> int:
	return d.hour*60+d.minute

func sync_clock():
	refresh_bar()
	schedule.sync(minutes(),office!=null)
	if office: office.attendance(schedule)
	else: schedule.advance(minutes()+fraction)

func tick(dt:float):
	if d.hour>=23 or d.end!="": return
	# One real minute is one hour in the game at 1x.
	fraction+=dt
	if fraction>=1:
		var next=mini(1380,minutes()+floori(fraction))
		fraction=fraction-floor(fraction) if next<1380 else 0.0
		d.hour=floori(next/60.0)
		d.minute=next%60
		if next%15==0: update_ui()
		else: sync_clock()
	elif not office: schedule.advance(minutes()+fraction)

func wait_until(next:int):
	if next<=minutes() or next>1380: return
	fraction=0
	d.hour=floori(next/60.0)
	d.minute=next%60
	close()

func timetable(group=0):
	page("Jadwal pegawai   •   "+schedule.clock(minutes()),"Berangkat   /   Makan di Warung Ibu   /   Pulang")
	for i in range(group*6,group*6+6):
		var p=schedule.roster[i]
		if i%2==0: label(list,TITLES[p.office].to_upper(),16,Color("17675a"))
		var row=HBoxContainer.new()
		list.add_child(row)
		var name_tag=label(row,p.person[0]+"  •  "+p.state,16)
		name_tag.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		label(row,"%s   /   %s–%s   /   %s"%[schedule.clock(p.start),schedule.clock(p.meal),schedule.clock(p.end),schedule.clock(p.finish)],16)
	option("Kantor berikutnya   •   %d / 3"%(group+1),timetable.bind((group+1)%3))
	var controls=HBoxContainer.new()
	list.add_child(controls)
	label(controls,"Tunggu",16)
	if minutes()+15<=1380: button(controls,"+15 mnt",wait_until.bind(minutes()+15))
	for t in [435,600,745,990,1110]:
		if t>minutes() and t!=minutes()+15:
			button(controls,schedule.clock(t),wait_until.bind(t))
	if minutes()>=1366: label(controls,"Pukul 23.00 kamu beristirahat otomatis.",16)
