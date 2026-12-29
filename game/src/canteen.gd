extends "res://src/office.gd"

var diners={}
var seats=[]
var dishes=[]

func arrange(index:int):
	location=index
	accent=Color("ac5128")
	shell()
	for i in 6:
		var x=[-5.1,-2.05,4.3][i%3]
		var z=-1.82 if i<3 else 1.36
		var y=prop("desk1",x,z,0,PI,1.12,true,.735)
		prop("office_chair_blue",x,z-.935,0,PI,.86)
		prop("mug",x+.41,z-.32,y,0,.9,false)
		seats.append(Vector3(x,.008,z-.91))
		var dish=Node3D.new()
		add_child(dish)
		dish.position=Vector3(x,y,z-.36)
		dishes.append(dish)
		for item in [[0,0,0,.225,.034,"d0e4dc"],[-.04,.014,0,.126,.17,"fffae5"],[.108,.034,.04,.076,.082,"b55421"],[.09,.03,-.082,.066,.068,"5b973b"]]:
			var food=MeshInstance3D.new()
			var shape=SphereMesh.new()
			shape.radius=item[3]
			shape.height=item[4]
			shape.radial_segments=16
			shape.rings=6
			var mat=StandardMaterial3D.new()
			mat.albedo_color=Color(item[5])
			shape.material=mat
			food.mesh=shape
			food.position=Vector3(item[0],item[1],item[2])
			dish.add_child(food)
	prop("water_cooler_bottle_attached",6.65,-3.5)

func attendance(schedule):
	for i in diners.keys():
		if diners[i].profile.state!=schedule.EAT:
			diners[i].actor.hide()
			diners[i].actor.queue_free()
			diners.erase(i)
	for p in schedule.roster:
		if p.state!=schedule.EAT or diners.has(p.seat): continue
		var actor=load("res://assets/staff/Character_"+p.person[2]+".glb").instantiate()
		add_child(actor)
		actor.position=seats[p.seat]
		var anim=actor.find_child("AnimationPlayer",true,false)
		anim.play("Armature")
		anim.pause()
		var tag=caption(p.person[0],Vector3.ZERO,.0055)
		tag.reparent(actor,false)
		tag.position.y=1.74
		var talk=preload("res://src/talk.gd").attach(actor,actor)
		talk.reach=.8
		diners[p.seat]={"actor":actor,"anim":anim,"profile":p,"time":p.seat*.74,"talk":talk}
	for i in 6: dishes[i].visible=diners.has(i)

func approach(point:Vector3,dt:float) -> String:
	var local=point-ORIGIN
	target=-1
	if local.distance_to(EXIT)<1.45:
		target=2
		return "E   •   Keluar ke jalan"
	var nearest=1.85
	for i in diners:
		var diner=diners[i]
		var dist=local.distance_to(seats[i]+Vector3(0,0,.68))
		if dist<nearest:
			nearest=dist
			target=i+3
	for i in diners:
		var diner=diners[i]
		var before=floori(diner.time/3)
		# Someone who is greeted finishes the bite, looks up and talks.
		diner.time+=dt*(3.0 if target==i+3 else .92+.03*i)
		var ready=target==i+3 and (diner.talk.goal>0 or floori(diner.time/3)>before)
		if ready: diner.time=3.0*floori(diner.time/3) if diner.talk.goal==0 else 3.0*before
		diner.talk.goal=1.0 if ready else 0.0
		diner.anim.seek(5+fmod(diner.time,3),true)
	if target>=3: return "E   •   Sapa "+diners[target-3].profile.person[0]
	return "Jam makan siang 11.10–13.49   •   E di pintu untuk keluar"
