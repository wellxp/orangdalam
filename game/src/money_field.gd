extends VBoxContainer
# A sum of money that can be typed, clicked or scrolled. "value" is always a
# whole number of rupiah between zero and the ceiling.

signal changed
const LIMIT=900000000000
var value=0
var base=0
var ceiling=LIMIT
var field=LineEdit.new()
var row=HBoxContainer.new()
var writing=false

# whole: what 100 percent means. most: the highest sum allowed.
func setup(start:int,whole:int,most:int):
	base=whole
	ceiling=maxi(0,most)
	add_theme_constant_override("separation",4)
	add_child(row)
	row.add_theme_constant_override("separation",6)
	field.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	field.alignment=HORIZONTAL_ALIGNMENT_CENTER
	field.select_all_on_focus=true
	field.text_changed.connect(typed)
	field.focus_exited.connect(show_value)
	field.gui_input.connect(keys)
	row.add_child(field)
	set_value(start)

static func pretty(amount:int) -> String: return preload("res://src/career.gd").money(amount)

func set_value(amount:int):
	value=clampi(amount,0,ceiling)
	show_value()
	changed.emit()

func show_value():
	writing=true
	field.text=pretty(value)
	writing=false

# One step of a percentage of the whole, on round thousands.
func nudge(percent:float):
	set_value(roundi((value+base*percent/100.0)/1000)*1000)

# Dots appear while typing; anything that is not a digit is ignored.
func typed(text:String):
	if writing: return
	var digits=""
	for letter in text: if letter>="0" and letter<="9": digits+=letter
	var after=0
	for letter in text.substr(field.caret_column): if letter>="0" and letter<="9": after+=1
	value=mini(int(digits.left(12)),ceiling)
	show_value()
	# Keep the caret in front of the same digits.
	var column=field.text.length()
	while after>0 and column>0:
		column-=1
		if field.text[column]>="0" and field.text[column]<="9": after-=1
	field.caret_column=column
	changed.emit()

func keys(event:InputEvent):
	var step=0
	if event is InputEventKey and event.pressed: step={KEY_UP:1,KEY_DOWN:-1}.get(event.keycode,0)
	elif event is InputEventMouseButton and event.pressed and field.has_focus(): step={MOUSE_BUTTON_WHEEL_UP:1,MOUSE_BUTTON_WHEEL_DOWN:-1}.get(event.button_index,0)
	if step==0: return
	nudge(step)
	field.accept_event()
