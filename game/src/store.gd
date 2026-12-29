extends "res://src/office.gd"
# Rooms outside the staff timetable: the wholesaler, the car dealer and the
# player's own company office.

const WHOLESALE=12
const DEALER=13
const OWN=100
const HOUSE=101
const CLERKS={12:[["Kasir","Grosir Hemat","05"],["Pramuniaga","Rak barang","Female_06"]],13:[["Sales","Kendaraan","04"],["Kasir","Pembayaran","31_Female"]]}
const FACES={"mira":"Female_13","joko":"02","putri":"Female_06","yusuf":"05","dedi":"29","wati":"30_Female"}
const FLEET=preload("res://assets/district/Fleet.glb")
const TINT={14:"2e6d8e",15:"a24b7a",16:"8a5a2b",17:"2f5fa8",18:"b8432f",19:"3f7d55",20:"c9661c",21:"4c8a3a",22:"168b70",23:"c73445",24:"b8860b",25:"7a4a2b",26:"36578b"}
const HELPERS=["05","Female_06","04","31_Female","Female_13","02","29","30_Female"]
var people=[]
var title=""
# What stands on display: [vehicle id, where to stand].
var display=[]

func name_of() -> String: return title
func crew(i:int) -> Array: return people[i]

# crowd: hired staff, for the company office.
func furnish(k:int,name_shown:String,level=1,crowd:Array=[]):
	location=k
	title=name_shown
	accent=Color(TINT[k]) if TINT.has(k) else Color({12:"3f7a3a",13:"8c2f39",OWN:"1d5b4f",HOUSE:["8a6a4a","2f6f73","3a4f7a"][clampi(level,0,2)]}[k])
	shell()
	match k:
		WHOLESALE: wholesale()
		_ when TINT.has(k): shopfloor(k)
		DEALER: dealer()
		OWN: headquarters(level,crowd)
		HOUSE: house(level,crowd)
	for x in [-4,4]:
		var light=OmniLight3D.new()
		light.position=Vector3(x,4.1,.15)
		light.light_color=Color("ffebcf")
		light.light_energy=.61
		light.omni_range=8
		add_child(light)

func shelf(x:float,z:float,yaw:float):
	prop("book_case_with_back",x,z,0,yaw,1,true,.6)

func boxes(x:float,z:float,rows:int):
	for i in rows:
		for j in 3-i: panel(Vector3(x+(j-(2-i)*.5)*.62,.25+i*.5,z),Vector3(.56,.46,.56),[Color("c79a5f"),Color("b98a50"),Color("d3aa72")][(i+j)%3])
	solid(Vector3(x,.7,z),Vector3(1.9,1.4,.6))

# Pasar Baru: a till, an assistant, and what the shop is known for.
func shopfloor(k:int):
	people=[["Kasir","Pembayaran",HELPERS[k%8]],["Pramuniaga","Barang",HELPERS[(k+3)%8]]]
	counter(0,-2.12,-.9)
	counter(1,2.12,-.9)
	if k in [20,25]:
		for spot_at in [[-5.6,2.2],[5.6,2.2],[-5.8,-1.6],[5.8,-1.6]]:
			panel(Vector3(spot_at[0],.74,spot_at[1]),Vector3(1.3,.08,1.0),accent.lightened(.25))
			panel(Vector3(spot_at[0],.37,spot_at[1]),Vector3(.14,.7,.14),Color("3a332c"))
			solid(Vector3(spot_at[0],.4,spot_at[1]),Vector3(1.3,.8,1.0))
			prop("mug",spot_at[0],spot_at[1],.78,0,.9,false)
		return
	if k==16:
		prop("couch_blue",-6.4,1.6,0,PI*.5,1.0)
		prop("couch_green",6.4,1.6,0,-PI*.5,1.0)
		for side in [-1,1]: prop("conference_desk",side*5.8,-2.3,0,PI*.5,.6)
		return
	if k==26:
		for side in [-1,1]:
			prop("couch_blue",side*6.4,1.8,0,-side*PI*.5,.95)
			prop("file_cabinet_large",side*5.4,-3.9)
		return
	for side in [-1,1]:
		for z in [-2.4,-.4,1.6]:
			# Shelves with goods in the colours of the shop.
			var x=side*6.9
			for row in 3:
				panel(Vector3(x,.35+row*.55,z),Vector3(.7,.06,1.7),Color("cfc6b4"))
				for i in 4: panel(Vector3(x,.55+row*.55,z-.6+i*.4),Vector3(.42,.3,.28),accent.lightened(.12*((i+row)%4)) if (i+row)%3 else Color("f0e6cf"))
			panel(Vector3(x+side*.33,.85,z),Vector3(.06,1.7,1.7),Color("a59c8a"))
			solid(Vector3(x,.85,z),Vector3(.75,1.7,1.75))
		if k in [18,22]: boxes(side*4.9,2.6,3)

func wholesale():
	people=CLERKS[WHOLESALE]
	counter(0,-2.12,-.9)
	counter(1,2.12,-.9)
	for side in [-1,1]:
		for z in [-2.4,-.4,1.6]: shelf(side*7.0,z,-side*PI*.5)
		boxes(side*5.0,2.9,3)
		boxes(side*4.9,.6,2)

func dealer():
	people=CLERKS[DEALER]
	counter(0,-1.9,-2.6)
	counter(1,1.9,-2.6)
	var fleet=FLEET.instantiate()
	for item in [["mobil","NormalCar2",-4.7],["suv","SUV",4.7]]:
		panel(Vector3(item[2],.05,.9),Vector3(3.0,.1,5.0),Color("25394a"))
		panel(Vector3(item[2],.105,.9),Vector3(2.8,.02,4.8),Color("e9e2d2"))
		var car=fleet.get_node(item[1]).duplicate()
		car.position=Vector3(item[2],.12,.9)
		car.rotation.y=0
		add_child(car)
		solid(Vector3(item[2],.8,.9),Vector3(2.2,1.6,4.6))
		display.append([item[0],Vector3(item[2]-signf(item[2])*1.75,0,1.2)])
	fleet.free()

# Six people at most: four desks in a row and two in front.
const PLACES=[[-2.12,-1.5],[2.12,-1.5],[-5.3,-1.5],[5.3,-1.5],[-5.3,1.75],[5.3,1.75]]

func headquarters(level:int,crowd:Array):
	if crowd.size()>2: return full_house(crowd)
	people=crowd.map(func(member): return [member[1],member[2],FACES[member[0]]])
	var places=[-2.12,2.12]
	for i in 2:
		if i<people.size(): counter(i,places[i],-.9)
		elif i<level:
			var y=prop("desk2",places[i],-.9,0,PI,1.12,true,.735)
			prop("computer_monitor",places[i],-.84,y,PI,.82,false)
			prop("office_chair_blue",places[i],-1.83,0,PI,.86)
	prop("couch_green",6.49,1.65,0,-PI*.5,.95)
	prop("water_cooler_bottle_attached",6.5,-.36,0,0,.8)
	prop("file_cabinet_large",5.25,-3.87)
	prop("whiteboard",-5.8,-2.6,0,0,.9)
	if level>1:
		var table=prop("conference_desk",-5.95,1.24,0,PI*.5,.76)
		for seat in [-.05,1.24,2.53]: prop("conference_chair_black",-4.57,seat,0,-PI*.5,.8)
		prop("paper_stack_large",-5.9,.85,table,0,1,false)
		prop("coffee_machine",-5.9,1.9,table,PI*.5,.36,false)

func full_house(crowd:Array):
	people=crowd.slice(0,6).map(func(member): return [member[1],member[2],FACES[member[0]]])
	for i in people.size():
		counter(i,PLACES[i][0],PLACES[i][1])
		# Only the two by the aisle walk to the counter side.
		if i>1:
			workers[i].work_time=INF
			workers[i].elapsed=0
	prop("water_cooler_bottle_attached",6.9,-3.9,0,0,.8)
	prop("file_cabinet_large",5.25,-3.95)
	prop("file_cabinet_large_open",-5.25,-3.95)
	if people.size()<5: prop("couch_green",-6.49,1.9,0,PI*.5,.95)
	if people.size()<6: prop("couch_green",6.49,1.9,0,-PI*.5,.95)

# The player's home. Rooms fill up with the home level, the wall with the work.
func house(level:int,record:Array):
	var wood=[Color("8a6a4a"),Color("7a5230"),Color("5a3a26")][level]
	var cloth=[Color("9aa7b0"),Color("4f8f8b"),Color("43578f")][level]
	# Sleeping corner.
	if level==0:
		panel(Vector3(-5.4,.09,-2.5),Vector3(2.2,.18,3.0),Color("c9b48a"))
		panel(Vector3(-5.4,.2,-2.5),Vector3(1.6,.14,2.6),cloth)
		panel(Vector3(-5.4,.31,-3.4),Vector3(1.0,.12,.5),Color("f4efe4"))
		solid(Vector3(-5.4,.3,-2.5),Vector3(1.7,.6,2.7))
	else:
		var w=2.2+level*.35
		panel(Vector3(-5.3,.22,-2.55),Vector3(w,.44,3.1),wood)
		panel(Vector3(-5.3,.52,-2.5),Vector3(w-.15,.22,2.9),Color("f4efe4"))
		panel(Vector3(-5.3,.6,-2.05),Vector3(w-.05,.16,2.1),cloth)
		panel(Vector3(-5.3,.85,-4.1),Vector3(w+.2,1.3,.14),wood)
		for side in [-1,1]: panel(Vector3(-5.3+side*w*.24,.68,-3.55),Vector3(.8,.16,.5),Color("fffaf0"))
		solid(Vector3(-5.3,.45,-2.5),Vector3(w,.9,3.2))
	display.append(["tidur",Vector3(-3.35,0,-2.0)])
	# Living corner.
	if level==0:
		panel(Vector3(4.9,.02,1.2),Vector3(3.2,.03,2.4),Color("b8a06a"))
		panel(Vector3(4.9,.36,1.2),Vector3(1.3,.08,.9),wood)
		for x in [-.55,.55]: panel(Vector3(4.9+x,.18,1.2),Vector3(.08,.34,.8),wood)
		solid(Vector3(4.9,.3,1.2),Vector3(1.3,.6,.9))
		prop("mug",4.7,1.2,.4,0,.9,false)
	else:
		panel(Vector3(4.6,.02,1.3),Vector3(4.6,.03,3.2),cloth.lightened(.35))
		prop("couch_green" if level==1 else "couch_blue",6.4,1.3,0,-PI*.5,1.0)
		if level==2: prop("couch_blue",4.4,3.5,0,PI,1.0)
		panel(Vector3(4.5,.4,1.3),Vector3(.9,.1,1.5),wood)
		panel(Vector3(4.5,.2,1.3),Vector3(.6,.34,1.1),wood)
		solid(Vector3(4.5,.3,1.3),Vector3(.9,.6,1.5))
		prop("mug",4.5,1.1,.45,0,.9,false)
	# Kitchen along the back wall: a burner, then a counter, then a fridge too.
	var length=[1.3,2.2,2.2][level]
	panel(Vector3(7.2-length*.5,.45,-3.9),Vector3(length,.9,.8),wood)
	panel(Vector3(7.2-length*.5,.93,-3.9),Vector3(length+.08,.07,.86),Color("d9d5cc"))
	solid(Vector3(7.2-length*.5,.5,-3.9),Vector3(length,1,.8))
	for i in 1+int(level>0): panel(Vector3(6.75-i*.6,1.0,-3.9),Vector3(.42,.08,.42),Color("2b2f33"))
	panel(Vector3(6.75,1.12,-3.9),Vector3(.34,.2,.34),Color("b9bec2"))
	if level>0:
		var x=7.2-length-.5
		panel(Vector3(x,.95,-3.9),Vector3(.85,1.9,.8),Color("dfe5e8"))
		panel(Vector3(x,1.25,-3.49),Vector3(.8,.03,.02),Color("7b878d"))
		solid(Vector3(x,.95,-3.9),Vector3(.85,1.9,.8))
	if level==2:
		panel(Vector3(5.7,.45,-1.9),Vector3(2.3,.9,.7),wood)
		panel(Vector3(5.7,.93,-1.9),Vector3(2.4,.07,.8),Color("d9d5cc"))
		solid(Vector3(5.7,.5,-1.9),Vector3(2.4,1,.8))
		var table=prop("conference_desk",-5.6,2.2,0,PI*.5,.7)
		for seat in [1.1,2.2,3.3]: prop("conference_chair_black",-4.25,seat,0,-PI*.5,.8)
		prop("books",-5.6,2.2,table,0,.8,false)
		prop("book_case_with_back",-7.0,-.35,0,PI*.5,.8,true,.8)
	elif level==1: prop("book_case_with_back",-7.0,1.7,0,PI*.5,.85,true,.6)
	# Television, from a small set to a wide screen.
	var screen=[.8,1.4,2.3][level]
	panel(Vector3(1.4 if level<2 else 0.0,.32,-4.05),Vector3(screen+.4,.6,.5),wood)
	panel(Vector3(1.4 if level<2 else 0.0,.68+screen*.29,-4.05),Vector3(screen,screen*.58,.09),Color("15191d"))
	panel(Vector3(1.4 if level<2 else 0.0,.68+screen*.29,-4.0),Vector3(screen-.1,screen*.58-.1,.02),Color("3f6f8a"))
	solid(Vector3(1.4 if level<2 else 0.0,.5,-4.05),Vector3(screen+.4,1,.5))
	# One framed paper for every finished project, up to ten.
	for i in mini(10,record[0] if record else 0):
		var at=Vector3(-3.05+(i%5)*.45,1.95-floori(i/5.0)*.5,-4.3)
		panel(at,Vector3(.4,.4,.05),Color("c99a3a"))
		panel(at+Vector3(0,0,.03),Vector3(.31,.31,.03),Color("fbf6e6"))
		panel(at+Vector3(0,-.06,.05),Vector3(.2,.05,.02),accent)

func attendance(_schedule): pass

func approach(point:Vector3,dt:float) -> String:
	var hint=super(point,dt)
	if target<0:
		var local=point-ORIGIN
		for i in display.size():
			if local.distance_to(display[i][1])<1.5:
				target=i+3
				if location==HOUSE: return "E   •   Tidur atau istirahat"
				return "E   •   Lihat "+get_parent().Career.VEHICLES[display[i][0]].name
	if target<0: return "Dekati %smeja atau pintu keluar   •   E"%({DEALER:"mobil, ",HOUSE:"tempat tidur, "}.get(location,""))
	return hint
