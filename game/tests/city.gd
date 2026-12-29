extends SceneTree

var checks=0
var errors=0
var scene

func check(ok,message):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",message)

func click(text):
	for item in scene.list.find_children("*","Button",true,false)+scene.web.links():
		if item is Button and item.get_meta("full",item.text).begins_with(text):
			item.pressed.emit()
			return
	check(false,"missing "+text)

func _initialize():
	run.call_deferred()

func run():
	scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	for i in 3: await physics_frame
	var player=scene.player
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_G
	for i in scene.SPOTS.size():
		scene._unhandled_input(key)
		check(scene.atlas.visible,"atlas")
		var atlas=scene.atlas
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=true
		event.position=atlas.pins[i]-Vector2(0,14)
		atlas._gui_input(event)
		check(atlas.selected==i,"pin %d"%i)
		atlas.go.pressed.emit()
		check(scene.nearest()==i and scene.overlay.visible and not atlas.visible,"destination %d"%i)
		check(not player.test_move(player.transform,Vector3.ZERO,null,.001,true),"clear landing %d"%i)
		scene.close()
		if i<5:
			var building=scene.get_node_or_null("Town/"+scene.TITLES[i].to_upper()+" exterior")
			check(building is MeshInstance3D and building.is_visible_in_tree(),"plaza facade %d"%i)
			player.collision_mask=1
			check(not player.test_move(player.transform,Vector3.FORWARD*(.6 if i<3 else .9)),"access steps %d"%i)
			check(player.test_move(player.transform,Vector3.FORWARD*3),"plaza wall %d"%i)
			player.collision_mask=3
			continue
		var entrance=player.transform
		player.collision_mask=1
		check(player.test_move(entrance,Vector3.FORWARD*4),"building collider %d"%i)
		check(not player.test_move(entrance,Vector3.BACK*5),"crosswalk %d"%i)
		player.collision_mask=3
		var use=InputEventKey.new()
		use.pressed=true
		use.keycode=KEY_E
		scene._unhandled_input(use)
		check(scene.overlay.visible,"interaction %d"%i)
		scene.close()
	scene.d.business=true
	scene.d.wins=1
	scene.d.rep=12
	scene.d.fund=2500000
	for k in [6,7,8]:
		scene.travel(k)
		click("Lihat tender")
		var kind=scene.game.board(true,scene.Catalog.SERVICES[k])[0]
		click(scene.Catalog.JOBS[kind].title)
		click("Pemasok utama")
		click("Ubah")
		click("Pemasok utama")
		click("Ajukan")
		check(scene.d.project.get("kind","") in scene.Catalog.SERVICES[k],"department tender")
		scene.d.project.clear()
		scene.close()
	scene.travel(6)
	click("Lihat tender")
	click(scene.Catalog.JOBS[scene.game.board(true,scene.Catalog.SERVICES[6])[0]].title)
	click("Pemasok utama")
	click("Ajukan")
	scene.close()
	scene.travel(5)
	var hour=scene.d.hour
	click("Laporkan")
	check(scene.d.project.get("stage")=="review" and scene.d.hour==hour+1,"integrity report")
	print(checks," city checks, ",errors," failures")
	quit(1 if errors else 0)
