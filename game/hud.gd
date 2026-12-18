extends Control

signal tool_chosen(index: int)

signal purchase(key: String)
signal repair
signal motion_changed(reduced: bool)

const Glass = preload("res://game/glass.gd")
const ITEM_ICONS := ["alarm-clock","flame","radio","fan","bike","cog","car-front","rocket"]
# Icon, short display name and the effect at level 1.
const VISUALS := {
	"ph1":["ph1","Obeng PH1","Waktu putar turun 30%"],
	"ph0":["ph0","Obeng PH0","Waktu putar turun 35%"],
	"pliers":["pliers","Tang","Angkat muka jam 40% lebih cepat"],
	"bench":["bench","Meja kerja","Semua aksi 15% lebih cepat"],
	"lamp":["light","Lampu","Sorot lebih terang, penanda besar"],
	"rack":["shelf","Rak sortir","Bonus 10 Sekrup per pesanan"],
	"shop":["store","Toko","Harga pengganti turun 25%"],
	"base":["wrench","Dasar","Bonus 20 XP per pesanan"],
	"care":["shield-check","Presisi","Cegah satu kerusakan"],
	"trade":["coins","Niaga","Bonus 15 Sekrup per pesanan"]
}
var hud := Control.new()
var quest: Glass
var component: Glass
var hint: Label
var mode_button: Button
var minimal := false
var tool_panels := []
var backdrops: Array[Control] = []
var fraction := 0.0
var store: Button
var board: Button
var stats: Label
var overlay: Glass
var catalog: Glass
var menu_stats: Label
var notice: Label
var repair_button: Button
var close: Button
var tool_buttons: Array[Button] = []
var rows := {}
var previews := {}
var entries: Array[Glass] = []
var progress
var target := Vector2.ZERO
var radius := 23
var ring := 23.0
var left := false
var guide := true
var front_visible := true
var broken := false
var required := 0
var completed := 0
var selected := 0

func pane(parent: Control, rect: Rect2, dark := false, rounding := 19.0) -> Glass:
	var node := Glass.new(rect,dark,rounding)
	parent.add_child(node)
	return node

func control(parent: Control, value: String, rect: Rect2, dark := false) -> Button:
	var glass := pane(parent,rect,dark,14)
	return Glass.button(glass,value,Rect2(Vector2.ZERO,rect.size),20,false)

func _ready() -> void:
	theme = Theme.new()
	theme.default_font = Glass.BODY
	add_child(hud)
	hud.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hud.mouse_filter = MOUSE_FILTER_IGNORE
	quest = pane(hud,Rect2(32,30,279,153))
	board = quest.build("QUEST   01/08","Jam weker","","alarm-clock","Papan")
	board.pressed.connect(open_catalog)
	component = pane(hud,Rect2(32,300,279,153),true)
	component.build("","","","bolt","Pilih alat").pressed.connect(func(): tool_chosen.emit(required))
	var info := pane(hud,Rect2(32,194,279,42),false,12)
	stats = Glass.text_node(info,"",Rect2(0,0,279,42),16)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	store = control(hud,"Upgrade  /  Toko",Rect2(1061,30,187,52))
	store.pressed.connect(open_menu)
	notice = Glass.text_node(hud,"",Rect2(210,561,860,42),19)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_stylebox_override("normal",notice_style())
	notice.hide()
	for i in range(4):
		var b := control(hud,"",Rect2(335+155*i,627,145,60))
		b.pressed.connect(tool_chosen.emit.bind(i))
		tool_buttons.append(b)
		tool_panels.append(b.get_parent())
	mode_button = control(self,"Kamera",Rect2(479,30,220,45))
	var help := pane(hud,Rect2(968,627,280,60),true,14)
	hint = Glass.text_node(help,"",Rect2(5,0,270,60),16)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	set_anchors_and_offsets_preset(PRESET_TOP_LEFT)
	size = Vector2(1280,720)
	mouse_filter = MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(layout)
	layout()

func layout() -> void:
	var viewport := get_viewport_rect().size
	var safe := Rect2(Vector2.ZERO,viewport)
	if OS.get_name() in ["Android","iOS"]:
		var screen := DisplayServer.screen_get_size()
		var usable := DisplayServer.get_display_safe_area()
		if screen.x > 0 and screen.y > 0 and usable.has_area():
			var factor := viewport/Vector2(screen)
			safe = safe.intersection(Rect2(Vector2(usable.position)*factor,Vector2(usable.size)*factor))
	fit_safe_area(safe)

func fit_safe_area(safe: Rect2) -> void:
	var factor := minf(safe.size.x/1280.0,safe.size.y/720.0)
	scale = Vector2.ONE*factor
	position = safe.get_center()-size*factor*0.5
	for bg in backdrops:
		bg.position = -position/factor
		bg.size = get_viewport_rect().size/factor

func over_ui(pos: Vector2) -> bool:
	if mode_button.get_global_rect().has_point(pos) or not hud.visible:
		return true
	for panel in hud.get_children():
		if panel.visible and panel.get_global_rect().has_point(pos) and panel != hint.get_parent():
			return true
	return false

func notice_style() -> StyleBoxFlat:
	var s := Glass.border(0.48,0)
	s.bg_color = Color("343436f2")
	return s

func sheet(title: String) -> Glass:
	var node := Glass.new(Rect2(0,0,1280,720),false,0,true)
	add_child(node)
	var backdrop := Glass.new(get_viewport_rect(),false,0,true)
	node.add_child(backdrop)
	backdrops.append(backdrop)
	layout()
	Glass.text_node(node,title,Rect2(44,25,440,56),35,true)
	node.hide()
	return node

func setup(data) -> void:
	progress = data
	for i in range(4):
		tool_buttons[i].text = data.TOOLS[i]
	overlay = sheet("Upgrade bengkel")
	menu_stats = Glass.text_node(overlay,"",Rect2(710,29,361,48),20)
	menu_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	close = control(overlay,"Kembali",Rect2(1101,29,135,48))
	close.pressed.connect(close_menu)
	var i := 0
	for key in VISUALS:
		var item: Array = data.UPGRADES[key]
		var look: Array = VISUALS[key]
		var card := tile(overlay,i)
		var tag := "BUTUH LV. %d" % item[2]
		if item[3] != "":
			tag = "LV. %d + DASAR" % item[2]
		rows[key] = card.build(tag,look[1],look[2],look[0],"")
		rows[key].pressed.connect(purchase.emit.bind(key))
		card.title.add_theme_font_size_override("font_size",25)
		card.icon.size = Vector2(51,51)
		card.icon.position = Vector2(222,16)
		var before := TextureRect.new()
		before.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		before.texture = card.icon.texture
		before.size = Vector2(38,38)
		before.position = Vector2(162,23)
		before.modulate.a = 0.68
		card.add_child(before)
		var arrow := Glass.text_node(card,"→",Rect2(201,23,20,38),16)
		previews[key] = [before,arrow]
		card.set_icon(look[0]+"_plus")
		card.subtitle.add_theme_font_size_override("font_size",16)
		card.subtitle.position.y = 74
		card.set_progress(0,8)
		var levels := Glass.text_node(card,"",Rect2(20,107,148,25),16,true)
		levels.name = "Levels"
		i += 1
	var shop := tile(overlay,10)
	repair_button = shop.build("TOKO KOMPONEN","Pengganti","","package","Beli")
	repair_button.pressed.connect(repair.emit)
	var camera := tile(overlay,11)
	camera.build("PENGATURAN","Kamera","Atur jarak zoom komponen.","settings","Normal")
	camera.command.toggle_mode = true
	camera.command.toggled.connect(func(reduced: bool):
		camera.command.text = "Ringan" if reduced else "Normal"
		camera.set_progress(1 if reduced else 4,4)
		motion_changed.emit(reduced))
	camera.set_progress(4,4)
	catalog = sheet("Papan quest")
	var back := control(catalog,"Kembali",Rect2(1101,29,135,48))
	back.pressed.connect(close_catalog)
	for j in range(data.ITEMS.size()):
		var entry := tile(catalog,j,65)
		entry.build("QUEST   %02d/08" % (j+1),data.ITEMS[j],data.QUESTS[j],ITEM_ICONS[j],"Terkunci")
		entry.title.add_theme_font_size_override("font_size",25)
		entry.command.disabled = j != 0
		entry.set_progress(0)
		entries.append(entry)
	entries[0].command.pressed.connect(close_catalog)
	Glass.text_node(catalog,"Raih 2 bintang untuk membuka barang berikutnya. Saat ini hanya jam weker yang bisa dimainkan.",Rect2(44,581,1190,56),19)

func tile(parent: Control, i: int, offset := 0) -> Glass:
	return pane(parent,Rect2(44+(i%4)*302,103+offset+(i/4)*199,286,184))

func open_catalog() -> void:
	if store.disabled or overlay.visible:
		return
	entries[0].set_progress(completed)
	entries[0].command.text = "Kembali" if completed == 8 else "Lanjut"
	entries[1].command.text = "Terbuka" if progress.stars >= 2 else "2 bintang"
	entries[1].set_progress(mini(progress.stars,2),2)
	hud.hide()
	catalog.show()
	entries[0].command.grab_focus()
	queue_redraw()

func close_catalog() -> void:
	catalog.hide()
	hud.show()
	board.grab_focus()
	queue_redraw()

func refresh() -> void:
	stats.text = "Lv. %d   ·   %d XP   ·   Rep. %d   ·   %d Sekrup" % [progress.level,progress.xp,progress.reputation,progress.balance]
	menu_stats.text = stats.text
	for key in rows:
		var d: Array = progress.UPGRADES[key]
		var bought: bool = progress.owned.has(key)
		var locked: bool = progress.level < d[2] or (d[3] != "" and not progress.owned.has(d[3]))
		var b: Button = rows[key]
		b.disabled = bought or locked or progress.balance < d[1]
		b.text = "Terpasang" if bought else "%d Sekrup" % d[1]
		var card: Glass = b.get_parent()
		card.get_node("Levels").text = "Lv. 1   Maksimal" if bought else "Lv. 0    →    Lv. 1"
		card.set_progress(8 if bought else 4)
		for preview in previews[key]:
			preview.visible = not bought
	tool_buttons[3].disabled = not progress.owned.has("pliers")
	tool_buttons[3].text = "Tang · Lv. 1" if progress.owned.has("pliers") else "Tang (Lv. 0)"
	repair_button.disabled = not broken
	var enough: bool = progress.balance >= progress.price()
	var shop: Glass = repair_button.get_parent()
	shop.subtitle.text = "Harga %d Sekrup. " % progress.price() + ("Komponen rusak." if broken else "Semua bagian utuh.")
	repair_button.text = "Beli" if enough or not broken else "Sortir +16"
	shop.set_progress(0 if broken else 4,4)
	radius = 30 if progress.owned.has("lamp") else 23
	queue_redraw()

func open_menu() -> void:
	if store.disabled or catalog.visible:
		return
	refresh()
	hud.hide()
	overlay.show()
	close.grab_focus()
	queue_redraw()

func close_menu() -> void:
	if required == 2 and progress.owned.has("pliers"):
		component.subtitle.text = "Pelat  ·  Tangan atau tang"
	overlay.hide()
	hud.show()
	store.grab_focus()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if catalog.visible:
		close_catalog()
	elif overlay.visible:
		close_menu()
	else:
		return
	get_viewport().set_input_as_handled()

func message(value: String) -> void:
	notice.text = value
	notice.visible = not value.is_empty()

func select(index: int) -> void:
	selected = index
	for i in range(4):
		var b := tool_buttons[i]
		b.get_parent().set_dark(index == i)
		b.add_theme_font_override("font",Glass.HEAD if index == i else Glass.BODY)
	component.command.text = "Dipilih" if selected == required or (required == 2 and selected == 3) else "Pilih alat"
	component.command.disabled = selected == required or (required == 2 and selected == 3)

func describe(step: int, part: String, tool: int) -> void:
	required = tool
	completed = step
	quest.set_progress(mini(step+1,8))
	quest.subtitle.text = "Pesanan selesai" if step == 8 else ("Lepas " if step < 4 else "Pasang ")+part.to_lower()
	component.eyebrow.text = "KOMPONEN   %02d/08" % mini(step+1,8)
	component.title.text = part
	component.subtitle.text = "Baja  ·  "+progress.TOOLS[tool]
	if tool == 2:
		component.subtitle.text = "Pelat  ·  Tangan atau tang" if progress.owned.has("pliers") else "Pelat  ·  Tangan"
	component.set_icon("alarm-clock" if tool == 2 else "bolt")
	component.set_progress(mini(step+1,8))
	select(selected)

func point(pos: Vector2, scale_factor := 1.0) -> void:
	ring = radius*scale_factor/scale.x
	pos = get_global_transform().affine_inverse()*pos
	target = pos
	component.position = Vector2(32 if left else 969,clampf(pos.y-28,272,385))
	component.visible = guide and front_visible and not minimal
	queue_redraw()

func _draw() -> void:
	if minimal or not guide or not front_visible or not hud.visible:
		return
	var end := component.position+Vector2(component.size.x if left else 0,component.size.y/2)
	var corner := Vector2(target.x+(-1 if left else 1)*maxf(60,absf(target.y-end.y)),end.y)
	var start := target + target.direction_to(corner)*ring
	for c in [Color("111111aa"),Color.WHITE]:
		var w := 4.0 if c != Color.WHITE else 1.7
		draw_arc(target,ring,0,TAU,64,c,w,true)
		draw_polyline(PackedVector2Array([start,corner,end]),c,w,true)
	if fraction > 0:
		draw_arc(target,ring+7,-PI/2,-PI/2+TAU*fraction,80,Color.WHITE,5,true)

func set_mode(mode: int, title: String, busy: bool) -> void:
	mode_button.get_parent().move_to_front()
	mode_button.text = "Kamera   /   "+title
	minimal = mode == 2
	for panel in hud.get_children():
		if panel == notice:
			continue
		panel.visible = not minimal or (not busy and panel in tool_panels)
	component.visible = guide and front_visible and not minimal
	queue_redraw()
