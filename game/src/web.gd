extends Control
# The tender sites, drawn as a web page. e-Proyek is public, BizMarket private.

const Portal=preload("res://src/portal.gd")
const Catalog=preload("res://src/catalog.gd")
const TEXT=Color("26323d")
const SOFT=Color("66737f")
const LINK=Color("2648b0")
const LINE=Color("d9dee4")
const TABS=["Semua","Dibuka hari ini","Paket saya","Selesai"]
const STATES={1:"open",2:"mine",3:"done"}
var main
var gov=true
var pool=[]
var tab=0
var field=""
var agency=""
var words=""
var order=""
var down=false
var body:VBoxContainer
var count:Label
var accent:Color

func _init():
	mouse_filter=Control.MOUSE_FILTER_STOP
	hide()

func box(color:Color,pad=10,radius=4,line=Color.TRANSPARENT) -> StyleBoxFlat:
	var st=StyleBoxFlat.new()
	st.bg_color=color
	st.set_corner_radius_all(radius)
	st.content_margin_left=pad
	st.content_margin_right=pad
	st.content_margin_top=pad*.5
	st.content_margin_bottom=pad*.5
	if line.a>0:
		st.border_color=line
		st.set_border_width_all(1)
	return st

func text(parent,value:String,size=15,color=TEXT) -> Label: return main.label(parent,value,size,color)

func press(parent,value:String,fn:Callable,color=LINK,fill=Color.TRANSPARENT,size=15) -> Button:
	var b=Button.new()
	b.text=value
	b.focus_mode=Control.FOCUS_NONE
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	var pad=0 if fill.a==0 else 12
	b.add_theme_stylebox_override("normal",box(fill,pad))
	b.add_theme_stylebox_override("hover",box(fill.darkened(.08) if fill.a>0 else Color("e9eefb"),pad))
	b.add_theme_stylebox_override("pressed",box(fill.darkened(.16) if fill.a>0 else Color("d6e0f8"),pad))
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: b.add_theme_color_override(key,color)
	b.add_theme_font_size_override("font_size",roundi(size*main.settings.text))
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.pressed.connect(func(): main.sound.play("klik"); fn.call())
	parent.add_child(b)
	return b

func tag(parent,value:String,color:Color):
	var l=text(parent,value,13,Color.WHITE)
	l.add_theme_stylebox_override("normal",box(color,7,4))
	l.size_flags_vertical=Control.SIZE_SHRINK_CENTER

func spring(parent):
	var gap=Control.new()
	gap.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	gap.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(gap)

func strip(parent,color:Color,pad=14) -> HBoxContainer:
	var panel=PanelContainer.new()
	panel.add_theme_stylebox_override("panel",box(color,pad,0))
	parent.add_child(panel)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",roundi(14*main.settings.text))
	panel.add_child(row)
	return row

func open(game_main,public_site:bool,kinds:Array=[]):
	main=game_main
	if public_site!=gov or kinds!=pool:
		tab=0; field=""; agency=""; words=""; order=""
	gov=public_site
	pool=kinds
	accent=Color("b0293f") if gov else Color("16785a")
	build()
	show()

func build():
	for child in get_children():
		remove_child(child)
		child.queue_free()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sheet=PanelContainer.new()
	add_child(sheet)
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,20)
	var paper=box(Color.WHITE,0,8)
	paper.shadow_size=8
	paper.shadow_color=Color(0,0,0,.35)
	sheet.add_theme_stylebox_override("panel",paper)
	var page=VBoxContainer.new()
	page.add_theme_constant_override("separation",0)
	sheet.add_child(page)
	# The browser itself.
	var bar=strip(page,Color("dfe3e8"),12)
	var url=text(bar,"https://"+("eproyek.arunika/cari-paket" if gov else "bizmarket.arunika/paket"),14,SOFT)
	url.add_theme_stylebox_override("normal",box(Color.WHITE,12,12))
	url.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	press(bar,"Tutup  X",main.close,TEXT,Color("f7f8fa"),14)
	# Site header.
	var top=strip(page,Color.WHITE)
	var logo=text(top,"eP" if gov else "BM",20,Color.WHITE)
	logo.add_theme_stylebox_override("normal",box(accent,10,10))
	var names=VBoxContainer.new()
	names.add_theme_constant_override("separation",-4)
	top.add_child(names)
	text(names,"e-PROYEK" if gov else "BizMarket",20)
	text(names,"Pengadaan Kota Arunika" if gov else "Bursa pekerjaan swasta",13,SOFT)
	spring(top)
	for site in [[true,"Tender pemerintah"],[false,"Tender swasta"]]:
		var active=site[0]==gov
		press(top,site[1],func(): main.market(site[0]),Color.WHITE if active else TEXT,accent if active else Color("eef0f3"))
	var notice=main.site_notice(gov)
	if notice!="":
		var warning=strip(page,Color("fff1cc"))
		var line=text(warning,notice,14,Color("6b4a00"))
		line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		line.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	# Tabs and filters.
	var tabs=strip(page,Color("f1f3f5"))
	for i in TABS.size():
		press(tabs,TABS[i],func(): tab=i; build(),TEXT if tab==i else LINK,Color.WHITE if tab==i else Color("f1f3f5"))
	spring(tabs)
	count=text(tabs,"",14,SOFT)
	var filters=strip(page,Color("f7faff"))
	text(filters,"Jenis",14)
	choice(filters,[""]+Catalog.FIELDS.keys(),["Semua"]+Catalog.FIELDS.values(),field,func(value): field=value; fill())
	var agencies=[""]+(Portal.AGENCIES.values() if gov else Array(Portal.CLIENTS))
	text(filters,"Instansi" if gov else "Klien",14)
	choice(filters,agencies,["Semua"]+agencies.slice(1),agency,func(value): agency=value; fill())
	spring(filters)
	text(filters,"Cari",14)
	var search=LineEdit.new()
	search.text=words
	search.placeholder_text="nama atau kode paket"
	search.custom_minimum_size.x=190*main.settings.text
	search.add_theme_font_size_override("font_size",roundi(14*main.settings.text))
	main.field_style(search)
	search.add_theme_color_override("font_placeholder_color",Color("8a949e"))
	search.text_changed.connect(func(value): words=value; fill())
	filters.add_child(search)
	# Table.
	var head=strip(page,Color("e9edf2"))
	for column in columns():
		var arrow=("  ▼" if down else "  ▲") if order==column[0] else ""
		var title=press(head,column[1]+arrow,sort_by.bind(column[0]),TEXT)
		size_cell(title,column)
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(scroll)
	body=VBoxContainer.new()
	body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",0)
	scroll.add_child(body)
	fill()

# Larger text leaves room for fewer columns.
func columns() -> Array:
	var all=[["code","Kode",112],["name","Nama paket",0],["agency","Instansi" if gov else "Klien",190],["stage","Tahapan",150],["value","HPS",84]]
	return all if main.settings.text<=1.1 else [all[1],all[3],all[4]]

func size_cell(cell:Control,column:Array):
	if column[2]==0: cell.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	else: cell.custom_minimum_size.x=column[2]*main.settings.text

func choice(parent,keys:Array,labels:Array,current:String,fn:Callable):
	var pick=OptionButton.new()
	for item in labels: pick.add_item(item)
	pick.select(maxi(0,keys.find(current)))
	pick.focus_mode=Control.FOCUS_NONE
	pick.fit_to_longest_item=false
	pick.custom_minimum_size.x=170*main.settings.text
	for state in ["normal","hover","pressed"]: pick.add_theme_stylebox_override(state,box(Color.WHITE,10,4,LINE))
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: pick.add_theme_color_override(key,TEXT)
	pick.add_theme_color_override("modulate_arrow",TEXT)
	pick.add_theme_font_size_override("font_size",roundi(14*main.settings.text))
	pick.get_popup().add_theme_font_size_override("font_size",roundi(14*main.settings.text))
	pick.item_selected.connect(func(index): fn.call(keys[index]))
	parent.add_child(pick)

func sort_by(key:String):
	down=not down if order==key else key=="value"
	order=key
	build()

func shown() -> Array:
	var rows=Portal.rows(main.game,gov,pool).filter(func(row):
		return (tab==0 or row.state==STATES[tab]) and (field=="" or row.field==field) and (agency=="" or row.agency==agency) and (words=="" or words.to_lower() in (row.name+" "+row.code).to_lower()))
	if order!="": rows.sort_custom(func(a,b): return b[order]<a[order] if down else a[order]<b[order])
	return rows

func fill():
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	var rows=shown()
	count.text="%d paket"%rows.size()
	if rows.is_empty():
		var none=strip(body,Color.WHITE,24)
		text(none,"Tidak ada paket yang cocok. Tender baru terbit setiap pagi.",15,SOFT)
	for row in rows:
		var line=strip(body,Color("fbfffb") if row.state=="mine" else Color.WHITE)
		for column in columns():
			var cell=VBoxContainer.new()
			cell.add_theme_constant_override("separation",1)
			line.add_child(cell)
			size_cell(cell,column)
			match column[0]:
				"name":
					var title=HBoxContainer.new()
					title.add_theme_constant_override("separation",8)
					cell.add_child(title)
					if row.state=="done": text(title,row.name,15,TEXT)
					else:
						var link=press(title,row.name,main.open_package.bind(row))
						link.set_meta("package",row)
						link.add_to_group("package")
					if row.lock!="": tag(title,"Terkunci",Color("8a5a14"))
					elif row.state=="open": tag(title,"Dibuka",Color("1c7d47"))
					elif row.state=="mine": tag(title,"Paketmu",accent)
					var about=text(cell,Catalog.FIELDS[row.field]+"  •  "+(row.lock if row.lock!="" else row.note),13,SOFT)
					about.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
				"value": text(cell,Portal.short(row.value))
				_: text(cell,str(row[column[0]]),14,TEXT if column[0]!="stage" else (LINK if row.state!="done" else SOFT)).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		var rule=ColorRect.new()
		rule.color=LINE
		rule.custom_minimum_size.y=1
		body.add_child(rule)

# Packages that can be opened, for keyboard helpers and tests.
func links() -> Array:
	return body.find_children("*","Button",true,false).filter(func(b): return b.is_in_group("package")) if visible and body else []
