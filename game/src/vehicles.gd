extends RefCounted
# City traffic the bought fleet does not have: angkot and motorbikes with their
# riders. Same layout as a fleet car: a "<key>_Body" with a surface named
# RearLights, then the wheels. The front points to positive z.

const Maker=preload("res://src/industry.gd")
const ANGKOT={"Angkot":["2f7fc1","f2c230","05"],"AngkotHijau":["3f9a55","f4efe4","12"]}
# Paint, helmet, who rides, and the box of a courier.
const BIKES={"Ojek":["23282e","2f9e4f","district/Character_10",""],"Motor":["b3342d","d8d8d4","staff/Character_12",""],"MotorBiru":["2b6cb0","26292e","staff/Character_11",""],"MotorKurir":["e9e6df","c4472f","staff/Character_06","d0651c"]}
const Scooter=preload("res://src/scooter.gd")
static var cache={}

static func has(key:String) -> bool: return ANGKOT.has(key) or BIKES.has(key)

static func open() -> Maker:
	var maker=Maker.new()
	maker.start()
	return maker

static func paint(rough=.5) -> StandardMaterial3D:
	var material=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.vertex_color_is_srgb=true
	material.roughness=rough
	material.albedo_color=Color(.86,.86,.86)
	return material

static func wheel(radius:float,width:float) -> Mesh:
	var maker=open()
	for part in [[radius,width,Color("1b1d20")],[radius*.55,width+.02,Color("b4babd")]]:
		var x=part[1]*.5
		for i in 14:
			var a=TAU*i/14
			var b=TAU*(i+1)/14
			var pa=Vector3(0,sin(a),cos(a))*part[0]
			var pb=Vector3(0,sin(b),cos(b))*part[0]
			var side=Vector3(x,0,0)
			maker.quad(pa-side,pa+side,pb+side,pb-side,part[2])
			maker.quad(pb-side,pb+side,pa+side,pa-side,part[2])
			for s in [-1,1]:
				maker.tool.set_color(part[2])
				maker.tool.set_normal(Vector3(s,0,0))
				var disc=[side*s,pa+side*s,pb+side*s]
				for p in disc if s<0 else [disc[0],disc[2],disc[1]]: maker.tool.add_vertex(p)
	var mesh=maker.tool.commit()
	mesh.surface_set_material(0,paint(.8))
	return mesh

# A sitting or standing figure in plain shapes, readable from above.
static func figure(maker:Maker,at:Vector3,shirt:Color,cap:Color,riding:bool):
	var skin=Color("a8704c")
	var cloth=Color("2c3446")
	if riding:
		for side in [-1,1]:
			maker.box(at+Vector3(side*.15,0,.16),Vector3(.13,.14,.44),cloth)
			maker.box(at+Vector3(side*.17,-.38,.34),Vector3(.12,.42,.14),cloth)
			maker.box(at+Vector3(side*.25,.3,.24),Vector3(.09,.1,.5),shirt.darkened(.1))
			maker.box(at+Vector3(side*.25,.29,.5),Vector3(.09,.1,.1),skin)
	else:
		for side in [-1,1]:
			maker.box(at+Vector3(side*.1,-.8,0),Vector3(.15,.82,.17),cloth)
			maker.box(at+Vector3(side*.27,.02,.04),Vector3(.1,.5,.12),shirt.darkened(.1))
	maker.box(at+Vector3(0,.02,0),Vector3(.4,.54,.24),shirt)
	maker.drum(at+Vector3(0,.58,.02),.1,.12,.12,skin,10)
	maker.drum(at+Vector3(0,.68,.02),.15,.16,.13,cap if riding else skin,12)
	maker.drum(at+Vector3(0,.81,.02),.16,.07,.1,cap,12)

static func shell(maker:Maker,lights:Array) -> ArrayMesh:
	var mesh=maker.tool.commit()
	mesh.surface_set_material(0,paint())
	maker.start()
	for lamp in lights: maker.box(lamp[0],lamp[1],Color("a3241b"))
	maker.tool.commit(mesh)
	var red=paint()
	red.resource_name="RearLights"
	mesh.surface_set_material(1,red)
	return mesh

static func make(key:String) -> Node3D:
	if BIKES.has(key): return motor(key)
	if not cache.has(key): cache[key]=angkot(key)
	var data=cache[key]
	var root=Node3D.new()
	var body=MeshInstance3D.new()
	body.name=key+"_Body"
	body.mesh=data[0]
	root.add_child(body)
	for item in data[1]:
		var tyre=MeshInstance3D.new()
		tyre.mesh=item[0]
		tyre.position=item[1]
		root.add_child(tyre)
	if ANGKOT.has(key):
		var number=Label3D.new()
		number.text=ANGKOT[key][2]
		number.font_size=64
		number.pixel_size=.009
		number.outline_size=10
		number.position=Vector3(0,1.93,.1)
		number.rotation=Vector3(-PI*.5,0,0)
		body.add_child(number)
	return root

static func angkot(key:String) -> Array:
	var main=Color(ANGKOT[key][0])
	var stripe=Color(ANGKOT[key][1])
	var glass=Color("33474f")
	var maker=open()
	maker.box(Vector3(0,.28,0),Vector3(1.56,.62,3.7),main)
	maker.box(Vector3(0,.62,0),Vector3(1.6,.16,3.72),stripe)
	maker.box(Vector3(0,.9,-.22),Vector3(1.5,.8,3.2),main)
	# Windows all round and the open side door angkot are known for.
	maker.box(Vector3(0,1.08,-.22),Vector3(1.54,.42,2.8),glass)
	maker.box(Vector3(0,1.06,1.36),Vector3(1.3,.46,.1),glass)
	maker.box(Vector3(0,1.1,-1.83),Vector3(1.2,.4,.06),glass)
	for z in [-1.05,-.1,.85]: maker.box(Vector3(0,.9,z),Vector3(1.56,.8,.1),main)
	maker.box(Vector3(-.76,.42,.38),Vector3(.1,1.18,.78),Color("1d2428"))
	maker.box(Vector3(0,1.7,-.22),Vector3(1.56,.1,3.3),main.lightened(.12))
	maker.box(Vector3(0,1.8,.95),Vector3(.9,.18,.22),Color("fff6d8"))
	for side in [-1,1]:
		maker.box(Vector3(side*.56,.58,1.84),Vector3(.26,.18,.06),Color("fff3c4"))
		maker.box(Vector3(side*.86,1.08,1.2),Vector3(.12,.2,.06),Color("20242a"))
	maker.box(Vector3(0,.26,1.86),Vector3(1.5,.18,.12),Color("3a4044"))
	maker.box(Vector3(0,.26,-1.86),Vector3(1.5,.18,.12),Color("3a4044"))
	var mesh=shell(maker,[[Vector3(-.6,.62,-1.87),Vector3(.2,.24,.05)],[Vector3(.6,.62,-1.87),Vector3(.2,.24,.05)]])
	var tyre=wheel(.3,.2)
	var axle=wheel(.3,1.54)
	return [mesh,[[tyre,Vector3(.68,.3,1.15)],[tyre,Vector3(-.68,.3,1.15)],[axle,Vector3(0,.3,-1.15)]]]

static func motor(key:String) -> Node3D:
	var look=BIKES[key]
	var root=Scooter.build(Color(look[0]),Color(look[3]) if look[3]!="" else null)
	root.get_child(0).name=key+"_Body"
	root.get_child(0).add_child(Scooter.rider("res://assets/%s.glb"%look[2],Color(look[1])))
	return root
