extends Control
# The first screen: the living town at dusk, the name of the game and a menu.

const MINUTE=1088.0
const PATH=[Vector3(-6,0,3),Vector3(12,0,6)]
var game
var clock=0.0
var menu:VBoxContainer

func setup(world):
	game=world
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	# Dark on the left, so the letters stay readable above any building.
	var shade=TextureRect.new()
	var fade=Gradient.new()
	fade.set_color(0,Color(.02,.06,.11,.95))
	fade.set_color(1,Color(.02,.06,.11,0))
	fade.add_point(.3,Color(.02,.06,.11,.84))
	shade.texture=GradientTexture2D.new()
	shade.texture.gradient=fade
	shade.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode=TextureRect.STRETCH_SCALE
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.anchor_right=.78
	var side=CenterContainer.new()
	add_child(side)
	side.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	side.offset_left=72
	side.offset_right=72+400*game.settings.text
	side.mouse_filter=Control.MOUSE_FILTER_IGNORE
	menu=VBoxContainer.new()
	menu.add_theme_constant_override("separation",9)
	menu.custom_minimum_size.x=400*game.settings.text
	side.add_child(menu)
	refresh()

func refresh():
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()
	var name_tag=game.label(menu,"ORANG DALAM",50,game.GOLD)
	name_tag.add_theme_constant_override("outline_size",6)
	name_tag.add_theme_color_override("font_outline_color",Color("0b1a26"))
	var line=game.label(menu,"Dari warung Ibu ke Rp1 triliun.\nLewat pintu depan, atau pintu belakang.",17,game.PAPER)
	line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var gap=Control.new()
	gap.custom_minimum_size.y=14
	menu.add_child(gap)
	var d=game.d
	var going=d.name!=""
	if going: item("Lanjutkan","%s  •  hari %d"%[d.name,d.day],"lanjut",game.begin,true)
	item("Karier baru","","misi",game.new_career,not going)
	item("Muat dari slot","","buku",game.slots_page.bind(false))
	item("Pengaturan","","pengaturan",game.settings_page)
	item("Kredit dan lisensi","","suara",game.credits)
	item("Keluar","","pintu",func(): game.get_tree().quit())
	game.label(menu,"by wellxp  •  Versi "+str(ProjectSettings.get_setting("application/config/version","")),13,Color("9fb3c0"))

func item(title:String,detail:String,key:String,fn:Callable,primary=false):
	var b=game.face(game.button(menu,title,fn,primary),key,detail)
	b.focus_mode=Control.FOCUS_ALL
	var ring=StyleBoxFlat.new()
	ring.draw_center=false
	ring.border_color=Color("fffaf0")
	ring.set_border_width_all(3)
	ring.set_corner_radius_all(12)
	b.add_theme_stylebox_override("focus",ring)
	if primary and is_inside_tree(): b.grab_focus()

# A slow walk of the camera over the old market street.
func look(dt:float) -> Vector3:
	clock+=dt
	return PATH[0].lerp(PATH[1],.5-.5*cos(clock*.045))
