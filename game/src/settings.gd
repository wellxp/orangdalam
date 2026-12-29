extends RefCounted
# Preferences of this device. They are kept apart from the career.

const FILE="user://settings.cfg"
var text=1.0
var volume=.75
var music=.75
var calm=false
var full=false
var keep=true

func load_file():
	var config=ConfigFile.new()
	if config.load(FILE)==OK:
		text=clampf(float(config.get_value("view","text",1.0)),1.0,1.5)
		volume=clampf(float(config.get_value("sound","volume",.75)),0,1)
		music=clampf(float(config.get_value("sound","music",.75)),0,1)
		full=bool(config.get_value("view","full",false))
		calm=bool(config.get_value("view","calm",false))
	apply()

func apply():
	# Only the real game touches the window.
	if keep and DisplayServer.get_name()!="headless":
		DisplayServer.window_set_min_size(Vector2i(960,540))
		var now=DisplayServer.window_get_mode()
		var filled=now in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
		if full!=filled: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
	AudioServer.set_bus_mute(0,volume<=0)
	if volume>0: AudioServer.set_bus_volume_db(0,linear_to_db(volume))
	var bus=AudioServer.get_bus_index("Musik")
	if bus<0: return
	AudioServer.set_bus_mute(bus,music<=0)
	if music>0: AudioServer.set_bus_volume_db(bus,linear_to_db(music))

func save_file():
	apply()
	if not keep: return
	var config=ConfigFile.new()
	config.set_value("view","text",text)
	config.set_value("view","calm",calm)
	config.set_value("view","full",full)
	config.set_value("sound","volume",volume)
	config.set_value("sound","music",music)
	config.save(FILE)
