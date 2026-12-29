extends SceneTree

var game
var checks=0
var failures=0

func check(ok:bool,tag:String):
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",tag)

func click(prefix:String):
	for item in game.list.find_children("*","Button",true,false)+game.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(prefix):
			item.pressed.emit()
			return
	check(false,"button "+prefix)

func use():
	var e=InputEventKey.new()
	e.keycode=KEY_E
	e.pressed=true
	game._unhandled_input(e)

func _initialize(): run.call_deferred()

func run():
	game=load("res://Main.tscn").instantiate()
	game.test_mode=true
	root.add_child(game)
	game.d.hour=10
	await physics_frame
	var player=game.player
	for k in game.Office.STAFF:
		game.travel(k)
		game.close()
		use()
		click("Masuk  •")
		await physics_frame
		await physics_frame
		check(game.office!=null and not game.overlay.visible,"enter %s"%k)
		var room=game.office
		check(room.workers.size()==2 and room.target==-1,"staff %s"%k)
		check(game.d.pos.distance_to(game.SPOTS[k])<.25 and game.d.office==k,"safe save")
		var touch=KinematicCollision3D.new()
		var contact=player.test_move(player.transform,Vector3.ZERO,touch,.001,true)
		check(not contact or touch.get_normal().dot(Vector3.UP)>.99,"clear entry")
		var spawn=player.position
		Input.action_press("ui_up")
		for tick in 9: await physics_frame
		Input.action_release("ui_up")
		check(player.position.z<spawn.z-.22 and player.position.x>200,"walk indoors")
		var start=room.ORIGIN+Vector3(0,.06,2.3)
		for i in 2:
			var spot=room.ORIGIN+room.desks[i]+Vector3.UP*.06
			var corner=Vector3(spot.x,start.y,start.z)
			check(not player.test_move(Transform3D(Basis.IDENTITY,start),corner-start),"clear aisle")
			check(not player.test_move(Transform3D(Basis.IDENTITY,corner),spot-corner),"access counter")
			check(player.test_move(Transform3D(Basis.IDENTITY,spot),Vector3.FORWARD*1.5),"desk collision")
			player.position=spot
			use()
			check(game.overlay.visible and game.list.get_child(0).get_child(0).text.begins_with(room.STAFF[k][i][0]),"staff dialog")
			game.list.get_child(2).pressed.emit()
			check(game.overlay.visible and game.office==room,"service")
			game.close()
		game.open_map()
		check(game.atlas.current.distance_to(Vector2(game.SPOTS[k].x,game.SPOTS[k].z))<.1,"indoor map")
		game.close()
		player.position=room.ORIGIN+Vector3(0,.06,3.65)
		use()
		check(game.office==null and game.nearest()==k and not game.d.has("office"),"exit")
		await physics_frame
	game.travel(5)
	click("Masuk  •")
	check(game.game.save_game("user://office_test"),"save room")
	var copy=game.Career.new()
	check(copy.load_game("user://office_test") and copy.d.office==5,"load room")
	game.open_map()
	game.atlas.select(6)
	game.atlas.depart()
	check(not game.office and game.nearest()==6,"fast travel out")
	click("Masuk  •")
	game.d.business=true
	game.d.wins=1
	game.d.rep=10
	game.d.fund=2500000
	player.position=game.Office.ORIGIN+game.office.desks[0]+Vector3.UP*.08
	use()
	click("Tender pendidikan")
	click("Lihat tender")
	click(game.Catalog.JOBS[game.game.board(true,game.Catalog.SERVICES[6])[0]].title)
	click("Pemasok utama")
	click("Ajukan")
	check(game.d.project.get("kind","") in game.Catalog.SERVICES[6],"tender through staff")
	game.travel(5)
	click("Masuk  •")
	player.position=game.Office.ORIGIN+game.office.desks[0]+Vector3.UP*.08
	use()
	click("Layanan pengaduan")
	click("Laporkan")
	check(game.d.project.get("stage")=="review","report through staff")
	game.restart()
	check(game.office==null and game.nearest()==1,"restart outside")
	print(checks," office checks, ",failures," failures")
	quit(1 if failures else 0)
