extends Node3D

# Shared by the world, service prompts, fast travel and the street atlas.
const LIMIT=Rect2(-86,-72,246,184)
const NAMES=["Warung Ibu","Rumah","Cetak Rani","PT Arunika","Balai Kota","Komisi Integritas","Dinas Pendidikan","Dinas Kesehatan","Dinas Pekerjaan Umum","Bank Arunika","Dinas Perizinan","Gudang Karya","Grosir Hemat","Arunika Motor",
	"Sinar Kertas","Konveksi Melati","Mebel Jati Arum","Datakom Resmi","Bangunan Kokoh","Arena Olahraga","Dapur Nusa","Kebun Rindang","Swalayan Arunika","Apotek Sehat","Emas Kencana","Kafe Senja","Arunika Properti","Ruko Niaga"]
const STOPS=[Vector3(-11,0,.45),Vector3(0,0,.45),Vector3(11,0,.45),Vector3(-8,0,13.5),Vector3(8,0,13.5),
	Vector3(34,0,-47),Vector3(-35,0,-19),Vector3(-63,0,-3),Vector3(-6,0,-47),Vector3(34,0,-3),Vector3(34,0,37),Vector3(-57.2,0,37.7),
	Vector3(-34,0,27.2),Vector3(58.3,0,28.6),
	Vector3(110,0,-27),Vector3(119.5,0,-27),Vector3(129,0,-27),Vector3(144.5,0,-27),Vector3(154,0,-27),
	Vector3(110,0,-50.5),Vector3(119.5,0,-50.5),Vector3(129,0,-50.5),Vector3(119.5,0,-3),Vector3(129,0,-3),
	Vector3(144.5,0,-3),Vector3(154,0,-3),Vector3(110,0,-3),Vector3(118,0,43)]
# The shops of Pasar Baru: stop, frontage, depth, floors.
const MARKET=[[14,8,8,2],[15,8,8,3],[16,8.4,9,2],[17,8.4,9,3],[18,8,9,2],[19,8.4,9,2],[20,8,8,2],[21,8,8,2],[22,8.6,9,2],[23,7.6,8,2],[24,7.6,8,3],[25,8,8,2],[26,8,8,3]]
# Nine shop houses that wait for the player's own business.
const ROW=9
const ROW_WIDTH=3.05
const COLORS=["df7a34","168b70","a24bb8","36578b","256ca3","c73445","2369be","008d89","a27021","126d85","624598","8a5a2b","3f7a3a","8c2f39","2e6d8e","a24b7a","8a5a2b","2f5fa8","b8432f","3f7d55","c9661c","4c8a3a","168b70","c73445","b8860b","7a4a2b","36578b","d19a2a"]
# Keep bends at least one crossing road width away from a junction. The kit
# intersection is straight, so a bend inside it leaves jagged kerbs.
# Streets run past LIMIT so the camera never reaches a dead end.
const ROADS=[
	["Jl. Trunojoyo",4,[-111,2,186,2]],
	["Jl. Melawai Raya",4,[-111,16,186,16]],
	["Jl. Senopati",7,[-111,-42,56,-42,67,-35,75,-22,79,-8,79,2]],
	["Jl. Pakubuwono VI",5,[-111,-14,76.4,-14]],
	["Jl. Hang Tuah Raya",6,[-21,-98,-21,23,-28,35.5,-28,140]],
	["Jl. Sisingamangaraja",7,[21,-98,21,25,15,35.5,15,140]],
	["Jl. Gunawarman",5,[49,-98,49,140]],
	["Jl. Panglima Polim",5,[-1,16,-1,140]],
	["Jl. Wijaya I",6,[-111,42,58,42,76,29,186,29]],
	["Jl. Bumi",4,[-50,-98,-50,-8.8,-47,-2.2,-47,140]],
	["Jl. Teuku Nyak Arief",5,[-78.5,-14,-78.5,-32,-67,-55,-68,-98]],
	["Jl. Niaga Raya",6,[100,-98,100,140]],
	["Jl. Saudagar",5,[136,-98,136,140]],
	["Jl. Pasar Baru",5,[100,-22,186,-22]],
	["Jl. Kencana",5,[100,-45.5,186,-45.5]],
	["Jl. Ruko Niaga",5,[100,48,186,48]],
	["",3,[0,-42,0,-14]],["",3,[63,-14,63,20.5,69,34]],
	["",3,[-78.5,2,-78.5,28,-23.8,28]],["",3,[-1,30,18.1,30]],
	["",3,[-50,-68,49,-68]],["",3,[-67,16,-67,42]],
	["",3,[40,2,40,16]],
	["",3,[-21,22,-1,22]],
	# The southern half of the city.
	["Jl. Kartini",5,[-111,66,186,66]],
	["Jl. Diponegoro",6,[-111,90,186,90]],
	["Jl. Pelita",5,[-111,108,186,108]],
	["Jl. Merdeka",5,[75,66,75,140]],
	["Jl. Veteran",4,[-68,66,-68,140]]
]
const LARGE="Building_Large_2"
const MEDIUM="Building_Medium_2_001"
const SMALL="Building_Small_1"
# Model, frontage width. Doors face positive Z.
const OFFICES=[[LARGE,18],[MEDIUM,15],[SMALL,11],[LARGE,17],[MEDIUM,12],[SMALL,12]]
const BLOCKS=[
	[-58,-49,9],[-35,-49,11],[9,-49,10],[62,-51,12],
	[-60,-22,10],[-10,-21,9],[10,-21,9],[34,-21,10],[55,-21,7],
	[-34,-3,8],[56,-3,5],[-33,12,8],[33,12,6],[69,12,8],
	[-57,25,5],[-12,36,10],[7,28,7],[58.3,27,6],[-34,26,5],
	[-55.5,53.4,7,"Lumbung"],[-14,54,6],[32,53,7],[57,54,6]]
# Shops on the ground floor of ordinary blocks: block, stop.
const SHOPS={18:12,17:13}
const PARKS=[[-7,49],[34,-32.5],[7,-32.5],[75,-50],[-63,6],[-38.5,34],[39,49],[6.75,35]]
# Paved yards of the industrial quarter.
const YARDS=[Rect2(-64,31,14,6.5),Rect2(-82,31,12,6.5),Rect2(-81.5,46.5,31,2)]
var streets=[]
var lanterns:Array[Vector2]=[]
var meshes={}
var batches={}
var test_layout={}
var footprints:Array[Rect2]=[]

static func path(points:Array) -> PackedVector2Array:
	var result=PackedVector2Array()
	for i in range(0,points.size(),2): result.append(Vector2(points[i],points[i+1]))
	return result

func mesh_for(asset:String) -> Mesh:
	if not meshes.has(asset):
		var source=(load("res://assets/district/"+asset+".glb") as PackedScene).instantiate()
		var mesh=source.find_children("*","MeshInstance3D",true,false)[0].mesh
		if asset in [LARGE,MEDIUM,SMALL,"Sidewalk_NoCurb_3m","Street_Asphalt_6x6"]:
			for i in mesh.get_surface_count():
				var material=mesh.surface_get_material(i)
				if material is StandardMaterial3D: material.vertex_color_use_as_albedo=false
			if asset in [LARGE,MEDIUM,SMALL]: kampung.repaint(mesh,{LARGE:"brick",MEDIUM:"mint",SMALL:"peach"}[asset])
		meshes[asset]=mesh
		source.free()
	return meshes[asset]

func place(asset:String,point:Vector3,width:float,depth:float,angle=0.0):
	var box=mesh_for(asset).get_aabb()
	var tile_basis=Basis(Vector3.UP,-angle).scaled_local(Vector3(width/box.size.x,1,depth/box.size.z))
	var mid=box.get_center()
	mid.y=box.end.y
	var key=Vector3i(floori(point.x/28),floori(point.z/28),0)
	var group=asset+str(key)
	if not batches.has(group): batches[group]=[asset,[]]
	batches[group][1].append(Transform3D(tile_basis,point-tile_basis*mid))

func flush():
	for group in batches.values():
		# Headless Godot returns identity for GPU instance transforms.
		if get_parent().test_mode and group[0] in ["StreetLight","Street_4WayIntersection","Street_TIntersection","Sidewalk_Straight_3m","Street_2Lane_noSidewalk"]:
			if not test_layout.has(group[0]): test_layout[group[0]]=[]
			for pose in group[1]: test_layout[group[0]].append(Vector2(pose.origin.x,pose.origin.z))
		var node=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=mesh_for(group[0])
		mm.instance_count=group[1].size()
		for i in mm.instance_count: mm.set_instance_transform(i,group[1][i])
		node.multimesh=mm
		if group.size()==2: node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	batches.clear()

func street_name(p:Vector2) -> String:
	var distance=INF
	var title=""
	for street in streets:
		var line=street[1]
		for j in range(1,line.size()):
			var gap=Geometry2D.get_closest_point_to_segment(p,line[j-1],line[j]).distance_to(p)
			if gap<distance:
				distance=gap
				title=street[0]
	return title

# The three quarters of the city, or an empty string in between.
static func zone(p:Vector2) -> String:
	if p.y>58: return "Arunika Selatan"
	if p.x>92: return "Pasar Baru"
	if p.x<-48 and p.y>17.5: return "Kawasan Industri"
	if absf(p.x)<21 and p.y>-12 and p.y<42: return "Pasar Lama"
	if p.y<-16 and p.x>-48: return "Pusat Kota"
	return ""

func on_bridge(point:Vector2) -> bool:
	for route in ROADS:
		var line=path(route[2])
		for j in range(1,line.size()):
			if Geometry2D.get_closest_point_to_segment(point,line[j-1],line[j]).distance_to(point)<route[1]*.5+.5: return true
	return false

func building(asset:String,x:float,front:float,width:float,office=-1):
	var node=MeshInstance3D.new()
	node.mesh=mesh_for(asset)
	var box=node.mesh.get_aabb()
	var factor=width/box.size.x
	var stretch=Vector3.ONE*factor
	if office==7 or office==9: stretch.z=5.5/box.size.z
	var foot=box.get_center()
	foot.y=box.position.y
	foot.z=box.end.z
	node.transform=Transform3D(Basis.from_scale(stretch),Vector3(x,.028,front)-foot*stretch)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.name=NAMES[office] if office>=0 else asset
	add_child(node)
	var size=box.size*stretch
	hiders.append(node)
	footprints.append(Rect2(x-width*.5,front-size.z,width,size.z))
	get_parent().obstacle(Vector3(x,size.y*.5,front-size.z*.5),size)
	kampung.cap(node,size,Vector3(x,.028+size.y,front-size.z*.5))
	if office<0: return
	var office_sign=Label3D.new()
	office_sign.text=NAMES[office].to_upper()
	office_sign.font_size=64
	office_sign.pixel_size=minf(.013,12.0/(office_sign.text.length()*43.0))
	office_sign.outline_size=20
	office_sign.outline_modulate=Color(COLORS[office]).darkened(.4)
	office_sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	office_sign.position=Vector3(x,3.2,front+1.1)
	add_child(office_sign)
	signs.append(office_sign)
	var greenery=[-1,1] if office<11 else []
	for side in greenery:
		var px=x+side*3.5
		place("Prop_Planter_Single",Vector3(px,.6,front+1.35),1.4,1.4)
		plant("Ar14",px,front+1.35,.78,.56)
		plant("Ar6",px,front+1.35,1.48,.56)
		get_parent().obstacle(Vector3(px,.55,front+1.35),Vector3(1.4,1,1.4))
	for side in greenery:
		tree(x+side*(width*.5+1),front+1,.83)
		var length=width*.5-4.35
		garden(x+side*(4.35+length*.5),front+.78,length,.94)
		for j in floori(length/.57):
			plant("Ar14",x+side*(4.66+j*.57),front+.78,.49+.06*sin(j))
	var pin=Label3D.new()
	pin.text="▼"
	pin.font_size=60
	pin.pixel_size=.012
	pin.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	pin.modulate=Color("ffcc45")
	pin.position=Vector3(x,1.3,front+1.1)
	add_child(pin)

const TREES=["Arbol8","Arbol10","Arbol13","Arbol12"]
var plant_materials={}
var trunks:Array[Vector2]=[]
var hiders:Array[MeshInstance3D]=[]
# Building -> the clay roof standing on it.
var caps={}
# Open land that belongs to something: rice, the football field.
var fields:Array[Rect2]=[]
var kampung=preload("res://src/kampung.gd").new()
# Streets of shop houses. The other plots are kampung.
const RUKO=[1,2,3,5,6,7,8,15,16]

func plant(asset:String,x:float,z:float,height:float,y=.035):
	var mesh=mesh_for(asset)
	for i in mesh.get_surface_count():
		var mat=mesh.surface_get_material(i) as StandardMaterial3D
		if not mat or plant_materials.has(mat): continue
		plant_materials[mat]=true
		mat.roughness=1
		if mat.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED:
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			mat.alpha_scissor_threshold=.32
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
			mat.albedo_color=Color("d1f5ce")
	var turn=fposmod(x*5.27+z*3.1,TAU)
	var spread=1.36 if asset in ["Arbol10","Arbol12","Arbol13"] else 1.0
	var basis=Basis(Vector3.UP,turn).scaled_local(Vector3(spread,1,spread)*height)
	var group=asset+str(Vector2i(floori(x/22),floori(z/22)))
	if not batches.has(group): batches[group]=[asset,[],true]
	batches[group][1].append(Transform3D(basis,Vector3(x,y,z)))

func tree(x:float,z:float,factor:float,solid=true):
	var variant=absi(roundi(x*13+z*11))%4
	plant("Arbol2" if solid and variant%2==0 else TREES[variant],x,z,4.65*factor)
	trunks.append(Vector2(x,z))
	if solid: get_parent().obstacle(Vector3(x,1,z),Vector3(.45,2,.45))

static func canal_x(z:float) -> float:
	return -87.0+sin(z/17.0)

static func canal_line() -> PackedVector2Array:
	var line=PackedVector2Array()
	for z in range(-104,149,6): line.append(Vector2(canal_x(z),z))
	return line

func in_canal(p:Vector2) -> bool:
	return absf(p.x-canal_x(p.y))<4

func garden(x:float,z:float,width:float,depth:float):
	var lawn=MeshInstance3D.new()
	lawn.mesh=PlaneMesh.new()
	lawn.scale=Vector3(width*.5,1,depth*.5)
	lawn.position=Vector3(x,.03,z)
	var grass=StandardMaterial3D.new()
	grass.albedo_texture=preload("res://assets/district/Bush_07.jpg")
	grass.uv1_scale=Vector3(width/2,depth/2,1)
	grass.albedo_color=Color("cfe4b7")
	lawn.material_override=grass
	add_child(lawn)

func park(x:float,z:float):
	garden(x,z,8,4.9)
	for offset in [Vector2(-2.5,-1),Vector2(2.6,-.65)]:
		tree(x+offset.x,z+offset.y,.96+offset.y*.13)
	for i in 11:
		plant("Ar14",x-3.25+i*.65,z-1.83,.53+.09*sin(i))
	for side in [-1,1]:
		for j in 4:
			plant("Ar6" if j%2 else "Ar10",x+side*(3.35-.48*j),z+1.55-.24*cos(j),.66+.13*sin(j))

func landscape():
	for i in 5:
		var sign=Label3D.new()
		sign.text=NAMES[i].to_upper()
		sign.font_size=60
		sign.pixel_size=.0105
		sign.outline_size=19
		sign.outline_modulate=Color(COLORS[i]).darkened(.52)
		sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sign.position=STOPS[i]+Vector3(0,4.33,-1.94)
		sign.no_depth_test=true
		sign.render_priority=12
		sign.outline_render_priority=11
		add_child(sign)
		signs.append(sign)
	for x in [-15,15]:
		plant("Ar14",x,5.25,.71,.39)
		plant("Ar6",x,5.25,1.31,.39)
	for lot in [[0,-1.2],[-11,-1.2],[11,-1.2],[-8,11.8],[8,11.8]]:
		for side in [-1,1]:
			var px=lot[0]+side*3.47
			plant("Ar14",px,lot[1],.55,.66)
			plant("Ar6",px,lot[1],1.15,.66)
	for side in [-1,1]:
		for x in [5.5,16.7]:
			for z in [-6,-3]: tree(side*x,z,.79 if z==-3 else .97,false)
		for x in [14,17]:
			for z in [7,10]: tree(side*x,z,.87,false)
		garden(side*1.32,8.55,1.33,5.99)
		tree(side*1.14,10,.68,false)
		for i in 8:
			plant("Ar14",side*1.42,6+i*.68,.54+.1*cos(i))
			plant("Ar6",side*.92,6.2+i*.65,.46+.08*sin(i))
	# Keep new tree pits off junctions, entrances and residential paths.
	for data in ROADS:
		if data[1]<5: continue
		var line=path(data[2])
		for i in range(1,line.size()):
			var axis=line[i]-line[i-1]
			for step in range(5,int(axis.length()),10):
				for side in [-1,1]:
					var p=line[i-1]+axis.normalized()*step+axis.orthogonal().normalized()*side*(data[1]*.5+1.85)
					if not LIMIT.grow(-2).has_point(p) or on_bridge(p) or in_canal(p): continue
					if abs(p.x)<20 and p.y>-11 and p.y<19: continue
					var clear=true
					for lot in footprints:
						if lot.grow(2.1).has_point(p): clear=false
					for trunk in trunks:
						if trunk.distance_to(p)<4: clear=false
					for stop in STOPS:
						if Vector2(stop.x,stop.z).distance_to(p)<5: clear=false
					if not clear: continue
					tree(p.x,p.y,.82+.105*sin(step))
					plant("Ar14",p.x,p.y,.63)

# A shop house with its own colour, a name and a pin at the door.
func storefront(data:Array):
	var stop=STOPS[data[0]]
	var luck=RandomNumberGenerator.new()
	luck.seed=data[0]*7
	var front=stop.z-2.5
	footprints.append(Rect2(stop.x-data[1]*.5,front-data[2],data[1],data[2]))
	var node=kampung.stand(kampung.ruko(data[1],data[2],data[3],luck,Color(COLORS[data[0]]),true),Vector3(stop.x,.028,front),data[1],data[2],3.1*data[3])
	node.name=NAMES[data[0]]
	name_board(NAMES[data[0]],COLORS[data[0]],Vector3(stop.x,3.4,front+1.1))
	name_board("▼","ffcc45",Vector3(stop.x,1.3,front+1.1))

# Names above the doors grow a little when the view is far away.
var signs=[]
var sign_scale=1.0
func grow_signs(view:float):
	var wanted=snappedf(clampf(1+(view-19)/45.0,1.0,2.4),.1)
	if wanted==sign_scale: return
	sign_scale=wanted
	for sign in signs:
		# The arrows at the doors mean nothing from up here.
		if sign.text=="▼": sign.visible=wanted<1.4
		# Shops of Pasar Baru stand too close together for large names.
		else: sign.scale=Vector3.ONE*(minf(wanted,1.5) if sign.position.x>92 else wanted)
		if not sign.has_meta("over"): sign.set_meta("over",sign.no_depth_test)
		sign.no_depth_test=wanted>1.3 or sign.get_meta("over")

func name_board(value:String,color:String,at:Vector3) -> Label3D:
	var sign=Label3D.new()
	sign.text=value.to_upper()
	sign.font_size=60
	sign.pixel_size=.012 if value=="▼" else minf(.013,7.6/(value.length()*41.0))
	sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	if value=="▼": sign.modulate=Color(color)
	else:
		sign.outline_size=20
		sign.outline_modulate=Color(color).darkened(.4)
	sign.position=at
	add_child(sign)
	signs.append(sign)
	return sign

# What is written above each house of Ruko Niaga.
var boards=[]

func own_row():
	var stop=STOPS[27]
	var front=stop.z-1.5
	var left=stop.x-ROW*ROW_WIDTH*.5
	footprints.append(Rect2(left,front-7,ROW*ROW_WIDTH,7))
	for i in ROW:
		var luck=RandomNumberGenerator.new()
		luck.seed=400+i
		var x=left+(i+.5)*ROW_WIDTH
		kampung.stand(kampung.ruko(ROW_WIDTH,7,2,luck),Vector3(x,.028,front),ROW_WIDTH,7,6.2)
		boards.append(name_board("Disewakan","77726a",Vector3(x,3.1,front+.6)))
		boards[i].pixel_size=.0062
	name_board("Ruko Niaga",COLORS[27],Vector3(stop.x,7.4,front+.6))
	name_board("▼","ffcc45",Vector3(stop.x,1.3,front+1))

# names: what the player runs, in order.
func rename_row(names:Array):
	for i in boards.size():
		boards[i].text=names[i].to_upper() if i<names.size() else "DISEWAKAN"
		boards[i].pixel_size=minf(.0066,2.6/(boards[i].text.length()*41.0))
		boards[i].outline_modulate=Color("1d5b4f") if i<names.size() else Color("4a463f")

func _ready():
	get_parent().get_node("Town/Canopy").hide()
	get_parent().get_node("Town/Arunika").hide()
	get_parent().get_node("Town/Scooters").hide()
	for parked in [[Vector3(-2.36,.03,-.71),"2f8f83",1],[Vector3(13.1,.03,-.45),"c9c4b8",-1],[Vector3(-10.5,.03,12.65),"b3342d",1]]:
		var bike=preload("res://src/scooter.gd").build(Color(parked[1]))
		bike.position=parked[0]
		bike.rotation=Vector3(0,parked[2]*PI*.5,.06)
		add_child(bike)
	kampung.setup(self)
	for node in get_parent().get_node("Town").find_children("* exterior","MeshInstance3D",true,false):
		kampung.repaint(node.mesh,{"RUMAH exterior":"mint"}.get(str(node.name),"brick"))
		if node.name=="PT ARUNIKA exterior": continue
		for i in node.mesh.get_surface_count():
			if node.mesh.surface_get_material(i)!=kampung.plaster.slab: continue
			var flat=AABB(node.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX][0],Vector3.ZERO)
			for p in node.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]: flat=flat.expand(p)
			kampung.cap(node,flat.size,flat.get_center()+Vector3.UP*(flat.size.y*.5+.1))
	var industry=preload("res://src/industry.gd").new()
	industry.prepare(self)
	for pos in PARKS: park(pos[0],pos[1])
	for i in OFFICES.size():
		var p=STOPS[5+i]
		building(OFFICES[i][0],p.x,p.z-2.5,OFFICES[i][1],5+i)
	for i in BLOCKS.size():
		var b=BLOCKS[i]
		if b.size()>3: building(b[3],b[0],b[1],industry.width(b[3]))
		elif SHOPS.has(i): building(MEDIUM if i%2 else SMALL,b[0],b[1],b[2],SHOPS[i])
		else: kampung.plot(b[0],b[1],b[2],b[2]*(.867 if i%2 else 1.166),i in RUKO)
	for shop in MARKET: storefront(shop)
	own_row()
	industry.build()
	kampung.landmarks()
	kampung.line_up()
	kampung.spread()
	kampung.fill()
	kampung.power()
	kampung.carts()
	landscape()
	preload("res://src/ground.gd").new().build(self)
	var roads=preload("res://src/streets.gd").new()
	roads.build(self)
	lanterns=roads.lights
	flush()
