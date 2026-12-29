extends RefCounted
# Preferences of this device. They are kept apart from the career.

const FILE="user://settings.cfg"
var text=1.0
var volume=.75
var music=.75
var calm=false
var full=true
var keep=true

func load_file():
	var config=ConfigFile.new()
	if config.load(FILE)==OK:
		text=clampf(float(config.get_value("view","text",1.0)),1.0,1.5)
		volume=clampf(float(config.get_value("sound","volume",.75)),0,1)
		music=clampf(float(config.get_value("sound","music",.75)),0,1)
		# Older files hold "full", which was off without anybody choosing it.
		full=bool(config.get_value("view","filled",true))
		calm=bool(config.get_value("view","calm",false))
	apply()

func apply():
	# Only the real game touches the window.
	if keep and DisplayServer.get_name()!="headless":
		DisplayServer.window_set_min_size(Vector2i(960,540))
		var now=DisplayServer.window_get_mode()
		var filled=now in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
		if full and not filled: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif filled and not full:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			var desk=DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
			var room=window_for(desk)
			DisplayServer.window_set_size(room.size)
			DisplayServer.window_set_position(room.position)
	AudioServer.set_bus_mute(0,volume<=0)
	if volume>0: AudioServer.set_bus_volume_db(0,linear_to_db(volume))
	var bus=AudioServer.get_bus_index("Musik")
	if bus<0: return
	AudioServer.set_bus_mute(bus,music<=0)
	if music>0: AudioServer.set_bus_volume_db(bus,linear_to_db(music))

# The city is drawn with at most this many pixels and then enlarged. Words and
# buttons keep every pixel of the screen.
const PIXELS=3200000.0
static func detail(size:Vector2i) -> float: return clampf(sqrt(PIXELS/maxf(1,float(size.x)*size.y)),.5,1.0)

func watch(window:Window):
	if not keep: return
	var fit=func(): window.scaling_3d_scale=detail(window.size)
	window.size_changed.connect(fit)
	fit.call()

# A window takes most of the screen, whatever its resolution.
static func window_for(desk:Rect2i) -> Rect2i:
	var size=Vector2i(Vector2(16,9)*minf(desk.size.x/16.0,desk.size.y/9.0)*.85)
	return Rect2i(desk.position+(desk.size-size)/2,size)

func save_file():
	apply()
	if not keep: return
	var config=ConfigFile.new()
	config.set_value("view","text",text)
	config.set_value("view","calm",calm)
	config.set_value("view","filled",full)
	config.set_value("sound","volume",volume)
	config.set_value("sound","music",music)
	config.save(FILE)
