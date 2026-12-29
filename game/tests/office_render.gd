extends SceneTree
func _initialize(): run.call_deferred()
func shot(key):
	for i in 6: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://office"+key+".png")
func run():
	var s=load("res://Main.tscn").instantiate()
	s.test_mode=true
	root.add_child(s)
	s.d.hour=10
	for k in s.Office.STAFF:
		s.travel(k)
		if k==5: await shot("entry")
		s.list.get_child(1).pressed.emit()
		await shot(str(k))
		if k==5:
			s.player.position=s.Office.ORIGIN+s.office.desks[0]+Vector3.UP*.08
			s.converse(0)
			await shot("talk")
			s.close()
		s.exit_office()
	quit()
