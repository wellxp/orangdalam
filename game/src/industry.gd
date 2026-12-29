extends RefCounted
# The industrial quarter by the river. Every mesh is built here from plain
# shapes with vertex colours, one material and one draw call per object.

const CONCRETE=Color("a7a59c")
const STEEL=Color("8d979d")
const DARK=Color("30383d")
const GLASS=Color("9fc4cf")
# The second texture coordinate says which faces shine at night.
const PLAIN=Vector2(.25,.5)
const SHINE=Vector2(.75,.5)
var city
var tool:SurfaceTool
var material:StandardMaterial3D

func quad(a:Vector3,b:Vector3,c:Vector3,e:Vector3,color:Color):
	# Corners run clockwise when seen from outside.
	tool.set_color(color)
	tool.set_normal((c-a).cross(b-a).normalized())
	for p in [a,b,c,a,c,e]: tool.add_vertex(p)

func box(at:Vector3,size:Vector3,color:Color):
	# "at" is the middle of the underside.
	var x=size.x*.5
	var z=size.z*.5
	var l=at+Vector3(-x,0,-z)
	var h=at+Vector3(x,size.y,z)
	quad(Vector3(l.x,h.y,h.z),Vector3(h.x,h.y,h.z),Vector3(h.x,l.y,h.z),Vector3(l.x,l.y,h.z),color)
	quad(Vector3(h.x,h.y,l.z),Vector3(l.x,h.y,l.z),Vector3(l.x,l.y,l.z),Vector3(h.x,l.y,l.z),color)
	quad(Vector3(h.x,h.y,h.z),Vector3(h.x,h.y,l.z),Vector3(h.x,l.y,l.z),Vector3(h.x,l.y,h.z),color)
	quad(Vector3(l.x,h.y,l.z),Vector3(l.x,h.y,h.z),Vector3(l.x,l.y,h.z),Vector3(l.x,l.y,l.z),color)
	quad(Vector3(l.x,h.y,l.z),Vector3(h.x,h.y,l.z),Vector3(h.x,h.y,h.z),Vector3(l.x,h.y,h.z),color)

func drum(at:Vector3,low:float,high:float,height:float,color:Color,sides=14):
	for i in sides:
		var a=TAU*i/sides
		var b=TAU*(i+1)/sides
		var pa=Vector3(cos(a),0,sin(a))
		var pb=Vector3(cos(b),0,sin(b))
		quad(at+pb*high+Vector3.UP*height,at+pa*high+Vector3.UP*height,at+pa*low,at+pb*low,color)
		if high>.05: quad(at+Vector3.UP*height,at+pa*high+Vector3.UP*height,at+pb*high+Vector3.UP*height,at+Vector3.UP*height,color.lightened(.1))

func start():
	tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_uv2(PLAIN)

func finish(key:String):
	var mesh=tool.commit()
	mesh.surface_set_material(0,material)
	city.meshes[key]=mesh

func walls(w:float,d:float,h:float,color:Color):
	box(Vector3.ZERO,Vector3(w,.35,d),CONCRETE)
	box(Vector3(0,.35,0),Vector3(w-.16,h-.35,d-.16),color)
	# Corrugated sheets.
	for i in int(w/.6)+1:
		for side in [-1,1]: box(Vector3(-w*.5+.1+i*(w-.2)/int(w/.6),.35,side*(d*.5-.06)),Vector3(.1,h-.35,.1),color.darkened(.1))
	for i in int(d/.6)+1:
		for side in [-1,1]: box(Vector3(side*(w*.5-.06),.35,-d*.5+.1+i*(d-.2)/int(d/.6)),Vector3(.1,h-.35,.1),color.darkened(.1))

func gate(x:float,z:float,width:float,height:float,color:Color):
	var out=signf(z)
	box(Vector3(x,0,z+out*.05),Vector3(width+.3,height+.18,.12),DARK)
	for i in 6: box(Vector3(x,.04+i*height/6,z+out*.11),Vector3(width,height/6-.05,.1),color)
	for side in [-1,1]: box(Vector3(x+side*(width*.5+.32),0,z+out*.22),Vector3(.16,.95,.16),Color("f0b72f"))

func shed(key:String,w:float,d:float,h:float,color:Color,roof:Color,gates:int):
	start()
	walls(w,d,h,color)
	var rise=minf(1.5,d*.2)
	var x=w*.5+.18
	var z=d*.5+.25
	quad(Vector3(-x,h+rise,0),Vector3(x,h+rise,0),Vector3(x,h-.05,z),Vector3(-x,h-.05,z),roof)
	quad(Vector3(x,h+rise,0),Vector3(-x,h+rise,0),Vector3(-x,h-.05,-z),Vector3(x,h-.05,-z),roof.darkened(.08))
	for side in [-1,1]:
		var g=side*(w*.5-.08)
		# Gable ends.
		tool.set_color(color.lightened(.05))
		tool.set_normal(Vector3(side,0,0))
		var tip=[Vector3(g,h+rise,0),Vector3(g,h,-d*.5),Vector3(g,h,d*.5)]
		if side<0: tip.reverse()
		for p in tip: tool.add_vertex(p)
	for i in int(w/1.2):
		var at=-w*.5+.6+i*1.2
		for side in [-1,1]:
			var a=Vector3(at,h+rise+.06,0)
			var b=Vector3(at,h+.01,side*z)
			var across=Vector3(.05,0,0)
			if side>0: quad(a-across,a+across,b+across,b-across,roof.lightened(.12))
			else: quad(a+across,a-across,b-across,b+across,roof.lightened(.12))
	for i in gates:
		var at=(i-(gates-1)*.5)*w/gates
		for side in [-1,1]:
			gate(at,side*d*.5,minf(2.6,w/gates-1),2.5,Color("d8dcdc"))
			box(Vector3(at,2.75,side*(d*.5+.4)),Vector3(minf(3.1,w/gates-.5),.09,.8),roof)
	for i in int(w/2):
		for side in [-1,1]: box(Vector3(-w*.5+1+i*2,h-.75,side*(d*.5-.02)),Vector3(1.1,.42,.12),GLASS)
	finish(key)

func plant_hall(key:String,w:float,d:float,h:float):
	start()
	var color=Color("b9b2a2")
	walls(w,d,h,color)
	var teeth=roundi(w/3.2)
	var step=w/teeth
	for i in teeth:
		var x=-w*.5+i*step
		var z=d*.5
		# A steep glass side and a long sloping roof.
		quad(Vector3(x,h+1.35,z),Vector3(x,h+1.35,-z),Vector3(x+step,h,-z),Vector3(x+step,h,z),Color("6f7f88"))
		quad(Vector3(x,h+1.35,-z),Vector3(x,h+1.35,z),Vector3(x,h,z),Vector3(x,h,-z),GLASS)
		for side in [-1,1]:
			tool.set_color(color)
			tool.set_normal(Vector3(0,0,side))
			var tip=[Vector3(x,h+1.35,side*z),Vector3(x+step,h,side*z),Vector3(x,h,side*z)]
			if side<0: tip.reverse()
			for p in tip: tool.add_vertex(p)
	for i in 4:
		for side in [-1,1]:
			if i%3==0: gate((i-1.5)*w/4,side*d*.5,3,3,Color("35617a"))
			else: box(Vector3((i-1.5)*w/4,1.9,side*(d*.5)),Vector3(3.2,1.3,.14),GLASS)
	for x in [-w*.32,-w*.18]:
		for band in 6: drum(Vector3(x,h+band*1.05,-d*.22),.62-.03*band,.59-.03*band,1.05,Color("c8493a") if band%2 else Color("ece7da"),12)
	box(Vector3(w*.28,h+.7,0),Vector3(2.4,1.3,1.8),STEEL)
	box(Vector3(0,3.9,-d*.5-.32),Vector3(w*.94,.22,.22),Color("c98a2e"))
	finish(key)

func silos(key:String):
	start()
	box(Vector3.ZERO,Vector3(7,.3,3.4),CONCRETE)
	for i in 2:
		var x=-1.7+i*3.4
		for band in 4: drum(Vector3(x,.3+band*1.3,0),1.45,1.45,1.24,Color("d9dcda") if band%2 else Color("c6cbca"))
		drum(Vector3(x,5.5,0),1.5,.2,.85,STEEL)
		box(Vector3(x,.3,1.5),Vector3(.4,5.2,.08),DARK)
	box(Vector3(0,4.9,0),Vector3(1.6,.12,.7),Color("f0b72f"))
	finish(key)

func containers(key:String):
	start()
	var hues=[Color("b8432f"),Color("2e6d8e"),Color("d19a2a"),Color("3f7d55"),Color("8a4f86")]
	var spots=[[0,0,0],[0,0,1.35],[0,1.3,.2],[3.35,0,.1],[3.35,0,1.45]]
	for i in spots.size():
		var at=Vector3(spots[i][0]-1.65,spots[i][1],spots[i][2]-.75)
		box(at,Vector3(3.1,1.28,1.2),hues[i])
		for k in 8:
			for side in [-1,1]: box(at+Vector3(-1.4+k*.4,.08,side*.62),Vector3(.12,1.1,.05),hues[i].darkened(.18))
		for side in [-1,1]: box(at+Vector3(1.57,.1,side*.29),Vector3(.05,1.05,.5),hues[i].lightened(.15))
	finish(key)

func pallets(key:String):
	start()
	for i in 3:
		var at=Vector3(-1.15+i*1.15,0,0)
		for k in 3: box(at+Vector3(0,0,-.36+k*.36),Vector3(.95,.12,.16),Color("a9793f"))
		for level in 2-i%2:
			for side in [-1,1]: box(at+Vector3(side*.23,.12+level*.42,0),Vector3(.43,.4,.8),Color("c79a5d") if (i+level)%2 else Color("b98548"))
	finish(key)

func prepare(world):
	city=world
	material=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.vertex_color_is_srgb=true
	material.roughness=.85
	# Weathered, to sit with the photographed walls of the rest of the city.
	material.albedo_color=Color(.66,.65,.62)
	shed("Gudang",12.6,3.6,3.7,Color("3f7f86"),Color("a8573a"),3)
	shed("Bengkel",6.6,5.0,3.4,Color("c2a14a"),Color("5c6b72"),1)
	shed("Lumbung",9.0,6.0,4.0,Color("7d8f6a"),Color("7a4637"),2)
	plant_hall("Pabrik",19,9.6,4.6)
	silos("Silo")
	containers("PetiKemas")
	pallets("Palet")
	start()
	drum(Vector3.ZERO,.145,.13,.09,Color("f4c22e"),10)
	drum(Vector3(0,.09,0),.13,.05,.05,Color("f4c22e"),10)
	box(Vector3(0,-.005,.13),Vector3(.22,.025,.13),Color("f4c22e"))
	finish("Helm")

func prop(key:String,x:float,z:float,angle=0.0):
	var node=MeshInstance3D.new()
	node.mesh=city.meshes[key]
	node.position=Vector3(x,.03,z)
	node.rotation.y=angle
	city.add_child(node)
	city.hiders.append(node)
	var size=node.mesh.get_aabb().size
	if absf(sin(angle))>.7: size=Vector3(size.z,size.y,size.x)
	city.get_parent().obstacle(Vector3(x,size.y*.5,z),size)

func width(key:String) -> float: return city.meshes[key].get_aabb().size.x

func board(text:String,at:Vector3):
	var sign=Label3D.new()
	sign.text=text
	sign.font_size=56
	sign.pixel_size=.011
	sign.outline_size=18
	sign.outline_modulate=Color("4d3216")
	sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sign.position=at
	city.add_child(sign)

func smoke(at:Vector3):
	var puff=CPUParticles3D.new()
	puff.amount=12
	puff.lifetime=5
	puff.preprocess=5
	puff.direction=Vector3(.35,1,0)
	puff.spread=9
	puff.gravity=Vector3(.12,.05,0)
	puff.initial_velocity_min=.55
	puff.initial_velocity_max=.8
	puff.scale_amount_min=.5
	puff.scale_amount_max=1.1
	var fade=Gradient.new()
	fade.set_color(0,Color(1,1,1,.5))
	fade.set_color(1,Color(1,1,1,0))
	puff.color_ramp=fade
	puff.mesh=SphereMesh.new()
	puff.mesh.radius=.45
	puff.mesh.height=.9
	puff.mesh.radial_segments=8
	puff.mesh.rings=4
	var paint=StandardMaterial3D.new()
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.vertex_color_use_as_albedo=true
	paint.albedo_color=Color("d8dcdd")
	puff.mesh.material=paint
	puff.position=at
	city.add_child(puff)

# Karto and Hadi work here by day.
func person(key:String,at:Vector3,facing:float):
	var node=preload("res://src/builder.gd").new()
	city.add_child(node)
	node.setup(key,at,facing,city.get_parent().player,city.meshes["Helm"])
	city.get_parent().obstacle(at+Vector3.UP,Vector3(.6,2,.6))

func build():
	var spot=city.STOPS[11]
	city.building("Gudang",spot.x,spot.z-1.9,width("Gudang"),11)
	city.building("Pabrik",-70,57.8,width("Pabrik"))
	city.building("Bengkel",-72.8,25.2,width("Bengkel"))
	prop("Silo",-74.2,33.4)
	prop("PetiKemas",-80.4,34.4,PI*.5)
	prop("Palet",-52.2,36.6)
	board("PABRIK BAJA ARUNIKA",Vector3(-70,5.2,47.6))
	smoke(Vector3(-76.1,11.2,50.9))
	smoke(Vector3(-73.4,11.2,50.9))
	person("29",Vector3(spot.x-3.4,.03,spot.z-.5),.5)
	person("32",Vector3(spot.x+2.3,.03,spot.z-.5),-.5)
