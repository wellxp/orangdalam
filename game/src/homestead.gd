extends Node3D
# What the player owns, shown at home: the facade and the car behind the house.

const FLEET=preload("res://assets/district/Fleet.glb")
const PARKING=Vector3(0,.03,-10.25)
var car:StaticBody3D
# What the player drives now: the car, or a motorbike by the front door.
var ride:StaticBody3D
var decor:Node3D
var shown=[]

func box(size:Vector3,at:Vector3,color:Color,glow=0.0):
	var node=MeshInstance3D.new()
	node.mesh=BoxMesh.new()
	node.mesh.size=size
	var paint=StandardMaterial3D.new()
	paint.albedo_color=color
	paint.roughness=.8
	if glow>0:
		paint.emission_enabled=true
		paint.emission=color
		paint.emission_energy_multiplier=glow
	node.material_override=paint
	node.position=at
	decor.add_child(node)

func refresh(home:int,model:String,id=""):
	if shown==[home,model,id]: return
	shown=[home,model,id]
	if decor: decor.free()
	decor=Node3D.new()
	add_child(decor)
	if home>=1:
		for side in [-1,1]:
			box(Vector3(.16,.34,.16),Vector3(side*1.12,1.75,-1.72),Color("ffd98a"),1.6)
			box(Vector3(.22,.06,.22),Vector3(side*1.12,1.95,-1.72),Color("2b2b2b"))
			for x in [1.75,3.05]:
				box(Vector3(.95,.2,.26),Vector3(side*x,.93,-1.72),Color("6b4a32"))
				for i in 4: box(Vector3(.17,.17,.17),Vector3(side*x-.33+i*.22,1.1,-1.7),Color("e4587a") if i%2==0 else Color("f3b63f"))
	if home>=2:
		# Door canopy, matching window awnings and a cornice along the wall.
		box(Vector3(2.7,.1,.9),Vector3(0,2.72,-1.5),Color("1d6b5f"))
		box(Vector3(2.7,.2,.06),Vector3(0,2.62,-1.05),Color("f1dfb4"))
		for x in [-3.05,-1.75,1.75,3.05]:
			box(Vector3(1.0,.07,.5),Vector3(x,2.5,-1.62),Color("1d6b5f"))
			box(Vector3(1.0,.12,.04),Vector3(x,2.45,-1.37),Color("f1dfb4"))
		box(Vector3(7.9,.16,.16),Vector3(0,3.3,-1.82),Color("f1dfb4"))
	if ride and ride!=car: ride.free()
	if car: car.free()
	car=null
	ride=null
	if model=="":
		var bike=preload("res://src/drive.gd").bike(id=="motor")
		bike.rotation.y=PI*.5
		ride=StaticBody3D.new()
		ride.add_child(bike)
		var hull=CollisionShape3D.new()
		hull.shape=BoxShape3D.new()
		hull.shape.size=Vector3(1.7,1.1,.6)
		hull.position.y=.55
		ride.add_child(hull)
		add_child(ride)
		bring_home()
		return
	var fleet=FLEET.instantiate()
	var body=fleet.get_node(model).duplicate()
	fleet.free()
	car=StaticBody3D.new()
	body.rotation.y=PI*.5
	car.add_child(body)
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(4.2,1.4,1.85)
	col.position.y=.7
	car.add_child(col)
	add_child(car)
	ride=car
	bring_home()

func bring_home():
	if not ride: return
	ride.position=PARKING if ride==car else preload("res://src/drive.gd").BIKE
	ride.rotation.y=0.0 if ride==car else -PI*.5

# The company office, marked on a real building in town.
const DOORS={1:Vector3(7,3.2,29.1),2:Vector3(-12,3.2,37.1)}
var plate:Label3D

func nameplate(level:int,owner_name:String):
	if plate: plate.free()
	plate=null
	if level==0: return
	plate=Label3D.new()
	plate.text="KANTOR "+(owner_name if owner_name!="" else "ARKA").to_upper()
	plate.font_size=64
	plate.pixel_size=.012
	plate.outline_size=20
	plate.outline_modulate=Color("1d5b4f")
	plate.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	plate.position=DOORS[level]
	add_child(plate)
