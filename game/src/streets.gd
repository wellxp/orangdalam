extends RefCounted

# Street meshes have their origin on the asphalt. The kit intersection has
# 12 m between curbs, 18 m overall, with crossings extending past that seam.
const KIT=preload("res://assets/district/Streets.glb")
const LEVEL=.041
const WALK=1.55
const ZEBRAS=[
	[0,2,4],[8,16,4],[34,-42,7],[-35,-14,5],
	[-63,2,4],[-6,-42,7],[34,2,4],[34,42,6]]
var segments=[]
var joints=[]
var lights:Array[Vector2]=[]
var city

func build(world):
	city=world
	var pack=KIT.instantiate()
	for item in pack.find_children("*","MeshInstance3D",true,false):
		city.meshes[item.name]=item.mesh
	# World-space asphalt keeps the aggregate continuous across rotated tiles.
	var asphalt=city.meshes["Street_2Lane_noSidewalk"].surface_get_material(0).duplicate()
	asphalt.uv1_triplanar=true
	asphalt.uv1_world_triplanar=true
	asphalt.uv1_scale=Vector3.ONE/6.0
	for asset in ["Street_2Lane_noSidewalk","Street_4WayIntersection","Street_TIntersection"]:
		city.meshes[asset].surface_set_material(0,asphalt)
	city.mesh_for("Street_Asphalt_6x6").surface_set_material(0,asphalt)
	pack.free()
	for i in city.ROADS.size():
		var data=city.ROADS[i]
		var line=city.path(data[2])
		if data[0]!="": city.streets.append([data[0],line])
		for j in range(1,line.size()):
			var a=line[j-1]
			var b=line[j]
			var v=b-a
			segments.append({"id":i,"a":a,"b":b,"dir":v.normalized(),"len":v.length(),"w":data[1]})
			var r=segments.back()
			r.start_slope=tan((a-line[j-2]).angle_to(v)*.5) if j>1 else 0.0
			r.end_slope=-tan(v.angle_to(line[j+1]-b)*.5) if j+1<line.size() else 0.0
	# Smaller alleys use dropped curbs so zebras stay within the main roads.
	for h in segments:
		if abs(h.dir.x)<.999 or h.w<4: continue
		for v in segments:
			if v.w<4 or v.id==h.id: continue
			# A full kit intersection needs space for four crosswalks.
			if abs(v.dir.y)>=.8 and abs(v.dir.y)<.999:
				var cross_point=Geometry2D.segment_intersects_segment(h.a,h.b,v.a,v.b)
				if cross_point!=null:
					var scale=1.0/abs(v.dir.y)
					var vertical_room=minf(cross_point.distance_to(v.a),cross_point.distance_to(v.b))
					var horizontal_room=minf(cross_point.distance_to(h.a),cross_point.distance_to(h.b))
					if vertical_room>h.w*scale*1.04 and horizontal_room>v.w*scale*1.04:
						var slope=v.dir.x/v.dir.y
						joints.append([cross_point,v.w*scale,h.w*scale,h.id,v.id,slope])
						tile("Street_4WayIntersection",cross_point,.054,v.w*scale/12,h.w/12.0,0,slope)
				continue
			if abs(v.dir.y)<.999: continue
			var p=Vector2(v.a.x,h.a.y)
			if p.x<h.a.x+v.w or p.x>h.b.x-v.w: continue
			# A bend may start a new segment at the junction, with the previous
			# segment still approaching from the opposite side (Jl. Bumi).
			var top=p.y-v.a.y
			var bottom=v.b.y-p.y
			if top==0 or bottom==0:
				for part in segments:
					if part.id!=v.id or part==v: continue
					if top==0 and part.b==p and part.dir.y>.85: top=part.len
					if bottom==0 and part.a==p and part.dir.y>.85: bottom=part.len
			if top>=h.w and bottom>=h.w: junction(p,v.w,h.w,0,false)
			elif top==0 and bottom>=h.w: junction(p,v.w,h.w,PI,true)
			elif bottom==0 and top>=h.w: junction(p,v.w,h.w,0,true)
	for r in segments: pave(r)
	for z in ZEBRAS:
		city.place("Decal_Crosswalk",Vector3(z[0],.066,z[1]),2.65,z[2]-.35)
	for x in [-17,-5,5,17]:
		for z in [-.42,13.5]: lantern(Vector2(x,z),0,false)

func tile(asset:String,p:Vector2,y:float,width:float,depth:float,angle=0.0,shear=0.0):
	var transform=Transform3D(Basis(Vector3.UP,-angle).scaled_local(Vector3(width,1,depth)),Vector3(p.x,y,p.y))
	transform.basis.z.x+=shear*depth
	var group=asset+str(Vector2i(floori(p.x/28),floori(p.y/28)))
	if not city.batches.has(group):
		city.batches[group]=[asset,[],true] if asset=="StreetLight" else [asset,[]]
	city.batches[group][1].append(transform)

func junction(p:Vector2,w:float,d:float,angle:float,tee:bool):
	joints.append([p,w,d])
	tile("Street_TIntersection" if tee else "Street_4WayIntersection",p,.054,w/12,d/12,angle)

# Clip a line against a rotated road rectangle. This also cuts curb openings
# for side streets terminating at an angle.
func cut(intervals:Array,origin:Vector2,axis:Vector2,r,margin:float):
	var delta=origin-r.a
	var normal=Vector2(-r.dir.y,r.dir.x)
	var low=-INF
	var high=INF
	for slab in [[r.dir,-.06,r.len+.06],[normal,-r.w*.5-margin,r.w*.5+margin]]:
		var start=delta.dot(slab[0])
		var rate=axis.dot(slab[0])
		if abs(rate)<.00001:
			if start<slab[1] or start>slab[2]: return intervals
			continue
		var a=(slab[1]-start)/rate
		var b=(slab[2]-start)/rate
		low=maxf(low,minf(a,b))
		high=minf(high,maxf(a,b))
	if high<=low: return intervals
	return subtract(intervals,low,high)

func subtract(intervals:Array,a:float,b:float):
	var result=[]
	for span in intervals:
		if span.y<=a or span.x>=b: result.append(span)
		else:
			if a>span.x: result.append(Vector2(span.x,a))
			if b<span.y: result.append(Vector2(b,span.y))
	return result

# A miter cuts both adjacent strips on their shared angle bisector. Warp
# the existing kit vertices, keeping UVs, curb height and material slots.
func strip(r,asset:String,span:Vector2,y:float,width:float,offset:float,reverse=false):
	var length=span.y-span.x
	var walk=asset=="Sidewalk_Straight_3m"
	var start=r.start_slope if abs(span.x)<.001 else 0.0
	var end=r.end_slope if abs(span.y-r.len)<.001 else 0.0
	for joint in joints:
		if joint.size()<6 or not r.id in [joint[3],joint[4]]: continue
		var horizontal=r.id==joint[3]
		var at=(joint[0]-r.a).dot(r.dir)
		var reach=joint[1 if horizontal else 2]*(.75 if walk else 1.03)
		var slope=joint[5] if horizontal else -joint[5]
		if abs(span.x-at-reach)<.01: start=slope
		if abs(span.y-at+reach)<.01: end=slope
	var normal=Vector2(-r.dir.y,r.dir.x)
	var step=3.0 if walk else 6.0
	var count=ceili(length/step)
	var sign_x=-1 if reverse else 1
	for j in count:
		var center=r.a+r.dir*(span.x+(j+.5)*length/count)+normal*offset
		var key=asset
		# Fit the ends only. All intermediate tiles still share a MultiMesh.
		var taper=mini(count,2)
		var left=start*maxf(0,1.0-float(j)/taper)+end*maxf(0,1.0-float(count-j)/taper)
		var right=start*maxf(0,1.0-float(j+1)/taper)+end*maxf(0,1.0-float(count-j-1)/taper)
		if abs(left)+abs(right)>.0001:
			key=asset+"_"+str(city.meshes.size())
			var source=city.mesh_for(asset)
			var fitted=ArrayMesh.new()
			for surface in source.get_surface_count():
				var arrays=source.surface_get_arrays(surface)
				var vertices=arrays[Mesh.ARRAY_VERTEX]
				for k in vertices.size():
					var vertex=vertices[k]
					var t=.5+sign_x*vertex.x/step
					var lateral=offset+sign_x*vertex.z*width/step
					vertex.x+=sign_x*lateral*lerpf(left,right,t)*step*count/length
					vertices[k]=vertex
				arrays[Mesh.ARRAY_VERTEX]=vertices
				fitted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
				fitted.surface_set_material(surface,source.surface_get_material(surface))
			city.meshes[key]=fitted
		tile(key,center,y,length/count/step,width/step,r.dir.angle()+(PI if reverse else 0))

func pave(r):
	var angle=r.dir.angle()
	var normal=Vector2(-r.dir.y,r.dir.x)
	var base=.029+r.id*.00054
	strip(r,"Street_Asphalt_6x6",Vector2(0,r.len),base+.15,r.w,0)
	var path_width=WALK if r.w>=4 else .9
	var road=[Vector2(0,r.len)]
	var sides=[road.duplicate(),road.duplicate()]
	for other in segments:
		if other.id==r.id: continue
		var fitted=false
		for joint in joints:
			if joint.size()==6 and r.id in [joint[3],joint[4]] and other.id in [joint[3],joint[4]] and Geometry2D.get_closest_point_to_segment(joint[0],other.a,other.b).distance_to(joint[0])<.01:
				fitted=true
				break
		if fitted: continue
		# Cut both white shoulders, not just the centre. At a skew crossing
		# the near shoulder reaches the adjoining road before the centreline.
		road=cut(road,r.a,r.dir,other,.08)
		if other.w>=4 and abs(r.dir.dot(other.dir))>.01:
			for side in [-1,1]:
				road=cut(road,r.a+normal*side*r.w*.45,r.dir,other,.22)
		for i in 2:
			for distance in [.05,path_width-.03]:
				var edge=r.a+normal*(i*2-1)*(r.w*.5+distance)
				# Lane kerbs stop at the outer edge of a main sidewalk.
				var margin=WALK-.02 if r.w<4 and other.w>=4 else .04
				sides[i]=cut(sides[i],edge,r.dir,other,margin)
	var marks=road.duplicate()
	for joint in joints:
		var delta=joint[0]-r.a
		if abs(delta.dot(normal))>.02 or (joint.size()==6 and not r.id in [joint[3],joint[4]]): continue
		var at=delta.dot(r.dir)
		var size=joint[1] if abs(r.dir.x)>.99 else joint[2]
		road=subtract(road,at-size*1.03,at+size*1.03)
		marks=subtract(marks,at-size*1.08,at+size*1.08)
		for i in 2: sides[i]=subtract(sides[i],at-size*.75,at+size*.75)
	for z in ZEBRAS:
		var delta=Vector2(z[0],z[1])-r.a
		if abs(delta.dot(normal))<.1:
			var at=delta.dot(r.dir)
			marks=subtract(marks,at-1.6,at+1.6)
			road=subtract(road,at-1.34,at+1.34)
	if r.w<4:
		road=[]
		marks=[]
	for span in road:
		var length=span.y-span.x
		if length<.55: continue
		strip(r,"Street_2Lane_noSidewalk",span,LEVEL,r.w,0)
	for span in marks:
		var length=span.y-span.x
		if length<2.4: continue
		var count=maxi(1,roundi(length/5))
		for j in count:
			var p=r.a+r.dir*(span.x+(j+.5)*length/count)
			if r.w>=6: tile("Decal_DoubleYellow_Straight",p,.052,length/count/6,.64,angle)
			else: city.place("Decal_BrokenLine_Straight",Vector3(p.x,.06,p.y),length/count,.12,angle)
		if length>12:
			for side in [-1,1]:
				if side<0 and span.x<.01 and abs(r.start_slope)>.001: continue
				if side>0 and span.y>r.len-.01 and abs(r.end_slope)>.001: continue
				var at=span.x+2.2 if side<0 else span.y-2.2
				var p=r.a+r.dir*at-normal*side*r.w*.25
				tile("Decal_ArrowStraight",p,.056,.65,.72,angle+side*PI/2)
	for i in 2:
		var side=i*2-1
		for span in sides[i]:
			var length=span.y-span.x
			if length<.28: continue
			strip(r,"Sidewalk_Straight_3m",span,.024+i*.001+r.id*.0003,path_width,side*(r.w+path_width)*.5,i==1)
			if length>7:
				var at=span.x+3.25
				for free in marks:
					if at>free.x+.4 and at<free.y-.4:
						var drain=r.a+r.dir*at+normal*side*(r.w*.5-.43)
						tile("Prop_Drain",drain,.045,.61,.51,angle)
						break
			if length>8 and r.w>=4:
				var lamps=maxi(1,roundi(length/17))
				for j in lamps:
					var p=r.a+r.dir*(span.x+(j+.5)*length/lamps)+normal*side*(r.w*.5+.51)
					if safe(p): lantern(p,angle+(PI if i else 0),true)

func safe(p:Vector2):
	if not city.LIMIT.grow(-1).has_point(p): return false
	if abs(p.x)<19 and p.y>-10 and p.y<19: return false
	if city.on_bridge(p) or city.in_canal(p): return false
	for joint in joints:
		if joint[0].distance_to(p)<maxf(joint[1],joint[2])*.94: return false
	for z in ZEBRAS:
		if abs(p.x-z[0])<1.9 and abs(p.y-z[1])<z[2]*.5+1: return false
	for q in city.STOPS:
		if p.distance_to(Vector2(q.x,q.z))<3: return false
	for q in lights:
		if p.distance_to(q)<6: return false
	for q in city.trunks:
		if p.distance_to(q)<2: return false
	for lot in city.footprints:
		if lot.grow(.8).has_point(p): return false
	return true

func lantern(p:Vector2,angle:float,solid:bool):
	lights.append(p)
	tile("StreetLight",p,.065,1,1,angle)
	if solid: city.get_parent().obstacle(Vector3(p.x,1,p.y),Vector3(.25,2,.25))
