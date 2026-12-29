extends Node3D

# The city and the room share the player and the career. Only one room is loaded.
const ORIGIN=Vector3(240,0,0)
const ENTRY=Vector3(0,.04,2.3)
const EXIT=Vector3(0,0,4.12)
const City=preload("res://src/city.gd")
const Employee=preload("res://src/employee.gd")
const STAFF={
	2:[["Rani","Percetakan","Female_14"],["Bima","Pesanan","06"]],
	3:[["Dimas","Pengadaan","02"],["Ayu","Kontrak","Female_13"]],
	4:[["Wulan","Tender publik","30_Female"],["Rizal","Verifikasi","29"]],
	5:[["Ratih","Pengaduan","Female_07"],["Arif","Pencegahan","32"]],
	6:[["Sari","Pengadaan","19_Female_Police"],["Agus","Verifikasi","19_Police"]],
	7:[["Maya","Pengadaan","23_Female_Doctor"],["Irfan","Verifikasi","25_Doctor"]],
	8:[["Bayu","Pengadaan","20_Police"],["Laras","Verifikasi","20_Female_Police"]],
	9:[["Nadia","Teller","Female_05"],["Fajar","Rekening","05"]],
	10:[["Tika","Perizinan","Female_06"],["Reza","Konsultasi","04"]]
}
const THEMES={2:"80499d",3:"2e5877",4:"266b88",5:"a8293d",6:"265fac",7:"12796d",8:"a5681e",9:"106075",10:"604989"}
var location:int
var accent:Color
var desks:Array[Vector3]=[]
var workers:Array[Employee]=[]
var signs:Array[Label3D]=[]
var stock={}
var materials={}
var target=-1

func name_of() -> String: return City.NAMES[location]
func crew(i:int) -> Array: return STAFF[location][i]

func solid(center:Vector3,extent:Vector3):
	var body=StaticBody3D.new()
	var box=BoxShape3D.new()
	box.size=extent
	var hit=CollisionShape3D.new()
	hit.shape=box
	body.add_child(hit)
	body.position=center
	add_child(body)
	return body

func panel(center:Vector3,extent:Vector3,tint:Color,blocking=false):
	var item=MeshInstance3D.new()
	var shape=BoxMesh.new()
	shape.size=extent
	item.mesh=shape
	if not materials.has(tint):
		var finish=StandardMaterial3D.new()
		finish.albedo_color=tint
		finish.roughness=.86
		materials[tint]=finish
	item.material_override=materials[tint]
	item.position=center
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	if blocking: solid(center,extent)

# Center each imported mesh over its footprint, including off-center carpet tiles.
func prop(asset:String,x:float,z:float,y=0.0,yaw=0.0,factor=1.0,blocking=true,height_scale=1.0):
	if not stock.has(asset):
		var folder="district" if asset in ["coffee_machine","Prop_Planter_Single","Ar2"] else "office"
		var source=(load("res://assets/%s/%s.glb"%[folder,asset]) as PackedScene).instantiate()
		var part:MeshInstance3D=source.find_children("*","MeshInstance3D",true,false)[0]
		stock[asset]=[part.mesh,part.transform.basis]
		source.free()
	var item=MeshInstance3D.new()
	item.mesh=stock[asset][0]
	var axes=Basis(Vector3.UP,yaw)*stock[asset][1].scaled(Vector3(1,height_scale,1)*factor)
	var box=Transform3D(axes,Vector3.ZERO)*item.mesh.get_aabb()
	var foot=box.get_center()
	foot.y=box.position.y
	item.transform=Transform3D(axes,Vector3(x,y,z)-foot)
	add_child(item)
	if blocking: solid(Vector3(x,y+box.size.y*.5,z),box.size)
	return y+box.size.y

func caption(value:String,point:Vector3,pixel:float,ink=Color.WHITE) -> Label3D:
	var label=Label3D.new()
	label.text=value
	label.font_size=56
	label.pixel_size=pixel
	label.outline_size=12
	label.outline_modulate=Color("112939")
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate=ink
	label.no_depth_test=true
	label.position=point
	add_child(label)
	return label

func shell():
	var trim=Color("25394a")
	var cream=Color("f1e7d3")
	var tile=Color("e3c298")
	panel(Vector3(0,-.23,0),Vector3(15.3,.46,9.3),trim,true)
	panel(Vector3(0,-.47,0),Vector3(60,.04,40),Color("152539"))
	for x in [-6,-3,0,3,6]:
		for z in [-3,0,3]: prop("floor_3x3",x,z,.002,0,1,false)
	panel(Vector3(0,1.72,-4.58),Vector3(15.3,3.5,.18),cream,true)
	panel(Vector3(0,1.66,-4.43),Vector3(7.65,3.32,.16),accent)
	panel(Vector3(0,3.42,-4.52),Vector3(15.4,.16,.42),trim)
	panel(Vector3(0,3.28,-4.29),Vector3(7.65,.065,.08),Color("ffca5a"))
	caption(name_of().to_upper(),Vector3(0,2.78,-4.25),.0093)
	for side in [-1,1]:
		panel(Vector3(side*7.54,.7,0),Vector3(.18,1.42,9.15),cream,true)
		panel(Vector3(side*7.54,1.44,0),Vector3(.22,.09,9.18),accent)
		panel(Vector3(side*5.68,2.0,-4.43),Vector3(3.02,2.13,.09),trim)
		for i in [-1,0,1]:
			panel(Vector3(side*5.68+i*.97,2.0,-4.37),Vector3(.91,1.98,.05),Color("aad9df"))
		panel(Vector3(side*4.42,.24,4.5),Vector3(6.25,.52,.19),cream,true)
		panel(Vector3(side*4.42,.54,4.5),Vector3(6.27,.09,.22),accent)
		panel(Vector3(side*1.29,.65,4.5),Vector3(.18,1.32,.26),trim,true)
		panel(Vector3(side*1.29,1.33,4.5),Vector3(.2,.09,.28),Color("ffd453"))
	# The central aisle ends at an explicit E exit, never an accidental teleport.
	solid(Vector3(0,.75,4.61),Vector3(2.6,1.5,.15))
	panel(Vector3(0,.014,2.48),Vector3(2.36,.015,3.98),accent)
	for side in [-1,1]:
		panel(Vector3(side*1.08,.022,2.48),Vector3(.036,.01,3.9),tile)
	caption("KELUAR",Vector3(0,.2,4.27),.0068,Color("ffdc80"))
	prop("wall_clock",0,-4.25,1.34,0,1.25,false)
	for side in [-1,1]:
		for n in 5:
			panel(Vector3(side*(3.22+.115*n),1.65,-4.32),Vector3(.048,3.15,.08),tile)
		panel(Vector3(side*1.5,1.8,-4.315),Vector3(1.56,.035,.06),tile)
		panel(Vector3(side*5.62,.87,-4.34),Vector3(3.19,.09,.21),trim)
		prop("Prop_Planter_Single",side*3.65,-3.74,0,0,.5)
		prop("Ar2",side*3.65,-3.74,.25,0,.72,false)
		panel(Vector3(side*4.42,.49,4.36),Vector3(6.25,.035,.05),tile)
	# The exit and service cues share the same gold highlight.
	panel(Vector3(0,.025,4.36),Vector3(2.13,.01,.06),Color("ffcc64"))

func counter(i:int,x:float,z:float):
	var y=prop("desk1" if location in [2,5,9] else "desk2",x,z,0,PI,1.12,true,.735)
	var side=-1 if i==0 else 1
	prop("computer_monitor",x,z+.06,y,PI,.82,false)
	prop("computer_keyboard",x,z-.458,y,PI,.74,false)
	prop("computer_mouse",x+side*.35,z-.445,y,0,1,false)
	prop("paper_stack_large",x-side*.7,z+.2,y,0,1,false)
	prop("desk_phone" if i==0 else "mug",x-side*.71,z-.24,y,0,.9,false)
	prop("office_chair_blue",x,z-.935,0,PI,.86,false)
	var chair=get_child(-1) as MeshInstance3D
	var chair_hit=solid(Vector3(x,.44,z-.935),Vector3(.72,.88,.68))
	panel(Vector3(x,.395,z+.621),Vector3(2.36,.5,.04),accent)
	for dx in [-.48,.48]:
		panel(Vector3(x+dx,.41,z+.644),Vector3(.63,.025,.02),Color("e9c884"))
	caption("0"+str(i+1),Vector3(x,.42,z+.69),.0056)
	panel(Vector3(x,.656,z+.646),Vector3(2.36,.045,.03),Color("ffcd6a"))
	var data=crew(i)
	var npc=Employee.new()
	add_child(npc)
	npc.setup(data[2],Vector3(x,0,z),i,location,chair,chair_hit)
	npc.monitor(Vector3(x,y,z+.06),accent)
	workers.append(npc)
	desks.append(Vector3(x,0,z+1.14))
	signs.append(caption(data[0]+"  •  "+data[1],Vector3(x,2.21,z-1.03),.0055))

func arrange(index:int):
	location=index
	accent=Color(THEMES[index])
	shell()
	var offset={2:-.35,3:.35,4:.65,5:0.0,6:.65,7:-.65,8:-.35,9:0.0,10:.35}[index]
	counter(0,-2.12,-.75-offset)
	counter(1,2.12,-.75+offset)
	var side=-1 if index in [3,5,8,10] else 1
	var fabric="red" if index in [2,5,8] else ("green" if index in [7,9] else "blue")
	prop("couch_"+fabric,side*6.49,1.65,0,-side*PI/2,.95)
	prop("water_cooler_bottle_attached",side*6.5,-.36,0,0,.8)
	if index in [6,7]:
		prop("books",-side*4.47,2.88,.891,0,.58,false)
	if index==9:
		for seat in [4.7,5.7,6.7]:
			prop("conference_chair_black",-side*seat,.68,0,PI,.94)
	var top=prop("file_cabinet_large",side*5.25,-3.87)
	prop("books",side*5.25,-3.87,top,0,1,false)
	var storage=prop("file_cabinet_large_open",-side*5.75,-3.86)
	prop("file_binder",-side*5.34,-3.88,storage,0,1,false)
	prop("circular_desklamp",-side*6.1,-3.84,storage,0,1,false)
	if index in [3,4,8]:
		var table=prop("conference_desk",-side*5.95,1.24,0,PI/2,.76)
		for seat in [-.05,1.24,2.53]:
			prop("conference_chair_black",-side*4.57,seat,0,-side*PI/2,.8)
		prop("paper_stack_large",-side*5.9,.85,table,0,1,false)
		prop("mug",-side*6.2,1.9,table,0,1,false)
	elif index in [2,6,7]:
		prop("whiteboard",-side*5.8,-1.95,0,0,.9)
		prop("book_case_with_back",-side*7.03,1.68,0,side*PI/2,.94)
		var work=prop("desk1",-side*5.15,2.9)
		prop("computer_tower",-side*5.9,2.88,work,0,1,false)
		prop("computer_monitor",-side*5.13,2.75,work,0,.84,false)
		prop("computer_keyboard",-side*5.13,3.1,work,0,.75,false)
	else:
		prop("divider_wood" if index==5 else "divider_black_blue_low",-side*5.62,-.87,0,0,.92)
		for seat in [4.7,5.7,6.7]:
			prop("conference_chair_black",-side*seat,2.15,0,PI,1)
		var surface=prop("file_cabinet_large",-side*6.87,3.46,0,PI/2,.85)
		prop("coffee_machine",-side*6.88,3.46,surface,side*PI/2,.36,false)
	for x in [-4,4]:
		var light=OmniLight3D.new()
		light.position=Vector3(x,4.1,.15)
		light.light_color=Color("ffebcf")
		light.light_energy=.61
		light.omni_range=8
		add_child(light)

func attendance(schedule):
	for i in workers.size():
		var p=schedule.roster[(location-2)*2+i]
		var present=p.state==schedule.WORK
		var worker=workers[i]
		signs[i].text=p.person[0]+"  •  "+(p.person[1] if present else p.state)
		if present==worker.visible: continue
		worker.visible=present
		worker.collision_layer=1 if present else 0
		worker.collision_mask=1 if present else 0
		worker.change(Employee.Activity.WORK)
		worker.attention=0
		if present:
			worker.sit_pose(0)
			worker.position=worker.route[2]
			worker.rotation.y=PI
			worker.waypoint=1
			worker.change(Employee.Activity.RETURN)
			worker.animator.seek(0,true)
		else:
			worker.sit_pose(1)
		worker.display.set_shader_parameter("active",present)

func approach(point:Vector3,dt:float) -> String:
	var local=point-ORIGIN
	target=-1
	var closest=INF
	for i in desks.size():
		var worker=workers[i]
		var distance=local.distance_to(desks[i])
		if worker.visible: worker.advance(dt,local,distance<1.56)
		var gap=local.distance_to(worker.position) if worker.visible else INF
		var score=minf(distance/1.56,gap/1.4)
		if score<1 and score<closest:
			closest=score
			target=i
		signs[i].position=worker.position+Vector3.UP*lerpf(2.17,1.74,worker.seated)
	for i in signs.size():
		signs[i].modulate=Color("ffcf4c") if i==target else Color.WHITE
	if target>=0 and not workers[target].visible: return "E   •   Cek jadwal "+crew(target)[0]
	if target>=0: return "E   •   Bicara dengan "+crew(target)[0]
	if local.distance_to(EXIT)<1.45:
		target=2
		return "E   •   Keluar ke jalan"
	return "Dekati pegawai atau pintu keluar   •   E"
