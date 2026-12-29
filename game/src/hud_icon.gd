extends Control
# Line icons for the main screen, drawn on a 24 × 24 grid.
var key=""
var ink=Color.WHITE
var badge=""
# Where the icon goes: the full control, the top of a tile or the left of a button.
var spot="fill"
var pixels=24.0

func _init(name_of="",color=Color.WHITE,size_of=24.0,place="fill"):
	key=name_of
	ink=color
	pixels=size_of
	spot=place
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	if spot=="fill":
		custom_minimum_size=Vector2(pixels,pixels)
		size_flags_vertical=Control.SIZE_SHRINK_CENTER

func mark(value:String):
	if badge==value: return
	badge=value
	queue_redraw()

func shape(points:Array,closed=false):
	var line=PackedVector2Array()
	for i in range(0,points.size(),2): line.append(Vector2(points[i],points[i+1]))
	if closed: line.append(line[0])
	draw_polyline(line,ink,2.0,true)

func fill(points:Array):
	var area=PackedVector2Array()
	for i in range(0,points.size(),2): area.append(Vector2(points[i],points[i+1]))
	draw_colored_polygon(area,ink)

func ring(x:float,y:float,r:float,from=0.0,to=TAU): draw_arc(Vector2(x,y),r,from,to,28,ink,2.0,true)

func _draw():
	var at=Vector2((size.x-pixels)*.5,(size.y-pixels)*.5)
	if spot=="top": at.y=pixels*.3
	if spot=="left": at.x=pixels*.6
	draw_set_transform(at,0,Vector2.ONE*pixels/24.0)
	match key:
		"hari":
			shape([4,6,20,6,20,20,4,20],true)
			shape([4,10.5,20,10.5])
			shape([8,3,8,7]); shape([16,3,16,7])
		"jam":
			ring(12,12,9)
			shape([12,7,12,12,15.5,14])
		"energi": fill([13.5,2,5,13.5,11,13.5,9.5,22,19,9.5,12.5,9.5])
		"stres":
			ring(12,12,9)
			for x in [9,15]: draw_circle(Vector2(x,10),1.3,ink)
			ring(12,18,3.6,PI*1.15,PI*1.85)
		"uang":
			shape([3,7,18,7,18,4,3,7,3,20,21,20,21,7,18,7])
			draw_circle(Vector2(17,13.5),1.6,ink)
		"usaha":
			shape([3,8,21,8,21,20,3,20],true)
			shape([9,8,9,4,15,4,15,8])
			shape([3,13.5,21,13.5])
		"peta":
			shape([3,6,9,3.5,15,6,21,3.5,21,18,15,20.5,9,18,3,20.5],true)
			shape([9,3.5,9,18]); shape([15,6,15,20.5])
		"bank":
			shape([3,9,12,3.5,21,9],true)
			for x in [6,10,14,18]: shape([x,11.5,x,17.5])
			shape([3,20.5,21,20.5])
		"tender":
			shape([5,3,15,3,19,7,19,21,5,21],true)
			for y in [10,13.5,17]: shape([8.5,y,15.5,y])
		"ponsel":
			shape([7,2.5,17,2.5,17,21.5,7,21.5],true)
			draw_circle(Vector2(12,18.5),1.3,ink)
			shape([10.5,5.5,13.5,5.5])
		"menu": for y in [6,12,18]: shape([4,y,20,y])
		"misi":
			shape([6,21.5,6,3])
			fill([7,3.5,19,3.5,16,8,19,12.5,7,12.5])
		"lokasi":
			ring(12,9.5,6.5,PI*.86,PI*2.14)
			shape([6.1,12.2,12,21.5,17.9,12.2])
			draw_circle(Vector2(12,9.5),2.2,ink)
		"cepat":
			fill([4,5,12,12,4,19]); fill([12,5,20,12,12,19])
		"rumah":
			shape([2.5,12,12,3.5,21.5,12])
			shape([5,10.5,5,20.5,19,20.5,19,10.5])
			shape([10,20.5,10,14.5,14,14.5,14,20.5])
		"mobil":
			shape([2.5,16.5,2.5,12,6,11,8.5,6.5,16,6.5,18.5,11,21.5,12,21.5,16.5],true)
			for x in [7,17]: draw_circle(Vector2(x,17),2.6,ink)
		"tidur":
			ring(12,12,8.5,PI*.12,PI*1.45)
			ring(17,7.5,8.2,PI*.62,PI*1.02)
		"istirahat":
			shape([4,9,16,9,16,17,13.5,20,6.5,20,4,17],true)
			ring(17,13,3.4,-PI*.5,PI*.5)
			for x in [8,12]: shape([x,3,x,6.5])
		"staf":
			ring(12,7.5,4)
			ring(12,21,7.5,PI,TAU)
			shape([4.5,21,19.5,21])
		"kantor":
			shape([5,21,5,3,15,3,15,21],true)
			shape([15,10,20,10,20,21,15,21])
			for y in [7,11,15]: shape([8,y,12,y])
		"pinjaman":
			ring(12,12,9)
			shape([12,6.5,12,17.5]); shape([8.5,14,12,17.5,15.5,14])
		"modal":
			ring(12,12,9)
			shape([12,17.5,12,6.5]); shape([8.5,10,12,6.5,15.5,10])
		"buku":
			shape([12,6,12,20.5])
			shape([12,6,8,4,3,4,3,18.5,8,18.5,12,20.5,16,18.5,21,18.5,21,4,16,4,12,6])
		"jamtangan":
			ring(12,12,5.5)
			shape([12,9,12,12,14,13])
			shape([9.5,7,10,2.5,14,2.5,14.5,7]); shape([9.5,17,10,21.5,14,21.5,14.5,17])
		"reputasi":
			var star=[]
			for i in 10:
				var r=9.5 if i%2==0 else 4.0
				star.append_array([12+r*sin(i*PI/5),12.5-r*cos(i*PI/5)])
			shape(star,true)
		"integritas":
			shape([12,2.5,20,5.5,19,14,12,21.5,5,14,4,5.5],true)
			shape([8.5,11.5,11,14.5,15.5,8.5])
		"kekayaan":
			shape([7,3.5,17,3.5,16,11,12,14,8,11],true)
			shape([12,14,12,20]); shape([7.5,20.5,16.5,20.5])
			shape([7,5.5,3.5,5.5,4.5,9,7.6,9.5]); shape([17,5.5,20.5,5.5,19.5,9,16.4,9.5])
		"lunas":
			ring(12,12,9)
			shape([7.5,12.5,11,16,16.5,8.5])
		"audit":
			ring(10,10,6.5)
			shape([15,15,21,21])
		"jual":
			shape([3,3,12,3,21,12,12,21,3,12],true)
			draw_circle(Vector2(7.5,7.5),1.7,ink)
		"kembali":
			shape([20,12,4,12]); shape([10,5.5,4,12,10,18.5])
		"lanjut": shape([9,5.5,15.5,12,9,18.5])
		"toko":
			shape([2.5,4,5.5,4,8,15.5,18.5,15.5,21,7,6.2,7])
			for x in [9.5,17]: draw_circle(Vector2(x,19.5),1.8,ink)
		"kirim":
			shape([2,6,14,6,14,16.5,2,16.5],true)
			shape([14,9.5,18.5,9.5,22,13,22,16.5,14,16.5])
			for x in [6.5,17.5]: draw_circle(Vector2(x,17.5),2.4,ink)
		"makan":
			shape([3,11.5,21,11.5])
			ring(12,11.5,8.5,0,PI)
			for x in [9,14]: shape([x,3.5,x,8])
		"pengaturan":
			for row in [[6,15],[12,8],[18,14]]:
				shape([3.5,row[0],20.5,row[0]])
				draw_circle(Vector2(row[1],row[0]),2.7,ink)
		"simpan":
			shape([4,4,17,4,20.5,7.5,20.5,20.5,4,20.5],true)
			shape([8,4,8,9,15,9,15,4]); shape([7.5,20.5,7.5,14,17,14,17,20.5])
		"suara":
			fill([3,9,7,9,12,4.5,12,19.5,7,15,3,15])
			ring(12.5,12,4,-PI*.35,PI*.35); ring(12.5,12,8,-PI*.35,PI*.35)
		"pintu":
			shape([6,21,6,3,18,3,18,21]); shape([3,21,21,21])
			draw_circle(Vector2(14.5,12.5),1.4,ink)
		"tolak":
			ring(12,12,9)
			shape([8.5,8.5,15.5,15.5]); shape([15.5,8.5,8.5,15.5])
	if badge!="":
		draw_set_transform(Vector2(at.x+pixels*1.05,at.y+pixels*.08),0,Vector2.ONE*pixels/24.0)
		draw_circle(Vector2.ZERO,7.5,Color("c8323f"))
		draw_string(ThemeDB.fallback_font,Vector2(-7.5,4),badge,HORIZONTAL_ALIGNMENT_CENTER,15,11,Color.WHITE)
