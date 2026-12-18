extends Control

signal tool_chosen(index: int)
signal action_down
signal action_up
signal purchase(key: String)
signal repair
signal motion_changed(reduced: bool)

const HEAD = preload("res://assets/BarlowCondensed-Bold.ttf")
const BODY = preload("res://assets/Barlow-SemiBold.ttf")
const BLACK := Color("101619")
const PAPER := Color("f4f3ea")
const MUTED := Color("becacb")
const YELLOW := Color("ffce26")
var mission: Label
var stats: Label
var caption: Label
var action: Button
var meter: ColorRect
var board: Button
var catalog: ColorRect
var second: Label
var left := false
var store: Button
var overlay: ColorRect
var menu_stats: Label
var notice: Label
var repair_button: Button
var close: Button
var tool_buttons: Array[Button] = []
var rows := {}
var progress
var target := Vector2.ZERO
var radius := 23
var ring := 23.0
var guide := true
var broken := false

func style(fill: Color, edge := Color.TRANSPARENT, width := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(width)
	return s

func put(parent: Control, c: Control, rect: Rect2) -> void:
	parent.add_child(c)
	c.position = rect.position
	c.size = rect.size

func slab(parent: Control, rect: Rect2, tint: Color) -> ColorRect:
	var c := ColorRect.new()
	c.color = tint
	c.mouse_filter = MOUSE_FILTER_IGNORE
	put(parent,c,rect)
	return c

func label(parent: Control, value: String, rect: Rect2, px: int, tint := PAPER, title := false) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_override("font",HEAD if title else BODY)
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",tint)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	put(parent,l,rect)
	return l

func button(parent: Control, value: String, rect: Rect2, primary := false) -> Button:
	var b := Button.new()
	b.add_theme_color_override("font_focus_color",BLACK if primary else PAPER)
	b.add_theme_color_override("font_hover_pressed_color",BLACK if primary else PAPER)
	b.text = value
	b.add_theme_font_override("font",HEAD)
	b.add_theme_font_size_override("font_size",30 if primary else 23)
	for state in ["normal","pressed","hover","hover_pressed"]:
		var bg := YELLOW if primary else BLACK
		if state.begins_with("hover"):
			bg = bg.lightened(0.08)
		b.add_theme_stylebox_override(state,style(bg))
		b.add_theme_color_override("font_"+state+"_color",BLACK if primary else PAPER)
	b.add_theme_stylebox_override("disabled",style(Color("222b2e")))
	put(parent,b,rect)
	return b

func _ready() -> void:
	theme = Theme.new()
	theme.default_font = BODY
	theme.set_stylebox("focus","Button",style(Color.TRANSPARENT,Color("899b9d"),2))
	var plate := slab(self,Rect2(38,34,325,148),BLACK)
	slab(plate,Rect2(0,0,5,148),PAPER)
	label(plate,"BREAKDOWN SIMULATOR",Rect2(22,10,218,27),20,MUTED,true)
	label(plate,"01 / 08",Rect2(250,10,70,27),18,MUTED,true)
	label(plate,"JAM WEKER",Rect2(20,33,275,62),49,PAPER,true)
	slab(plate,Rect2(21,99,282,1),Color("526063"))
	mission = label(plate,"",Rect2(21,103,285,38),21)
	slab(self,Rect2(38,182,325,40),Color("263237"))
	stats = label(self,"",Rect2(57,182,300,40),18)
	stats.add_theme_constant_override("outline_size",0)
	stats.add_theme_color_override("font_outline_color",BLACK)
	store = button(self,"UPGRADE   /   TOKO",Rect2(1030,34,212,62))
	store.pressed.connect(open_menu)
	board = button(self,"PAPAN QUEST",Rect2(38,610,211,74))
	board.pressed.connect(open_catalog)
	caption = label(self,"",Rect2(0,0,230,48),21)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_stylebox_override("normal",style(BLACK))
	notice = label(self,"",Rect2(215,554,850,45),21)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation",3)
	put(self,tools,Rect2(362,610,556,74))
	for i in range(3):
		var b := button(tools,"",Rect2())
		b.custom_minimum_size = Vector2(182,74)
		b.pressed.connect(tool_chosen.emit.bind(i))
		tool_buttons.append(b)
	action = button(self,"TAHAN LEPAS",Rect2(965,610,277,74),true)
	action.button_down.connect(action_down.emit)
	action.button_up.connect(action_up.emit)
	meter = slab(self,Rect2(965,678,0,6),PAPER)
	action.grab_focus()

func setup(data) -> void:
	progress = data
	for i in range(3):
		tool_buttons[i].text = data.TOOLS[i].to_upper()
	overlay = slab(self,Rect2(0,0,1280,720),Color("0b1015fa"))
	overlay.mouse_filter = MOUSE_FILTER_STOP
	overlay.hide()
	label(overlay,"UPGRADE BENGKEL",Rect2(50,18,330,58),43,PAPER,true)
	menu_stats = label(overlay,"",Rect2(410,23,565,50),22)
	close = button(overlay,"KEMBALI",Rect2(1054,20,177,56))
	close.pressed.connect(close_menu)
	var list := VBoxContainer.new()
	put(overlay,list,Rect2(50,91,1180,468))
	for key in data.UPGRADES:
		var d: Array = data.UPGRADES[key]
		var row := HBoxContainer.new()
		list.add_child(row)
		row.custom_minimum_size.y = 51
		var name_label := label(row,d[0],Rect2(),22,PAPER,true)
		name_label.custom_minimum_size.x = 200
		var effect := label(row,d[4],Rect2(),18,MUTED)
		effect.custom_minimum_size.x = 551
		var req := "Lv. %d%s" % [d[2]," + Dasar" if d[3] else ""]
		var rule := label(row,req,Rect2(),18)
		rule.custom_minimum_size.x = 147
		var buy := button(row,"",Rect2())
		buy.custom_minimum_size.x = 265
		buy.pressed.connect(purchase.emit.bind(key))
		rows[key] = buy
	slab(overlay,Rect2(50,594,1180,1),Color("516064"))
	repair_button = button(overlay,"",Rect2(50,617,550,64))
	repair_button.pressed.connect(repair.emit)
	var reduce := CheckButton.new()
	reduce.text = "Kurangi gerak kamera"
	reduce.add_theme_font_size_override("font_size",20)
	put(overlay,reduce,Rect2(885,617,345,64))
	reduce.toggled.connect(motion_changed.emit)
	catalog = slab(self,Rect2(0,0,1280,720),Color("0b1015fc"))
	catalog.mouse_filter = MOUSE_FILTER_STOP
	label(catalog,"PAPAN QUEST",Rect2(50,20,480,65),44,PAPER,true)
	var back := button(catalog,"KEMBALI",Rect2(1054,24,177,56))
	back.name = "Back"
	back.pressed.connect(close_catalog)
	for i in range(data.ITEMS.size()):
		var y := 109+i*62
		slab(catalog,Rect2(50,y,1170,1),Color("415055"))
		label(catalog,"%02d    %s" % [i+1,data.ITEMS[i]],Rect2(55,y,285,60),25,PAPER,true)
		label(catalog,data.QUESTS[i],Rect2(340,y,585,60),21,MUTED)
		var status := label(catalog,"Terkunci",Rect2(931,y,290,60),20)
		if i == 0:
			status.text = "Bisa dimainkan"
		if i == 1:
			second = status
	label(catalog,"Selesaikan pesanan dengan minimal 2 bintang untuk membuka barang berikutnya. Hanya jam weker tersedia di versi ini.",Rect2(55,620,1170,70),19,MUTED)
	catalog.hide()

func open_catalog() -> void:
	if store.disabled or overlay.visible:
		return
	second.text = "Terbuka, model belum ada" if progress.stars >= 2 else "Perlu 2 bintang"
	for b in tool_buttons + [store,action,board]:
		b.focus_mode = FOCUS_NONE
	catalog.show()
	catalog.get_node("Back").grab_focus()

func close_catalog() -> void:
	catalog.hide()
	for b in tool_buttons + [store,action,board]:
		b.focus_mode = FOCUS_ALL
	board.grab_focus()

func refresh() -> void:
	stats.text = "Lv. %d    %d XP    Rep. %d    /    %d Sekrup" % [progress.level,progress.xp,progress.reputation,progress.balance]
	menu_stats.text = stats.text
	for key in rows:
		var d: Array = progress.UPGRADES[key]
		var bought: bool = progress.owned.has(key)
		var locked: bool = progress.level < d[2] or (d[3] != "" and not progress.owned.has(d[3]))
		rows[key].disabled = bought or locked or progress.balance < d[1]
		rows[key].text = "TERPASANG" if bought else ("%s   %d SEKRUP" % ["TERKUNCI" if locked else "BELI",d[1]])
	repair_button.disabled = not broken
	repair_button.text = "BELI PENGGANTI   /   %d SEKRUP" % progress.price() if progress.balance >= progress.price() else "SORTIR ONDERDIL   /   DAPAT 16 SEKRUP"
	radius = 30 if progress.owned.has("lamp") else 23
	queue_redraw()

func open_menu() -> void:
	if store.disabled or catalog.visible:
		return
	for b in tool_buttons + [store,action,board]:
		b.focus_mode = FOCUS_NONE
	refresh()
	overlay.show()
	close.grab_focus()

func close_menu() -> void:
	overlay.hide()
	for b in tool_buttons + [store,action,board]:
		b.focus_mode = FOCUS_ALL
	action.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if catalog.visible and event.is_action_pressed("ui_cancel"):
		close_catalog()
		get_viewport().set_input_as_handled()
	elif overlay.visible and event.is_action_pressed("ui_cancel"):
		close_menu()
		get_viewport().set_input_as_handled()

func message(value: String) -> void:
	notice.text = value
	notice.add_theme_stylebox_override("normal",style(BLACK if value else Color.TRANSPARENT))

func select(index: int) -> void:
	for i in range(3):
		for state in ["normal","hover"]:
			var s := style(BLACK if index != i else Color("303e42"))
			s.border_color = PAPER
			s.border_width_bottom = 5 if index == i else 0
			tool_buttons[i].add_theme_stylebox_override(state,s)

func point(pos: Vector2, scale_factor := 1.0) -> void:
	ring = radius*scale_factor
	target = pos

	caption.position = Vector2(106,pos.y+50) if left else Vector2(924,clampf(pos.y-102,145,480))
	caption.visible = guide
	queue_redraw()

func _draw() -> void:
	if not guide:
		return

	var end := caption.position+Vector2(230 if left else 0,24)
	var corner := Vector2(target.x+(-1 if left else 1)*absf(target.y-end.y),end.y)
	var start := target + target.direction_to(corner)*ring
	for c in [BLACK,PAPER]:
		var w := 5.0 if c == BLACK else 2.3
		draw_arc(target,ring,0,TAU,64,c,w,true)
		draw_polyline(PackedVector2Array([start,corner,end]),c,w,true)
