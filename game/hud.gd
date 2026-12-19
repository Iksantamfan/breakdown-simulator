extends Control

signal tool_chosen(index: int)
signal purchase(key: String)
signal skill_purchased(skill_id: String)
signal repair
signal motion_changed(reduced: bool)
signal item_selected(index: int)
signal workshop_upgrade_requested
signal customer_accepted
signal customer_switched
signal daily_claimed
signal final_challenge_requested
signal service_action(action: String, arg: String)

const Glass = preload("res://game/glass.gd")
# Icon, short display name and the effect at level 1.
const VISUALS := {
	"ph1": ["ph1", "Obeng PH1", "Waktu putar turun 30%"],
	"ph0": ["ph0", "Obeng PH0", "Waktu putar turun 35%"],
	"pliers": ["pliers", "Tang", "Pelat & pelindung 40% lebih cepat"],
	"bench": ["bench", "Meja kerja", "Semua aksi 15% lebih cepat"],
	"lamp": ["light", "Lampu", "Sorot lebih terang, penanda besar"],
	"rack": ["shelf", "Rak sortir", "Bonus 10 Sekrup per pesanan"],
	"shop": ["store", "Toko", "Harga pengganti turun 25%"],
	"base": ["wrench", "Dasar", "Bonus 20 XP per pesanan"],
	"care": ["shield-check", "Presisi", "Cegah satu kerusakan"],
	"trade": ["coins", "Niaga", "Bonus 15 Sekrup per pesanan"]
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
var skill_button: Button
var board: Button
var stats: Label
var side_strip: Glass
var side_strip_label: Label
var daily_strip: Glass
var daily_strip_button: Button
var customer_card: Glass
var customer_button: Button
var customer_switch_button: Button
var service_card: Glass
var service_eyebrow: Label
var service_title: Label
var service_pay: Label
var service_complaint: Label
var service_status: Label
var service_patience_label: Label
var service_patience_bg: ColorRect
var service_patience_fill: ColorRect
var service_buttons: Control
var service_visible := false
var service_phase := ""
var scope_card: Glass
var scope_title: Label
var scope_hint: Label
var trace := preload("res://game/response_trace.gd").new()
var reduced_motion := false
var inspection: Glass
var detail := preload("res://game/inspection.gd").new()
var evidence: Label
var readout: Label
var sweep: Tween
var flash_rect: ColorRect
var overlay: Glass
var catalog: Glass
var skill_panel: Glass
var skill_lines: Control
var skill_stats: Label
var skill_close: Button
var skill_rows := {}
var skill_cards := {}
var skill_summary_card: Glass
var menu_stats: Label
var notice: Label
var repair_button: Button
var workshop_card: Glass
var workshop_button: Button
var workshop_previews: Array = []
var daily_card: Glass
var daily_claim_button: Button
var side_card: Glass
var final_card: Glass
var final_button: Button
var summary_card: Glass
var leaderboard_panel: Glass
var lb_stats: Label
var lb_close: Button
var lb_tabs: Array[Button] = []
var lb_mode := 0 # 0 = Top 10, 1..5 = Tier 1..5
var lb_tiles: Array[Glass] = []
var lb_total_card: Glass
var lb_ending_button: Button
var ending_panel: Glass
var ending_hero: Glass
var ending_cards: Array[Glass] = []
var ending_close: Button
var ending_lb_button: Button
var last_final_result := {}
var close: Button
var tier_tabs: Array[Button] = []
var active_tier := 0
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
var alt_required := -1
var completed := 0
var total_steps := 8
var selected := 0
var active_item_index := 0
var live_no_wrong_tool := true
var live_order_elapsed := 0.0
var live_target_time := 46.0
var live_found_rare := false

func pane(parent: Control, rect: Rect2, dark := false, rounding := 19.0) -> Glass:
	var node := Glass.new(rect, dark, rounding)
	parent.add_child(node)
	return node

func control(parent: Control, value: String, rect: Rect2, dark := false) -> Button:
	var glass := pane(parent, rect, dark, 14)
	return Glass.button(glass, value, Rect2(Vector2.ZERO, rect.size), 20, false)

func _ready() -> void:
	theme = Theme.new()
	theme.default_font = Glass.BODY
	add_child(hud)
	hud.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hud.mouse_filter = MOUSE_FILTER_IGNORE
	quest = pane(hud, Rect2(32, 30, 279, 153))
	board = quest.build("QUEST   01/50", "Jam weker", "", "alarm-clock", "Papan")
	board.pressed.connect(open_catalog)
	component = pane(hud, Rect2(32, 300, 279, 153), true)
	component.build("", "", "", "bolt", "Pilih alat").pressed.connect(func():
		var pick := required
		if alt_required >= 0 and alt_required == 3 and progress and progress.owned.has("pliers"):
			pick = alt_required
		tool_chosen.emit(pick))
	component.title.add_theme_font_size_override("font_size", 23)
	component.subtitle.add_theme_font_size_override("font_size", 15)
	var info := pane(hud, Rect2(32, 194, 279, 42), false, 12)
	stats = Glass.text_node(info, "", Rect2(0, 0, 279, 42), 14)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side_strip = pane(hud, Rect2(32, 240, 279, 28), false, 10)
	side_strip_label = Glass.text_node(side_strip, "", Rect2(6, 0, 267, 28), 12)
	side_strip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skill_button = control(hud, "Skill Tree", Rect2(886, 30, 165, 52))
	skill_button.pressed.connect(open_skills)
	store = control(hud, "Upgrade  /  Toko", Rect2(1061, 30, 187, 52))
	store.pressed.connect(open_menu)
	daily_strip = pane(hud, Rect2(969, 92, 279, 42), false, 12)
	daily_strip_button = Glass.button(daily_strip, "Harian", Rect2(Vector2.ZERO, Vector2(279, 42)), 15, false)
	daily_strip_button.pressed.connect(func():
		if progress and progress.is_daily_ready():
			daily_claimed.emit()
		else:
			open_catalog())
	customer_card = pane(hud, Rect2(32, 282, 279, 122), false, 16)
	customer_button = customer_card.build("PELANGGAN", "Menunggu", "", "user", "Terima")
	customer_card.title.add_theme_font_size_override("font_size", 21)
	customer_card.title.position.y = 30
	customer_card.title.size.y = 28
	customer_card.subtitle.add_theme_font_size_override("font_size", 14)
	customer_card.subtitle.position.y = 56
	customer_card.subtitle.size = Vector2(240, 24)
	customer_card.icon.size = Vector2(32, 32)
	customer_card.icon.position = Vector2(230, 16)
	customer_button.add_theme_font_size_override("font_size", 14)
	customer_button.position = Vector2(204, 82)
	customer_button.size = Vector2(64, 30)
	customer_button.pressed.connect(func(): customer_accepted.emit())
	customer_switch_button = Glass.button(customer_card, "Slot 2", Rect2(146, 82, 54, 30), 13, true)
	customer_switch_button.pressed.connect(func(): customer_switched.emit())
	customer_switch_button.hide()
	customer_card.hide()
	service_card = pane(hud, Rect2(943, 144, 305, 356), true, 16)
	service_eyebrow = Glass.text_node(service_card, "ORDER SERVIS", Rect2(18, 10, 269, 20), 13)
	service_eyebrow.add_theme_color_override("font_color", Glass.MINT)
	service_title = Glass.text_node(service_card, "", Rect2(18, 30, 269, 30), 22, true)
	service_pay = Glass.text_node(service_card, "", Rect2(18, 58, 269, 20), 16)
	service_pay.add_theme_color_override("font_color", Glass.BRASS)
	service_complaint = Glass.text_node(service_card, "", Rect2(18, 82, 269, 58), 16)
	service_complaint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	service_complaint.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	service_status = Glass.text_node(service_card, "", Rect2(18, 141, 269, 43), 15)
	service_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	service_status.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	service_status.add_theme_color_override("font_color", Glass.CREAM)
	service_patience_label = Glass.text_node(service_card, "", Rect2(18, 186, 269, 18), 14)
	service_patience_bg = ColorRect.new()
	service_patience_bg.color = Color(Glass.CREAM, 0.18)
	service_patience_bg.position = Vector2(18, 206)
	service_patience_bg.size = Vector2(269, 7)
	service_patience_bg.mouse_filter = MOUSE_FILTER_IGNORE
	service_card.add_child(service_patience_bg)
	service_patience_fill = ColorRect.new()
	service_patience_fill.color = Glass.MINT
	service_patience_fill.position = Vector2(18, 206)
	service_patience_fill.size = Vector2(269, 7)
	service_patience_fill.mouse_filter = MOUSE_FILTER_IGNORE
	service_card.add_child(service_patience_fill)
	service_buttons = Control.new()
	service_buttons.position = Vector2(18, 222)
	service_buttons.size = Vector2(269, 186)
	service_buttons.mouse_filter = MOUSE_FILTER_IGNORE
	service_card.add_child(service_buttons)
	service_card.hide()
	scope_card = pane(hud, Rect2(32, 282, 279, 170), true, 16)
	scope_title = Glass.text_node(scope_card, "", Rect2(18, 9, 243, 26), 17, true)
	scope_card.add_child(trace)
	trace.position = Vector2(18, 42)
	trace.size = Vector2(243, 82)
	trace.mouse_filter = MOUSE_FILTER_IGNORE
	scope_hint = Glass.text_node(scope_card, "", Rect2(18, 128, 243, 33), 14)
	scope_hint.add_theme_color_override("font_color", Glass.MINT)
	scope_card.hide()
	inspection = pane(hud, Rect2(32, 282, 279, 226), true, 16)
	var tag := Glass.text_node(inspection, "INSPEKSI KOMPONEN", Rect2(18, 8, 243, 20), 14, true)
	tag.add_theme_color_override("font_color", Glass.MINT)
	inspection.add_child(detail)
	evidence = Glass.text_node(inspection, "", Rect2(18, 170, 243, 46), 16)
	evidence.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspection.hide()
	readout = Glass.text_node(service_card, "", Rect2(156, 30, 130, 30), 16, true)
	readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	notice = Glass.text_node(hud, "", Rect2(180, 561, 920, 42), 18)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_stylebox_override("normal", notice_style())
	notice.hide()
	for i in range(4):
		var b := control(hud, "", Rect2(335 + 155 * i, 627, 145, 60))
		b.pressed.connect(tool_chosen.emit.bind(i))
		tool_buttons.append(b)
		tool_panels.append(b.get_parent())
	mode_button = control(self, "Kamera", Rect2(479, 30, 220, 45))
	var help := pane(hud, Rect2(968, 627, 280, 60), true, 14)
	hint = Glass.text_node(help, "", Rect2(5, 0, 270, 60), 16)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	flash_rect = ColorRect.new()
	flash_rect.color = Color(1, 1, 1, 0)
	flash_rect.position = Vector2.ZERO
	flash_rect.size = Vector2(1280, 720)
	flash_rect.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(flash_rect)
	set_anchors_and_offsets_preset(PRESET_TOP_LEFT)
	size = Vector2(1280, 720)
	mouse_filter = MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(layout)
	layout()

func trigger_shutter_flash() -> void:
	if not flash_rect:
		return
	flash_rect.color = Color(1, 1, 1, 0.55)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(flash_rect, "color:a", 0.0, 0.24)

func layout() -> void:
	var viewport := get_viewport_rect().size
	var safe := Rect2(Vector2.ZERO, viewport)
	if OS.get_name() in ["Android", "iOS"]:
		var screen := DisplayServer.screen_get_size()
		var usable := DisplayServer.get_display_safe_area()
		if screen.x > 0 and screen.y > 0 and usable.has_area():
			var factor := viewport / Vector2(screen)
			safe = safe.intersection(Rect2(Vector2(usable.position) * factor, Vector2(usable.size) * factor))
	fit_safe_area(safe)

func fit_safe_area(safe: Rect2) -> void:
	var factor := minf(safe.size.x / 1280.0, safe.size.y / 720.0)
	scale = Vector2.ONE * factor
	position = safe.get_center() - size * factor * 0.5
	for bg in backdrops:
		bg.position = -position / factor
		bg.size = get_viewport_rect().size / factor

func over_ui(pos: Vector2) -> bool:
	if mode_button.get_global_rect().has_point(pos) or not hud.visible:
		return true
	for panel in hud.get_children():
		if panel.visible and panel.get_global_rect().has_point(pos) and panel != hint.get_parent() and panel != notice and panel != side_strip:
			return true
	return false

func notice_style() -> StyleBoxFlat:
	var s := Glass.border(0.48, 0)
	s.bg_color = Color("17302cf2")
	s.border_color = Color(Glass.MINT, 0.45)
	return s

func sheet(title: String) -> Glass:
	var node := Glass.new(Rect2(0, 0, 1280, 720), false, 0, true)
	add_child(node)
	var backdrop := Glass.new(get_viewport_rect(), false, 0, true)
	node.add_child(backdrop)
	backdrops.append(backdrop)
	layout()
	Glass.text_node(node, title, Rect2(44, 22, 440, 52), 34, true)
	node.hide()
	return node

func setup(data) -> void:
	progress = data
	for i in range(4):
		tool_buttons[i].text = data.TOOLS[i]
	# --- Upgrade & Shop Sheet ---
	overlay = sheet("Upgrade bengkel")
	menu_stats = Glass.text_node(overlay, "", Rect2(440, 26, 488, 46), 18)
	menu_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var to_skills := control(overlay, "Skill Tree", Rect2(944, 26, 145, 46))
	to_skills.pressed.connect(func():
		close_menu()
		open_skills())
	close = control(overlay, "Kembali", Rect2(1101, 26, 135, 46))
	close.pressed.connect(close_menu)
	var i := 0
	for key in VISUALS:
		var item: Array = data.UPGRADES[key]
		var look: Array = VISUALS[key]
		var card := upgrade_tile(overlay, i)
		var tag := "BUTUH LV. %d" % item[2]
		if item[3] != "":
			tag = "LV. %d + DASAR" % item[2]
		rows[key] = card.build(tag, look[1], look[2], look[0], "")
		rows[key].pressed.connect(purchase.emit.bind(key))
		card.eyebrow.position.y = 10
		card.title.add_theme_font_size_override("font_size", 22)
		card.title.position.y = 28
		card.title.size.y = 30
		card.icon.size = Vector2(44, 44)
		card.icon.position = Vector2(226, 14)
		var before := TextureRect.new()
		before.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		before.texture = card.icon.texture
		before.size = Vector2(34, 34)
		before.position = Vector2(168, 19)
		before.modulate.a = 0.68
		card.add_child(before)
		var arrow := Glass.text_node(card, "→", Rect2(204, 19, 20, 34), 15)
		previews[key] = [before, arrow]
		card.set_icon(look[0] + "_plus")
		card.subtitle.add_theme_font_size_override("font_size", 14)
		card.subtitle.position.y = 58
		card.subtitle.size = Vector2(card.size.x - 36, 26)
		card.command.position = Vector2(card.size.x - 118, card.size.y - 42)
		card.command.size = Vector2(100, 32)
		card.set_progress(0, 8)
		var levels := Glass.text_node(card, "", Rect2(20, 88, 148, 20), 13, true)
		levels.name = "Levels"
		i += 1
	var shop := upgrade_tile(overlay, 10)
	repair_button = shop.build("TOKO KOMPONEN", "Pengganti", "", "package", "Beli")
	shop.eyebrow.position.y = 10
	shop.title.add_theme_font_size_override("font_size", 22)
	shop.title.position.y = 28
	shop.subtitle.add_theme_font_size_override("font_size", 14)
	shop.subtitle.position.y = 60
	shop.subtitle.size = Vector2(shop.size.x - 36, 46)
	shop.command.position = Vector2(shop.size.x - 118, shop.size.y - 42)
	shop.command.size = Vector2(100, 32)
	repair_button.pressed.connect(repair.emit)
	var cam_card := upgrade_tile(overlay, 11)
	cam_card.build("PENGATURAN", "Kamera", "Atur jarak zoom komponen.", "settings", "Normal")
	cam_card.eyebrow.position.y = 10
	cam_card.title.add_theme_font_size_override("font_size", 22)
	cam_card.title.position.y = 28
	cam_card.subtitle.add_theme_font_size_override("font_size", 14)
	cam_card.subtitle.position.y = 60
	cam_card.subtitle.size = Vector2(cam_card.size.x - 36, 46)
	cam_card.command.position = Vector2(cam_card.size.x - 118, cam_card.size.y - 42)
	cam_card.command.size = Vector2(100, 32)
	cam_card.command.toggle_mode = true
	cam_card.command.toggled.connect(func(reduced: bool):
		cam_card.command.text = "Ringan" if reduced else "Normal"
		cam_card.set_progress(1 if reduced else 4, 4)
		motion_changed.emit(reduced))
	cam_card.set_progress(4, 4)
	# Workshop Place Upgrade Banner Card
	workshop_card = pane(overlay, Rect2(44, 576, 1192, 120), false, 18)
	workshop_button = workshop_card.build(
		"UPGRADE TEMPAT   ·   LV. 1 GARASI KECIL ke LV. 2 BENGKEL RAPI",
		"Bengkel Rapi (Lv. 2)",
		"",
		"workshop_plus",
		"120 Sekrup"
	)
	workshop_card.eyebrow.position = Vector2(21, 10)
	workshop_card.eyebrow.size = Vector2(880, 18)
	workshop_card.title.add_theme_font_size_override("font_size", 23)
	workshop_card.title.position = Vector2(20, 27)
	workshop_card.title.size = Vector2(520, 28)
	workshop_card.subtitle.add_theme_font_size_override("font_size", 14)
	workshop_card.subtitle.position = Vector2(21, 56)
	workshop_card.subtitle.size = Vector2(910, 22)
	workshop_card.icon.size = Vector2(44, 44)
	workshop_card.icon.position = Vector2(1004, 14)
	var ws_before := TextureRect.new()
	ws_before.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ws_before.texture = load("res://assets/icons/workshop.svg")
	ws_before.size = Vector2(34, 34)
	ws_before.position = Vector2(944, 19)
	ws_before.modulate.a = 0.68
	workshop_card.add_child(ws_before)
	var ws_arrow := Glass.text_node(workshop_card, "→", Rect2(981, 19, 20, 34), 16)
	workshop_previews = [ws_before, ws_arrow]
	workshop_button.position = Vector2(1062, 70)
	workshop_button.size = Vector2(114, 36)
	workshop_button.pressed.connect(func(): workshop_upgrade_requested.emit())
	workshop_card.set_progress(1, 3)

	# --- Dedicated Glass Skill Tree Panel (8 skills in 3 branches + summary card) ---
	skill_panel = sheet("Skill tree mekanik")
	skill_stats = Glass.text_node(skill_panel, "", Rect2(430, 26, 498, 46), 18)
	skill_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var skill_to_up := control(skill_panel, "Upgrade", Rect2(944, 26, 145, 46))
	skill_to_up.pressed.connect(func():
		close_skills()
		open_menu())
	skill_close = control(skill_panel, "Kembali", Rect2(1101, 26, 135, 46))
	skill_close.pressed.connect(close_skills)
	skill_lines = Control.new()
	skill_lines.position = Vector2.ZERO
	skill_lines.size = Vector2(1280, 720)
	skill_lines.mouse_filter = MOUSE_FILTER_IGNORE
	skill_lines.draw.connect(_draw_skill_connectors)
	skill_panel.add_child(skill_lines)
	for sid in data.SKILL_ORDER:
		var sdata: Array = data.SKILLS[sid]
		var col: int = int(sdata[5])
		var row: int = int(sdata[6])
		var rect := _skill_tile_rect(col, row)
		var scard := pane(skill_panel, rect, false, 18.0)
		var btn := scard.build(str(sdata[3]), str(sdata[0]), str(sdata[7]), str(sdata[4]), "%d Poin Lv" % int(sdata[1]))
		scard.eyebrow.add_theme_font_size_override("font_size", 12)
		scard.eyebrow.position = Vector2(18, 12)
		scard.eyebrow.size = Vector2(rect.size.x - 70, 18)
		scard.title.add_theme_font_size_override("font_size", 23)
		scard.title.position = Vector2(18, 30)
		scard.title.size = Vector2(rect.size.x - 74, 30)
		scard.subtitle.add_theme_font_size_override("font_size", 14)
		scard.subtitle.position = Vector2(18, 64)
		scard.subtitle.size = Vector2(rect.size.x - 36, 46)
		scard.icon.size = Vector2(36, 36)
		scard.icon.position = Vector2(rect.size.x - 52, 16)
		btn.add_theme_font_size_override("font_size", 14)
		btn.position = Vector2(rect.size.x - 152, rect.size.y - 44)
		btn.size = Vector2(134, 32)
		btn.pressed.connect(skill_purchased.emit.bind(sid))
		scard.set_progress(0, 4)
		skill_rows[sid] = btn
		skill_cards[sid] = scard
	# Center-bottom slot (col 1, row 2): Active Skill Bonus Summary Card
	var sum_rect := _skill_tile_rect(1, 2)
	skill_summary_card = pane(skill_panel, sum_rect, true, 18.0)
	var sum_btn := skill_summary_card.build("RINGKASAN MEKANIK", "Poin Level", "", "skill-tree", "Papan")
	skill_summary_card.eyebrow.add_theme_font_size_override("font_size", 12)
	skill_summary_card.eyebrow.position = Vector2(18, 12)
	skill_summary_card.title.add_theme_font_size_override("font_size", 22)
	skill_summary_card.title.position = Vector2(18, 30)
	skill_summary_card.subtitle.add_theme_font_size_override("font_size", 14)
	skill_summary_card.subtitle.position = Vector2(18, 62)
	skill_summary_card.subtitle.size = Vector2(sum_rect.size.x - 36, 52)
	skill_summary_card.icon.size = Vector2(36, 36)
	skill_summary_card.icon.position = Vector2(sum_rect.size.x - 52, 16)
	sum_btn.add_theme_font_size_override("font_size", 14)
	sum_btn.position = Vector2(sum_rect.size.x - 114, sum_rect.size.y - 44)
	sum_btn.size = Vector2(96, 32)
	sum_btn.pressed.connect(func():
		close_skills()
		open_catalog())
	skill_summary_card.set_progress(0, data.SKILL_ORDER.size())
	Glass.text_node(skill_panel, "Setiap kenaikan level mekanik memberi +1 Poin Level. Buka cabang Kecepatan, Presisi, dan Koleksi untuk efek nyata di meja kerja.", Rect2(44, 656, 1192, 38), 15)

	# --- Quest Board (Papan quest: 50 items across 5 Tier Tabs, 5x2 grid per tab) ---
	catalog = sheet("Papan quest")
	var tab_specs := []
	for t_idx in range(data.TIER_TAB_LABELS.size()):
		tab_specs.append([data.TIER_TAB_LABELS[t_idx], Rect2(248 + t_idx * 168, 26, 160, 46)])
	tier_tabs.clear()
	for t_idx in range(tab_specs.size()):
		var tbtn := control(catalog, tab_specs[t_idx][0], tab_specs[t_idx][1], t_idx == 0)
		tbtn.add_theme_font_size_override("font_size", 14)
		tbtn.pressed.connect(set_catalog_tier.bind(t_idx))
		tier_tabs.append(tbtn)
	var back := control(catalog, "Kembali", Rect2(1101, 26, 135, 46))
	back.pressed.connect(close_catalog)
	entries.clear()
	for j in range(data.ITEMS.size()):
		var entry := catalog_tile(catalog, j % data.TIER_SIZE)
		var tag := "#%02d/50" % (j + 1)
		entry.build(tag, data.ITEMS[j], data.QUESTS[j], data.ITEM_ICONS[j], "Terkunci")
		entry.eyebrow.add_theme_font_size_override("font_size", 12)
		entry.eyebrow.position = Vector2(16, 12)
		entry.eyebrow.size = Vector2(entry.size.x - 62, 18)
		entry.title.add_theme_font_size_override("font_size", 19)
		entry.title.position = Vector2(16, 30)
		entry.title.size = Vector2(entry.size.x - 64, 28)
		entry.subtitle.add_theme_font_size_override("font_size", 13)
		entry.subtitle.position = Vector2(16, 60)
		entry.subtitle.size = Vector2(entry.size.x - 30, 62)
		entry.icon.size = Vector2(32, 32)
		entry.icon.position = Vector2(entry.size.x - 46, 14)
		entry.command.add_theme_font_size_override("font_size", 14)
		entry.command.position = Vector2(entry.size.x - 104, entry.size.y - 44)
		entry.command.size = Vector2(90, 30)
		entry.command.disabled = j != 0
		entry.command.pressed.connect(func():
			if progress.is_item_unlocked(j):
				item_selected.emit(j)
				close_catalog())
		entry.set_progress(0, 3)
		entry.visible = (j / data.TIER_SIZE) == active_tier
		entries.append(entry)
	# Bottom Row of Quest Board: Daily Quest | Side Quests | Final Challenge | Workshop & Leaderboard
	daily_card = pane(catalog, Rect2(44, 482, 316, 140), false, 18)
	daily_claim_button = daily_card.build("QUEST HARIAN", "Kerja Presisi", "", "calendar", "0/1")
	daily_card.eyebrow.add_theme_font_size_override("font_size", 12)
	daily_card.title.add_theme_font_size_override("font_size", 20)
	daily_card.title.position.y = 32
	daily_card.subtitle.add_theme_font_size_override("font_size", 13)
	daily_card.subtitle.position.y = 60
	daily_card.subtitle.size = Vector2(204, 48)
	daily_card.icon.size = Vector2(32, 32)
	daily_card.icon.position = Vector2(268, 16)
	daily_claim_button.add_theme_font_size_override("font_size", 13)
	daily_claim_button.position = Vector2(204, 88)
	daily_claim_button.size = Vector2(98, 34)
	daily_claim_button.pressed.connect(func(): daily_claimed.emit())

	side_card = pane(catalog, Rect2(372, 482, 320, 140), false, 18)
	var sq_btn := side_card.build("QUEST SAMPINGAN", "Bonus Barang Aktif", "", "sparkle", "Skill")
	side_card.eyebrow.add_theme_font_size_override("font_size", 12)
	side_card.title.add_theme_font_size_override("font_size", 19)
	side_card.title.position.y = 32
	side_card.subtitle.add_theme_font_size_override("font_size", 12)
	side_card.subtitle.position.y = 58
	side_card.subtitle.size = Vector2(214, 52)
	side_card.icon.size = Vector2(32, 32)
	side_card.icon.position = Vector2(272, 16)
	sq_btn.add_theme_font_size_override("font_size", 13)
	sq_btn.position = Vector2(226, 88)
	sq_btn.size = Vector2(80, 34)
	sq_btn.pressed.connect(func():
		close_catalog()
		open_skills())
	side_card.set_progress(0, 3)

	final_card = pane(catalog, Rect2(704, 482, 260, 140), false, 18)
	final_button = final_card.build("TANTANGAN FINAL", "Ujian Master", "", "trophy", "Terkunci")
	final_card.eyebrow.add_theme_font_size_override("font_size", 12)
	final_card.title.add_theme_font_size_override("font_size", 19)
	final_card.title.position.y = 32
	final_card.subtitle.add_theme_font_size_override("font_size", 12)
	final_card.subtitle.position.y = 58
	final_card.subtitle.size = Vector2(150, 52)
	final_card.icon.size = Vector2(32, 32)
	final_card.icon.position = Vector2(214, 16)
	final_button.add_theme_font_size_override("font_size", 13)
	final_button.position = Vector2(152, 88)
	final_button.size = Vector2(96, 34)
	final_button.pressed.connect(func():
		if progress.is_final_unlocked():
			close_catalog()
			final_challenge_requested.emit())
	final_card.set_progress(0, 3)

	summary_card = pane(catalog, Rect2(976, 482, 260, 140), false, 18)
	summary_card.build("MARKAS & SKOR", "Garasi Kecil", "", "workshop", "Peringkat")
	summary_card.eyebrow.add_theme_font_size_override("font_size", 12)
	summary_card.title.add_theme_font_size_override("font_size", 19)
	summary_card.title.position.y = 32
	summary_card.subtitle.add_theme_font_size_override("font_size", 12)
	summary_card.subtitle.position.y = 58
	summary_card.subtitle.size = Vector2(148, 52)
	summary_card.icon.size = Vector2(32, 32)
	summary_card.icon.position = Vector2(214, 16)
	summary_card.command.add_theme_font_size_override("font_size", 13)
	summary_card.command.position = Vector2(152, 88)
	summary_card.command.size = Vector2(96, 34)
	summary_card.command.pressed.connect(func():
		close_catalog()
		open_leaderboard())
	Glass.text_node(catalog, "Raih minimal 2★ & penuhi syarat level untuk membuka 50 barang berurutan. Tingkat 3 butuh Lv. 3, tingkat 4 butuh Lv. 4, tingkat 5 butuh Markas Lv. 5. Selesaikan #50 untuk Tantangan Final.", Rect2(44, 638, 1192, 40), 14)

	# --- Local Leaderboard Glass Sheet (Skor terbaik per barang & total, tersimpan permanen) ---
	leaderboard_panel = sheet("Leaderboard lokal")
	lb_stats = Glass.text_node(leaderboard_panel, "", Rect2(420, 26, 665, 46), 17)
	lb_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lb_close = control(leaderboard_panel, "Kembali", Rect2(1101, 26, 135, 46))
	lb_close.pressed.connect(close_leaderboard)
	var lb_tab_names := ["Top 10", "T1 · 1–10", "T2 · 11–20", "T3 · 21–30", "T4 · 31–40", "T5 · 41–50"]
	lb_tabs.clear()
	for ti in range(lb_tab_names.size()):
		var lbtn := control(leaderboard_panel, lb_tab_names[ti], Rect2(44 + ti * 199, 86, 190, 40), ti == 0)
		lbtn.add_theme_font_size_override("font_size", 14)
		lbtn.pressed.connect(set_leaderboard_mode.bind(ti))
		lb_tabs.append(lbtn)
	lb_tiles.clear()
	for ti in range(10):
		var col := ti % 5
		var row := ti / 5
		var tile := pane(leaderboard_panel, Rect2(44 + col * 241, 140 + row * 194, 227, 182), false, 16.0)
		tile.build("#%02d" % (ti + 1), "Belum ada skor", "", "trophy", "")
		tile.eyebrow.add_theme_font_size_override("font_size", 12)
		tile.eyebrow.position = Vector2(16, 12)
		tile.eyebrow.size = Vector2(150, 18)
		tile.title.add_theme_font_size_override("font_size", 18)
		tile.title.position = Vector2(16, 32)
		tile.title.size = Vector2(152, 28)
		tile.subtitle.add_theme_font_size_override("font_size", 13)
		tile.subtitle.position = Vector2(16, 66)
		tile.subtitle.size = Vector2(196, 76)
		tile.icon.size = Vector2(32, 32)
		tile.icon.position = Vector2(180, 14)
		tile.command.hide()
		tile.set_progress(0, 3)
		lb_tiles.append(tile)
	lb_total_card = pane(leaderboard_panel, Rect2(44, 540, 1192, 134), true, 18.0)
	lb_ending_button = lb_total_card.build("REKOR LOKAL PERMANEN", "Total Skor: 0", "", "trophy", "Layar Tamat")
	lb_total_card.eyebrow.position = Vector2(22, 12)
	lb_total_card.eyebrow.size = Vector2(920, 20)
	lb_total_card.title.add_theme_font_size_override("font_size", 26)
	lb_total_card.title.position = Vector2(22, 34)
	lb_total_card.title.size = Vector2(820, 34)
	lb_total_card.subtitle.add_theme_font_size_override("font_size", 15)
	lb_total_card.subtitle.position = Vector2(22, 72)
	lb_total_card.subtitle.size = Vector2(940, 44)
	lb_total_card.icon.size = Vector2(46, 46)
	lb_total_card.icon.position = Vector2(1010, 18)
	lb_ending_button.position = Vector2(1042, 78)
	lb_ending_button.size = Vector2(132, 38)
	lb_ending_button.pressed.connect(func():
		close_leaderboard()
		open_ending(last_final_result))
	lb_total_card.set_progress(0, 50)

	# --- Ending Screen Glass Sheet (Layar Tamat setelah Tantangan Final) ---
	ending_panel = sheet("TAMAT  ·  MASTER BREAKDOWN")
	ending_hero = pane(ending_panel, Rect2(44, 92, 1192, 146), true, 18.0)
	ending_hero.build("TANTANGAN FINAL TUNTAS", "Selamat! Markas Breakdown Selesai", "", "trophy", "")
	ending_hero.eyebrow.position = Vector2(24, 14)
	ending_hero.eyebrow.size = Vector2(900, 20)
	ending_hero.title.add_theme_font_size_override("font_size", 30)
	ending_hero.title.position = Vector2(24, 38)
	ending_hero.title.size = Vector2(980, 40)
	ending_hero.subtitle.add_theme_font_size_override("font_size", 16)
	ending_hero.subtitle.position = Vector2(24, 84)
	ending_hero.subtitle.size = Vector2(1020, 44)
	ending_hero.icon.size = Vector2(56, 56)
	ending_hero.icon.position = Vector2(1110, 44)
	ending_hero.command.hide()
	ending_hero.set_progress(50, 50)
	ending_cards.clear()
	var end_specs := [
		["RINGKASAN BINTANG", "sparkle"],
		["KOMPONEN LANGKA", "telescope"],
		["REPUTASI & MARKAS", "workshop"],
		["LEADERBOARD LOKAL", "trophy"]
	]
	for ei in range(4):
		var ec := ei % 2
		var er := ei / 2
		var ecard := pane(ending_panel, Rect2(44 + ec * 604, 256 + er * 176, 588, 160), false, 18.0)
		ecard.build(end_specs[ei][0], "", "", end_specs[ei][1], "")
		ecard.eyebrow.position = Vector2(22, 14)
		ecard.eyebrow.size = Vector2(480, 20)
		ecard.title.add_theme_font_size_override("font_size", 26)
		ecard.title.position = Vector2(22, 38)
		ecard.title.size = Vector2(490, 36)
		ecard.subtitle.add_theme_font_size_override("font_size", 15)
		ecard.subtitle.position = Vector2(22, 80)
		ecard.subtitle.size = Vector2(536, 56)
		ecard.icon.size = Vector2(42, 42)
		ecard.icon.position = Vector2(524, 18)
		ecard.command.hide()
		ending_cards.append(ecard)
	ending_lb_button = control(ending_panel, "Leaderboard Lokal", Rect2(44, 624, 240, 52), true)
	ending_lb_button.pressed.connect(func():
		close_ending()
		open_leaderboard())
	ending_close = control(ending_panel, "Lanjut Bermain", Rect2(996, 624, 240, 52), true)
	ending_close.pressed.connect(close_ending)

func _skill_tile_rect(col: int, row: int) -> Rect2:
	return Rect2(44 + col * 408, 96 + row * 190, 376, 166)

func _draw_skill_connectors() -> void:
	if not progress or not skill_panel or not skill_panel.visible:
		return
	for sid in progress.SKILL_ORDER:
		var sdata: Array = progress.SKILLS[sid]
		var prereq := str(sdata[2])
		if prereq.is_empty() or not progress.SKILLS.has(prereq):
			continue
		var pdata: Array = progress.SKILLS[prereq]
		var r_from := _skill_tile_rect(int(pdata[5]), int(pdata[6]))
		var r_to := _skill_tile_rect(int(sdata[5]), int(sdata[6]))
		var p1 := Vector2(r_from.position.x + r_from.size.x * 0.5, r_from.position.y + r_from.size.y)
		var p2 := Vector2(r_to.position.x + r_to.size.x * 0.5, r_to.position.y)
		var active: bool = progress.has_skill(prereq)
		var col := Color(1.0, 1.0, 1.0, 0.92 if active else 0.30)
		skill_lines.draw_line(p1, p2, col, 3.0 if active else 2.0, true)
		skill_lines.draw_circle(p1, 4.0, col)
		skill_lines.draw_circle(p2, 4.0, col)

func upgrade_tile(parent: Control, i: int) -> Glass:
	return pane(parent, Rect2(44 + (i % 4) * 302, 88 + (i / 4) * 162, 286, 150))

func catalog_tile(parent: Control, i: int) -> Glass:
	return pane(parent, Rect2(44 + (i % 5) * 241, 92 + (i / 5) * 190, 227, 178), false, 16.0)

func set_catalog_tier(tier_index: int) -> void:
	if not progress:
		return
	var max_tier: int = (int(progress.ITEMS.size()) - 1) / int(progress.TIER_SIZE)
	active_tier = clampi(tier_index, 0, max_tier)
	for t in range(tier_tabs.size()):
		var is_cur := t == active_tier
		tier_tabs[t].get_parent().set_dark(is_cur)
		tier_tabs[t].add_theme_font_override("font", Glass.HEAD if is_cur else Glass.BODY)
	for j in range(entries.size()):
		entries[j].visible = (j / int(progress.TIER_SIZE)) == active_tier

func update_side_quests(item_index: int, no_wrong: bool, elapsed_s: float, target_s: float, rare_ok: bool) -> void:
	live_no_wrong_tool = no_wrong
	live_order_elapsed = elapsed_s
	live_target_time = maxf(1.0, target_s)
	live_found_rare = rare_ok
	if not side_strip_label:
		return
	var tool_mark := "✓" if no_wrong else "✗"
	var time_ok := elapsed_s <= live_target_time
	var time_mark := "✓" if time_ok else "✗"
	var rare_mark := "✓" if rare_ok else "○"
	var cur_s := int(elapsed_s)
	var tgt_s := int(live_target_time)
	side_strip_label.text = "%s Alat  ·  %s %02d:%02d/%02d:%02d  ·  %s Langka" % [
		tool_mark,
		time_mark,
		cur_s / 60, cur_s % 60,
		tgt_s / 60, tgt_s % 60,
		rare_mark
	]
	if side_strip:
		side_strip.set_dark(no_wrong and time_ok and rare_ok)
	if catalog and catalog.visible:
		_refresh_side_card(item_index)

func _refresh_side_card(item_index: int) -> void:
	if not progress or not side_card:
		return
	var idx := clampi(item_index, 0, progress.ITEMS.size() - 1)
	var sq_done_count := 0
	var parts_txt: Array[String] = []
	for sq_id in progress.SIDE_QUEST_ORDER:
		var done: bool = progress.is_side_quest_done(idx, sq_id)
		if done:
			sq_done_count += 1
		var mark := "✓" if done else "○"
		var short_n: String = str(progress.SIDE_QUESTS[sq_id][1])
		var rew: int = int(progress.SIDE_QUESTS[sq_id][3])
		if sq_id == "under_time":
			var tgt := int(progress.target_time_for(idx))
			parts_txt.append("%s %s <%ds (+%d)" % [mark, short_n, tgt, rew])
		else:
			parts_txt.append("%s %s (+%d/+1★)" % [mark, short_n, rew])
	side_card.eyebrow.text = "QUEST SAMPINGAN  ·  BONUS +%d★ TOTAL" % progress.side_stars_total()
	side_card.title.text = "%s (%d/3)" % [progress.ITEMS[idx], sq_done_count]
	side_card.subtitle.text = "%s · %s\n%s" % [parts_txt[0], parts_txt[1], parts_txt[2]]
	side_card.set_dark(sq_done_count == 3)
	side_card.set_progress(sq_done_count, 3)

func refresh_skills() -> void:
	if not progress or not skill_panel:
		return
	var avail: int = progress.available_skill_points()
	var spent: int = progress.spent_skill_points()
	skill_stats.text = "Lv. %d   ·   Poin Tersedia: %d   ·   Terpakai: %d" % [progress.level, avail, spent]
	for sid in progress.SKILL_ORDER:
		var b: Button = skill_rows[sid]
		var card: Glass = skill_cards[sid]
		var owned_sk: bool = progress.has_skill(sid)
		var can_buy: bool = progress.can_buy_skill(sid)
		card.set_dark(owned_sk)
		b.disabled = owned_sk or not can_buy
		b.text = progress.skill_lock_label(sid)
		card.set_progress(4 if owned_sk else (2 if can_buy else 0), 4)
	if skill_summary_card:
		var active_count: int = progress.skills.size()
		var speed_pct := int(round((1.0 - progress.duration(0) / 1.1) * 100.0))
		skill_summary_card.eyebrow.text = "RINGKASAN SKILL   ·   %d/%d AKTIF" % [active_count, progress.SKILL_ORDER.size()]
		skill_summary_card.title.text = "%d Poin Tersedia" % avail
		skill_summary_card.subtitle.text = "Efisiensi PH1: +%d%%  ·  Batas salah: %.2f dtk\nHarga ganti: %d Sekrup  ·  Putar: %.2fx" % [
			maxi(0, speed_pct),
			progress.wrong_tool_limit(false),
			progress.price(),
			progress.manual_turn_multiplier()
		]
		skill_summary_card.set_progress(active_count, progress.SKILL_ORDER.size())
	if skill_lines:
		skill_lines.queue_redraw()

func refresh_catalog() -> void:
	if not progress:
		return
	set_catalog_tier(active_tier)
	for j in range(entries.size()):
		var entry: Glass = entries[j]
		var unlocked: bool = progress.is_item_unlocked(j)
		var best: int = progress.item_best_stars(j)
		var sq_stars: int = progress.item_side_stars(j)
		var item_id: String = progress.ITEM_IDS[j]
		var has_rare: bool = progress.rare_found.has(item_id)
		var tag := "#%02d/50" % (j + 1)
		if best > 0:
			tag += " · ★%d" % best
		if sq_stars > 0:
			tag += "+%d" % sq_stars
		if has_rare:
			tag += " · ✦"
		entry.eyebrow.text = tag
		entry.command.disabled = not unlocked
		if j == active_item_index:
			entry.command.text = "Lanjut" if completed < total_steps else "Ulangi"
			entry.set_dark(true)
			entry.set_progress(completed, total_steps)
		elif unlocked:
			entry.command.text = "Pilih"
			entry.set_dark(false)
			entry.set_progress(best, 3)
		else:
			entry.command.text = progress.lock_label(j)
			entry.set_dark(false)
			var rule: Array = progress.UNLOCK_RULES[j]
			var prev_stars: int = progress.item_best_stars(rule[0]) if rule[0] >= 0 else 0
			entry.set_progress(mini(prev_stars, rule[1]), maxi(rule[1], 1))
	# Daily Quest Card refresh
	var dq: Dictionary = progress.ensure_daily()
	var prog := int(dq.get("progress", 0))
	var tgt := maxi(1, int(dq.get("target", 1)))
	var claimed := bool(dq.get("claimed", false))
	var ready: bool = progress.is_daily_ready()
	daily_card.eyebrow.text = "HARIAN · +%d SEKRUP / +%d XP" % [
		int(dq.get("reward_sekrup", 40)),
		int(dq.get("reward_xp", 20))
	]
	daily_card.title.text = str(dq.get("title", "Quest Harian"))
	daily_card.subtitle.text = str(dq.get("desc", ""))
	daily_card.set_dark(ready)
	daily_card.set_progress(prog, tgt)
	daily_claim_button.disabled = not ready
	if claimed:
		daily_claim_button.text = "Diklaim"
	elif ready:
		daily_claim_button.text = "Klaim +%d" % int(dq.get("reward_sekrup", 40))
	else:
		daily_claim_button.text = "%d / %d" % [prog, tgt]
	# Side Quest Card refresh
	_refresh_side_card(active_item_index)
	# Final Challenge Card refresh
	if final_card and final_button:
		var fin_open: bool = progress.is_final_unlocked()
		var fin_done: bool = progress.final_completed
		final_card.set_dark(fin_open)
		final_button.disabled = not fin_open
		if fin_done:
			final_card.eyebrow.text = "TANTANGAN FINAL  ·  TUNTAS ✓"
			final_card.title.text = "Skor %d" % progress.final_best_score
			final_card.subtitle.text = "3 Ronde Master selesai.\nUlangi untuk rekor baru."
			final_button.text = "Ulangi"
			final_card.set_progress(3, 3)
		elif fin_open:
			final_card.eyebrow.text = "TANTANGAN FINAL  ·  TERBUKA!"
			final_card.title.text = "Ujian Master 3 Ronde"
			final_card.subtitle.text = "Jam ke Mesin ke Teleskop\ntanpa rusak (+2500 Skr)"
			final_button.text = "Mulai"
			final_card.set_progress(1, 3)
		else:
			final_card.eyebrow.text = "TANTANGAN FINAL  ·  TERKUNCI"
			final_card.title.text = "Ujian Master"
			final_card.subtitle.text = "Selesaikan #50 Teleskop\nmin. 2★ untuk membuka."
			final_button.text = "Terkunci"
			final_card.set_progress(0, 3)
	# Summary & Leaderboard Card refresh
	var ws_name: String = progress.WORKSHOP_NAMES[progress.workshop_level]
	summary_card.eyebrow.text = "LV. %d  ·  %d SLOT" % [
		progress.workshop_level,
		progress.max_customer_slots()
	]
	summary_card.title.text = ws_name
	summary_card.subtitle.text = "Skor: %d  ·  ★ %d\nLangka: %d/%d" % [
		progress.leaderboard_total_score(),
		progress.total_stars(),
		progress.rare_found.size(),
		progress.PLAYABLE_COUNT
	]
	summary_card.set_progress(progress.rare_found.size(), progress.PLAYABLE_COUNT)

func set_leaderboard_mode(mode_idx: int) -> void:
	lb_mode = clampi(mode_idx, 0, lb_tabs.size() - 1)
	for ti in range(lb_tabs.size()):
		var is_cur := ti == lb_mode
		lb_tabs[ti].get_parent().set_dark(is_cur)
		lb_tabs[ti].add_theme_font_override("font", Glass.HEAD if is_cur else Glass.BODY)
	refresh_leaderboard()

func _fmt_time(sec: float) -> String:
	var s := maxi(0, int(round(sec)))
	return "%02d:%02d" % [s / 60, s % 60]

func refresh_leaderboard() -> void:
	if not progress or not leaderboard_panel:
		return
	var total_score: int = progress.leaderboard_total_score()
	lb_stats.text = "Total Skor: %d   ·   Barang: %d/%d   ·   ★ %d   ·   Rep. %d" % [
		total_score,
		progress.completed_items_count(),
		progress.PLAYABLE_COUNT,
		progress.total_stars(),
		progress.reputation
	]
	if lb_mode == 0:
		var top: Array = progress.leaderboard_top_items(10)
		for ti in range(lb_tiles.size()):
			var tile: Glass = lb_tiles[ti]
			if ti < top.size():
				var row: Dictionary = top[ti]
				var idx: int = int(row["index"])
				tile.eyebrow.text = "#%02d · #%02d/50 · ★%d" % [ti + 1, idx + 1, int(row["stars"])]
				tile.title.text = str(row["name"])
				tile.subtitle.text = "Skor terbaik: %d\nWaktu: %s · %s" % [
					int(row["score"]),
					_fmt_time(float(row["time"])),
					"Bersih" if bool(row["clean"]) else "Ganti"
				]
				tile.set_icon(progress.ITEM_ICONS[idx])
				tile.set_dark(ti < 3)
				tile.set_progress(int(row["stars"]), 3)
			else:
				tile.eyebrow.text = "#%02d · KOSONG" % (ti + 1)
				tile.title.text = "Belum tercatat"
				tile.subtitle.text = "Selesaikan pesanan\nuntuk mencatat skor."
				tile.set_icon("trophy")
				tile.set_dark(false)
				tile.set_progress(0, 3)
	else:
		var start_idx := (lb_mode - 1) * int(progress.TIER_SIZE)
		for ti in range(lb_tiles.size()):
			var tile: Glass = lb_tiles[ti]
			var idx := start_idx + ti
			if idx < progress.PLAYABLE_COUNT:
				var sc: int = progress.item_best_score(idx)
				var bt: float = progress.item_best_time(idx)
				var st: int = progress.item_best_stars(idx)
				tile.eyebrow.text = "#%02d/50%s" % [idx + 1, (" · ★%d" % st) if st > 0 else ""]
				tile.title.text = progress.ITEMS[idx]
				if sc > 0:
					tile.subtitle.text = "Skor terbaik: %d\nWaktu terbaik: %s" % [sc, _fmt_time(bt)]
					tile.set_dark(st >= 3)
				else:
					tile.subtitle.text = "Belum ada skor.\nSelesaikan di meja kerja."
					tile.set_dark(false)
				tile.set_icon(progress.ITEM_ICONS[idx])
				tile.set_progress(st, 3)
	if lb_total_card:
		lb_total_card.eyebrow.text = "LEADERBOARD LOKAL PERMANEN  ·  %s (LV. %d)" % [
			progress.WORKSHOP_NAMES[progress.workshop_level].to_upper(),
			progress.workshop_level
		]
		lb_total_card.title.text = "Skor Total Terbaik: %d Poin" % total_score
		var fin_txt := "Final: %d poin (%s)" % [progress.final_best_score, _fmt_time(progress.final_best_time)] if progress.final_completed else "Tantangan Final: belum selesai"
		lb_total_card.subtitle.text = "Barang tuntas: %d/50  ·  Langka: %d/50  ·  %s" % [
			progress.completed_items_count(),
			progress.rare_found.size(),
			fin_txt
		]
		lb_total_card.set_progress(progress.completed_items_count(), progress.PLAYABLE_COUNT)
		if lb_ending_button:
			lb_ending_button.visible = progress.final_completed

func open_leaderboard() -> void:
	if store.disabled or overlay.visible or catalog.visible or (skill_panel and skill_panel.visible) or (ending_panel and ending_panel.visible):
		return
	refresh_leaderboard()
	hud.hide()
	mode_button.get_parent().hide()
	leaderboard_panel.show()
	lb_close.grab_focus()
	queue_redraw()

func close_leaderboard() -> void:
	if not leaderboard_panel:
		return
	leaderboard_panel.hide()
	hud.show()
	mode_button.get_parent().show()
	board.grab_focus()
	queue_redraw()

func refresh_ending(final_res := {}) -> void:
	if not progress or not ending_panel:
		return
	if not final_res.is_empty():
		last_final_result = final_res.duplicate()
	var fscore: int = int(last_final_result.get("score", progress.final_best_score))
	var ftime: float = float(last_final_result.get("time", progress.final_best_time))
	var ws_name: String = progress.WORKSHOP_NAMES[progress.workshop_level]
	ending_hero.eyebrow.text = "TANTANGAN FINAL TUNTAS  ·  %s (LV. %d)" % [ws_name.to_upper(), progress.workshop_level]
	ending_hero.title.text = "Selamat! Anda Master Breakdown Simulator"
	ending_hero.subtitle.text = "Seluruh 50 barang dari Jam Weker hingga Teleskop Observatorium dan Tantangan Final 3 Ronde berhasil dituntaskan! Skor Final: %d poin (%s)." % [
		fscore,
		_fmt_time(ftime)
	]
	if ending_cards.size() >= 4:
		ending_cards[0].title.text = "%d Bintang Total" % progress.total_stars()
		ending_cards[0].subtitle.text = "Utama: %d / 150 ★  ·  Sampingan: +%d / 150 ★\nBarang selesai: %d / 50" % [
			progress.item_stars_total(),
			progress.side_stars_total(),
			progress.completed_items_count()
		]
		ending_cards[0].set_progress(progress.item_stars_total(), 150)

		ending_cards[1].title.text = "%d / 50 Komponen Langka" % progress.rare_found.size()
		ending_cards[1].subtitle.text = "Seluruh trofi langka dari Tingkat 1–5 dipajang\ndi 3 lemari pamer koleksi Markas Breakdown."
		ending_cards[1].set_progress(progress.rare_found.size(), 50)

		ending_cards[2].title.text = "Reputasi %d  ·  Lv. %d" % [progress.reputation, progress.level]
		ending_cards[2].subtitle.text = "Tempat: %s (Lv. %d/5)  ·  Skill: %d/%d\nPelanggan dilayani: %d  ·  Saldo: %d Sekrup" % [
			ws_name,
			progress.workshop_level,
			progress.skills.size(),
			progress.SKILL_ORDER.size(),
			progress.customer_completed,
			progress.balance
		]
		ending_cards[2].set_progress(progress.workshop_level, progress.MAX_WORKSHOP_LEVEL)

		ending_cards[3].title.text = "Skor Total: %d Poin" % progress.leaderboard_total_score()
		ending_cards[3].subtitle.text = "Rekor Tantangan Final: %d poin (%s)\nTersimpan permanen di Leaderboard Lokal HP." % [
			progress.final_best_score,
			_fmt_time(progress.final_best_time)
		]
		ending_cards[3].set_progress(progress.completed_items_count(), 50)

func open_ending(final_res := {}) -> void:
	if not ending_panel:
		return
	overlay.hide()
	catalog.hide()
	if skill_panel:
		skill_panel.hide()
	if leaderboard_panel:
		leaderboard_panel.hide()
	refresh_ending(final_res)
	hud.hide()
	mode_button.get_parent().hide()
	ending_panel.show()
	ending_close.grab_focus()
	queue_redraw()

func close_ending() -> void:
	if not ending_panel:
		return
	ending_panel.hide()
	hud.show()
	mode_button.get_parent().show()
	board.grab_focus()
	queue_redraw()

func open_catalog() -> void:
	if store.disabled or overlay.visible or (skill_panel and skill_panel.visible):
		return
	active_tier = active_item_index / int(progress.TIER_SIZE)
	refresh_catalog()
	hud.hide()
	mode_button.get_parent().hide()
	catalog.show()
	entries[active_item_index].command.grab_focus()
	queue_redraw()

func close_catalog() -> void:
	catalog.hide()
	hud.show()
	mode_button.get_parent().show()
	board.grab_focus()
	queue_redraw()

func open_skills() -> void:
	if store.disabled or overlay.visible or catalog.visible or not skill_panel:
		return
	refresh_skills()
	hud.hide()
	mode_button.get_parent().hide()
	skill_panel.show()
	skill_close.grab_focus()
	queue_redraw()

func close_skills() -> void:
	if not skill_panel:
		return
	skill_panel.hide()
	hud.show()
	mode_button.get_parent().show()
	if skill_button:
		skill_button.grab_focus()
	queue_redraw()


func inspect_part(piece: Node3D, damage: Node3D, finding: String) -> void:
	evidence.text = finding
	detail.inspect(piece, damage)

func _service_button(label: String, row: int, action: String, arg: String, filled: bool, disabled := false) -> Button:
	var b := Glass.accent_button(service_buttons, label, Rect2(0, row * 45, 269, 40), 15, filled)
	b.disabled = disabled
	b.pressed.connect(func(): service_action.emit(action, arg))
	return b

func update_service_patience(order: Dictionary) -> void:
	if order.is_empty():
		return
	var limit := maxf(1.0, float(order.get("patience_limit", 1.0)))
	var left := float(order.get("patience_left", 0.0))
	var ratio := clampf(left / limit, 0.0, 1.0)
	service_patience_fill.size.x = 269.0 * ratio
	service_patience_fill.color = Glass.MINT if ratio > 0.45 else (Glass.BRASS if ratio > 0.22 else Glass.DANGER)
	var mins := int(left) / 60
	var secs := int(left) % 60
	var mood := "Bonus cepat +10%" if ratio >= 0.6 else ("Menunggu" if ratio >= 0.25 else "Gelisah, upah -15%")
	if order.phase == "tes" and not order.get("counter", false):
		mood = "Waktu mulai saat tes"
	service_patience_label.text = "%d:%02d     %s" % [mins, secs, mood]
	service_patience_label.add_theme_color_override("font_color", Glass.SOFT if ratio > 0.22 else Glass.DANGER)

func service_choice(order: Dictionary) -> String:
	for option in order.candidates:
		if option.id == order.diagnosis:
			return option.label
	return ""

func refresh_service(order: Dictionary, balance: int, status: String) -> void:
	service_visible = not order.is_empty()
	var previous := service_phase
	service_phase = order.get("phase", "")
	inspection.visible = service_phase == "perbaiki"
	scope_card.visible = not minimal and service_phase == "bongkar" and order.diagnosis == ""
	if scope_card.visible or service_phase in ["selesai", "gagal"] and order.tested:
		scope_title.text = order.test_label
		scope_hint.text = "Respons relatif   ·   Garis putus = normal"
		trace.show_test(order, reduced_motion)
		scope_card.visible = not minimal and (service_phase == "bongkar" or progress.workshop_level == 1)
	if not service_visible:
		service_card.hide()
		refresh_customer()
		return
	service_card.visible = not minimal or service_phase in ["tes", "perbaiki", "tes_akhir", "selesai", "gagal"]
	refresh_customer()
	var phase := service_phase
	var done := phase in ["selesai", "gagal"]
	var stages := {"tes": "1/5   TES AWAL", "bongkar": "2/5   DIAGNOSIS",
		"perbaiki": "3/5   INSPEKSI", "pasang": "4/5   PERAKITAN", "tes_akhir": "5/5   TES AKHIR"}
	service_eyebrow.text = stages.get(phase, "HASIL SERVIS")
	service_title.text = order.customer_name
	service_pay.add_theme_font_size_override("font_size", 14 if done else 16)
	service_pay.text = "%d Sekrup   ·   +%d Rep" % [order.pay, order.rep]
	if order.get("counter", false):
		service_pay.text += "   ·   +%d konter" % order.counter_bonus
	service_patience_bg.visible = not done
	service_patience_fill.visible = not done
	service_patience_label.visible = not done
	service_complaint.text = "“%s”" % order.complaint
	service_status.text = status
	readout.text = ""
	if phase == "bongkar":
		service_complaint.text = order.test_result
		readout.text = "Gangguan"
		if order.ruled_out != "" and order.diagnosis == "":
			service_status.text = "Satu dugaan gugur. Pilih dari dua kemungkinan yang tersisa."
	elif phase == "perbaiki":
		service_complaint.text = order.test_result
		service_status.text = "Cocokkan dengan bukti di kiri. Salah komponen, upah nol."
	elif phase == "pasang":
		service_complaint.text = "%s\nBiaya %d Sekrup" % [service_choice(order), order.fix_cost]
	elif phase == "tes_akhir":
		service_complaint.text = order.test_result
		service_status.text = [
			"“Coba sekali lagi, ya. Saya lihat dari sini.”",
			"“Sudah bisa saya pakai malam ini?”",
			"“Coba ulangi tes yang tadi, Mas.”",
			"“Kalau sudah siap, saya mau lihat.”",
			"“Masih ada gejala yang tadi?”",
			"“Saya tunggu tes terakhirnya, ya.”"
		][order.seq % 6]
	elif done:
		var result: Dictionary = order.result
		readout.text = "Lulus" if result.success else "Gagal"
		var gross: int = result.pay + result.get("counter_pay", 0)
		service_pay.text = "Upah %d  ·  Biaya %d  ·  Neto %+d" % [gross, result.fix_cost, gross - result.fix_cost]
		service_complaint.text = result.text
		service_status.text = "XP +%d   ·   Rep %+d" % [result.xp, result.rep + result.get("counter_rep", 0)]
		if not result.notes.is_empty():
			service_status.text += "\n" + "  ".join(result.notes)
		if result.success:
			service_eyebrow.text = "SERVIS SELESAI"
		else:
			service_eyebrow.text = "SERVIS GAGAL"
	readout.add_theme_color_override("font_color", Glass.MINT if phase == "selesai" else Glass.CREAM)
	if not reduced_motion and previous != phase and (phase == "bongkar" or done):
		if sweep:
			sweep.kill()
		sweep = create_tween()
		service_complaint.visible_ratio = 0.0
		sweep.tween_property(service_complaint, "visible_ratio", 1.0, 0.46)
	else:
		service_complaint.visible_ratio = 1.0
	update_service_patience(order)
	service_buttons.position.y = 212 if done else 222
	for child in service_buttons.get_children():
		service_buttons.remove_child(child)
		child.queue_free()
	var row := 0
	if phase == "tes":
		_service_button(str(order.get("test_label", "Tes fungsi")), row, "test", "", true)
	elif phase in ["bongkar", "perbaiki"]:
		for c in order.get("candidates", []):
			var cid := str(c.get("id", ""))
			var chosen := cid == str(order.get("diagnosis", ""))
			var locked: bool = phase == "bongkar" and order.diagnosis != ""
			if locked and not chosen:
				continue
			var excluded: bool = cid == order.ruled_out
			var price_tag := "Gugur" if excluded else "%d Skr" % c.price
			var button := _service_button("%s  ·  %s" % [c.label, price_tag], row, "diagnose", cid, chosen, excluded or locked)
			if locked:
				button.add_theme_color_override("font_disabled_color", Glass.MINT)
			row += 1
		if phase == "bongkar" and order.diagnosis == "" and order.ruled_out == "":
			var seconds: int = order.comparison_seconds
			_service_button("Uji pembanding  ·  -%d detik" % seconds, row, "compare", "", false)
		if phase == "perbaiki":
			var chosen_id := str(order.get("diagnosis", ""))
			var price := 0
			var label := "Pilih dugaan dulu"
			for c in order.get("candidates", []):
				if str(c.get("id", "")) == chosen_id:
					price = int(c.get("price", 0))
					label = "%s sekarang  ·  %d Sekrup" % ["Ganti" if c.action == "ganti" else "Perbaiki", price]
			if chosen_id != "" and balance < price:
				_service_button("Sortir komponen  ·  +%d Sekrup" % mini(16, price - balance), row, "sortir", "", true)
			else:
				_service_button(label, row, "fix", "", true, chosen_id == "")
	elif phase == "tes_akhir":
		_service_button("Tes akhir di depan pelanggan", row, "final_test", "", true)
	elif phase in ["selesai", "gagal"]:
		_service_button("Order berikutnya", row, "next", "", true)
	var rows_used := service_buttons.get_child_count()
	service_card.size.y = service_buttons.position.y + rows_used * 45.0 + 8.0
	service_card.material.set_shader_parameter("dimensions", service_card.size)

func refresh_customer() -> void:
	if not progress or not customer_card:
		return
	if progress.workshop_level < 2 or progress.customer_order.is_empty():
		customer_card.hide()
		return
	var co: Dictionary = progress.customer_order
	var accepted := bool(co.get("accepted", false))
	var item_idx := int(co.get("item_index", 0))
	var item_name: String = progress.ITEMS[item_idx]
	var t_left := float(co.get("time_left", 0.0))
	var t_lim := maxf(1.0, float(co.get("time_limit", 120.0)))
	var mins := int(t_left) / 60
	var secs := int(t_left) % 60
	var slot_tag := ""
	if progress.customer_slots.size() >= 2:
		slot_tag = " · S%d/%d" % [progress.active_customer_slot + 1, progress.customer_slots.size()]
	customer_card.eyebrow.text = ("PELANGGAN%s  ·  %02d:%02d" % [slot_tag, mins, secs]) if accepted else ("PELANGGAN DI KONTER" + slot_tag)
	customer_card.title.text = str(co.get("customer_name", "Pelanggan"))
	customer_card.subtitle.text = "%s · +%d Sekrup · +%d Rep" % [item_name, int(co.get("reward_sekrup", 100)), int(co.get("on_time_rep", 3))]
	customer_card.set_dark(accepted and active_item_index == item_idx)
	customer_button.text = "Aktif" if accepted else "Terima"
	customer_button.disabled = accepted and active_item_index == item_idx
	if customer_switch_button:
		var multi: bool = progress.customer_slots.size() >= 2
		customer_switch_button.visible = multi
		customer_switch_button.disabled = accepted
		var next_slot: int = ((progress.active_customer_slot + 1) % maxi(1, progress.customer_slots.size())) + 1
		customer_switch_button.text = "Slot %d" % next_slot
	var segs := int(ceil(8.0 * (t_left / t_lim))) if accepted else 8
	customer_card.set_progress(clampi(segs, 0, 8), 8)
	customer_card.visible = not minimal and service_phase in ["tes", "gagal", "selesai"] and not accepted

func refresh() -> void:
	if not progress:
		return
	stats.text = "Lv. %d  ·  %d XP  ·  Rep. %d  ·  %d Skr" % [progress.level, progress.xp, progress.reputation, progress.balance]
	menu_stats.text = "Lv. %d  ·  %d XP  ·  Rep. %d  ·  %d Sekrup" % [progress.level, progress.xp, progress.reputation, progress.balance]
	if skill_button:
		var sp: int = progress.available_skill_points()
		skill_button.text = "Skill (%d)" % sp if sp > 0 else "Skill Tree"
		skill_button.get_parent().set_dark(sp > 0)
	# Daily strip in top-right HUD
	var dq: Dictionary = progress.ensure_daily()
	var d_prog := int(dq.get("progress", 0))
	var d_tgt := int(dq.get("target", 1))
	var d_ready: bool = progress.is_daily_ready()
	var d_claimed := bool(dq.get("claimed", false))
	daily_strip.set_dark(d_ready)
	if d_claimed:
		daily_strip_button.text = "Harian: %s  ✓" % str(dq.get("title", ""))
	elif d_ready:
		daily_strip_button.text = "Klaim Harian  +%d Sekrup" % int(dq.get("reward_sekrup", 40))
	else:
		daily_strip_button.text = "Harian: %s  (%d/%d)" % [str(dq.get("title", "")), d_prog, d_tgt]
	# Customer card in HUD
	refresh_customer()
	# Upgrade cards
	for key in rows:
		var d: Array = progress.UPGRADES[key]
		var bought: bool = progress.owned.has(key)
		var locked: bool = progress.level < d[2] or (d[3] != "" and not progress.owned.has(d[3]))
		var b: Button = rows[key]
		b.disabled = bought or locked or progress.balance < d[1]
		b.text = "Terpasang" if bought else "%d Sekrup" % d[1]
		var card: Glass = b.get_parent()
		card.get_node("Levels").text = "Lv. 1   Maksimal" if bought else "Lv. 0    ke    Lv. 1"
		card.set_progress(8 if bought else 4)
		for preview in previews[key]:
			preview.visible = not bought
	# Workshop Place Upgrade Card
	var ws_done: bool = progress.workshop_level >= progress.MAX_WORKSHOP_LEVEL
	var ws_can: bool = progress.can_upgrade_workshop()
	var ws_spec: Dictionary = progress.next_workshop_spec()
	workshop_card.set_dark(ws_can)
	workshop_card.eyebrow.text = str(ws_spec["eyebrow"])
	workshop_card.title.text = str(ws_spec["name"])
	workshop_card.subtitle.text = str(ws_spec["desc"])
	workshop_button.disabled = ws_done or not ws_can
	workshop_button.text = progress.workshop_lock_reason()
	workshop_card.set_progress(progress.workshop_level, progress.MAX_WORKSHOP_LEVEL)
	for p in workshop_previews:
		p.visible = not ws_done
	tool_buttons[3].disabled = not progress.owned.has("pliers")
	tool_buttons[3].text = "Tang · Lv. 1" if progress.owned.has("pliers") else "Tang (Lv. 0)"
	repair_button.disabled = not broken
	var enough: bool = progress.balance >= progress.price()
	var shop: Glass = repair_button.get_parent()
	shop.subtitle.text = "Harga %d Sekrup. " % progress.price() + ("Komponen rusak." if broken else "Semua bagian utuh.")
	repair_button.text = "Beli" if enough or not broken else "Sortir +16"
	shop.set_progress(0 if broken else 4, 4)
	radius = 30 if progress.owned.has("lamp") else 23
	if catalog and catalog.visible:
		refresh_catalog()
	if skill_panel and skill_panel.visible:
		refresh_skills()
	if leaderboard_panel and leaderboard_panel.visible:
		refresh_leaderboard()
	if ending_panel and ending_panel.visible:
		refresh_ending()
	queue_redraw()

func open_menu() -> void:
	if store.disabled or catalog.visible or (skill_panel and skill_panel.visible):
		return
	refresh()
	hud.hide()
	mode_button.get_parent().hide()
	overlay.show()
	close.grab_focus()
	queue_redraw()

func close_menu() -> void:
	overlay.hide()
	hud.show()
	mode_button.get_parent().show()
	store.grab_focus()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if ending_panel and ending_panel.visible:
		close_ending()
	elif leaderboard_panel and leaderboard_panel.visible:
		close_leaderboard()
	elif skill_panel and skill_panel.visible:
		close_skills()
	elif catalog.visible:
		close_catalog()
	elif overlay.visible:
		close_menu()
	else:
		return
	get_viewport().set_input_as_handled()

func message(value: String) -> void:
	notice.text = value
	notice.visible = not value.is_empty()

func _tool_matches(idx: int) -> bool:
	if idx == required:
		return true
	if alt_required >= 0 and idx == alt_required:
		if alt_required == 3 and progress and not progress.owned.has("pliers"):
			return false
		return true
	return false

func select(index: int) -> void:
	selected = index
	for i in range(4):
		var b := tool_buttons[i]
		b.get_parent().set_dark(index == i)
		b.add_theme_font_override("font", Glass.HEAD if index == i else Glass.BODY)
	var ok := _tool_matches(selected)
	component.command.text = "Dipilih" if ok else "Pilih alat"
	component.command.disabled = ok

func describe_item(item_index: int, item_name: String, item_icon: String, step: int, step_count: int, part_spec: Dictionary) -> void:
	active_item_index = item_index
	required = int(part_spec.get("tool", 0))
	alt_required = int(part_spec.get("alt_tool", -1))
	completed = step
	total_steps = step_count
	var half := step_count / 2
	var removing := step < half
	var part_name: String = str(part_spec.get("name", ""))
	if not removing and part_spec.has("reassemble_name"):
		part_name = str(part_spec.get("reassemble_name", part_name))
	var verb := str(part_spec.get("verb_remove", "Lepas")) if removing else str(part_spec.get("verb_install", "Pasang"))
	quest.eyebrow.text = "QUEST   %02d/50" % (item_index + 1)
	quest.title.add_theme_font_size_override("font_size", 16 if item_name.length() > 20 else (19 if item_name.length() > 13 else 29))
	quest.title.text = item_name
	quest.set_icon(item_icon)
	quest.set_progress(mini(step + 1, step_count), step_count)
	quest.subtitle.text = "Pesanan selesai" if step >= step_count else (verb + " " + part_name.to_lower())
	component.eyebrow.text = "KOMPONEN   %02d/%02d" % [mini(step + 1, step_count), step_count]
	component.title.add_theme_font_size_override("font_size", 14 if part_name.length() > 22 else (17 if part_name.length() > 15 else 23))
	component.title.text = part_name
	var mat_label := str(part_spec.get("material", "Baja"))
	var tool_text: String = progress.TOOLS[required]
	if alt_required == 3 and progress and progress.owned.has("pliers"):
		tool_text = progress.TOOLS[required] + " atau tang"
	if str(part_spec.get("tool_label", "")) != "":
		tool_text = str(part_spec.get("tool_label", ""))
	component.subtitle.text = mat_label + "  ·  " + tool_text
	component.set_icon(str(part_spec.get("icon", "bolt")))
	component.set_progress(mini(step + 1, step_count), step_count)
	select(selected)

# Backwards-compatible wrapper
func describe(step: int, part: String, tool: int) -> void:
	describe_item(0, "Jam weker", "alarm-clock", step, 8, {
		"name": part,
		"material": "Pelat" if tool == 2 else "Baja",
		"tool": tool,
		"alt_tool": 3 if tool == 2 else -1,
		"icon": "alarm-clock" if tool == 2 else "bolt"
	})

func point(pos: Vector2, scale_factor := 1.0) -> void:
	ring = radius * scale_factor / scale.x
	pos = get_global_transform().affine_inverse() * pos
	target = pos
	component.position = Vector2(32 if left else 969, clampf(pos.y - 28, 276, 385))
	component.visible = guide and front_visible and not minimal
	queue_redraw()

func _draw() -> void:
	if minimal or not guide or not front_visible or not hud.visible:
		return
	var end := component.position + Vector2(component.size.x if left else 0, component.size.y / 2)
	var corner := Vector2(target.x + (-1 if left else 1) * maxf(60, absf(target.y - end.y)), end.y)
	var start := target + target.direction_to(corner) * ring
	for c in [Color("111111aa"), Color.WHITE]:
		var w := 4.0 if c != Color.WHITE else 1.7
		draw_arc(target, ring, 0, TAU, 64, c, w, true)
		draw_polyline(PackedVector2Array([start, corner, end]), c, w, true)
	if fraction > 0:
		draw_arc(target, ring + 7, -PI / 2, -PI / 2 + TAU * fraction, 80, Color.WHITE, 5, true)

func set_mode(mode: int, title: String, busy: bool) -> void:
	mode_button.get_parent().move_to_front()
	mode_button.text = "Kamera   /   " + title
	minimal = mode == 2
	for panel in hud.get_children():
		if panel == notice:
			continue
		if panel == customer_card:
			refresh_customer()
			continue
		if panel == scope_card:
			panel.visible = not minimal and ((service_phase == "bongkar" and not guide and not busy) or (service_phase in ["selesai", "gagal"] and progress.workshop_level == 1))
			continue
		if panel == inspection:
			panel.visible = not busy and service_phase == "perbaiki"
			continue
		if panel == service_card:
			panel.visible = service_visible and (not minimal or (not busy and not guide))
			continue
		panel.visible = not minimal or (not busy and panel in tool_panels)
	component.visible = guide and front_visible and not minimal
	queue_redraw()
