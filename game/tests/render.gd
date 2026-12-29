extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	for p in [Vector3(0,.1,.55),Vector3(-8,.1,13.5),Vector3(-11,.1,.45),Vector3(8,.1,13.5),Vector3(11,.1,.45)]:
		scene.player.position=p
		scene.camera.position=p+scene.OFFSET
		for i in 15: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://od%d.png"%int(p.x))
	var start=Time.get_ticks_msec()
	for i in 240:
		await RenderingServer.frame_post_draw
	print("FPS ",240000.0/(Time.get_ticks_msec()-start))
	print("Draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	quit()
