extends "res://src/industry.gd"
# Indonesian streets: clay roofs, plastered houses around a gang, shop houses
# and the poles and wires along the road. Shapes are built here, like the
# industrial quarter: one mesh per house so each can fade on its own.

const WALLS=["f2e3c6","cfe3d6","f3cfae","d6dfea","f0dc97","e9c7c0","f4efe4","bcd8d8"]
const DOORS=["7a4a2b","2f6b5c","37597f","8a3b32"]
const SHOPS=["TOKO SEMBAKO","APOTEK SEHAT","WARTEG BAHARI","FOTOKOPI JAYA","PULSA 88","TOKO BANGUNAN","BENGKEL MAJU","RM SEDERHANA RASA","LAUNDRY KILAT","TOKO KAIN INDAH","PANGKAS RAPI","TOKO ELEKTRONIK"]
const CLAY=Color("8f4428")
var roof:SurfaceTool
var tiles:StandardMaterial3D
# Clay, old brown clay, grey zinc and green zinc.
var roofs=[]
var roofing=0
var plaster={}
var signs=0
var gangs=[]
# Shop houses have no terrace: whoever opens the door stands on the pavement.
var ruko_lots:Array[Rect2]=[]
# Materials with lit windows; dusk.gd turns them up in the evening.
var panes=[]
var rooms=0

# A small repeating picture of barrel tiles, four by four.
static func tile_picture() -> ImageTexture:
	var image=Image.create(64,64,true,Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var column=floori(x/16.0)
			var row=floori(y/16.0)
			var curve=sin((x%16+.5)/16.0*PI)
			var light=.62+.42*curve
			if y%16>12: light*=.62
			light*=1.0+.09*sin(column*5.1+row*9.7)
			var color=CLAY*light
			image.set_pixel(x,y,Color(clampf(color.r,0,1),clampf(color.g,0,1),clampf(color.b,0,1)))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

static func grey_picture() -> ImageTexture:
	var image=tile_picture().get_image()
	image.adjust_bcs(1.7,1.0,0.0)
	return ImageTexture.create_from_image(image)

func setup(world):
	city=world
	material=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.vertex_color_is_srgb=true
	material.roughness=.92
	material.albedo_color=Color(.82,.81,.78)
	var picture=Image.create(2,1,false,Image.FORMAT_RGB8)
	picture.set_pixel(1,0,Color("ffbe62"))
	material.emission_enabled=true
	material.emission=Color.BLACK
	material.emission_texture=ImageTexture.create_from_image(picture)
	material.emission_on_uv2=true
	material.emission_energy_multiplier=0
	panes.append(material)
	tiles=StandardMaterial3D.new()
	tiles.albedo_texture=tile_picture()
	tiles.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	tiles.roughness=.95
	for tint in ["ffffff","b99a86","8fa3ad","8fb09a"]:
		var skin=tiles.duplicate()
		skin.albedo_color=Color(tint)
		if roofs.size()>1:
			# Zinc: the same ribs, without the colour of clay.
			skin.albedo_texture=grey_picture()
		roofs.append(skin)
	for pair in [["brick","cbbd9f"],["mint","b3c7b4"],["peach","d0b595"],["slab","8f887c"]]:
		plaster[pair[0]]=StandardMaterial3D.new()
		plaster[pair[0]].albedo_color=Color(pair[1])
		plaster[pair[0]].roughness=.95

# Brick walls become painted plaster and slate becomes clay.
func repaint(mesh:Mesh,paint:String):
	for i in mesh.get_surface_count():
		var source=mesh.surface_get_material(i)
		if source==null: continue
		if source.resource_name=="MI_Glass" and source is StandardMaterial3D and not source in panes:
			source.emission_enabled=true
			source.emission=Color("ffbe62")
			source.emission_energy_multiplier=0
			panes.append(source)
		if source.resource_name.begins_with("MI_RedBrick"): mesh.surface_set_material(i,plaster[paint])
		elif source.resource_name=="MI_Roof_Slate":
			var clay=tiles.duplicate()
			clay.uv1_triplanar=true
			clay.uv1_scale=Vector3.ONE*.8
			mesh.surface_set_material(i,clay)
		elif source.resource_name=="MI_Asphalt": mesh.surface_set_material(i,plaster.slab)

func open():
	start()
	roof=SurfaceTool.new()
	roof.begin(Mesh.PRIMITIVE_TRIANGLES)

func close() -> ArrayMesh:
	var mesh=tool.commit()
	mesh.surface_set_material(0,material)
	var clay=roof.commit_to_arrays()
	if clay[Mesh.ARRAY_VERTEX]!=null and clay[Mesh.ARRAY_VERTEX].size()>0:
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,clay)
		mesh.surface_set_material(mesh.get_surface_count()-1,roofs[roofing])
		roofing=0
	return mesh

# Clay: corners clockwise from outside, the last two along the eave.
func slope(points:Array):
	var last=points[-1]
	var along=(points[-2]-last).normalized()
	var normal=(points[2]-points[0]).cross(points[1]-points[0]).normalized()
	var up=normal.cross(along)
	for i in range(1,points.size()-1):
		for p in [points[0],points[i],points[i+1]]:
			roof.set_normal(normal)
			roof.set_uv(Vector2((p-last).dot(along),(p-last).dot(up))/1.1)
			roof.add_vertex(p)

# Four slopes over a rectangle whose middle is "at".
func hip(at:Vector3,w:float,d:float,rise:float):
	var x=w*.5
	var z=d*.5
	var rx=maxf(0.05,x-z) if w>=d else .05
	var rz=maxf(0.05,z-x) if d>w else .05
	var a=at+Vector3(-rx,rise,-rz)
	var b=at+Vector3(rx,rise,-rz)
	var c=at+Vector3(rx,rise,rz)
	var e=at+Vector3(-rx,rise,rz)
	var p=[at+Vector3(-x,0,-z),at+Vector3(x,0,-z),at+Vector3(x,0,z),at+Vector3(-x,0,z)]
	slope([e,c,p[2],p[3]])
	slope([b,a,p[0],p[1]])
	slope([c,b,p[1],p[2]])
	slope([a,e,p[3],p[0]])
	box(at+Vector3(0,rise-.04,0),Vector3(rx*2+.16,.13,rz*2+.16),CLAY.darkened(.25))
	box(at+Vector3(0,-.12,0),Vector3(w-.05,.12,d-.05),Color("6d4a34"))

# Ridge from left to right, open gables on both sides.
func gable(at:Vector3,w:float,d:float,rise:float,wall:Color):
	var x=w*.5
	var z=d*.5
	slope([at+Vector3(-x,rise,0),at+Vector3(x,rise,0),at+Vector3(x,0,z),at+Vector3(-x,0,z)])
	slope([at+Vector3(x,rise,0),at+Vector3(-x,rise,0),at+Vector3(-x,0,-z),at+Vector3(x,0,-z)])
	box(at+Vector3(0,rise-.05,0),Vector3(w+.05,.14,.22),CLAY.darkened(.25))
	for side in [-1,1]:
		var g=side*(x-.32)
		var tip=[at+Vector3(g,rise-.03,0),at+Vector3(g,-.03,-z),at+Vector3(g,-.03,z)]
		if side<0: tip.reverse()
		tool.set_color(wall)
		tool.set_normal(Vector3(side,0,0))
		for p in tip: tool.add_vertex(p)

func window(at:Vector3,w:float,h:float,out:Vector3):
	var flat=Vector3(1,1,0) if out.z!=0 else Vector3(0,1,1)
	var thin=out.abs()*.08
	var wide=Vector3(w,0,w)*flat
	box(at,wide+thin+Vector3(0,h,0)+wide.normalized()*.16,Color("f7f1e2"))
	# Somebody is home behind most windows.
	rooms+=1
	if hash(rooms)%100<62: tool.set_uv2(SHINE)
	box(at+out*.03+Vector3(0,.08,0),wide+thin+Vector3(0,h-.16,0),Color("54707c"))
	tool.set_uv2(PLAIN)
	box(at+out*.05+Vector3(0,.06,0),wide.normalized()*.06+thin+Vector3(0,h-.12,0),Color("f7f1e2"))

# One storey, a tiled terrace in front. The front stands at z 0.
func house(w:float,d:float,luck:RandomNumberGenerator) -> ArrayMesh:
	open()
	var wall=Color(WALLS[luck.randi_range(0,WALLS.size()-1)])
	var door=Color(DOORS[luck.randi_range(0,DOORS.size()-1)])
	var h=2.75+luck.randf()*.25
	var t=minf(1.25,d*.3)
	var inner=d-t
	box(Vector3(0,0,-d*.5),Vector3(w,.22,d),Color("b9b2a3"))
	box(Vector3(0,.22,-t*.5),Vector3(w-.1,.02,t-.1),Color("a5543a") if luck.randf()<.5 else Color("d9d2c2"))
	box(Vector3(0,.22,-t-inner*.5),Vector3(w-.18,h-.22,inner-.12),wall)
	box(Vector3(0,.22,-t-inner*.5),Vector3(w-.12,.55,inner-.06),wall.darkened(.32))
	var side=1 if luck.randf()<.5 else -1
	box(Vector3(side*w*.23,.22,-t+.03),Vector3(1.02,2.12,.1),Color("f7f1e2"))
	box(Vector3(side*w*.23,.22,-t+.07),Vector3(.86,2.02,.1),door)
	box(Vector3(side*w*.23+.28,1.15,-t+.13),Vector3(.07,.07,.05),Color("e8c55a"))
	window(Vector3(-side*w*.22,1.05,-t+.04),minf(1.1,w*.3),1.1,Vector3.BACK)
	for wing in [-1,1]:
		if inner>2.6: window(Vector3(wing*(w*.5-.08),1.15,-t-inner*.5),.8,.9,Vector3(wing,0,0))
		box(Vector3(wing*(w*.5-.16),.22,-.14),Vector3(.13,h-.3,.13),Color("f7f1e2"))
	# Pots, a bench and a bicycle's worth of clutter on the terrace.
	for i in luck.randi_range(1,3):
		var px=-side*(w*.5-.42-i*.42)
		box(Vector3(px,.24,-.3),Vector3(.22,.22,.22),Color("a8522f"))
		box(Vector3(px,.46,-.3),Vector3(.3,.3,.3),Color("4f8a3d").lightened(.08*i))
	box(Vector3(-side*w*.22,.6,-t+.3),Vector3(1.0,.06,.32),Color("8b5e3c"))
	for leg in [-.42,.42]: box(Vector3(-side*w*.22+leg,.24,-t+.3),Vector3(.06,.36,.28),Color("6d4a34"))
	if luck.randf()<.45: hip(Vector3(0,h,-d*.5),w+.45,d+.35,minf(w,d)*.29)
	else: gable(Vector3(0,h,-d*.5),w+.45,d+.35,d*.25,wall)
	roofing=[0,0,1,0,1][absi(hash([w,rooms]))%5]
	return close()

# A residence of two floors: fence and gate on the street, a front garden, a
# porch on columns, a balcony above it. The gate and the door are in the middle.
func villa(w:float,d:float,grand:bool,flag:bool,luck:RandomNumberGenerator) -> ArrayMesh:
	open()
	var wall=Color(["f6efdf","efe6d2","f3e4cc","e6ebe6"][luck.randi_range(0,3)])
	var white=Color("fbf8ef")
	var iron=Color("23292e")
	var gold=Color("d8a93a")
	var yard=clampf(d*.34,1.35,3.1)
	var bw=w-.5
	var bd=d-yard-.2
	var mid=-yard-bd*.5
	var h=5.7
	box(Vector3(0,0,-d*.5),Vector3(w,.12,d),Color("b9b2a3"))
	for side in [-1,1]: box(Vector3(side*(w*.25+.42),.12,-yard*.5-.08),Vector3(w*.5-1.05,.05,yard-.35),Color("5f8f45"))
	box(Vector3(0,.12,-yard*.5),Vector3(1.6,.03,yard),Color("d9cdb4"))
	# The house itself.
	box(Vector3(0,.12,mid),Vector3(bw,h,bd),wall)
	box(Vector3(0,.12,mid),Vector3(bw+.08,.5,bd+.08),Color("8b8378"))
	for y in [2.95,h-.05]: box(Vector3(0,y,mid),Vector3(bw+.14,.16,bd+.14),white)
	for side in [-1,1]: box(Vector3(side*(bw*.5-.1),.12,-yard+.02),Vector3(.26,h,.1),white)
	box(Vector3(0,.3,-yard+.03),Vector3(1.55,2.35,.1),white)
	for side in [-1,1]:
		box(Vector3(side*.34,.3,-yard+.07),Vector3(.64,2.2,.1),Color("6a3f22"))
		box(Vector3(side*.08,1.25,-yard+.13),Vector3(.05,.3,.05),gold)
	box(Vector3(0,.12,-yard+.5),Vector3(2.0,.18,.95),Color("e8e2d4"))
	var span=bw*.5-1.15
	for side in [-1,1]:
		var x=side*(1.0+span*.5+.05)
		if grand and w>=9 and side==1:
			# Room for the car.
			box(Vector3(x,.12,-yard+.04),Vector3(minf(2.5,span),2.35,.1),white)
			for i in 8: box(Vector3(x,.2+i*.27,-yard+.08),Vector3(minf(2.3,span-.2),.23,.08),Color("a9b0b3").darkened(.06*(i%2)))
		else: window(Vector3(x,.95,-yard+.04),minf(1.5,span*.72),1.45,Vector3.BACK)
		window(Vector3(x,3.75,-yard+.04),minf(1.5,span*.72),1.3,Vector3.BACK)
	window(Vector3(0,3.2,-yard+.04),1.15,1.95,Vector3.BACK)
	# Porch and balcony. The columns of the grand ones reach the roof.
	var out=minf(1.25,yard-.35)
	box(Vector3(0,2.75,-yard+out*.5),Vector3(3.0,.2,out),white)
	for i in 9: box(Vector3(-1.4+i*.35,2.95,-yard+out-.08),Vector3(.07,.62,.07),white)
	box(Vector3(0,3.55,-yard+out-.08),Vector3(3.0,.08,.12),gold if grand else white)
	for side in [-1,1]:
		var c=Vector3(side*1.3,.12,-yard+out-.16)
		box(c,Vector3(.42,.22,.42),white)
		drum(c+Vector3.UP*.22,.15,.13,(h-.45 if grand else 2.42),white,12)
	if grand:
		box(Vector3(0,h-.12,-yard+out*.5),Vector3(3.3,.24,out+.1),white)
		gable(Vector3(0,h+.12,-yard+out*.5-.3),3.6,out+1.2,.85,white)
	hip(Vector3(0,h+.12,mid),bw+.7,bd+.6,minf(bw,bd)*.27)
	# Fence: a low wall, iron bars, pillars with a lamp at the gate.
	var long=w*.5-1.0
	for side in [-1,1]:
		var x=side*(1.0+long*.5)
		box(Vector3(x,.03,-.12),Vector3(long,.62,.16),wall.darkened(.08))
		box(Vector3(x,1.42,-.12),Vector3(long,.05,.05),iron)
		for i in int(long/.24)+1: box(Vector3(side*(1.0+.05+i*.24),.65,-.12),Vector3(.035,.95,.035),gold if grand and i%2==0 else iron)
		for px in [.95,w*.5-.14]:
			box(Vector3(side*px,.03,-.12),Vector3(.3,1.66,.3),white)
			box(Vector3(side*px,1.69,-.12),Vector3(.38,.08,.38),Color("8b8378"))
		tool.set_uv2(SHINE)
		drum(Vector3(side*.95,1.77,-.12),.11,.11,.2,Color("ffe9b8"),10)
		tool.set_uv2(PLAIN)
		# The gate stands open.
		for i in 5: box(Vector3(side*.78,.15,-.3-i*.2),Vector3(.035,1.3,.035),iron)
		for y in [.2,1.4]: box(Vector3(side*.78,y,-.7),Vector3(.04,.05,.9),iron)
		box(Vector3(side*(w*.5-.08),.03,-yard*.5),Vector3(.14,1.15,yard),wall.darkened(.08))
		for i in 3:
			var gx=side*(1.35+(long-.7)*i*.5)
			box(Vector3(gx,.15,-.55),Vector3(.42,.38+.12*(i%2),.42),Color("3f7a35").lightened(.07*i))
	# Name on the wall next to the gate.
	box(Vector3(1.62,.45,-.02),Vector3(1.25,.34,.05),Color("26343c"))
	if flag:
		var fx=-w*.5+.62
		box(Vector3(fx,.1,-.7),Vector3(.06,4.6,.06),Color("e4e4e0"))
		box(Vector3(fx+.46,4.3,-.7),Vector3(.86,.3,.03),Color("c8332c"))
		box(Vector3(fx+.46,4.0,-.7),Vector3(.86,.3,.03),Color("f4f1ea"))
	roofing=luck.randi_range(0,2)
	return close()

# Shop house: roller door below, flats above.
func ruko(w:float,d:float,floors:int,luck:RandomNumberGenerator,paint=null,glazed=false) -> ArrayMesh:
	open()
	var wall=Color(WALLS[luck.randi_range(0,WALLS.size()-1)])
	var tint=Color(["2e6d8e","b8432f","3f7d55","d19a2a","6b4a8a"][luck.randi_range(0,4)])
	if paint!=null: tint=paint
	var h=3.1*floors+.35
	box(Vector3(0,0,-d*.5),Vector3(w,.18,d),CONCRETE)
	box(Vector3(0,.18,-d*.5-.1),Vector3(w-.06,h-.18,d-.3),wall)
	for side in [-1,1]: box(Vector3(side*(w*.5-.12),.18,-.12),Vector3(.22,h-.1,.24),wall.darkened(.14))
	box(Vector3(0,.18,-.2),Vector3(w-.6,2.35,.1),DARK)
	if luck.randf()<.65 and not glazed:
		for i in 9: box(Vector3(0,.2+i*.25,-.15),Vector3(w-.75,.21,.08),tint.lightened(.12 if i%2 else .2))
	else:
		tool.set_uv2(SHINE)
		box(Vector3(0,.3,-.16),Vector3(w-.8,2.1,.08),GLASS)
		tool.set_uv2(PLAIN)
		for side in [-1,1]: box(Vector3(side*.55,.2,-.12),Vector3(.07,2.25,.08),Color("f1f1ee"))
	box(Vector3(0,2.78,-.02),Vector3(w-.2,.62,.16),tint)
	# Awning over the pavement side.
	box(Vector3(0,2.58,.18),Vector3(w-.2,.07,.75),tint.darkened(.25))
	for level in range(1,floors):
		var y=.35+level*3.1
		box(Vector3(0,y-.12,-.05),Vector3(w-.05,.16,.4),wall.darkened(.22))
		for side in [-1,1]:
			window(Vector3(side*w*.23,y+.75,-.24),w*.28,1.25,Vector3.BACK)
			box(Vector3(side*(w*.5-.05),y+.9,-d*.5),Vector3(.08,1.1,1.2),Color("54707c"))
		box(Vector3(w*.02,y+.18,-.02),Vector3(.72,.46,.34),Color("e9ebe8"))
		box(Vector3(w*.02,y+.23,.16),Vector3(.36,.36,.02),Color("8d979d"))
	box(Vector3(0,h-.05,-.12),Vector3(w,.5,.22),wall.darkened(.1))
	gable(Vector3(0,h,-d*.5-.1),w+.05,d+.1,minf(1.6,d*.17),wall)
	roofing=[0,1,2,3,2,0][absi(hash([w,rooms]))%6]
	return close()

func toren(at:Vector3,color:Color):
	for x in [-.3,.3]:
		for z in [-.3,.3]: box(at+Vector3(x,0,z),Vector3(.07,2.3,.07),STEEL)
	box(at+Vector3(0,2.3,0),Vector3(.85,.07,.85),STEEL)
	drum(at+Vector3(0,2.37,0),.42,.42,.95,color,12)
	drum(at+Vector3(0,3.32,0),.42,.1,.2,color,12)

func stand(mesh:Mesh,at:Vector3,w:float,d:float,height:float) -> MeshInstance3D:
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.position=at
	city.add_child(node)
	city.hiders.append(node)
	city.get_parent().obstacle(at+Vector3(0,height*.5,-d*.5),Vector3(w,height,d))
	return node

func signboard(node:Node3D,w:float) -> Label3D:
	var sign=Label3D.new()
	sign.text=SHOPS[signs%SHOPS.size()]
	signs+=1
	sign.font_size=48
	sign.pixel_size=minf(.0088,(w-.5)/(sign.text.length()*31.0))
	sign.outline_size=8
	sign.outline_modulate=Color("2a2a2a")
	sign.position=Vector3(0,3.09,.08)
	node.add_child(sign)
	return sign

# Every ordinary building the player can own: where its door is and what it is.
var lots=[]

# A name on the building of the player, and the old sign back afterwards.
func name_lots(names:Dictionary):
	for lot in lots:
		if lot.board==null:
			if not names.has(lot.id): continue
			lot.board=Label3D.new()
			lot.board.font_size=48
			lot.board.outline_size=12
			lot.board.position=Vector3(0,2.75,.3)
			lot.node.add_child(lot.board)
		var mine=names.has(lot.id)
		lot.board.text=names[lot.id].to_upper() if mine else lot.sign
		lot.board.modulate=Color("ffd257") if mine else Color.WHITE
		lot.board.outline_modulate=Color("1d3b4f") if mine else Color("2a2a2a")
		lot.board.pixel_size=minf(.0105 if mine else .0088,(lot.w-.5)/(maxi(4,lot.board.text.length())*31.0))

func register(kind:String,node:Node3D,x:float,front:float,w:float,d:float,floors:int,board=null):
	if not city.LIMIT.grow(-2).has_point(Vector2(x,front+1)): return
	lots.append({"id":"%d,%d"%[roundi(x*2),roundi(front*2)],"kind":kind,"at":Vector3(x,0,front+1.0),"w":w,"d":d,"floors":floors,"node":node,"board":board,"sign":board.text if board else ""})

# Doors of the single houses, for whoever has to be found at home.
var homes=[]

# Every plot with what was built on it, so that a residence can take its place.
var sites=[]

# A plot of the city, w wide and d deep, whose front edge is at z "front".
func plot(x:float,front:float,w:float,d:float,shops:bool):
	var before=[city.hiders.size(),gangs.size(),lots.size()]
	fill_plot(x,front,w,d,shops)
	sites.append({"x":x,"front":front,"w":w,"d":d,"shops":shops,"nodes":city.hiders.slice(before[0])+gangs.slice(before[1]),"gangs":gangs.slice(before[1]),"lots":lots.slice(before[2]),"villa":null})

# The houses or shops of a plot give way to one residence behind a fence.
func settle(site:Dictionary,plate:String,grand:bool,flag:bool) -> MeshInstance3D:
	for node in site.nodes:
		node.hide()
		gangs.erase(node)
	for lot in site.lots: lots.erase(lot)
	ruko_lots.erase(Rect2(site.x-site.w*.5,site.front-site.d,site.w,site.d))
	var luck=RandomNumberGenerator.new()
	luck.seed=hash([roundi(site.x*10),roundi(site.front*10),"vila"])
	var node=MeshInstance3D.new()
	node.mesh=villa(site.w,site.d,grand,flag,luck)
	node.position=Vector3(site.x,.028,site.front)
	city.add_child(node)
	var sign=Label3D.new()
	sign.text=plate
	sign.font_size=40
	sign.pixel_size=minf(.0052,1.15/(plate.length()*22.0))
	sign.outline_size=0
	sign.modulate=Color("f4e3b0")
	sign.position=Vector3(1.62,.62,.12)
	node.add_child(sign)
	site.villa=node
	return node

func unsettle(site:Dictionary):
	site.villa.free()
	site.villa=null
	for node in site.nodes: node.show()
	gangs.append_array(site.gangs)
	lots.append_array(site.lots)
	if site.shops: ruko_lots.append(Rect2(site.x-site.w*.5,site.front-site.d,site.w,site.d))

func fill_plot(x:float,front:float,w:float,d:float,shops:bool):
	var luck=RandomNumberGenerator.new()
	luck.seed=hash([roundi(x*10),roundi(front*10)])
	city.footprints.append(Rect2(x-w*.5,front-d,w,d))
	if shops:
		ruko_lots.append(Rect2(x-w*.5,front-d,w,d))
		var units=maxi(1,roundi(w/3.8))
		for i in units:
			var floors=2+luck.randi_range(0,1)
			var node=stand(ruko(w/units,d,floors,luck),Vector3(x-w*.5+(i+.5)*w/units,.028,front),w/units,d,3.1*floors)
			register("ruko",node,node.position.x,front,w/units,d,floors,signboard(node,w/units))
		return
	if w<7.6:
		homes.append(Vector2(x,front+.9))
		register("rumah",stand(house(w,d,luck),Vector3(x,.028,front),w,d,3),x,front,w,d,1)
		return
	# Two rows of houses with a gang between them, wide enough to walk.
	var lane=1.75
	var each=(w-lane)*.5
	var rows=2 if d>8 else 1
	var gap=.5 if rows>1 else 0.0
	var depth=(d-gap)/rows
	for side in [-1,1]:
		for row in rows:
			var node=stand(house(each,depth,luck),Vector3(x+side*(lane+each)*.5,.028,front-row*(depth+gap)),each,depth,3)
			# The back row has no door of its own on the street.
			if row==0: register("rumah",node,node.position.x,front,each,depth,1)
	gang(x,front,d,lane,luck)

func gang(x:float,front:float,d:float,lane:float,luck:RandomNumberGenerator):
	open()
	box(Vector3(0,.03,-d*.5),Vector3(lane-.1,.05,d+.6),Color("8f8a80"))
	for i in int(d/.9): box(Vector3(0,.075,-.4-i*.9),Vector3(lane-.2,.012,.06),Color("77726a"))
	# The gate every gang has, in the national colours.
	for side in [-1,1]: box(Vector3(side*(lane*.5+.02),.03,.35),Vector3(.16,2.7,.16),Color("f4efe4"))
	box(Vector3(0,2.6,.35),Vector3(lane+.5,.3,.2),Color("c8332c"))
	box(Vector3(0,2.9,.35),Vector3(lane+.5,.22,.2),Color("f4f1ea"))
	# Washing across the lane.
	for line in [-d*.42,-d*.7]:
		box(Vector3(0,2.35,line),Vector3(lane+.2,.02,.02),DARK)
		for i in 4: box(Vector3(-.6+i*.4,1.85,line),Vector3(.3,.5,.03),Color(WALLS[luck.randi_range(0,7)]).lerp(Color(["b8432f","2e6d8e","d19a2a","3f7d55"][i]),.65))
	var node=MeshInstance3D.new()
	node.mesh=close()
	node.position=Vector3(x,0,front)
	city.add_child(node)
	gangs.append(node)

# A tiled roof for a block that came with a flat one.
func cap(node:MeshInstance3D,box_size:Vector3,at:Vector3) -> MeshInstance3D:
	open()
	hip(Vector3.ZERO,box_size.x+.5,box_size.z+.5,minf(3.0,minf(box_size.x,box_size.z)*.3))
	var top=MeshInstance3D.new()
	top.mesh=close()
	top.position=at
	city.add_child(top)
	city.caps[node]=top
	return top

const REACH=6.7

func pole(p:Vector2,big:bool,solid=true):
	box(Vector3(p.x,.03,p.y),Vector3(.2,REACH+.4,.2),Color("9a968c"))
	box(Vector3(p.x,REACH-.25,p.y),Vector3(1.1,.1,.24) if big else Vector3(1.1,.1,.1),Color("5b4a3a"))
	box(Vector3(p.x,.6,p.y),Vector3(.23,.5,.23),Color("e8b52f"))
	if big: drum(Vector3(p.x+.35,REACH-1.35,p.y),.3,.3,.85,Color("77807f"),10)
	city.trunks.append(p)
	if solid: city.get_parent().obstacle(Vector3(p.x,1,p.y),Vector3(.24,2,.24))

func wire(a:Vector2,b:Vector2):
	var way=(b-a).normalized()
	var across=way.orthogonal()
	var sag=a.distance_to(b)*.028
	for k in 3:
		var shift=across*(k-1)*.42
		var before=Vector3.ZERO
		for i in 9:
			var t=i/8.0
			var p=a.lerp(b,t)+shift
			var point=Vector3(p.x,REACH-.1*k-sag*4*t*(1-t),p.y)
			if i>0:
				var half=Vector3(across.x,0,across.y)*.028
				# Seen from both sides: the sun and the camera are above.
				quad(before-half,before+half,point+half,point-half,Color("24282b"))
				quad(before+half,before-half,point-half,point+half,Color("24282b"))
			before=point

func free_for_pole(p:Vector2) -> bool:
	if not city.LIMIT.grow(-1).has_point(p) or city.on_bridge(p) or city.in_canal(p): return false
	if absf(p.x)<20 and p.y>-11 and p.y<19: return false
	for lot in city.footprints:
		if lot.grow(.7).has_point(p): return false
	for trunk in city.trunks:
		if trunk.distance_to(p)<1.5: return false
	for stop in city.STOPS:
		if Vector2(stop.x,stop.z).distance_to(p)<3.4: return false
	return true

# More houses on the empty grass beside the ones that are there.
func spread():
	var row=city.footprints.slice(city.OFFICES.size(),city.OFFICES.size()+city.BLOCKS.size())
	for i in row.size():
		if city.BLOCKS[i].size()>3 or i in city.RUKO or city.SHOPS.has(i): continue
		var lot=row[i]
		for side in [-1,1]:
			for w in [8.4,5.2]:
				var x=lot.get_center().x+side*(lot.size.x*.5+.95+w*.5)
				var d=minf(lot.size.y,8.6)
				var area=Rect2(x-w*.5,lot.end.y-d,w,d)
				if not vacant(area): continue
				plot(x,lot.end.y,w,d,false)
				break

# Streets as [from, to, clearance, box around it].
var ways=[]

# The old market square, whose buildings are older than this list of plots.
const PLAZA=Rect2(-19,-12,38,27)

# Closed rows of buildings along every street that runs left to right, with a
# passage between them now and then to reach whatever stands behind.
func line_up():
	for road in city.ROADS:
		var line=city.path(road[2])
		for i in range(1,line.size()):
			if absf(line[i].y-line[i-1].y)>.01: continue
			var front=line[i].y-road[1]*.5-2.75
			var x=maxf(TOWN.position.x,line[i-1].x)
			var end=minf(TOWN.end.x,line[i].x)
			var run=0.0
			while x<end:
				var luck=absi(hash([roundi(x*2),roundi(front),"deret"]))%10
				var shops=luck<(7 if road[1]>=5 else 4)
				var placed=0.0
				for w in [11.4,7.6,3.8] if shops else [9.0,5.6,3.8]:
					if run+w>27 or placed>0: continue
					for deep in [12.4,10.0,8.0,7.0,6.0,4.6]+([3.6] if shops else []):
						var area=Rect2(x,front-deep,w,deep)
						# Room to walk between the back wall and the doors behind it.
						if city.footprints.any(func(lot): return lot.grow_individual(0,0,0,2).intersects(area)): continue
						if PLAZA.intersects(area) or not vacant(area,TOWN,.1): continue
						plot(x+w*.5,front,w,deep,shops or w<5)
						placed=w
						break
				if placed>0:
					x+=placed+.16
					run+=placed
				elif run>0:
					run=0.0
					x+=1.8
				else: x+=.5

# The city goes on past the edge where the player stops.
const TOWN=Rect2(-84,-70,242,208)

func vacant(area:Rect2,bounds=null,room=.9) -> bool:
	if not (bounds if bounds!=null else city.LIMIT.grow(-2)).encloses(area): return false
	for lot in city.footprints:
		if lot.grow(room).intersects(area): return false
	for land in city.fields:
		if land.grow(1.2).intersects(area): return false
	if ways.is_empty():
		for road in city.ROADS:
			var line=city.path(road[2])
			for j in range(1,line.size()): ways.append([line[j-1],line[j],road[1]*.5+2.6,Rect2(line[j-1],Vector2.ZERO).expand(line[j]).grow(road[1]*.5+2.6)])
	var near=ways.filter(func(way): return way[3].intersects(area))
	for x in 9:
		for y in 9:
			var p=area.position+area.size*Vector2(x,y)/8.0
			if city.in_canal(p): return false
			for way in near:
				if Geometry2D.get_closest_point_to_segment(p,way[0],way[1]).distance_to(p)<way[2]: return false
	for spot in city.PARKS:
		if Rect2(spot[0]-4.6,spot[1]-3,9.2,6).intersects(area): return false
	for yard in city.YARDS:
		if yard.grow(.5).intersects(area): return false
	for stop in city.STOPS:
		if area.grow(3.2).has_point(Vector2(stop.x,stop.z)): return false
	return true

# Empty land becomes kampung, rice fields, a football field and two prayer houses.
# Mosques, the football field and rice land come first; houses go round them.
func landmarks():
	for wish in [["masjid",Vector2(-10,48)],["masjid",Vector2(60,-60)],["masjid",Vector2(60,78)],["lapangan",Vector2(33,78)],["sawah",Vector2(-58,122)],["sawah",Vector2(-12,124)],["sawah",Vector2(66,122)],["sawah",Vector2(-34,-84)]]:
		var size={"masjid":Vector2(8.6,8.6),"lapangan":Vector2(17,10.5),"sawah":Vector2(15,9)}[wish[0]]
		var best=null
		for x in range(-84,158,3):
			for z in range(-70,138,3):
				var area=Rect2(Vector2(x,z),size)
				var gap=area.get_center().distance_to(wish[1])
				if gap<30 and (best==null or gap<best.get_center().distance_to(wish[1])) and vacant(area,TOWN,2.2): best=area
		if best!=null: call(wish[0],best)

func fill():
	for z in range(-62,138,2):
		for x in range(-83,154,2):
			var luck=absi(hash([x,z,"kampung"]))%10
			# Leave some of the land green, and room in front of every door.
			if luck>8: continue
			for w in [9.0,5.6] if luck<4 else [5.6]:
				var area=Rect2(x,z-7.4,w,7.4)
				if not vacant(area.grow_individual(0,.8,0,1.9),TOWN,.35): continue
				plot(area.get_center().x,area.end.y,w,7.4,false)
				break

func still(at:Vector3,shadow=true) -> MeshInstance3D:
	var node=MeshInstance3D.new()
	node.mesh=close()
	node.position=at
	if not shadow: node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	city.add_child(node)
	return node

func masjid(area:Rect2):
	var w=6.6
	var white=Color("efeadb")
	var green=Color("2f7d5b")
	open()
	box(Vector3(0,0,-w*.5-.9),Vector3(w+1.4,.3,w+1.8),Color("c9c2b2"))
	box(Vector3(0,.3,-w*.5-1),Vector3(w,3,w-.4),white)
	box(Vector3(0,.3,-w*.5-1),Vector3(w+.06,.5,w-.34),green)
	box(Vector3(0,.3,-1.1),Vector3(1.3,2.3,.12),green)
	for x in [-2.2,2.2]: window(Vector3(x,1.1,-1.14),1.2,1.4,Vector3.BACK)
	for x in [-3.1,-1.1,1.1,3.1]: box(Vector3(x,.3,-.2),Vector3(.2,2.7,.2),white)
	hip(Vector3(0,3.2,-w*.5-.6),w+1.6,w+1.6,1.7)
	box(Vector3(0,4.2,-w*.5-.6),Vector3(2.9,1.0,2.9),white)
	hip(Vector3(0,5.2,-w*.5-.6),3.7,3.7,.7)
	for band in 5:
		var a=PI*.5*band/5
		var b=PI*.5*(band+1)/5
		drum(Vector3(0,5.6+sin(a)*1.0,-w*.5-.6),cos(a)*1.05,cos(b)*1.05,(sin(b)-sin(a))*1.0,green,16)
	box(Vector3(0,6.55,-w*.5-.6),Vector3(.07,.5,.07),Color("e2b63c"))
	# Loudspeaker tower.
	box(Vector3(w*.5+.35,0,-1.0),Vector3(.8,6.4,.8),white)
	box(Vector3(w*.5+.35,5.2,-1.0),Vector3(1.0,.14,1.0),green)
	hip(Vector3(w*.5+.35,6.4,-1.0),1.3,1.3,.7)
	for side in [-1,1]: box(Vector3(w*.5+.35+side*.5,5.6,-1.0),Vector3(.3,.3,.3),Color("8d979d"))
	city.footprints.append(area)
	var node=stand(close(),Vector3(area.get_center().x,.028,area.end.y),area.size.x,area.size.y,6)
	var sign=Label3D.new()
	sign.text="MUSHOLA AL-IKHLAS"
	sign.font_size=48
	sign.pixel_size=.012
	sign.outline_size=12
	sign.outline_modulate=green.darkened(.4)
	sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sign.no_depth_test=true
	sign.position=Vector3(0,3.4,.9)
	node.add_child(sign)

func lapangan(area:Rect2):
	city.fields.append(area)
	open()
	var w=area.size.x
	var d=area.size.y
	box(Vector3(0,0,0),Vector3(w,.03,d),Color("7d9a4e"))
	box(Vector3(0,.03,0),Vector3(w*.34,.006,d*.4),Color("a58a5c"))
	var line=Color("e8e6d8")
	for side in [-1,1]:
		box(Vector3(side*(w*.5-.5),.032,0),Vector3(.1,.01,d-1),line)
		box(Vector3(0,.032,side*(d*.5-.5)),Vector3(w-1,.01,.1),line)
		for post in [-1.3,1.3]: box(Vector3(side*(w*.5-.5),.03,post),Vector3(.1,1.7,.1),Color("f4f1ea"))
		box(Vector3(side*(w*.5-.5),1.7,0),Vector3(.1,.1,2.7),Color("f4f1ea"))
	box(Vector3(0,.032,0),Vector3(.1,.01,d-1),line)
	drum(Vector3(1.4,.04,.8),.14,.14,.2,Color("f4f1ea"),8)
	still(Vector3(area.get_center().x,.02,area.get_center().y),false)

func sawah(area:Rect2):
	city.fields.append(area)
	open()
	var w=area.size.x
	var d=area.size.y
	box(Vector3.ZERO,Vector3(w,.1,d),Color("6b5a3a"))
	for column in 3:
		for row in 2:
			var cell=Vector2(w/3-.35,d*.5-.35)
			var at=Vector3((column-1)*w/3,.1,(row-.5)*d*.5)
			var ripe=(column+row)%3==0
			box(at,Vector3(cell.x,.015,cell.y),Color("5f7f86"))
			for i in int(cell.y/.42):
				box(at+Vector3(0,.01,-cell.y*.5+.24+i*.42),Vector3(cell.x-.25,.3 if ripe else .2,.17),Color("c2a83e") if ripe else Color("6fa03a").lightened(.06*(i%2)))
	# A hut and a scarecrow keep the birds away.
	for x in [-.6,.6]:
		for z in [-.5,.5]: box(Vector3(x+w*.5-1.2,.1,z),Vector3(.08,1.5,.08),Color("7a5a38"))
	box(Vector3(w*.5-1.2,.7,0),Vector3(1.4,.08,1.2),Color("94703f"))
	hip(Vector3(w*.5-1.2,1.6,0),1.9,1.7,.6)
	still(Vector3(area.get_center().x,.012,area.get_center().y))

# Food carts by the kerb, each with a seller under a parasol.
const CARTS=[["BAKSO","2e6d8e"],["ES CENDOL","3f9a55"],["NASI GORENG","b8432f"],["SATE","8a4b2a"],["GORENGAN","c98a1c"],["MIE AYAM","6b4a8a"],["SIOMAY","2f7d7a"],["MARTABAK","a33b52"]]

func carts():
	var set_up=[]
	for goal in [Vector2(-14,20),Vector2(24,6),Vector2(-24,-9),Vector2(14,-19),Vector2(28,40),Vector2(-42,20),Vector2(52,8),Vector2(-20,48)]:
		var best=null
		for road in city.ROADS:
			var line=city.path(road[2])
			for i in range(1,line.size()):
				var way=(line[i]-line[i-1]).normalized()
				# Only along streets that run left to right, facing the road.
				if absf(way.x)<.98: continue
				for step in range(3,int(line[i-1].distance_to(line[i])),2):
					var p=line[i-1]+way*step+Vector2(0,-(road[1]*.5+2.5))
					if p.distance_to(goal)>16 or best!=null and p.distance_to(goal)>=best.distance_to(goal): continue
					if roomy(p,set_up): best=p
		if best==null: continue
		cart(best,CARTS[set_up.size()%CARTS.size()])
		set_up.append(best)

func roomy(p:Vector2,others:Array) -> bool:
	if not city.LIMIT.grow(-3).has_point(p) or city.in_canal(p): return false
	if absf(p.x)<19 and p.y>-11 and p.y<14.5: return false
	for corner in [Vector2(-1.5,-1.2),Vector2(1.5,-1.2),Vector2(-1.5,1.0),Vector2(1.5,1.0)]:
		if city.on_bridge(p+corner): return false
	for lot in city.footprints:
		if lot.grow(1.3).has_point(p) or absf(lot.get_center().x-p.x)<2.2 and p.y>lot.end.y and p.y<lot.end.y+6: return false
	for trunk in city.trunks:
		if trunk.distance_to(p)<2.3: return false
	for stop in city.STOPS:
		if Vector2(stop.x,stop.z).distance_to(p)<5: return false
	for other in others:
		if other.distance_to(p)<9: return false
	return true

func cart(p:Vector2,kind:Array):
	open()
	var tint=Color(kind[1])
	box(Vector3(0,.45,0),Vector3(1.6,.6,.8),tint)
	box(Vector3(0,1.05,0),Vector3(1.7,.06,.9),Color("d8d2c4"))
	tool.set_uv2(SHINE)
	box(Vector3(-.3,1.11,-.1),Vector3(.8,.55,.45),GLASS)
	tool.set_uv2(PLAIN)
	drum(Vector3(.5,1.11,0),.22,.2,.26,Color("b9bec2"),12)
	for x in [-.78,.78]: box(Vector3(x,1.05,-.38),Vector3(.05,.95,.05),Color("6d4a34"))
	box(Vector3(0,1.95,-.05),Vector3(1.9,.07,1.2),tint.lightened(.2))
	quad(Vector3(-.85,1.63,.7),Vector3(-.85,1.95,.5),Vector3(.85,1.95,.5),Vector3(.85,1.63,.7),Color("f7f1e2"))
	for x in [-.6,.6]: drum(Vector3(x,.06,.44),.02,.3,.02,DARK,12)
	for x in [-.55,.55]: box(Vector3(x,0,0),Vector3(.1,.5,.6),DARK)
	# Plastic stools for the guests.
	for x in [1.35,-1.4]: box(Vector3(x,0,.35),Vector3(.3,.38,.3),Color("c8332c") if x>0 else Color("2e6d8e"))
	preload("res://src/vehicles.gd").figure(self,Vector3(0,.83,-.75),Color("efe6d0"),tint,false)
	var node=still(Vector3(p.x,.05,p.y))
	var sign=Label3D.new()
	sign.text=kind[0]
	sign.font_size=48
	sign.pixel_size=minf(.0065,1.45/(kind[0].length()*31.0))
	sign.modulate=tint.darkened(.3)
	sign.outline_size=0
	sign.position=Vector3(0,1.78,.62)
	sign.rotation.x=-.6
	node.add_child(sign)
	city.get_parent().obstacle(Vector3(p.x,.9,p.y-.15),Vector3(1.8,1.8,1.7))
	city.trunks.append(p)

func power():
	open()
	# The old market street, between doors, lamps and parked scooters.
	var market=[Vector2(-13.35,-.22),Vector2(-6.1,-.22),Vector2(6.35,-.22),Vector2(14.75,-.22)]
	for i in market.size():
		pole(market[i],i==2)
		if i>0: wire(market[i-1],market[i])
	for road in city.ROADS:
		if road[0]=="": continue
		var line=city.path(road[2])
		var before=null
		var count=0
		for i in range(1,line.size()):
			var axis=line[i]-line[i-1]
			var length=axis.length()
			var way=axis/length
			var at=7.0
			while at<length-3:
				for shift in [0,2,-2,4,-4]:
					var p=line[i-1]+way*(at+shift)+way.orthogonal()*(road[1]*.5+1.35)
					if at+shift<0 or at+shift>length or not free_for_pole(p): continue
					pole(p,count%4==2)
					count+=1
					if before!=null and before.distance_to(p)<36: wire(before,p)
					before=p
					break
				at+=16
	var node=MeshInstance3D.new()
	node.name="Kabel"
	node.mesh=close()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	city.add_child(node)
