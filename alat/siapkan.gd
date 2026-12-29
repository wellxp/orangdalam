extends SceneTree
# Collects the models of the released game into game/aset.pck, for this
# computer only. Run it as described in CONTRIBUTING.md.

var pack=PCKPacker.new()
var count=0

func _initialize():
	var out=OS.get_cmdline_user_args()
	if out.is_empty() or not FileAccess.file_exists("res://assets/district/Fleet.glb.import"):
		printerr("Pemakaian: godot --headless --main-pack <berkas game> --script alat/siapkan.gd -- <folder repo>/game/aset.pck")
		return quit(1)
	if pack.pck_start(out[0])!=OK:
		printerr("Tidak bisa menulis "+out[0])
		return quit(1)
	collect("res://assets")
	collect("res://.godot/imported")
	var error=pack.flush()
	print("Selesai: %d berkas di %s"%[count,out[0]] if error==OK else "Gagal menulis berkas.")
	quit(int(error!=OK))

func collect(folder:String):
	var dir=DirAccess.open(folder)
	dir.include_hidden=true
	for name in dir.get_directories(): collect(folder.path_join(name))
	for name in dir.get_files():
		var path=folder.path_join(name)
		if pack.add_file(path,path)==OK: count+=1
