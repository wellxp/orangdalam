extends "res://src/office.gd"
# The living room where an envelope changes hands. What stands in it depends on
# who lives there: rank buys marble, a bad conscience buys a safe.

const Talk=preload("res://src/talk.gd")
const Portrait=preload("res://src/portrait.gd")
const HOST=Vector3(0,.03,-2.05)
const COLORS=["5b3a63","27566b","7a3b32","2f5d46","6b5426"]
var title=""
var owner_name=""
var host:Node3D
var talk
var envelope:Node3D

func name_of() -> String: return title
func attendance(_schedule): pass

func receive(who:String,name_shown:String,grand:bool,honest:int):
	location=102
	title=name_shown
	owner_name=who
	accent=Color(COLORS[absi(hash(who))%COLORS.size()])
	shell()
	var wood=Color("5a3a26") if grand else Color("7d5f42")
	var gold=Color("a8842f")
	var stone=Color("b9b3a6") if grand else Color("a5835a")
	# Floor and carpet.
	for x in 5:
		for z in 3: panel(Vector3(-6+x*3,.012,-3+z*3),Vector3(2.96,.012,2.96),stone if (x+z)%2 else stone.darkened(.10))
	panel(Vector3(0,.026,-1.5),Vector3(6.2,.014,4.0),gold if grand else accent.lightened(.35))
	panel(Vector3(0,.034,-1.5),Vector3(5.9,.014,3.7),accent.lightened(.12))
	# Seats around a low table.
	var fabric="couch_red" if grand else ("couch_green" if honest>=70 else "couch_blue")
	prop(fabric,0,-3.2,.03,0,1.0)
	for side in [-1,1]:
		if side<0 or grand or honest<70: prop(fabric,side*2.75,-1.35,.03,-side*PI*.5,.9)
	panel(Vector3(0,.40,-.95),Vector3(1.7,.08,.85),wood)
	for x in [-.7,.7]: panel(Vector3(x,.2,-.95),Vector3(.1,.36,.7),wood)
	if grand: panel(Vector3(0,.45,-.95),Vector3(1.5,.02,.65),Color("8fa9b0"))
	solid(Vector3(0,.4,-.95),Vector3(1.7,.8,.85))
	prop("mug",-.6,-.95,.45,0,.9,false)
	# Dining table on the left.
	var table=prop("conference_desk",-5.5,1.3,.02,PI*.5,.72)
	for seat in [.3,1.3,2.3]: prop("conference_chair_black",-4.2,seat,.02,-PI*.5,.8)
	panel(Vector3(-5.5,table+.07,1.3),Vector3(.3,.12,.3),Color("d9a441"))
	# Stairs on the right, for a house with two floors.
	for i in 7:
		panel(Vector3(6.75,.14+i*.26,1.9-i*.42),Vector3(1.4,.28+i*.02,.44),wood.lightened(.1))
		panel(Vector3(6.02,.85+i*.26,1.9-i*.42),Vector3(.06,.75,.06),gold if grand else wood)
	solid(Vector3(6.7,1,.65),Vector3(1.5,2,3.1))
	pictures(grand,wood,gold)
	if honest>=70: books(wood)
	else: riches(grand,wood,gold)
	for x in [-4,4]:
		var light=OmniLight3D.new()
		light.position=Vector3(x,4.1,.15)
		light.light_color=Color("ffe3b8")
		light.light_energy=.6
		light.omni_range=8
		add_child(light)
	host=Node3D.new()
	host.position=HOST
	add_child(host)
	var face=Portrait.model_of(who)
	var body=preload("res://src/host.gd").figure(face if face!="" else "res://assets/staff/Character_32.glb")
	host.add_child(body)
	solid(HOST+Vector3(0,.9,0),Vector3(.5,1.8,.4))
	talk=Talk.attach(host,body)
	caption(who,HOST+Vector3(0,2.15,0),.0055)

func pictures(grand:bool,wood:Color,gold:Color):
	for side in [-1,1]:
		var at=Vector3(side*2.35,2.05,-4.28)
		panel(at,Vector3(1.0,1.2,.05),gold if grand else wood)
		panel(at+Vector3(0,0,.03),Vector3(.84,1.04,.03),Color("35505c") if side<0 else Color("8a9a5b"))
		panel(at+Vector3(0,-.25,.05),Vector3(.5,.5,.02),accent.lightened(.3))
	# Television.
	panel(Vector3(-5.6,.3,-4.0),Vector3(2.4,.6,.5),wood)
	panel(Vector3(-5.6,1.35,-4.0),Vector3(2.3,1.3,.08),Color("15191d"))
	panel(Vector3(-5.6,1.35,-3.95),Vector3(2.16,1.16,.02),Color("3f6f8a"))
	solid(Vector3(-5.6,.5,-4.0),Vector3(2.4,1,.5))

# Somebody who reads files at home too.
func books(wood:Color):
	prop("book_case_with_back",5.2,-4.0,.02,0,1.0,true,.7)
	prop("book_case_with_back",3.95,-4.0,.02,0,1.0,true,.7)
	panel(Vector3(4.5,.74,2.6),Vector3(1.6,.07,.8),wood)
	for x in [3.8,5.2]: panel(Vector3(x,.37,2.6),Vector3(.08,.72,.7),wood)
	solid(Vector3(4.5,.5,2.6),Vector3(1.6,1,.8))
	prop("paper_stack_large",4.2,2.6,.78,0,1,false)
	prop("circular_desklamp",5.0,2.5,.78,0,1,false)

# A cupboard full of trophies, a fish tank and a safe that does not quite close.
func riches(grand:bool,wood:Color,gold:Color):
	panel(Vector3(4.4,.95,-4.1),Vector3(1.7,1.9,.4),wood)
	for row in 3:
		panel(Vector3(4.4,.5+row*.55,-3.9),Vector3(1.55,.04,.1),Color("e8d9b5"))
		for i in 4: panel(Vector3(3.8+i*.4,.66+row*.55,-3.88),Vector3(.12,.24+.04*((i+row)%2),.1),gold if (i+row)%3 else Color("cfd6da"))
	solid(Vector3(4.4,1,-4.1),Vector3(1.7,2,.4))
	panel(Vector3(4.6,.35,2.9),Vector3(1.7,.7,.6),wood)
	panel(Vector3(4.6,1.0,2.9),Vector3(1.6,.6,.5),Color("4fa3b8"))
	for i in 4: panel(Vector3(4.05+i*.36,.9+.12*(i%2),3.17),Vector3(.16,.08,.03),Color("f08a2c") if i%2 else Color("f4f1ea"))
	solid(Vector3(4.6,.7,2.9),Vector3(1.7,1.4,.6))
	if not grand: return
	var safe=Vector3(-3.2,.55,-4.0)
	panel(safe,Vector3(.95,1.1,.6),Color("3b444b"))
	panel(safe+Vector3(.06,0,.29),Vector3(.74,.9,.05),Color("14181b"))
	for row in 3:
		for i in 3: panel(safe+Vector3(-.17+i*.23,-.32+row*.22,.33),Vector3(.2,.17,.06),Color("c8453a") if (i+row)%2 else Color("4b83a8"))
	panel(safe+Vector3(-.5,0,.62),Vector3(.07,.92,.7),Color("59646c"))
	solid(safe,Vector3(.95,1.1,.7))

# The envelope stays on the table between the two.
func lay_down():
	if envelope: return
	envelope=Node3D.new()
	add_child(envelope)
	envelope.position=Vector3(.52,.49,-.90)
	envelope.rotation.y=.25
	for part in [[Vector3(.42,.05,.26),Vector3.ZERO,"d8b27a"],[Vector3(.05,.052,.262),Vector3(0,.002,0),"c4574a"]]:
		panel(part[1],part[0],Color(part[2]))
		get_child(-1).reparent(envelope,false)

func approach(point:Vector3,dt:float) -> String:
	var local=point-ORIGIN
	target=-1
	var to=local-HOST
	if dt>0: host.rotation.y=lerp_angle(host.rotation.y,clampf(atan2(to.x,to.z),-1.2,1.2),1-exp(-dt*5))
	if Vector2(to.x,to.z).length()<2.6:
		target=0
		return "E   •   "+("Bicara dengan " if envelope else "Temui ")+owner_name
	if local.distance_to(EXIT)<1.45:
		target=2
		return "E   •   Keluar ke jalan"
	return "Temui %s di ruang tamu"%owner_name

func _process(_dt):
	talk.goal=1.0 if get_parent().overlay.visible else 0.0
