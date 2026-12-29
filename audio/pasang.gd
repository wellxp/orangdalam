extends SceneTree
# Turns the generated WAV files into Godot resources that need no import step.
# godot --headless --path game --script "$PWD/audio/pasang.gd" -- <WAV folder>
const LOOPS=["kota","kantor","malam","siang","jangkrik","mesin_motor","mesin_mobil"]

func _initialize():
	var from=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute("res://assets/audio")
	for file in DirAccess.get_files_at(from):
		if not file.ends_with(".wav"): continue
		var key=file.get_basename()
		var wav=AudioStreamWAV.load_from_file(from.path_join(file))
		if key in LOOPS:
			wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
			wav.loop_begin=0
			wav.loop_end=wav.data.size()/2
		print(key," ",snappedf(wav.get_length(),.01)," ",error_string(ResourceSaver.save(wav,"res://assets/audio/%s.res"%key)))
	quit()
