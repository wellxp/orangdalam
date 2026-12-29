extends RefCounted

# Lawns, paved lots and the river. Streets are laid on top by streets.gd.
const RIVER=2.4
const TILE="Sidewalk_NoCurb_3m"
var city
var paved:Array[Rect2]=[]

func build(world):
	city=world
	lawn()
	# The five plaza buildings share one paved square.
	pave(Rect2(-18,-11.5,35.5,25.5))
	for pair in city.PARKS: pave(meet(Rect2(pair[0]-5,pair[1]-3.45,10,6.9)))
	for yard in city.YARDS: pave(meet(yard))
	# Kerb returns where a lane meets a slanted street.
	for area in [[-28.6,25.2,3.6,1.4],[-31,29.4,4,1.6],[12.8,27.2,3,1.6],[10.9,31.2,3.4,1.6],[64.4,30.6,2.2,1.8],[67.8,27.8,2.2,1.8]]:
		pave(Rect2(area[0],area[1],area[2],area[3]))
	for i in city.footprints.size():
		var lot=city.footprints[i]
		pave(meet(lot.grow(1.2)))
		var road=road_below(lot.get_center().x,lot.end.y)
		if road-lot.end.y>16: continue
		var width=lot.size.x+2.4 if i<city.OFFICES.size() else 2.6
		pave(Rect2(lot.get_center().x-width*.5,lot.end.y+1.2,width,maxf(.1,road-lot.end.y-1.2)))
	river()
	woods()

func lawn():
	var ground=MeshInstance3D.new()
	ground.name="Lawn"
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(310,250)
	ground.position=Vector3(37,.008,22)
	var grass=ShaderMaterial.new()
	grass.shader=preload("res://src/grass.gdshader")
	grass.set_shader_parameter("blades",preload("res://assets/district/Bush_07.jpg"))
	ground.material_override=grass
	ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	city.add_child(ground)

func pave(area:Rect2):
	if area.size.x<=.2 or area.size.y<=.2: return
	var nx=maxi(1,roundi(area.size.x/3))
	var nz=maxi(1,roundi(area.size.y/3))
	var size=area.size/Vector2(nx,nz)
	# Overlapping lots sit at slightly different heights to avoid flicker.
	var y=.0125+.0004*(paved.size()%22)
	for x in nx:
		for z in nz:
			var p=area.position+size*(Vector2(x,z)+Vector2.ONE*.5)
			city.place(TILE,Vector3(p.x,y,p.y),size.x,size.y)
	paved.append(area)

# Extend a lot to any sidewalk close by, so no sliver of lawn is left between.
func meet(area:Rect2) -> Rect2:
	var middle=area.get_center()
	var reach=[0.0,0.0,0.0,0.0]
	var sides=[Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]
	for i in 4:
		var edge=middle+sides[i]*area.size*.5
		for step in range(1,10):
			if road_gap(edge+sides[i]*step*.3)<1.5:
				reach[i]=step*.3
				break
	return area.grow_individual(reach[0],reach[1],reach[2],reach[3])

# Upper kerb of the first east-west street in front of a building.
func road_below(x:float,front:float) -> float:
	var best=INF
	for road in city.ROADS:
		var line=city.path(road[2])
		for i in range(1,line.size()):
			var a=line[i-1]
			var b=line[i]
			if x<minf(a.x,b.x) or x>maxf(a.x,b.x) or absf(b.x-a.x)<absf(b.y-a.y): continue
			var z=lerpf(a.y,b.y,inverse_lerp(a.x,b.x,x))-road[1]*.5
			if z>front: best=minf(best,z)
	return best

func road_gap(p:Vector2) -> float:
	var best=INF
	for road in city.ROADS:
		var line=city.path(road[2])
		for i in range(1,line.size()):
			best=minf(best,Geometry2D.get_closest_point_to_segment(p,line[i-1],line[i]).distance_to(p)-road[1]*.5)
	return best

# [centre z, half width including both sidewalks]
func bridges() -> Array:
	var result=[]
	for road in city.ROADS:
		var line=city.path(road[2])
		if line[0].x<-100: result.append([line[0].y,road[1]*.5+1.55])
	result.sort_custom(func(a,b): return a[0]<b[0])
	return result

func river():
	var water=SurfaceTool.new()
	water.begin(Mesh.PRIMITIVE_TRIANGLES)
	water.set_normal(Vector3.UP)
	for z in range(-104,148,2):
		var a=city.canal_x(z)
		var b=city.canal_x(z+2)
		for corner in [[a,z,0],[a,z,1],[b,z+2,1],[a,z,0],[b,z+2,1],[b,z+2,0]]:
			water.set_uv(Vector2(corner[2],corner[1]))
			water.add_vertex(Vector3(corner[0]+(corner[2]*2-1)*RIVER,.0225,corner[1]))
	var surface=MeshInstance3D.new()
	surface.name="River"
	surface.mesh=water.commit()
	var shader=ShaderMaterial.new()
	shader.shader=preload("res://src/water.gdshader")
	surface.material_override=shader
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	city.add_child(surface)
	var stone=SurfaceTool.new()
	var coping=SurfaceTool.new()
	var from=-104.0
	for span in bridges()+[[152.0,4.0]]:
		bank(stone,coping,from,span[0]-span[1])
		from=span[0]+span[1]
		if span[0]>140: break
		for side in [-1,1]:
			# Parapets close both edges of the deck, outside the sidewalk.
			var z=span[0]+side*(span[1]+.13)
			var x=city.canal_x(z)
			block(stone,Vector3(x,.36,z),Vector3(RIVER*2+1.5,.72,.26))
			block(coping,Vector3(x,.75,z),Vector3(RIVER*2+1.7,.09,.4))
			for end in [-1,1]:
				block(stone,Vector3(x+end*(RIVER+.62),.5,z),Vector3(.5,1,.5))
				block(coping,Vector3(x+end*(RIVER+.62),1.04,z),Vector3(.64,.1,.64))
			city.get_parent().obstacle(Vector3(x,.7,z),Vector3(RIVER*2+1.8,1.5,.35))
	for part in [[stone,Color("6b675f"),"Embankment"],[coping,Color("908b7f"),"Coping"]]:
		var node=MeshInstance3D.new()
		node.name=part[2]
		node.mesh=part[0].commit()
		var finish=StandardMaterial3D.new()
		finish.albedo_color=part[1]
		finish.roughness=.95
		node.material_override=finish
		city.add_child(node)

func block(tool:SurfaceTool,center:Vector3,size:Vector3,turn=0.0):
	var box=BoxMesh.new()
	box.size=size
	tool.append_from(box,0,Transform3D(Basis(Vector3.UP,turn),center))

func bank(stone:SurfaceTool,coping:SurfaceTool,from:float,to:float):
	var count=ceili((to-from)/3.0)
	var length=(to-from)/count
	for i in count:
		var z=from+(i+.5)*length
		var x=city.canal_x(z)
		var turn=atan2(city.canal_x(z+.5)-city.canal_x(z-.5),1.0)
		for side in [-1,1]:
			var edge=x+side*(RIVER+.16)
			block(stone,Vector3(edge,.2,z),Vector3(.34,.4,length+.05),turn)
			block(coping,Vector3(edge,.43,z),Vector3(.5,.08,length+.05),turn)
			for step in [-.25,.25]:
				var q=z+step*length
				var out=city.canal_x(q)+side*(RIVER+.85)
				if road_gap(Vector2(out,q))>2.3: city.plant("Ar14" if absi(roundi(q))%3 else "Ar6",out,q,.5+.12*sin(q*2.7))
		var wall=city.get_parent().obstacle(Vector3(x,.7,z),Vector3(RIVER*2+.7,1.5,length+.1))
		wall.rotation.y=turn

func woods():
	for gx in range(-106,182,8):
		for gz in range(-84,131,8):
			var p=Vector2(gx+2.6*sin(gx*1.7+gz*.9),gz+2.6*cos(gz*1.3-gx*.6))
			if road_gap(p)<2.7 or absf(p.x-city.canal_x(p.y))<5: continue
			var clear=true
			for area in paved:
				if area.grow(1.3).has_point(p): clear=false
			for area in city.fields:
				if area.grow(1.2).has_point(p): clear=false
			for trunk in city.trunks:
				if trunk.distance_to(p)<4.5: clear=false
			if not clear: continue
			city.tree(p.x,p.y,.8+.16*sin(gx*.7+gz),city.LIMIT.grow(2).has_point(p))
			city.plant("Ar10" if (gx+gz)%3 else "Ar6",p.x+1.1,p.y+.7,.7)
