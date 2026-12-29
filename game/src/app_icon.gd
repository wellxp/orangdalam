extends Control
# Phone icons drawn from plain shapes, so each app differs in form, not only colour.
const COLORS={"ChatKita":"17805f","e-Proyek":"266b88","BizMarket":"b5561f","BankKu":"5a4a94","CompanyOS":"33485c","Kalender":"b03a4a"}
var key=""
var badge=""

func _draw():
	var s=minf(size.x,size.y)
	draw_set_transform(Vector2((size.x-s)/2,(size.y-s)/2),0,Vector2.ONE*s/48)
	var tile=StyleBoxFlat.new()
	tile.bg_color=Color(COLORS[key])
	tile.set_corner_radius_all(11)
	draw_style_box(tile,Rect2(0,0,48,48))
	var w=Color("fffaf0")
	match key:
		"ChatKita":
			draw_rect(Rect2(10,12,28,18),w)
			draw_colored_polygon(PackedVector2Array([Vector2(15,29),Vector2(25,29),Vector2(15,37)]),w)
			for x in [17,24,31]: draw_circle(Vector2(x,21),2,Color(COLORS[key]))
		"e-Proyek":
			draw_colored_polygon(PackedVector2Array([Vector2(24,8),Vector2(40,18),Vector2(8,18)]),w)
			for x in [11,18.5,26,33.5]: draw_rect(Rect2(x,20,4,13),w)
			draw_rect(Rect2(8,35,32,4),w)
		"BizMarket":
			for i in 4: draw_rect(Rect2(9+i*7.5,10,7.5,10),w if i%2==0 else Color("f3c58f"))
			draw_rect(Rect2(11,22,26,16),w)
			draw_rect(Rect2(27,26,7,12),Color(COLORS[key]))
		"BankKu":
			draw_rect(Rect2(8,13,32,22),w)
			draw_rect(Rect2(8,18,32,5),Color(COLORS[key]))
			draw_rect(Rect2(12,28,10,3),Color(COLORS[key]))
		"CompanyOS":
			draw_rect(Rect2(18,10,12,6),w,false,3)
			draw_rect(Rect2(8,16,32,21),w)
			draw_rect(Rect2(8,25,32,2),Color(COLORS[key]))
			draw_rect(Rect2(21,23,6,6),Color(COLORS[key]))
		"Kalender":
			draw_rect(Rect2(10,12,28,26),w)
			draw_rect(Rect2(10,12,28,6),Color("f3c0c0"))
			for y in 2:
				for x in 3: draw_rect(Rect2(14+x*7.5,22+y*7.5,4.5,4.5),Color(COLORS[key]))
	if badge!="":
		draw_circle(Vector2(44,5),9,Color("ffc247"))
		draw_string(ThemeDB.fallback_font,Vector2(35,10),badge,HORIZONTAL_ALIGNMENT_CENTER,18,14,Color("10273a"))
