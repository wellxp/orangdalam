extends Control
const City=preload("res://src/city.gd")
const INK=Color("193345")
const FONT_SIZE=14
var game
var selected=-1
var current=Vector2.ZERO
var pins=[]
var entries=[]
var selected_name:Label
var distance:Label
var go:Button
var map_rect=Rect2(22,22,898,676)
var scale_map=3.62
var half=0
var flip:Button
var errand:Button

# The map is drawn for one sheet, which stays in the middle of any window.
const SHEET=Vector2(1280,720)
func center():
	if not is_inside_tree(): return
	position=((get_viewport_rect().size-SHEET)/2).floor()
	queue_redraw()

func project(p:Vector2) -> Vector2:
	return map_rect.get_center()+(p-City.LIMIT.get_center())*scale_map

func _ready():
	game=get_parent().get_parent().get_parent()
	size=SHEET
	center()
	if not get_viewport().size_changed.is_connected(center): get_viewport().size_changed.connect(center)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var panel=Panel.new()
	panel.position=Vector2(920,22)
	panel.size=Vector2(338,676)
	panel.add_theme_stylebox_override("panel",game.style(Color("fffdf8")))
	add_child(panel)
	var title=game.label(self,"Tujuan",24)
	title.position=Vector2(944,39)
	var back=game.button(self,"Tutup",game.close)
	back.position=Vector2(1146,33)
	for i in City.STOPS.size():
		var p=City.STOPS[i]
		var point=project(Vector2(p.x,p.z))
		pins.append(point)
		var entry=Button.new()
		entry.text="   %02d     %s"%[i+1,City.NAMES[i]]
		entry.alignment=HORIZONTAL_ALIGNMENT_LEFT
		entry.size=Vector2(302,28)
		entry.position=Vector2(938,80+29*(i%14))
		entry.focus_mode=Control.FOCUS_NONE
		entry.add_theme_font_size_override("font_size",16)
		for s in ["font_color","font_hover_color","font_pressed_color"]: entry.add_theme_color_override(s,INK)
		entry.add_theme_stylebox_override("hover",game.style(Color("e5f0f2")))
		entry.pressed.connect(select.bind(i))
		add_child(entry)
		entries.append(entry)
	errand=game.button(self,"",func(): game.close(); game.errand_page(),true)
	errand.position=Vector2(35,100)
	flip=game.button(self,"",func(): show_half(1-half))
	flip.position=Vector2(940,492)
	flip.size=Vector2(298,34)
	selected_name=game.label(self,"",20)
	selected_name.position=Vector2(944,544)
	distance=game.label(self,"",15,Color("556a79"))
	distance.position=Vector2(944,575)
	go=game.button(self,"Naik ojek gratis",depart,true)
	go.position=Vector2(940,620)
	go.size=Vector2(298,52)

func open_map():
	var origin=game.world_position()
	current=Vector2(origin.x,origin.z)
	errand.visible=not game.d.errand.is_empty()
	if errand.visible: errand.text="Antar amplop  •  "+game.Errand.home_name(game.d.errand)
	show()
	select(selected if selected>=0 else 5)

func show_half(which:int):
	half=which
	for i in entries.size(): entries[i].visible=floori(i/14.0)==half
	flip.text="Toko di Pasar Baru  ›" if half==0 else "‹  Kota lama"

func select(index:int):
	selected=index
	show_half(floori(index/14.0))
	for i in entries.size():
		var background=StyleBoxFlat.new()
		background.bg_color=Color("e2f0f1") if i==index else Color("fffdf8")
		background.border_color=Color(City.COLORS[i])
		background.border_width_left=4
		background.set_corner_radius_all(5)
		entries[i].add_theme_stylebox_override("normal",background)
	selected_name.text=City.NAMES[index]
	var pos=City.STOPS[index]
	distance.text="%d m dari sini   •   %s"%[roundi(current.distance_to(Vector2(pos.x,pos.z))),City.zone(Vector2(pos.x,pos.z)) if City.zone(Vector2(pos.x,pos.z))!="" else "Arunika"]
	queue_redraw()

func depart():
	var target=selected
	game.close()
	game.travel(target)

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for i in pins.size():
			if (pins[i]-Vector2(0,13)).distance_to(event.position)<21:
				select(i)
				accept_event()
				return

func caption(value:String,point:Vector2,font_size:int,color:Color,angle=0.0):
	var font=ThemeDB.fallback_font
	var at=Vector2(-font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x/2,font_size*.32)
	draw_set_transform(point,angle)
	draw_string_outline(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,5,Color("fffefa"))
	draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)
	draw_set_transform(Vector2.ZERO)

func _draw():
	draw_rect(Rect2(-position,get_viewport_rect().size),Color("112438dd"))
	draw_rect(map_rect,Color("f4f2ef"))
	var clip=Rect2(24,24,893,670)
	for lot in game.city.footprints:
		if not City.LIMIT.encloses(lot): continue
		draw_rect(Rect2(project(lot.position),lot.size*scale_map),Color("e2e1df"))
	for i in 5:
		draw_rect(Rect2(pins[i]-Vector2(21,41),Vector2(42,34)),Color("dedcda"))
	for i in range(5,City.STOPS.size()):
		draw_rect(Rect2(pins[i]-Vector2(33,47),Vector2(66,39)),Color(City.COLORS[i]).lightened(.78))
	for pair in City.PARKS:
		draw_rect(Rect2(project(Vector2(pair[0]-4,pair[1]-2.45)),Vector2(8,4.9)*scale_map),Color("a8e4c0"))
	for row in [City.canal_line()]:
		var points=PackedVector2Array()
		for p in row: points.append(project(p).clamp(clip.position,clip.end))
		draw_polyline(points,Color("83d3e9"),11,true)
	for pass_no in 2:
		for road in City.ROADS:
			var coords=PackedVector2Array()
			for p in City.path(road[2]): coords.append(project(p).clamp(clip.position+Vector2.ONE*5,clip.end-Vector2.ONE*5))
			var thick=road[1]*2.25
			var fill=Color("fff1cc") if road[1]>=6 else Color("ffffff")
			draw_polyline(coords,Color("c4d0d7") if pass_no==0 else fill,thick+3 if pass_no==0 else thick,true)
	for data in [[0,36,2,0],[1,-39,16,0],[2,10,-42,0],[3,-36,-14,0],[4,-21,-35,-PI/2],[5,21,-30,-PI/2],[6,49,-26,-PI/2],[7,-1,29,-PI/2],[8,-14,42,0],[9,-50,-29,-PI/2],[10,-74,-40,-1.08],[11,100,-10,-PI/2],[12,136,-10,-PI/2],[13,170-28,-22,0],[14,170-28,-45.5,0],[15,146,48,0]]:
		caption(City.ROADS[data[0]][0],project(Vector2(data[1],data[2])),FONT_SIZE,Color("455768"),data[3])
	caption("PUSAT KOTA",project(Vector2(26,-63)),18,Color("566673"))
	caption("PASAR LAMA",project(Vector2(-11,27)),17,Color("586b79"))
	caption("KAWASAN INDUSTRI",project(Vector2(-67,22)),15,Color("7a5a34"))
	caption("PASAR BARU",project(Vector2(118,-62)),18,Color("566673"))
	caption("Kota Arunika",project(Vector2(66,33)),21,INK)
	for item in [["Jl. Kartini",20,66,0],["Jl. Diponegoro",20,90,0],["Jl. Pelita",20,108,0],["Jl. Merdeka",75,78,-PI/2],["Jl. Veteran",-68,78,-PI/2]]: caption(item[0],project(Vector2(item[1],item[2])),FONT_SIZE,Color("455768"),item[3])
	caption("ARUNIKA SELATAN",project(Vector2(38,79)),18,Color("566673"))
	for lot in game.d.lots.values():
		var spot_at=project(Vector2(lot.x,lot.z-3))
		draw_rect(Rect2(spot_at-Vector2(8,8),Vector2(16,16)),INK)
		draw_rect(Rect2(spot_at-Vector2(6,6),Vector2(12,12)),Color("ffbf33"))
		caption(game.Lots.title(lot),spot_at+Vector2(0,17),13,INK)
	for i in pins.size():
		var tip=pins[i]
		var c=tip-Vector2(0,14)
		var color=Color(City.COLORS[i])
		if i==selected: draw_circle(c,23,Color("ffbf33"))
		draw_circle(c+Vector2(0,2),17,Color("25374d40"))
		draw_colored_polygon(PackedVector2Array([c+Vector2(-11,10),c+Vector2(11,10),tip+Vector2(0,9)]),Color.WHITE)
		draw_circle(c,16,Color.WHITE)
		draw_circle(c,13,color)
		draw_string(ThemeDB.fallback_font,c+Vector2(-13,5),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,26,14,Color.WHITE)
	if errand.visible:
		var door=project(Vector2(game.spot(game.Errand.STOP).x,game.spot(game.Errand.STOP).z))
		draw_circle(door,17,Color("a3322640"))
		draw_circle(door,12,Color.WHITE)
		draw_circle(door,9,Color("a33226"))
		caption(game.Errand.home_name(game.d.errand),door+Vector2(0,24),14,Color("a33226"))
	var here=project(current)
	draw_circle(here,14,Color("207df038"))
	draw_circle(here,9,Color.WHITE)
	draw_circle(here,6,Color("207df0"))
	draw_rect(Rect2(35,35,280,54),Color("ffffffef"))
	draw_string(ThemeDB.fallback_font,Vector2(51,59),"Peta Kota Arunika",HORIZONTAL_ALIGNMENT_LEFT,-1,19,INK)
	draw_string(ThemeDB.fallback_font,Vector2(51,78),"Pilih nomor tujuan",HORIZONTAL_ALIGNMENT_LEFT,-1,13,INK)
	draw_rect(Rect2(35,645,225,38),Color("ffffffef"))
	draw_circle(Vector2(52,664),6,Color("207df0"))
	draw_string(ThemeDB.fallback_font,Vector2(66,669),"Kamu",HORIZONTAL_ALIGNMENT_LEFT,-1,14,INK)
	draw_line(Vector2(136,664),Vector2(136+scale_map*10,664),INK,3)
	draw_string(ThemeDB.fallback_font,Vector2(195,669),"10 m",HORIZONTAL_ALIGNMENT_LEFT,-1,14,INK)
	caption("U",Vector2(886,56),16,INK)
	draw_colored_polygon(PackedVector2Array([Vector2(886,69),Vector2(878,90),Vector2(886,85),Vector2(894,90)]),INK)
