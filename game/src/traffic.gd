extends RefCounted

const City=preload("res://src/city.gd")
const Vehicles=preload("res://src/vehicles.gd")
const FLEET=preload("res://assets/district/Fleet.glb")
# Junctions in world X/Z, including straight-through movements. The south
# route also follows the two bends of Sisingamangaraja and Hang Tuah.
const CENTER=[21,2,-21,2,-21,16,-1,16,21,16]
const NORTH=[-21,-42,21,-42,21,-14,21,2,-21,2,-21,-14]
const EAST=[21,-14,49,-14,49,2,49,16,21,16,21,2]
const WEST=[-47,2,-21,2,-21,16,-47,16]
const MARKET=[-50,-14,-21,-14,-21,2,-47,2,-47,-2.2,-50,-8.8]
const SOUTH=[-21,16,-1,16,21,16,21,25,15,35.5,15,42,-1,42,-28,42,-28,35.5,-21,23]
const BENDS=[Vector2(21,25),Vector2(15,35.5),Vector2(-28,35.5),Vector2(-21,23),Vector2(-47,-2.2),Vector2(-50,-8.8)]
# Around the shops of Pasar Baru, and out to them from the old town.
const NIAGA=[100,-22,136,-22,136,2,100,2]
# The two rounds of the southern half.
const KARTINI=[-28,66,15,66,15,90,-28,90]
const MERDEKA=[75,66,100,66,100,90,75,90]
var cars=[]
var owners={}
var brake_material:StandardMaterial3D
# Times a driver lost patience with the player standing in the way.
var honks=0

func setup(street):
	var fleet=FLEET.instantiate()
	brake_material=StandardMaterial3D.new()
	brake_material.emission_enabled=true
	brake_material.emission=Color("ff1d09")
	brake_material.emission_energy_multiplier=2.2
	brake_material.albedo_color=Color("ff3220")
	# Stagger entry points between junctions, including both directions.
	for spec in [
		["NormalCar1",CENTER,false,12,3,5.8],["Taxi",WEST,true,-34,3,5.4],
		["SUV",CENTER,false,-10,15,5.6],["NormalCar2",CENTER,true,10,17,5.1],
		["Angkot",EAST,false,49, -6,5.6],["Taxi",EAST,true,34,15,5.7],
		["Cop",NORTH,false,2,-42,6.4],["NormalCar2",NORTH,true,-21,-28,6.1],
		["NormalCar1",MARKET,false,-35,-14,5.4],["SUV",WEST,false,-47,9,5.3],
		["AngkotHijau",SOUTH,false,15,33,5.6],["Taxi",SOUTH,true,-10,42,5.6],
		["NormalCar2",NORTH,true,-11,1,5.3],["NormalCar1",EAST,false,36,-14,5.8],
		["Ojek",CENTER,false,-21,9,6.1],["Motor",WEST,false,-30,16,6.3],
		["MotorBiru",SOUTH,true,-28,38,6.2],["MotorKurir",NORTH,false,21,-26,6.5],
		["Ojek",MARKET,true,-50,-11,5.9],
		["AngkotHijau",NIAGA,false,112,-22,5.5],["Taxi",NIAGA,true,136,-12,5.6],
		["MotorKurir",NIAGA,false,124,2,6.2],["NormalCar2",NIAGA,true,108,2,5.3],
		["Angkot",KARTINI,false,-10,66,5.6],["Motor",KARTINI,true,5,90,6.2],["NormalCar1",KARTINI,true,-28,80,5.4],
		["SUV",MERDEKA,false,88,66,5.4],["Ojek",MERDEKA,true,88,90,6.0]]:
		var points=City.path(spec[1])
		if spec[2]: points.reverse()
		var route=lane(points)
		var at=route.path.get_closest_offset(Vector2(spec[3],spec[4]))
		spawn(street,fleet,spec[0],route,at,spec[5])
	fleet.free()

# Offset left in map coordinates (+Z south). Use the road's actual width.
func offset(a:Vector2,b:Vector2) -> Vector2:
	var mid=(a+b)*.5
	var direction=a.direction_to(b)
	var width=4.0
	for road in City.ROADS:
		var line=City.path(road[2])
		for j in range(1,line.size()):
			if abs(direction.dot(line[j-1].direction_to(line[j])))<.98: continue
			if Geometry2D.get_closest_point_to_segment(mid,line[j-1],line[j]).distance_to(mid)<.55:
				width=road[1]
				break
	return direction.orthogonal()*width*.25

func lane(points:PackedVector2Array):
	var curve=Curve2D.new()
	curve.bake_interval=.16
	var gates=[]
	for i in points.size():
		var p=points[i]
		var a=points[i-1]
		var b=points[(i+1)%points.size()]
		var incoming=a.direction_to(p)
		var outgoing=p.direction_to(b)
		var turning=incoming.dot(outgoing)<.97
		var start=p+offset(a,p)
		var end=p+offset(p,b)
		if turning:
			# Junction turns need more of a short approach than the gentle bend.
			var cut=3.3
			for near in [a,b]:
				var share=.44
				if (p in BENDS)!=(near in BENDS): share=.3 if p in BENDS else .68
				cut=minf(cut,p.distance_to(near)*share)
			start-=incoming*cut
			end+=outgoing*cut
			var corner=Geometry2D.line_intersects_line(start,incoming,end,outgoing)
			curve.add_point(start,Vector2.ZERO,(corner-start)*.555)
			curve.add_point(end,(corner-end)*.555)
		else:
			curve.add_point((start+end)*.5)
		if not p in BENDS: gates.append({"key":p,"turn":turning,"exit":p+offset(p,b),"dir":outgoing,"in":incoming})
	curve.add_point(curve.get_point_position(0))
	for gate in gates:
		gate.at=curve.get_closest_offset(gate.key)
		# Measure the stop line from the junction centre even for tight curves.
		var entry=curve.sample_baked(fposmod(gate.at-6,curve.get_baked_length()))
		gate.stop=clampf(13.6-(gate.key-entry).dot(gate["in"]),4.8,8.1)
	return {"path":curve,"length":curve.get_baked_length(),"gates":gates}

func sample(car,delta:float) -> Vector2:
	return car.route.path.sample_baked(fposmod(car.at+delta,car.route.length))

func spawn(street,fleet,key,route,at,speed):
	var model=Vehicles.make(key) if Vehicles.has(key) else fleet.get_node(key).duplicate()
	var shell=model.get_node(key+"_Body")
	var bounds=shell.get_aabb()
	var wheels=[]
	for part in model.get_children():
		if part==shell: continue
		wheels.append(part)
		bounds=bounds.merge(part.transform*part.get_aabb())
	var car={"route":route,"at":at,"speed":speed,"cruise":speed,"half":bounds.size.z*.5,
		"width":bounds.size.x*.5,"key":key,"wheels":wheels,"spin":0.0,"steer":0.0,
		"brake":false,"shell":shell,"rear":-1,"odometer":0.0,"lock":null,"wait":0.0}
	for i in shell.mesh.get_surface_count():
		if shell.mesh.surface_get_material(i).resource_name=="RearLights": car.rear=i
	var hero=Vector2(street.player.position.x,street.player.position.z)
	if sample(car,0).distance_to(hero)<3.1: car.at=fposmod(car.at-4,route.length)
	car.body=street.actor(model,bounds.size,Vector3.ZERO)
	cars.append(car)
	pose(car,0,0)

# Both axles stay on the lane. Rotating about the centre instead swings the
# tail into the oncoming lane at the start of a turn.
func axles(car,delta:float) -> Array[Vector2]:
	var reach=car.half-.5
	var rear=sample(car,delta-reach)
	var front=sample(car,delta+reach)
	return [(rear+front)*.5,rear.direction_to(front)]

func pose(car,travel:float,dt:float):
	var placement=axles(car,0)
	var p=placement[0]
	var direction=placement[1]
	car.body.position=Vector3(p.x,.048,p.y)
	car.body.rotation.y=atan2(direction.x,direction.y)
	car.heading=direction
	var steer=clampf(-direction.angle_to(p.direction_to(sample(car,2.8)))*1.4,-.58,.58)
	car.steer=move_toward(car.steer,steer,dt*2.7)
	car.spin=fmod(car.spin+travel/car.wheels[0].position.y,TAU)
	for wheel in car.wheels:
		wheel.rotation=Vector3(car.spin,car.steer if wheel.position.z>0 else 0,0)

# Reserve the conflict area until the rear bumper clears the crossing.
func exit_clear(gate):
	for other in cars:
		var pos=other.body.position
		var delta=Vector2(pos.x,pos.z)-gate.exit
		var along=gate.dir.dot(delta)
		if along>2 and along<9.6 and abs(gate.dir.cross(delta))<1.5 and gate.dir.dot(other.heading)>.6:
			return false
	return true

# Only the first in the queue may reserve: motorbikes are short enough for two
# to wait at one stop line, and the second would hold the junction forever.
func leading(car,reach:float) -> bool:
	for other in cars:
		if other==car or car.heading.dot(other.heading)<.7: continue
		var v=Vector2(other.body.position.x-car.body.position.x,other.body.position.z-car.body.position.z)
		var ahead=v.dot(car.heading)
		if ahead>0 and ahead<reach and absf(v.cross(car.heading))<1.2: return false
	return true

func junction(car):
	var next=INF
	var target
	for gate in car.route.gates:
		var d=fposmod(gate.at-car.at,car.route.length)
		if d<next:
			next=d
			target=gate
	if car.lock!=null and fposmod(car.at-car.lock.at,car.route.length)>3.55 and fposmod(car.lock.at-car.at,car.route.length)>10:
		owners.erase(car.lock.key)
		car.lock=null
	if next<9 and car.lock==null and not owners.has(target.key) and leading(car,next) and exit_clear(target):
		owners[target.key]=car
		car.lock=target
	var gap=INF
	if next<10 and owners.get(target.key)!=car: gap=maxf(0,next-target.stop)
	var limit=car.cruise
	if (target.turn and next<8) or (car.lock!=null and car.lock.turn):
		limit=3.15
	elif next<7: limit=minf(limit,4.6)
	return Vector2(gap,limit)

func walker_gap(car,p:Vector2,walker:Vector3) -> float:
	var q=Vector2(walker.x,walker.z)
	if p.distance_squared_to(q)>110: return INF
	var delta=q-p
	if delta.dot(car.heading)<0: return INF
	# Sample the swept front bumper, including the inside of a turn.
	for d in [0.0,1.0,2.0,3.0,4.0,5.0,6.0,7.0,8.0,9.0]:
		var placement=axles(car,d)
		var at=placement[0]
		var fwd=placement[1]
		var v=q-at
		if abs(v.cross(fwd))<car.width+.56 and abs(v.dot(fwd))<1.25:
			return maxf(0,d+v.dot(fwd)-car.half-.76)
	return INF

func advance(dt,hero,people,crossings,anticipated):
	for car in cars:
		var constraints=junction(car)
		var p=sample(car,0)
		var ahead_gap=walker_gap(car,p,hero)
		car.wait=car.wait+dt if ahead_gap<1.4 and car.speed<.05 else minf(car.wait,0.0)
		if car.wait>2.2:
			honks+=1
			car.wait=-6.0
		elif car.wait<0: car.wait=minf(0.0,car.wait+dt)
		var gap=minf(constraints.x,ahead_gap)
		for person in people: gap=minf(gap,walker_gap(car,p,person.body.position))
		for q in crossings: gap=minf(gap,walker_gap(car,p,q))
		for q in anticipated: gap=minf(gap,walker_gap(car,p,q))
		for other in cars:
			if other==car: continue
			var v=Vector2(other.body.position.x,other.body.position.z)-p
			if v.length_squared()>144: continue
			var ahead=v.dot(car.heading)
			if ahead<=0 or car.heading.dot(other.heading)<.35: continue
			if abs(v.cross(car.heading))<car.width+other.width+.12:
				gap=minf(gap,maxf(0,ahead-car.half-other.half-1.15))
		var goal=minf(constraints.y,sqrt(8*gap))
		var braking=goal<car.speed-.05 or goal<.15
		if braking!=car.brake and car.rear>=0:
			car.shell.set_surface_override_material(car.rear,brake_material if braking else null)
		car.brake=braking
		car.speed=move_toward(car.speed,goal,dt*(5.4 if braking else 2.2))
		var travel=minf(gap,car.speed*dt)
		if travel<=0:
			car.speed=0
			continue
		car.at=fposmod(car.at+travel,car.route.length)
		car.odometer+=travel
		pose(car,travel,dt)
