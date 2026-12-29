extends SceneTree
# Buildings to buy, lease, name and use; the wide view of the city; the bikes.

const Career=preload("res://src/career.gd")
const City=preload("res://src/city.gd")
const Lots=preload("res://src/lots.gd")
var scene
var count=0
var failures=0

func check(value:bool,what:String):
	count+=1
	if value: return
	failures+=1
	print("FAIL ",what)

func heading() -> String: return scene.overlay.find_children("*","Label",true,false)[0].text
func has_text(part:String) -> bool: return scene.overlay.find_children("*","Label",true,false).any(func(node): return part in node.text) or scene.overlay.find_children("*","Button",true,false).any(func(node): return part in node.text)
func click(start:String) -> bool:
	for b in scene.overlay.find_children("*","Button",true,false):
		if b.text.begins_with(start) and not b.is_queued_for_deletion():
			b.pressed.emit()
			return true
	check(false,"button "+start)
	return false

func _initialize(): run.call_deferred()

func career() -> Career:
	var g=Career.new()
	g.d.cash=0; g.d.fund=0
	g.move("Uji",g.PERSONAL,500000,"Awal")
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	g.d.business=true
	return g

func rules():
	var g=career()
	g.move("Uji",g.BUSINESS,100000000,"Modal")
	var plan={"id":"1,1","kind":"ruko","price":40000000,"address":"Jl. Uji","x":1.0,"z":2.0}
	var other={"id":"2,2","kind":"rumah","price":30000000,"address":"Jl. Uji","x":9.0,"z":2.0}
	var before=g.wealth()
	check(Lots.take(g,plan,true)=="" and g.d.fund==60000000,"buy")
	check(g.wealth()==before-2000000,"bought building counts for 95%")
	check(Lots.take(g,plan,false)!="","only once")
	check(Lots.put_to_use(g,"1,1","kos")!="","no boarding house in a shop")
	check(Lots.put_to_use(g,"1,1","sewa")=="" and g.d.fund==60000000,"let without setup")
	check(Lots.take(g,other,false)=="" and g.d.fund==59730000,"lease in advance")
	check(Lots.put_to_use(g,"2,2","sewa")!="","a leased house is not let again")
	check(Lots.put_to_use(g,"2,2","kos")=="" and g.d.fund==56730000,"setup costs money")
	check(Lots.take(g,{"id":"3,3","kind":"ruko","price":1000000,"address":"","x":0,"z":0},true)!="","limit of the first tier")
	check(g.bills(g.d.day+6)==0 and g.bills(g.d.day+7)==270000,"rent in the bills")
	Lots.christen(g,"1,1","   Kafe    Senja yang namanya panjang sekali  ")
	check(g.d.lots["1,1"].name=="Kafe Senja yang nama","name is trimmed "+g.d.lots["1,1"].name)
	Lots.christen(g,"1,1","  ")
	check(Lots.title(g.d.lots["1,1"])=="ruko","empty name")
	g.d.living=0
	for k in 14: g.sleep_day()
	check(g.d.lots["1,1"].last==520000,"steady rent %d"%g.d.lots["1,1"].last)
	check(g.d.lots["2,2"].last>=552000 and g.d.lots["2,2"].last<=828000,"boarding house %d"%g.d.lots["2,2"].last)
	check(g.d.lots["2,2"].due==22 and g.audit_book()=="","lease paid twice, book holds")
	# An old career without buildings, and a round trip through the save.
	var old=g.d.duplicate(true); old.erase("lots")
	check(career().upgrade(old).lots=={},"older save")
	g.d.fund=0
	for k in 7: g.sleep_day()
	check(not g.d.lots.has("2,2") or g.d.fund>=0,"never below zero")
	var h=career()
	h.move("Uji",h.BUSINESS,300000,"Modal")
	check(Lots.take(h,other,false)=="","small start")
	for k in 7: h.sleep_day()
	check(h.d.lots.is_empty(),"lease ends without money")
	check(Lots.take(h,other,true)!="","cannot afford")
	h.move("Uji",h.BUSINESS,50000000,"Modal")
	h.d.hour=9; h.d.energy=100
	check(Lots.take(h,other,false)=="" and Lots.buy_leased(h,"2,2")=="" and h.d.lots["2,2"].own,"lease becomes own")
	var fund=h.d.fund
	check(Lots.leave(h,"2,2")=="" and h.d.fund==fund+28500000 and h.d.lots.is_empty() and h.audit_book()=="","sell")
	# Buildings stay a slow, safe way: a shop of the same price earns far more.
	for use in Lots.USES: check(Lots.USES[use].rent<Career.Retail.YIELD*.5,"slower than a shop "+use)

func run():
	rules()
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	for i in 3: await physics_frame
	scene.close()
	var d=scene.d
	var plots=scene.plots
	check(plots.size()>=100,"buildings on offer %d"%plots.size())
	check(plots.filter(func(lot): return lot.zone=="Arunika Selatan").size()>=40,"the south")
	var ids={}
	for lot in plots:
		ids[lot.id]=true
		check(lot.price>=5000000 and lot.price<=250000000 and lot.address!="","price and street %s"%lot.id)
		check(not scene.player.test_move(Transform3D(Basis.IDENTITY,Vector3(lot.at.x,.15,lot.at.z)),Vector3.ZERO,null,.001,true),"door free %s"%lot.at)
		for id in scene.doors: check(scene.doors[id].distance_to(lot.at)>3,"home of %s is not for sale"%id)
	check(ids.size()==plots.size(),"every building has its own number")
	# In the street.
	var shop=plots.filter(func(lot): return lot.kind=="ruko")[4]
	scene.player.position=Vector3(shop.at.x,.15,shop.at.z)
	check(scene.nearest()<0 and scene.lot_near().id==shop.id,"at the door")
	scene.refresh_exterior_hud(); check("dijual" in scene.hint_text.text,"hint")
	scene.lot_page(shop); check(has_text("Daftarkan usahamu"),"needs a business")
	d.business=true; d.fund=shop.price+20000000; d.hour=9
	scene.lot_page(shop); click("Beli"); check(heading()=="Beri nama","asks for a name")
	var field=scene.overlay.find_children("*","LineEdit",true,false)[0]
	field.text="Kafe Senja"; click("Simpan"); check(heading()=="Kafe Senja","page of the building")
	check(shop.board.text=="KAFE SENJA","name on the sign")
	click("Kafe"); check(d.lots[shop.id].use=="kafe","in use")
	scene.refresh_exterior_hud(); check("Kafe Senja" in scene.hint_text.text,"hint with the name")
	scene.estates(); check(has_text("Kafe Senja") and has_text("1 dari 2"),"list")
	scene.listings("rumah",0); check(heading()=="Rumah di pasaran","houses on offer")
	scene.business(); click("Properti"); check(heading()=="Properti","from the business page")
	scene.open_map(); check(scene.atlas.visible,"map with a building"); scene.close()
	scene.own_lot(shop.id); click("Jual"); click("Ya, lepaskan"); check(d.lots.is_empty() and shop.board.text==shop.sign,"old sign returns")
	scene.close()
	# The wide view.
	scene.zoom=12.5; scene.update_camera(1.0)
	check(is_equal_approx(scene.camera.size,12.5),"street view")
	scene.toggle_city(); scene.update_camera(1.0); check(scene.camera.size>90,"city view")
	check(scene.camera.position.y>60,"above the roofs")
	scene.toggle_city(); check(is_equal_approx(scene.zoom,12.5),"back to the street")
	for k in 60: scene.zoom_by(1.1)
	check(scene.zoom==scene.FAR,"widest")
	for k in 60: scene.zoom_by(1/1.1)
	check(scene.zoom==scene.NEAR,"closest")
	for corner in [City.LIMIT.position,City.LIMIT.end]:
		scene.zoom=scene.FAR; scene.player.position=Vector3(corner.x,.15,corner.y); scene.update_camera(1.0)
		var focus=scene.camera.position+scene.camera.basis.z*(-scene.camera.position.y/scene.camera.basis.z.y)
		check(City.LIMIT.grow(1).has_point(Vector2(focus.x,focus.z)),"view stays over the city")
	# Bikes: wheels where the physics expects them, and riders on the traffic.
	var bike=preload("res://src/drive.gd").bike(true)
	check(bike.get_child_count()==3 and bike.get_child(1).position.z<0 and bike.get_child(2).position.z>0,"wheels of the bike")
	bike.free()
	for car in scene.street.cars: if car.key in ["Ojek","Motor","MotorBiru","MotorKurir"]: check(car.body.find_children("*","Skeleton3D",true,false).size()==1,"rider on "+car.key)
	print("Lots: ",count," checks, ",failures," failures, ",plots.size()," buildings")
	quit(int(failures>0))
