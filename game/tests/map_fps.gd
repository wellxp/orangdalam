extends SceneTree

const ZOOM = [7.0,12.5,19.0]
var before_draw:int
var process_start:int
var trace=PackedInt64Array()
var results=[]
var frames:Array[int]=[]
var focused=true
var focus_samples=PackedByteArray()

func _initialize():
	run.call_deferred()

func mark_process():
	process_start=Time.get_ticks_usec()

func mark_draw():
	before_draw=Time.get_ticks_usec()

func run():
	var args=OS.get_cmdline_user_args()
	# macOS can suspend presentation when another window covers the test.
	# Only opt in during an attended benchmark, never in the main scene.
	if "--visible" in args:
		root.always_on_top=true
	var expanded="--city" in args
	var edges="--edges" in args
	var profile="--profile" in args
	var samples=240 if edges else 16
	var views=[19.0] if edges else ZOOM
	var scene=load("res://Main.tscn").instantiate()
	scene.test_mode=true
	root.add_child(scene)
	var coords=[]
	if expanded:
		for stop in scene.SPOTS: coords.append(stop+Vector3.UP*.12)
		for z in [-70,-54,-42,-28,-14,2,16,30,42,52]:
			for x in [-80,-63,-50,-35,-21,0,21,34,49,62,79]:
				coords.append(Vector3(x,.12,z))
	elif edges:
		for i in 4:
			coords.append(Vector3(14,.12,15.5))
			coords.append(Vector3(-15.5,.12,16.5))
	else:
		for z in [-2.3,-.4,.55,2.0,3.45,4.25,5.5,7.5,9.5,11.5,13.5,14.5,15.5,16.5]:
			for x in [-15.5,-14,-12,-11,-10,-8,-6,-4,-2.82,-2,0,2,2.82,4,6,8,10,11,12,14,15.5]:
				coords.append(Vector3(x,.12,z))
	if profile:
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	process_frame.connect(mark_process)
	RenderingServer.frame_pre_draw.connect(mark_draw)
	for i in 45: await RenderingServer.frame_post_draw
	# As in the original sweep, use the actual capsule against permanent scenery.
	# Keep all dynamic actors, inputs, HUD, shadows and collisions active when rendering.
	var last_z=-99.0
	for p in coords:
		if not edges and p.z!=last_z:
			last_z=p.z
			print("Row z=",p.z," ticks_ms=",Time.get_ticks_msec()," focused=",root.has_focus())
		scene.player.collision_mask=1
		var blocked=scene.player.test_move(Transform3D(Basis.IDENTITY,p),Vector3.ZERO,null,.001,true)
		scene.player.collision_mask=3
		if blocked: continue
		scene.player.position=p
		scene.update_camera(1.0)
		for size in views:
			scene.zoom=size
			scene.camera.size=size
			for i in 3: await RenderingServer.frame_post_draw
			var start=Time.get_ticks_usec()
			var previous=start
			var maximum=0
			for i in samples:
				await RenderingServer.frame_post_draw
				var now=Time.get_ticks_usec()
				var us=now-previous
				frames.append(us)
				var active=root.has_focus()
				focus_samples.append(int(active))
				focused=focused and active
				maximum=maxi(maximum,us)
				trace.append(process_start-previous)
				trace.append(before_draw-process_start)
				trace.append(now-before_draw)
				previous=now
			var elapsed=previous-start
			var cpu=RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()) if profile else -1
			var gpu=RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()) if profile else -1
			results.append([p.x,p.z,size,samples,elapsed,1000000.0*samples/elapsed,maximum,
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),cpu,gpu])
	# Keep file I/O, sorting, readbacks and printing outside timed frames.
	var file=FileAccess.open("user://sweep.csv",FileAccess.WRITE)
	file.store_line("x,z,zoom,frames,elapsed_us,fps,max_us,draw_calls,primitives,cpu_ms,gpu_ms")
	var worst=INF
	for row in results:
		worst=minf(worst,row[5])
		file.store_csv_line(PackedStringArray(row))
	file.close()
	file=FileAccess.open("user://frames.csv",FileAccess.WRITE)
	file.store_line("view,frame_us,between_draw_and_process_us,process_to_draw_us,draw_us,focused")
	for i in frames.size():
		file.store_line("%d,%d,%d,%d,%d,%d"%[floori(float(i)/samples),frames[i],trace[i*3],trace[i*3+1],trace[i*3+2],focus_samples[i]])
	file.close()
	frames.sort()
	print("Views ",results.size()," frames ",frames.size()," mean ",1000000.0*frames.size()/frames.reduce(func(a,b):return a+b,0)," worst view ",worst," p99 ms ",frames[int(frames.size()*.99)]*.001," max ms ",frames.back()*.001," focused ",focused)
	if expanded:
		quit(0 if results.size()>180 else 1)
		return
	quit(0 if results.size()==(8 if edges else 558) else 1)
