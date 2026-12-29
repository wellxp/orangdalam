extends Node3D

const City=preload("res://src/city.gd")
const Office=preload("res://src/office.gd")
const HOME="Di rumah"
const INBOUND="Ke kantor"
const WORK="Bekerja"
const BREAK="Ke warung"
const EAT="Warung Ibu"
const BACK="Kembali"
const OUTBOUND="Pulang"
# [wave, seat] per employee. Long walks get the first and last waves.
const SLOTS=[
	[0,1],[1,1], [0,2],[1,2], [1,3],[2,3],
	[0,3],[2,1], [1,4],[2,4], [0,0],[1,5],
	[1,0],[2,5], [0,4],[2,0], [0,5],[2,2]]
# Aim to arrive early, leaving slack for traffic close to the destination.
const EARLY=2.0
var roster=[]
var walkers=[]
var crossings=[]
var vehicles=[]
var anticipated=[]
var grid:AStarGrid2D

static func clock(minutes:int) -> String:
	return "%02d.%02d"%[floori(minutes/60.0),minutes%60]

func prepare(world):
	vehicles=world.street.cars
	grid=AStarGrid2D.new()
	grid.region=Rect2i(-172,-144,493,369)
	grid.cell_size=Vector2(.5,.5)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for body in world.get_children():
		if not body is StaticBody3D: continue
		var box=body.get_child(0).shape
		if not box is BoxShape3D or box.size.x>200: continue
		var center=Vector2(body.position.x,body.position.z)*2
		var radius=Vector2(box.size.x,box.size.z)+Vector2.ONE*.75
		var start=Vector2i((center-radius).ceil())
		var end=Vector2i((center+radius).floor())
		var rect=Rect2i(start,end-start+Vector2i.ONE).intersection(grid.region)
		if rect.has_area(): grid.fill_solid_region(rect)
	for lane in [2,16]:
		grid.fill_weight_scale_region(Rect2i(-172,2*lane-3,345,7),4)
	for k in Office.STAFF:
		var lunch=path(grid,City.STOPS[k],City.STOPS[0])
		for i in 2:
			var id=roster.size()
			var block=City.BLOCKS[id]
			var commute=path(grid,Vector3(block[0],0,block[1]+1),City.STOPS[k])
			var start=421+(id*7%18)*3
			var finish=960+(id*5%18)*5
			var seat=SLOTS[id][1]
			var meal=670+SLOTS[id][0]*65+seat
			var travel=ceili(commute.get_baked_length()/3)
			var trip=ceili(lunch.get_baked_length()/3)
			roster.append({"person":Office.STAFF[k][i],"office":k,"seat":seat,"route":commute,"lunch":lunch,
				"start":start,"arrival":start+travel,"leave":meal-trip,"meal":meal,"end":meal+24,
				"back":meal+24+trip,"finish":finish,"home":finish+travel,"state":HOME,"actor":null})

func path(grid:AStarGrid2D,a:Vector3,b:Vector3) -> Curve3D:
	var curve=Curve3D.new()
	curve.up_vector_enabled=false
	var points=grid.get_point_path(Vector2i((Vector2(a.x,a.z)*2).round()),Vector2i((Vector2(b.x,b.z)*2).round()))
	assert(points.size()>1,"Rute terhalang %s → %s"%[a,b])
	for p in points: curve.add_point(Vector3(p.x,.06,p.y))
	return curve

# Recompute from absolute minutes so loading, work and waiting skip no transitions.
func sync(now:int,indoors:bool):
	walkers.clear()
	for p in roster:
		if p.actor: p.actor.hide()
		if now<p.start or now>=p.home: p.state=HOME
		elif now<p.arrival: p.state=INBOUND
		elif now<p.leave or (now>=p.back and now<p.finish): p.state=WORK
		elif now<p.meal: p.state=BREAK
		elif now<p.end: p.state=EAT
		elif now<p.back: p.state=BACK
		else: p.state=OUTBOUND
		if indoors: continue
		match p.state:
			INBOUND: walk(p,p.route,p.start,p.arrival,false)
			BREAK: walk(p,p.lunch,p.leave,p.meal,false)
			BACK: walk(p,p.lunch,p.end,p.back,true)
			OUTBOUND: walk(p,p.route,p.finish,p.home,true)
	advance(now)

func walk(p,curve,start,end,reverse):
	if not p.actor:
		p.actor=load("res://assets/staff/Character_"+p.person[2]+".glb").instantiate()
		add_child(p.actor)
		p.anim=p.actor.find_child("AnimationPlayer",true,false)
		p.anim.play("Armature")
		p.anim.pause()
		p.label=Label3D.new()
		p.label.position.y=2.1
		p.label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		p.label.pixel_size=.005
		p.actor.add_child(p.label)
	p.label.text=p.person[0]+" • "+p.state
	p.actor.show()
	walkers.append([p,curve,start,end,reverse])

# Replan around a stationary queue using the same sidewalk grid. Only change
# open cells, then restore them so the next commuter sees the static map.
func bypass(start:Vector3,destination:Vector3):
	var origin=Vector2i((Vector2(start.x,start.z)*2).round())
	var goal=Vector2i((Vector2(destination.x,destination.z)*2).round())
	var changed=[]
	for car in vehicles:
		if car.speed>.18 or start.distance_squared_to(car.body.position)>100: continue
		var center=Vector2i((Vector2(car.body.position.x,car.body.position.z)*2).round())
		for x in range(-6,7):
			for z in range(-6,7):
				var cell=center+Vector2i(x,z)
				if not grid.is_in_boundsv(cell) or grid.is_point_solid(cell): continue
				var local=car.body.to_local(Vector3(cell.x*.5,.06,cell.y*.5))
				if abs(local.x)<car.width+.52 and abs(local.z)<car.half+.52:
					changed.append(cell)
					grid.set_point_solid(cell)
	var nearest=origin
	var best=INF
	for x in range(-2,3):
		for z in range(-2,3):
			var cell=origin+Vector2i(x,z)
			if not grid.is_in_boundsv(cell) or grid.is_point_solid(cell): continue
			var gap=start.distance_squared_to(Vector3(cell.x*.5,.06,cell.y*.5))
			if gap<best:
				nearest=cell
				best=gap
	var result=grid.get_point_path(nearest,goal)
	for cell in changed: grid.set_point_solid(cell,false)
	if result.size()<2: return null
	var curve=Curve3D.new()
	curve.up_vector_enabled=false
	curve.add_point(start)
	for i in range(0,result.size()): curve.add_point(Vector3(result[i].x,.06,result[i].y))
	return curve

func portion(since:float,until:float,now:float) -> float:
	return clampf(inverse_lerp(since,maxf(until-EARLY,since+.1),now),0,1)

func advance(now:float):
	crossings.clear()
	anticipated.clear()
	for leg in walkers:
		var p=leg[0]
		var elapsed=now-p.get("last_minute",-100.0)
		if elapsed<0 or elapsed>=.05 or p.get("leg_start",-1)!=leg[2]:
			p.motion=leg[1]
			p.reverse=leg[4]
			p.since=leg[2]
			p.wait=0.0
			p.progress=p.motion.get_baked_length()*portion(p.since,leg[3],now)
			elapsed=0
		p.last_minute=now
		p.leg_start=leg[2]
		var route:Curve3D=p.motion
		var length=route.get_baked_length()
		var distance=minf(length*portion(p.since,leg[3],now),p.progress+elapsed*4.2)
		var proposed=route.sample_baked(length-distance if p.reverse else distance)
		var waiting=false
		for car in vehicles:
			if car.body.position.distance_squared_to(proposed)>12: continue
			var rel=car.body.to_local(proposed)
			if abs(rel.x)<car.width+.34 and abs(rel.z)<car.half+.29:
				distance=p.progress
				waiting=true
				break
		p.wait=p.wait+elapsed if waiting else 0.0
		p.progress=distance
		var at=length-distance if p.reverse else distance
		var pos=route.sample_baked(at)
		var direction=route.sample_baked(at+.38)-route.sample_baked(at-.38)
		if p.reverse: direction=-direction
		p.actor.position=pos
		p.actor.rotation.y=atan2(direction.x,direction.z)
		p.anim.seek(fmod(distance/1.75,1.0),true)
		crossings.append(pos)
		if not waiting:
			anticipated.append(route.sample_baked(at+(-1.7 if p.reverse else 1.7)))
		elif p.wait>.32:
			p.wait=0.0
			var alternative=bypass(pos,route.sample_baked(0 if p.reverse else length))
			if alternative:
				p.motion=alternative
				p.reverse=false
				p.progress=0.0
				p.since=now
