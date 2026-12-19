extends Node3D

enum State { READY, FOCUS, HOLD, MOVE, RETURN, DONE }

const ITEM_SCRIPTS := [
	preload("res://game/clock.gd"),
	preload("res://game/item_lighter.gd"),
	preload("res://game/item_flashlight.gd"),
	preload("res://game/item_radio.gd"),
	preload("res://game/item_fan.gd"),
	preload("res://game/item_iron.gd"),
	preload("res://game/item_blender.gd"),
	preload("res://game/item_rice_cooker.gd"),
	preload("res://game/item_padlock.gd"),
	preload("res://game/item_sewing_machine.gd"),
	preload("res://game/item_bike.gd"),
	preload("res://game/item_guitar.gd"),
	preload("res://game/item_drone.gd"),
	preload("res://game/item_camera.gd"),
	preload("res://game/item_console.gd"),
	preload("res://game/item_laptop.gd"),
	preload("res://game/item_phone.gd"),
	preload("res://game/item_speaker.gd"),
	preload("res://game/item_keyboard.gd"),
	preload("res://game/item_printer3d.gd"),
	preload("res://game/item_carburetor.gd"),
	preload("res://game/item_disc_brake.gd"),
	preload("res://game/item_cvt.gd"),
	preload("res://game/item_engine125.gd"),
	preload("res://game/item_fork.gd"),
	preload("res://game/item_chain_drive.gd"),
	preload("res://game/item_radiator.gd"),
	preload("res://game/item_turbo.gd"),
	preload("res://game/item_engine_car.gd"),
	preload("res://game/item_differential.gd"),
	preload("res://game/item_compressor.gd"),
	preload("res://game/item_genset.gd"),
	preload("res://game/item_water_pump.gd"),
	preload("res://game/item_ac_split.gd"),
	preload("res://game/item_forklift_hyd.gd"),
	preload("res://game/item_sewing_ind.gd"),
	preload("res://game/item_cargo_lift.gd"),
	preload("res://game/item_wind_turbine.gd"),
	preload("res://game/item_robot_arm.gd"),
	preload("res://game/item_ind_washer.gd"),
	preload("res://game/item_piston_aero.gd"),
	preload("res://game/item_mini_jet.gd"),
	preload("res://game/item_rc_heli.gd"),
	preload("res://game/item_satellite.gd"),
	preload("res://game/item_rocket.gd"),
	preload("res://game/item_capsule.gd"),
	preload("res://game/item_humanoid.gd"),
	preload("res://game/item_mini_reactor.gd"),
	preload("res://game/item_ship_engine.gd"),
	preload("res://game/item_telescope.gd")
]

var ORDER: Array[int] = [0, 1, 2, 3, 3, 2, 1, 0]
var REQUIRED: Array[int] = [0, 0, 2, 1]
var PARTS: Array[String] = ["Sekrup kiri", "Sekrup kanan", "Muka jam", "Sekrup poros"]

@onready var clock: Node3D = $Clock
@onready var camera = $Camera
@onready var ui = $Interface/HUD
@onready var sfx = $Sound

var progress := preload("res://game/progress.gd").new()
var state := State.READY
var hand := preload("res://game/mechanic.gd").new()
var customer := preload("res://game/customer.gd").new()
var customer2 := preload("res://game/customer.gd").new()
var customer3 := preload("res://game/customer.gd").new()
var gesture := preload("res://game/gesture.gd").new()
var current_item_index := 0
var item_spec: Dictionary = {}
var item_flags := {}
var fraction := 0.0
var angle := 0.0
var manual := false
var last_tick := 0
var original: Transform3D
var rest: Transform3D
var mounting: Array[Transform3D] = []
var step := 0
var tool := 0
var elapsed := 0.0
var held := false
var reduced := false
var clean := true
var no_wrong_tool := true
var protected_once := false
var fragile_protected_once := false
var order_elapsed := 0.0
var found_rare_this_order := false
var side_ui_accum := 0.0
var customer_ui_accum := 0.0
var auto_load_save := true
var final_active := false
var final_stage := 0
var final_elapsed := 0.0
var final_clean := true
var service = preload("res://game/service.gd").new()
var service_damage: Node3D
var service_ui_accum := 0.0
var visitor := preload("res://game/customer.gd").new()

var part: int:
	get: return ORDER[mini(step, ORDER.size() - 1)]

func _ready() -> void:
	if OS.get_name() == "Android":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		ui.layout.call_deferred()
	if auto_load_save:
		progress.load_save()
	add_child(hand)
	hand.make_body(self)
	add_child(visitor)
	customer.name = "Pelanggan3D"
	add_child(customer)
	customer.departed.connect(_on_customer_departed)
	customer2.name = "Pelanggan3D2"
	add_child(customer2)
	customer2.departed.connect(_on_customer_departed)
	customer3.name = "Pelanggan3D3"
	add_child(customer3)
	customer3.departed.connect(_on_customer_departed)
	camera.update_view(0)
	rest = camera.transform
	ui.setup(progress)
	ui.mode_button.pressed.connect(next_mode)
	add_child(gesture)
	ui.tool_chosen.connect(choose)
	ui.purchase.connect(buy)
	ui.skill_purchased.connect(buy_skill)
	ui.repair.connect(repair)
	ui.motion_changed.connect(func(value):
		reduced = value
		ui.reduced_motion = value)
	ui.item_selected.connect(select_item)
	ui.workshop_upgrade_requested.connect(upgrade_workshop)
	ui.customer_accepted.connect(accept_customer_order)
	ui.customer_switched.connect(switch_customer_order)
	ui.daily_claimed.connect(claim_daily_quest)
	ui.final_challenge_requested.connect(start_final_challenge)
	ui.service_action.connect(on_service_action)
	apply_workshop_visuals()
	sync_customer_actor(false)
	load_item(progress.current_item, true)
	ui.select(tool)

func apply_workshop_visuals() -> void:
	var ws = $Workshop
	ws.apply_workshop_level(progress.workshop_level)
	ws.apply_lamp_upgrade(progress.owned.has("lamp"))
	ws.apply_rack_upgrade(progress.owned.has("rack"))
	ws.apply_rare_display(progress.rare_found)
	_sync_reputation_board()

func customer_actors() -> Array:
	return [customer, customer2, customer3]

func _actor_by_name(cname: String):
	for a in customer_actors():
		if a.is_active() and a.customer_name == cname and a.state != a.State.LEAVING and a.state != a.State.REACTING:
			return a
	return null

# Mencocokkan pelanggan di slot progres dengan aktor 3D. Slot 1 berdiri di konter kiri,
# slot 2 di konter kanan, dan keduanya terlihat bersamaan. walk_in tetap diterima
# demi kompatibilitas dengan pemanggilan lama.
func _sync_reputation_board() -> void:
	var finished := 0
	for iid in progress.item_completed:
		if int(progress.item_completed[iid]) > 0:
			finished += 1
	$Workshop.update_reputation_board(progress.reputation, progress.total_stars(), finished)

func sync_customer_actor(_walk_in := true) -> void:
	var actors := customer_actors()
	var slots: Array = progress.customer_slots if progress.workshop_level >= 2 else []
	if slots.is_empty():
		for a in actors:
			if a.is_active() and a.state != a.State.LEAVING and a.state != a.State.REACTING:
				a.hide_customer()
		return
	var matched := {}
	var used := {}
	for j in range(slots.size()):
		var a = _actor_by_name(str(slots[j].get("customer_name", "")))
		if a != null and not used.has(a):
			used[a] = true
			matched[j] = true
			if a.slot_index != j:
				a.move_to(j)
	var spawn_delay := 0.0
	for j in range(slots.size()):
		if matched.has(j):
			continue
		var pick = null
		var preferred = actors[mini(j, actors.size() - 1)]
		if not preferred.is_active():
			pick = preferred
		elif used.has(preferred):
			for a in actors:
				if not a.is_active():
					pick = a
		if pick == null:
			continue # aktor sedang keluar, _on_customer_departed memanggil sync lagi
		used[pick] = true
		pick.arrive(str(slots[j].get("customer_name", "Pelanggan")), int(slots[j].get("palette_index", 0)), j, spawn_delay)
		spawn_delay += 2.2

func _on_customer_departed(_succeeded: bool) -> void:
	sync_customer_actor(false)
	ui.refresh_customer()

func load_item(index: int, initial := false) -> void:
	index = clampi(index, 0, ITEM_SCRIPTS.size() - 1)
	if not progress.is_item_unlocked(index):
		index = 0
	current_item_index = index
	progress.current_item = index
	if not (initial and index == 0 and clock != null):
		if clock != null:
			remove_child(clock)
			clock.queue_free()
		var inst: Node3D = ITEM_SCRIPTS[index].new()
		inst.name = "ActiveItem"
		add_child(inst)
		clock = inst
	item_spec = clock.get_spec()
	ORDER.clear()
	for idx in item_spec.get("order", [0, 1, 2, 3, 3, 2, 1, 0]):
		ORDER.append(int(idx))
	REQUIRED.clear()
	PARTS.clear()
	for p in item_spec.get("parts", []):
		REQUIRED.append(int(p.get("tool", 0)))
		PARTS.append(str(p.get("name", "")))
	mounting.clear()
	for piece in clock.pieces:
		mounting.append(piece.global_transform)
	camera.center_home = item_spec.get("camera_center", camera.CENTER)
	camera.home_zoom = float(item_spec.get("camera_zoom", 1.0))
	camera.zoom_goal = camera.home_zoom
	camera.zoom_scale = camera.home_zoom
	camera.focus = 0.0
	camera.tracking = 0.0
	camera.update_view(0)
	rest = camera.transform
	step = 0
	clean = true
	no_wrong_tool = true
	protected_once = false
	fragile_protected_once = false
	order_elapsed = 0.0
	found_rare_this_order = false
	item_flags = {}
	ui.broken = false
	clock.apply_step_visuals(0, item_flags)
	$Workshop.crane_assist(false)
	tool = REQUIRED[ORDER[0]] if not REQUIRED.is_empty() else 0
	if tool == 3 and not progress.owned.has("pliers"):
		tool = 2
	ui.select(tool)
	start_service_order()
	update_job()

func select_item(index: int) -> void:
	if state not in [State.READY, State.DONE]:
		return
	if not progress.is_item_unlocked(index):
		ui.message("Barang terkunci: " + progress.lock_label(index))
		return
	if service.active() and service.order.get("counter", false):
		ui.message("Tuntaskan pesanan konter dulu.")
		return
	if index == current_item_index and step < ORDER.size() and service.active():
		return
	final_active = false
	load_item(index)
	progress.save()
	ui.message("Memuat %s di meja kerja." % item_spec.get("name", "barang"))
	sfx.play("tool")

func _current_part_spec() -> Dictionary:
	var parts_list: Array = item_spec.get("parts", [])
	if part < parts_list.size():
		return parts_list[part]
	return {}

func _is_rotary() -> bool:
	return bool(_current_part_spec().get("rotary", true))

func _is_large() -> bool:
	return bool(_current_part_spec().get("large", false))

func _is_fragile() -> bool:
	return bool(_current_part_spec().get("fragile", false))

func _is_heavy() -> bool:
	return bool(_current_part_spec().get("heavy", _is_large()))

# Gerbang kerja khusus barang tingkat 3 dan 4: bendera dari langkah sebelumnya (needs_flag)
# atau kondisi waktu nyata milik barang (gate_open), misalnya tekanan tangki yang belum nol.
func _gate_block(ps: Dictionary) -> String:
	var need := str(ps.get("needs_flag", ""))
	if need != "" and not bool(item_flags.get(need, false)):
		return str(ps.get("needs_flag_msg", "Belum aman. Selesaikan langkah persiapan dulu."))
	if clock.has_method("gate_open") and not bool(clock.call("gate_open", step, part)):
		return str(clock.call("gate_message", step, part)) if clock.has_method("gate_message") else "Belum aman. Tunggu indikator."
	return ""

func _grip_offset() -> Vector3:
	return _current_part_spec().get("grip_offset", Vector3(0.081, 0, 0))

func _order_target_time() -> float:
	return progress.target_time_for(current_item_index, float(item_spec.get("target_time", 0.0)))

func _sync_side_hud() -> void:
	ui.update_side_quests(
		current_item_index,
		no_wrong_tool,
		order_elapsed,
		_order_target_time(),
		found_rare_this_order or progress.rare_found.has(str(item_spec.get("id", "")))
	)

func update_job() -> void:
	var ps := _current_part_spec()
	ui.refresh()
	ui.store.disabled = false
	ui.board.disabled = false
	if ui.skill_button:
		ui.skill_button.disabled = false
	ui.left = true if not service.order.is_empty() else bool(ps.get("left_card", part in [0, 2, 3]))
	ui.guide = step < ORDER.size()
	ui.describe_item(
		current_item_index,
		str(item_spec.get("name", "Jam weker")),
		str(item_spec.get("icon", "alarm-clock")),
		step,
		ORDER.size(),
		ps
	)
	if final_active:
		ui.quest.eyebrow.text = "TANTANGAN FINAL   %d/%d" % [final_stage + 1, progress.FINAL_GAUNTLET.size()]
	if not service.order.is_empty():
		ui.quest.eyebrow.text = "SERVIS   %02d/50" % (current_item_index + 1)
		ui.guide = service.phase() == "pasang" or (service.phase() == "bongkar" and service.order.diagnosis != "")
		ui.quest.subtitle.text = {
			"tes": "Tes fungsi dulu",
			"bongkar": "Buktikan dugaan" if ui.guide else "Pilih dugaan awal",
			"perbaiki": "Perbaiki komponen rusak",
			"pasang": "Pasang lagi komponen",
			"tes_akhir": "Tes akhir ke pelanggan",
			"selesai": "Order selesai",
			"gagal": "Order gagal",
		}.get(service.phase(), service.status_text())
		if service.phase() == "selesai":
			ui.quest.subtitle.text = "%d/50 barang selesai" % progress.completed_items_count()
		_sync_service_damage()
	_sync_side_hud()
	clock.apply_step_visuals(step, item_flags)
	point_at_part()
	if step == ORDER.size():
		state = State.DONE
		ui.hint.text = ("Order berikutnya di kartu order" if service.phase() in ["selesai", "gagal"] else "Tes akhir di kartu order") if not service.order.is_empty() else "Tahan untuk pesanan baru"
		show_mode()
		return
	state = State.READY
	ui.hint.text = "Orbit · Cubit zoom · Tahan aksi"
	show_mode()

func _menu_open() -> bool:
	return (
		ui.overlay.visible
		or ui.catalog.visible
		or (ui.skill_panel != null and ui.skill_panel.visible)
		or (ui.leaderboard_panel != null and ui.leaderboard_panel.visible)
		or (ui.ending_panel != null and ui.ending_panel.visible)
	)

func choose(index: int) -> void:
	if state != State.READY or _menu_open() or ui.broken:
		return
	if index == 3 and not progress.owned.has("pliers"):
		return
	tool = index
	ui.select(tool)
	hand.equip(tool, not _is_rotary(), _grip_offset())
	ui.message("")
	sfx.play("tool")

func buy(key: String) -> void:
	if not ui.overlay.visible or not progress.buy(key):
		return
	apply_workshop_visuals()
	progress.save()
	_sync_reputation_board()
	sfx.play("coin")
	ui.refresh()

func buy_skill(sid: String) -> void:
	if not progress.buy_skill(sid):
		return
	progress.save()
	sfx.play("done")
	ui.refresh()
	_sync_side_hud()
	var sname: String = str(progress.SKILLS[sid][0])
	ui.message("Skill aktif: %s! Sisa %d Poin Level." % [sname, progress.available_skill_points()])

func upgrade_workshop() -> void:
	var prev_lv: int = progress.workshop_level
	if not progress.buy_workshop_level():
		return
	apply_workshop_visuals()
	if progress.workshop_level >= 2:
		sync_customer_actor(false)
	progress.save()
	sfx.play("done")
	ui.refresh()
	if progress.workshop_level == 2:
		ui.message("Bengkel Rapi (Lv. 2) aktif! Pelanggan pertama berjalan menuju konter.")
	elif progress.workshop_level >= 5:
		ui.message("Markas Breakdown (Lv. 5) aktif! Dua lantai, galeri pamer T5, ruang uji, 3 slot pelanggan & tingkat 5 terbuka!")
	elif progress.workshop_level >= 4:
		ui.message("Bengkel Besar (Lv. 4) aktif! Crane atas, rak langka, papan reputasi, pesanan VIP & barang tingkat 4 terbuka.")
	elif progress.workshop_level >= 3:
		ui.message("Bengkel Pro (Lv. 3) aktif! Ruang anti-statis, diskon komponen, 2 slot pelanggan & barang tingkat 3 terbuka.")

func start_final_challenge() -> void:
	if state not in [State.READY, State.DONE]:
		return
	if service.active() and service.order.get("counter", false):
		ui.message("Tuntaskan pesanan konter dulu.")
		return
	if not progress.is_final_unlocked():
		ui.message("Selesaikan barang #50 Teleskop observatorium (min. 2★) untuk membuka Tantangan Final!")
		return
	final_active = true
	final_stage = 0
	final_elapsed = 0.0
	final_clean = true
	load_item(progress.FINAL_GAUNTLET[0])
	ui.message("Tantangan Final dimulai! Ronde 1/3: %s, selesaikan tanpa kerusakan!" % progress.ITEMS[progress.FINAL_GAUNTLET[0]])
	sfx.play("done")

func accept_customer_order() -> void:
	if state not in [State.READY, State.DONE]:
		return
	if progress.customer_order.get("accepted", false) or not progress.accept_customer():
		return
	var target_idx := int(progress.customer_order.get("item_index", 0))
	load_item(target_idx)
	progress.save()
	ui.refresh()
	ui.message("Pesanan %s diterima! Selesaikan tepat waktu untuk bonus reputasi." % str(progress.customer_order.get("customer_name", "Pelanggan")))
	sfx.play("tool")

func switch_customer_order() -> void:
	if state not in [State.READY, State.DONE]:
		return
	if not progress.switch_customer_slot():
		return
	sync_customer_actor(false)
	progress.save()
	ui.refresh_customer()
	ui.message("Memanggil pelanggan slot %d: %s." % [progress.active_customer_slot + 1, str(progress.customer_order.get("customer_name", "Pelanggan"))])
	sfx.play("tool")

func fail_active_customer() -> void:
	var failing = _actor_by_name(str(progress.customer_order.get("customer_name", "")))
	var res: Dictionary = progress.fail_customer()
	if res.is_empty():
		return
	if failing != null:
		failing.leave(false)
	sync_customer_actor(false)
	progress.save()
	ui.refresh_customer()
	ui.message("Waktu habis! %s meninggalkan konter karena pesanan gagal." % str(res["customer_name"]))
	sfx.play("slip")

func claim_daily_quest() -> void:
	var reward: Dictionary = progress.claim_daily()
	if reward.is_empty():
		return
	progress.save()
	_sync_reputation_board()
	sfx.play("coin")
	ui.refresh()
	ui.message("Quest harian selesai! +%d Sekrup · +%d XP · +%d Rep" % [reward["sekrup"], reward["xp"], reward["rep"]])

func repair() -> void:
	if not ui.overlay.visible or not ui.broken:
		return
	if progress.balance < progress.price():
		progress.balance += 16
	else:
		progress.balance -= progress.price()
		ui.broken = false
		ui.message("Pengganti siap. Pilih " + progress.TOOLS[REQUIRED[part]] + ".")
		ui.close_menu()
	progress.save()
	ui.refresh()
	sfx.play("coin")


# --- Bengkel servis pelanggan ---

func start_service_order() -> void:
	visitor.hide_customer()
	ui.detail.clear()
	service_damage = null
	if final_active or not service.is_service_item(current_item_index):
		service.order = {}
		ui.refresh_service({}, progress.balance, "")
		return
	var order := service.start(current_item_index, progress.service_seq, item_spec)
	order.pay = progress.workshop_pay(order.pay)
	order.xp = progress.workshop_xp(order.xp)
	order.expert_bonus = 25 if progress.has_skill("master_appraiser") else 0
	for option in order.candidates:
		option.price = maxi(1, roundi(option.price * (0.6 + progress.price() / 40.0)))
	if progress.has_skill("time_master"):
		order.patience_limit *= 1.25
	service.set_deadline(order.patience_limit, order.patience_limit)
	if bool(progress.customer_order.get("accepted", false)) and int(progress.customer_order.get("item_index", -1)) == current_item_index:
		order.customer_name = progress.customer_order.customer_name
		order.counter = true
		service.set_deadline(progress.customer_order.time_limit, progress.customer_order.time_left)
		order.counter_bonus = progress.customer_order.reward_sekrup
	else:
		var palette: int = progress.service_seq % service.CUSTOMER_NAMES.size()
		var waiting := []
		for slot in progress.customer_slots:
			waiting.append(int(slot.get("palette_index", 0)))
		while palette in waiting:
			palette = (palette + 1) % service.CUSTOMER_NAMES.size()
		order.customer_name = service.CUSTOMER_NAMES[palette]
		visitor.arrive(order.customer_name, palette, 3)
	_spawn_service_damage()
	ui.refresh_service(service.order, progress.balance, service.status_text())
	ui.message("Mulai dengan tes fungsi di kartu pelanggan.")

func _damage_material(color: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.roughness = 0.92
	mat.metallic = 0.05
	return mat

func _damage_box(parent: Node3D, pos: Vector3, size: Vector3, color: String, rot_z := 0.0) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = pos
	node.rotation_degrees.z = rot_z
	node.material_override = _damage_material(color)
	parent.add_child(node)

func _damage_disc(parent: Node3D, pos: Vector3, radius: float, color: String) -> void:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.004
	mesh.radial_segments = 20
	node.mesh = mesh
	node.position = pos
	node.rotation_degrees.x = 90.0
	node.material_override = _damage_material(color)
	parent.add_child(node)

func _spawn_service_damage() -> void:
	var part_idx := int(service.order.get("damage_part", 0))
	if part_idx < 0 or part_idx >= clock.pieces.size():
		return
	var piece: Node3D = clock.pieces[part_idx]
	var old := piece.get_node_or_null("ServiceDamage")
	if old:
		piece.remove_child(old)
		old.queue_free()
	service_damage = Node3D.new()
	service_damage.name = "ServiceDamage"
	if service.order.fault_id == "clock_bunyi_mati":
		clock.broken_spring(service_damage)
		_sync_service_damage()
		return
	# Cari permukaan tampak depan dalam koordinat lokal, termasuk grup bersarang.
	var face := AABB()
	var local := piece.global_transform.affine_inverse()
	for mesh in piece.find_children("*", "MeshInstance3D", true, false):
		var bounds: AABB = (local * mesh.global_transform) * mesh.get_aabb()
		if bounds.size.x * bounds.size.y > face.size.x * face.size.y:
			face = bounds
	var width := clampf(minf(face.size.x, face.size.y), 0.006, 0.13)
	service_damage.position = Vector3(face.get_center().x, face.get_center().y, face.end.z + width * 0.012)
	service_damage.scale = Vector3.ONE * width * 10.0
	piece.add_child(service_damage)
	match str(service.order.get("damage_kind", "")):
		"aus":
			for i in range(5):
				_damage_box(service_damage, Vector3(i * 0.004 - 0.009, i * 0.004 - 0.009, 0), Vector3(0.032 - absf(i - 2) * 0.006, 0.002, 0.003), "674535" if i % 2 else "dcb779", -34)
		"bocor":
			for i in range(6):
				_damage_disc(service_damage, Vector3(sin(i) * 0.006, 0.019 - i * 0.007, i * 0.0003), 0.008 if i != 5 else 0.012, "243833")
			_damage_disc(service_damage, Vector3(-0.009, -0.014, 0.003), 0.003, "85ac9c")
		"kotor":
			for i in range(26):
				var spot := Vector3(cos(i * 2.4), sin(i * 2.4), 0.0) * sqrt(i) * 0.006
				_damage_disc(service_damage, spot + Vector3.BACK * i * 0.0001, 0.003 + (i % 4) * 0.001, ["34291f", "594537", "876343"][i % 3])
		"retak":
			_damage_box(service_damage, Vector3.ZERO, Vector3(0.052, 0.004, 0.004), "1c1a17", 24.0)
			_damage_box(service_damage, Vector3(0.012, -0.010, 0.001), Vector3(0.034, 0.003, 0.004), "1c1a17", -38.0)
			_damage_box(service_damage, Vector3(-0.014, 0.012, 0.001), Vector3(0.028, 0.003, 0.004), "2b2721", 64.0)
		"karat":
			var tones := ["77391e", "b66631", "4d2817", "a74b20"]
			if current_item_index == 3:
				tones = ["1b6550", "307961", "213f39", "619f83"]
			for i in range(30):
				var angle_offset := i * 2.4
				var radius := sqrt(i) * 0.005
				var spot := Vector3(cos(angle_offset), sin(angle_offset), 0) * radius
				_damage_disc(service_damage, spot + Vector3.BACK * i * 0.00012, 0.003 + 0.002 * (i % 4), tones[(i * 7) % 4])
		"gosong":
			_damage_disc(service_damage, Vector3.ZERO, 0.020, "17130f")
			_damage_disc(service_damage, Vector3(0.016, 0.008, 0.002), 0.011, "2e241a")
			_damage_box(service_damage, Vector3(-0.010, -0.014, 0.002), Vector3(0.030, 0.005, 0.004), "17130f", 18.0)
		"putus":
			_damage_box(service_damage, Vector3(-0.020, 0, 0), Vector3(0.026, 0.005, 0.005), "c86c36", 8.0)
			_damage_box(service_damage, Vector3(0.021, 0.006, 0), Vector3(0.026, 0.005, 0.005), "c86c36", -14.0)
			_damage_disc(service_damage, Vector3(-0.006, 0.001, 0.003), 0.005, "17130f")
			_damage_disc(service_damage, Vector3(0.007, 0.004, 0.003), 0.005, "17130f")
	_sync_service_damage()

func _sync_service_damage() -> void:
	if service_damage == null or service.order.is_empty():
		return
	var revealed := step >= int(service.order.get("reveal_step", 99))
	service_damage.visible = revealed and not bool(service.order.get("fix_correct", false))

func _test_feedback(passed: bool) -> void:
	if reduced:
		return
	if clock.has_method("test_response"):
		clock.test_response(passed, service.order.fault_id)

func on_service_action(action: String, arg: String) -> void:
	if service.order.is_empty() or state not in [State.READY, State.DONE] or _menu_open():
		return
	match action:
		"test":
			var result := service.run_test()
			if result == "":
				return
			_test_feedback(false)
			ui.message("Pilih dugaan atau gunakan waktu untuk menyingkirkan satu pilihan.")
			sfx.play("shutter")
		"compare":
			if not service.compare():
				ui.message("Waktu tidak cukup untuk uji pembanding.")
				return
			order_elapsed += service.order.comparison_seconds
			if service.order.get("counter", false):
				progress.customer_order.time_left = service.order.patience_left
			ui.message("Hasil pembanding menyingkirkan satu dugaan.")
			sfx.play("lock")
		"diagnose":
			if service.diagnose(arg):
				ui.message("Pilihan: %s" % service.diagnosis_label())
				sfx.play("tool")
		"sortir":
			var selected := service.candidate(service.order.diagnosis)
			if service.phase() != "perbaiki" or selected.is_empty() or progress.balance >= selected.price:
				return
			var earned := mini(16, int(selected.price) - progress.balance)
			progress.balance += earned
			ui.message("Sortir selesai, +%d Sekrup." % earned)
			sfx.play("coin")
		"fix":
			var res: Dictionary = service.apply_fix(progress.balance)
			if not bool(res.get("ok", false)):
				ui.message(str(res.get("reason", "Belum bisa diperbaiki.")))
				sfx.play("vent")
			else:
				progress.balance -= int(res.get("cost", 0))
				ui.detail.clear()
				_sync_service_damage()
				if bool(res.get("correct", false)):
					ui.message("%s selesai. Pasang lagi, lalu tes akhir." % str(res.get("label", "")))
				else:
					ui.message("%s diganti, tapi komponen itu terlihat sehat. Pasang lagi dan tes akhir." % str(res.get("label", "")))
				sfx.play("coin")
		"final_test":
			if service.phase() != "tes_akhir":
				return
			var result: Dictionary = service.settle(clean)
			_test_feedback(result.success)
			progress.settle_service(result, current_item_index, clean)
			if bool(progress.customer_order.get("accepted", false)) and int(progress.customer_order.get("item_index", -1)) == current_item_index:
				if result.success:
					var bonus := progress.complete_customer(current_item_index)
					result.counter_pay = bonus.pay
					result.counter_rep = bonus.rep
				else:
					progress.fail_customer()
				sync_customer_actor(false)
			if bool(result.get("success", false)):
				var sq_rare := found_rare_this_order or progress.rare_found.has(str(item_spec.get("id", "")))
				progress.record_side_quests(current_item_index, no_wrong_tool, order_elapsed <= _order_target_time(), sq_rare)
				progress.record_item_score(current_item_index, clean, no_wrong_tool, order_elapsed, _order_target_time(), sq_rare)
				progress.record_daily_order(clean, no_wrong_tool)
			var actor = _actor_by_name(result.customer_name) if service.order.get("counter", false) else visitor
			if actor != null:
				actor.leave(bool(result.get("success", false)))
			_sync_reputation_board()
			if bool(result.get("success", false)):
				var next := current_item_index + 1
				if next == progress.PLAYABLE_COUNT and progress.is_final_unlocked():
					ui.message("Tantangan final terbuka. Mulai dari Papan.")
				elif next < progress.PLAYABLE_COUNT and progress.is_item_unlocked(next):
					ui.message("Berikutnya: %s. Saldo bengkel %d Sekrup." % [progress.ITEMS[next], progress.balance])
				elif next < progress.PLAYABLE_COUNT:
					ui.message("Untuk membuka %s: %s" % [progress.ITEMS[next], progress.lock_label(next)])
				sfx.play("done")
			else:
				ui.message("%s Bayaran 0 Sekrup, Rep %+d." % [str(result.get("text", "")), int(result.get("rep", 0))])
				sfx.play("slip")
		"next":
			if service.active():
				return
			var next_idx := current_item_index
			if service.phase() == "selesai" and progress.item_best_stars(current_item_index) >= 2:
				for offset in range(1, progress.PLAYABLE_COUNT):
					var idx := (current_item_index + offset) % progress.PLAYABLE_COUNT
					if progress.is_item_unlocked(idx):
						next_idx = idx
						break
			final_active = false
			load_item(next_idx)
			progress.save()
			return
	ui.refresh()
	ui.refresh_service(service.order, progress.balance, service.status_text())
	update_job()
	progress.save()

func expire_service_order() -> void:
	var result: Dictionary = service.expire()
	progress.settle_service(result, current_item_index, clean)
	if bool(progress.customer_order.get("accepted", false)) and int(progress.customer_order.get("item_index", -1)) == current_item_index:
		progress.fail_customer()
		sync_customer_actor(false)
	var actor = _actor_by_name(result.customer_name) if service.order.get("counter", false) else visitor
	if actor != null:
		actor.leave(false)
	_sync_reputation_board()
	state = State.DONE
	ui.guide = false
	ui.quest.subtitle.text = "Waktu habis"
	ui.message(str(result.get("text", "")))
	sfx.play("slip")
	ui.refresh()
	ui.refresh_service(service.order, progress.balance, service.status_text())
	progress.save()

func next_mode() -> void:
	camera.switch((camera.mode + 1) % 3)
	show_mode()

func show_mode() -> void:
	ui.set_mode(camera.mode, camera.NAMES[camera.mode], state not in [State.READY, State.DONE])
	if state in [State.READY, State.DONE]:
		hand.equip(tool, not _is_rotary(), _grip_offset())

func orbit(delta: Vector2) -> void:
	if state in [State.READY, State.DONE]:
		camera.drag(delta)

func pinch_zoom(factor: float) -> void:
	if _menu_open():
		return
	if state in [State.READY, State.DONE, State.HOLD]:
		camera.zoom_by(factor)

func begin() -> void:
	if _menu_open():
		return
	if not service.order.is_empty() and not service.active():
		return
	if service.active():
		if service.phase() == "bongkar" and service.order.diagnosis == "":
			ui.message("Pilih dugaan di kartu servis sebelum bongkar.")
			return
		if service.phase() == "tes":
			ui.message("Tes fungsi dulu dari kartu order, biar tahu gejalanya.")
			sfx.play("vent")
			return
		if service.phase() == "perbaiki":
			ui.message("Komponen sudah terbuka. Pilih dugaan dan perbaiki dari kartu order.")
			sfx.play("vent")
			return
		if service.phase() == "tes_akhir":
			ui.message("Jalankan tes akhir dari kartu order.")
			return
	if state == State.DONE:
		step = 0
		clean = true
		no_wrong_tool = true
		protected_once = false
		fragile_protected_once = false
		order_elapsed = 0.0
		found_rare_this_order = false
		item_flags = {}
		ui.message("")
		update_job()
		return
	if state != State.READY:
		return
	if ui.broken:
		ui.open_menu()
		return
	var pre_ps := _current_part_spec()
	var pre_special := str(pre_ps.get("special", ""))
	if pre_special == "thermal_safe" and clock.has_method("is_cooled") and not clock.is_cooled():
		var hot_name := "Nozzle printer 3D" if str(item_spec.get("id", "")) == "printer3d" else "Elemen setrika"
		ui.message("%s masih panas! Tunggu indikator suhu berubah hijau." % hot_name)
		sfx.play("vent")
		return
	var gate_msg := _gate_block(pre_ps)
	if gate_msg != "":
		ui.message(gate_msg)
		sfx.play("vent")
		return
	held = true
	elapsed = 0
	fraction = 0
	angle = 0
	last_tick = 0
	manual = false
	state = State.FOCUS
	show_mode()
	ui.store.disabled = true
	ui.board.disabled = true
	if ui.skill_button:
		ui.skill_button.disabled = true
	ui.message("")
	camera.stop_drag()
	camera.focus_point = mounting[part].origin
	camera.large = _is_large()
	camera.reduced = reduced
	camera.turn_phase = 0.0
	if _is_heavy() and progress.workshop_level >= 4:
		$Workshop.crane_assist(true)
	original = clock.pieces[part].global_transform
	hand.equip(tool, not _is_rotary(), _grip_offset())
	var half := ORDER.size() / 2
	if not _is_rotary():
		ui.hint.text = "Tetap tahan"
	else:
		ui.hint.text = "Tahan atau putar ke kiri" if step < half else "Tahan atau putar ke kanan"
	var duration := 0.52 + 0.24 * absf(wrapf(camera.yaw, -PI, PI))
	await camera.zoom(1, duration)
	if not held:
		rollback()
		return
	state = State.HOLD
	var ps := _current_part_spec()
	var special := str(ps.get("special", ""))
	if not valid_tool():
		no_wrong_tool = false
		_sync_side_hud()
		sfx.play("slip")
		if str(ps.get("wrong_msg", "")) != "":
			ui.message(str(ps.get("wrong_msg", "")))
		elif special == "sharp_blade":
			ui.message("Pisau blender tajam! Gunakan alat tepat agar tidak tergores.")
		elif special == "swollen_battery" or special == "safe_battery_tab":
			ui.message("Bahaya baterai kembung! Jangan tusuk dengan logam, pakai Tangan!")
		elif special == "flex_latch":
			ui.message("Pengunci ZIF rapuh! Pakai Tangan (alat plastik), bukan logam.")
		elif special == "scratch_guard":
			ui.message("Hati-hati bodi gitar bisa tergores! Ganti ke alat tepat.")
		elif _is_fragile():
			ui.message("Komponen rapuh! Alat salah cepat merusak. Lepaskan segera.")
		else:
			ui.message("Alat salah. Lepaskan sekarang agar komponen tidak rusak.")
	elif special in ["vent_gas", "blower_clean", "hot_pull_filament"] and step < half:
		sfx.play("vent")
	elif special == "photo_wires":
		ui.trigger_shutter_flash()
		sfx.play("shutter")
		item_flags["wires_photographed"] = true
		clock.apply_step_visuals(step, item_flags)
	elif special == "log_pickup_wires" and step < half:
		sfx.play("lock")
		item_flags["pickup_logged"] = true
		clock.apply_step_visuals(step, item_flags)
	elif special == "tag_wires" and step < half:
		sfx.play("lock")
		item_flags["wires_tagged"] = true
		clock.apply_step_visuals(step, item_flags)
	elif not _is_rotary():
		sfx.play("lift")

func release() -> void:
	held = false
	if state == State.HOLD:
		ui.message("")
		rollback()

func turn(screen_angle: float) -> void:
	if state != State.HOLD or not _is_rotary() or not valid_tool():
		return
	var half := ORDER.size() / 2
	var advance := screen_angle * (-1 if step < half else 1)
	if not manual and absf(advance) < 0.012:
		return
	manual = true
	fraction = clampf(fraction + (advance * progress.manual_turn_multiplier()) / TAU, 0.0, 1.0)

func raised() -> Transform3D:
	var lift: Vector3 = _current_part_spec().get("lift_offset", Vector3(0, 0, 0.036 if _is_large() else 0.012))
	return mounting[part].translated_local(lift)

func _process(delta: float) -> void:
	if state == State.HOLD:
		work(delta)
	if state != State.DONE and not _menu_open() and service.phase() != "tes":
		order_elapsed += delta
		if final_active:
			final_elapsed += delta
		side_ui_accum += delta
		if side_ui_accum >= 0.25:
			side_ui_accum = 0.0
			_sync_side_hud()
	if service.active() and not _menu_open():
		var expired := service.tick(delta)
		var guest = _actor_by_name(service.order.customer_name) if service.order.get("counter", false) else visitor
		if guest:
			guest.impatient = service.patience_ratio() < 0.25
		if service.order.get("counter", false):
			progress.customer_order.time_left = service.order.patience_left
		if expired and state in [State.READY, State.DONE]:
			expire_service_order()
		else:
			service_ui_accum += delta
			if service_ui_accum >= 0.25:
				service_ui_accum = 0.0
				ui.update_service_patience(service.order)
	if service.order.is_empty() and progress.workshop_level >= 2 and not progress.customer_order.is_empty():
		if bool(progress.customer_order.get("accepted", false)) and not _menu_open():
			progress.tick_customer(delta)
			if progress.is_customer_expired():
				fail_active_customer()
			else:
				customer_ui_accum += delta
				if customer_ui_accum >= 0.25:
					customer_ui_accum = 0.0
					ui.refresh_customer()
	camera.update_view(delta)
	pose()
	point_at_part()

func pose() -> void:
	var piece: Node3D = clock.pieces[part]
	var bp: Vector3 = hand.body.global_position
	var spine_y := clampf(camera.global_position.y, bp.y + 0.90, bp.y + 1.62)
	var spine_point := Vector3(bp.x, spine_y, bp.z)
	var cam_clear: bool = camera.global_position.distance_to(spine_point) > 0.42
	var outside: bool = camera.blend.x > 0.45 and camera.focus < 0.46 and cam_clear
	hand.body.visible = outside
	for glove in [hand.pinch, hand.palm]:
		glove.get_node("Manset/Lengan").visible = not outside
	var parked := Transform3D(Basis(Vector3.UP, 0.44), Vector3(0.16, 0.085, 0.15))
	var half := ORDER.size() / 2
	if state in [State.READY, State.DONE]:
		hand.visible = outside
		if outside:
			hand.approach = 0
			hand.follow(parked, 0)
			hand.connect_arm()
		return
	if state == State.FOCUS:
		if step >= half and valid_tool():
			piece.global_transform = transfer(original, raised(), camera.focus)
		hand.approach = (1.0 - camera.focus) * 0.05
		hand.follow(parked.interpolate_with(piece.global_transform, camera.focus), 0)
	elif state == State.RETURN:
		hand.approach = (1.0 - camera.focus) * 0.06
		hand.follow(parked.interpolate_with(original, camera.focus), 0)
	else:
		hand.approach = 0
		hand.follow(piece.global_transform, angle)
	hand.connect_arm()

func work(delta: float) -> void:
	elapsed += delta
	var valid := valid_tool()
	var wrong_limit: float = progress.wrong_tool_limit(_is_fragile())
	if not manual:
		fraction = minf(elapsed / (progress.duration(tool, _is_heavy()) if valid else wrong_limit), 1)
	ui.fraction = fraction
	var half := ORDER.size() / 2
	if valid:
		var piece: Node3D = clock.pieces[part]
		var t := fraction if step < half else 1.0 - fraction
		var rotary := _is_rotary()
		piece.global_transform = mounting[part].interpolate_with(raised(), t if rotary else smoothstep(0, 1, t))
		if rotary:
			angle = TAU * fraction * (1 if step < half else -1)
			piece.rotate_object_local(Vector3.BACK, angle)
			if int(fraction * 5) > last_tick:
				last_tick = int(fraction * 5)
				sfx.play("turn")
		camera.turn_phase = fraction
	if fraction < 1:
		return
	if valid:
		move_piece()
		return
	if _is_fragile() and progress.has_skill("fragile_guard") and not fragile_protected_once:
		fragile_protected_once = true
		ui.message("Skill Pelindung Rapuh mencegah kerusakan! Ganti alat.")
	elif progress.owned.has("care") and not protected_once:
		protected_once = true
		ui.message("Presisi mencegah kerusakan. Ganti alat.")
	else:
		clean = false
		ui.broken = true
		ui.message("Komponen rusak. Buka toko untuk membeli pengganti.")
	sfx.play("slip")
	rollback()

func transfer(a: Transform3D, b: Transform3D, t: float) -> Transform3D:
	var path := a.interpolate_with(b, t)
	path.origin += Vector3(0, 0.05, 0.08) * sin(PI * t)
	return path

func move_piece() -> void:
	state = State.MOVE
	ui.guide = false
	var piece: Node3D = clock.pieces[part]
	var ps := _current_part_spec()
	var half := ORDER.size() / 2
	var remove := step < half
	if remove:
		var slot_pos: Vector3 = ps.get("slot", Vector3(-0.39, 0.017, 0.04))
		var slot_rot: Vector3 = ps.get("slot_rot", Vector3(-PI / 2, 0, 0))
		var slot := Transform3D(Basis.from_euler(slot_rot), slot_pos)
		var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_method(func(t: float):
			piece.global_transform = transfer(raised(), slot, t)
			camera.track_point = piece.global_position
			camera.tracking = t
		, 0.0, 1.0, 0.64)
		await tween.finished
		piece.global_transform = slot
	else:
		piece.global_transform = mounting[part]
	original = piece.global_transform
	sfx.play("tray" if remove and not _is_large() else "lock")
	step += 1
	progress.record_daily_step()
	var set_flag := str(ps.get("sets_flag", ""))
	if remove and set_flag != "":
		item_flags[set_flag] = true
	var clear_flag := str(ps.get("clears_flag", ""))
	if not remove and clear_flag != "":
		item_flags[clear_flag] = false
	clock.apply_step_visuals(step, item_flags)
	# Challenge feedback messages & hidden rare component discovery when inner core is opened cleanly!
	var special := str(ps.get("special", ""))
	var custom_msg := str(ps.get("msg_remove" if remove else "msg_install", ""))
	if custom_msg != "":
		ui.message(custom_msg)
	elif remove and special == "vent_gas":
		ui.message("Gas dikosongkan. Kunci pengaman sebelum buka pelindung.")
	elif remove and special == "safety_lock":
		ui.message("Pengaman terkunci. Pelindung angin aman diangkat.")
	elif remove and special == "clean_rust":
		ui.message("Kerak karat bersih tanpa merusak kontak kuningan.")
	elif remove and special == "photo_wires":
		ui.message("Foto kabel tersimpan: Merah · Kuning · Biru.")
	elif not remove and special == "photo_wires":
		ui.message("Urutan kabel cocok dengan foto: Merah · Kuning · Biru.")
	elif remove and special == "fragile_clip":
		ui.message("Klip rapuh dilepas utuh tanpa patah.")
	elif remove and special == "cool_down":
		ui.message("Termostat dimatikan. Indikator suhu mendingin menuju hijau aman.")
	elif remove and special == "fit_blade_guard":
		ui.message("Sarung pengaman terpasang di pisau tajam! Unit pisau aman diangkat.")
	elif remove and special == "sharp_blade":
		ui.message("Unit pisau tajam diangkat aman dengan sarung pengaman.")
	elif remove and special == "tag_wires":
		ui.message("Label warna 1·2·3 terpasang pada kabel mirip sebelum dicabut.")
	elif not remove and special == "tag_wires":
		ui.message("Kabel sensor terpasang kembali sesuai label 1·2·3.")
	elif remove and special == "sort_pins_1":
		ui.message("Pin & pegas #1–#2 tersusun rapi di nampan bernomor.")
	elif remove and special == "sort_pins_2":
		ui.message("Pin & pegas #3–#4 tersusun rapi di nampan bernomor.")
	elif not remove and special == "sync_timing":
		ui.message("Timing jarum dan sekoci sinkron tepat (indikator hijau)!")
	elif remove and special == "measure_chain":
		ui.message("Tegangan rantai terukur tepat (hijau). Pelindung & gir aman dibuka.")
	elif remove and special == "scratch_guard":
		ui.message("Pickguard terangkat mulus tanpa menggores pernis bodi gitar.")
	elif remove and special == "log_pickup_wires":
		ui.message("Urutan kabel pickup dicatat: Merah · Kuning · Biru.")
	elif not remove and special == "log_pickup_wires":
		ui.message("Kabel pickup disolder ulang sesuai catatan M·K·B.")
	elif remove and special == "prop_cw":
		ui.message("Baling-baling CW (Merah) ditandai agar tidak tertukar.")
	elif remove and special == "prop_ccw":
		ui.message("Baling-baling CCW (Teal) ditandai berlawanan arah.")
	elif remove and special == "no_touch_lens":
		ui.message("Lensa diangkat dari tepi tanpa menyentuh permukaan kaca.")
	elif remove and special == "blower_clean":
		ui.message("Debu sensor bersih dengan blower tanpa kontak jari!")
	elif remove and special == "map_screws":
		ui.message("Baut beda panjang dipetakan di papan magnetik.")
	elif remove and special == "thermal_paste":
		ui.message("Pasta termal kering dibersihkan dari permukaan APU.")
	elif not remove and special == "thermal_paste":
		ui.message("Pasta termal baru dioles rata di atas chip konsol.")
	elif remove and special == "flex_latch":
		ui.message("Pengunci ZIF kabel fleksibel terbuka aman pakai alat plastik.")
	elif remove and special == "safe_battery_tab":
		ui.message("Tab perekat ditarik aman! Jalur angkat baterai kembung terbuka.")
	elif remove and special == "swollen_battery":
		ui.message("Baterai kembung diangkat aman tanpa tertusuk.")
	elif remove and special == "clear_magnetic_area":
		ui.message("Area kerja bebas sekrup lepas sebelum membuka magnet kuat.")
	elif remove and special == "strong_magnet":
		ui.message("Driver neodymium diangkat lurus tanpa menarik baut di meja.")
	elif remove and special == "hotswap_switch":
		ui.message("Switch hot-swap tercabut lurus dari soket PCB.")
	elif remove and special == "straighten_pins":
		ui.message("Pin tembaga bengkok diluruskan perlahan tanpa patah!")
	elif remove and special == "hot_pull_filament":
		ui.message("Filamen macet ditarik saat panas! Tunggu indikator nozzle mendingin ke hijau.")
	if step == half and clean:
		var item_id := str(item_spec.get("id", ""))
		var rare := progress.discover_rare(item_id)
		found_rare_this_order = true
		if not rare.is_empty():
			$Workshop.apply_rare_display(progress.rare_found)
			ui.message("Komponen langka ditemukan & dipajang: %s (+%d Sekrup)!" % [rare["name"], rare["bonus"]])
			sfx.play("coin")
	_sync_side_hud()
	if service.active():
		if step == half:
			service.set_phase("perbaiki")
			_sync_service_damage()
			ui.inspect_part(service_damage.get_parent(), service_damage, service.order.evidence)
			ui.refresh_service(service.order, progress.balance, service.status_text())
			ui.message("Komponen terbuka. Kerusakan terlihat, cocokkan dengan dugaanmu.")
			sfx.play("lock")
		if step == ORDER.size():
			service.set_phase("tes_akhir")
			ui.refresh_service(service.order, progress.balance, service.status_text())
			ui.message("Terpasang lagi. Tes akhir di depan pelanggan.")
		progress.save()
		return_home()
		return
	if step == ORDER.size():
		var next_idx := current_item_index + 1
		var was_next_unlocked: bool = next_idx < progress.PLAYABLE_COUNT and progress.is_item_unlocked(next_idx)
		var base_pay := int(item_spec.get("base_pay", 65))
		var base_xp := int(item_spec.get("base_xp", 100))
		var pay := progress.finish(clean, current_item_index, base_pay, base_xp)
		var under_time := order_elapsed <= _order_target_time()
		var sq_rare := found_rare_this_order or (clean and progress.rare_found.has(str(item_spec.get("id", ""))))
		var side_res := progress.record_side_quests(current_item_index, no_wrong_tool, under_time, sq_rare)
		var score_res := progress.record_item_score(current_item_index, clean, no_wrong_tool, order_elapsed, _order_target_time(), sq_rare)
		progress.record_daily_order(clean, no_wrong_tool)
		var finishing = _actor_by_name(str(progress.customer_order.get("customer_name", "")))
		var cust := progress.complete_customer(current_item_index)
		var unlocked_now := next_idx < progress.PLAYABLE_COUNT and not was_next_unlocked and progress.is_item_unlocked(next_idx)
		if final_active:
			final_clean = final_clean and clean
			final_stage += 1
			if final_stage < progress.FINAL_GAUNTLET.size():
				var next_final_item: int = progress.FINAL_GAUNTLET[final_stage]
				ui.message("Ronde %d/%d selesai! Lanjut ke %s..." % [final_stage, progress.FINAL_GAUNTLET.size(), progress.ITEMS[next_final_item]])
				_sync_reputation_board()
				sfx.play("done")
				progress.save()
				await return_home()
				load_item(next_final_item)
				return
			else:
				final_active = false
				var final_res := progress.complete_final_challenge(final_clean, final_elapsed)
				_sync_reputation_board()
				sfx.play("done")
				progress.save()
				await return_home()
				ui.open_ending(final_res)
				return
		var extra := ""
		if not cust.is_empty():
			if finishing != null:
				finishing.leave(true)
			sync_customer_actor(false)
			if bool(cust["on_time"]):
				extra = "Pesanan %s tepat waktu! +%d Sekrup · +%d Rep" % [cust["customer_name"], cust["pay"], cust["rep"]]
			else:
				extra = "Pesanan %s selesai (+%d Sekrup, terlambat)" % [cust["customer_name"], cust["pay"]]
		elif current_item_index == progress.PLAYABLE_COUNT - 1 and progress.is_final_unlocked():
			extra = "Tantangan Final terbuka di papan quest!"
		elif unlocked_now:
			extra = "%s terbuka di papan quest" % progress.ITEMS[next_idx]
		elif bool(score_res.get("is_new_best", false)):
			extra = "Rekor baru: %d poin!" % int(score_res.get("score", 0))
		elif int(side_res["bonus_sekrup"]) > 0 or int(side_res["bonus_stars"]) > 0:
			extra = "Sampingan +%d Sekrup%s" % [
				int(side_res["bonus_sekrup"]),
				(" · +%d★" % int(side_res["bonus_stars"])) if int(side_res["bonus_stars"]) > 0 else ""
			]
		else:
			extra = "Reputasi +%d" % (2 if clean else 1)
		ui.message("Selesai   /   +%d Sekrup   /   %d bintang   /   %s" % [pay + int(side_res["bonus_sekrup"]), 3 if clean else 1, extra])
		_sync_reputation_board()
		sfx.play("done")
	progress.save()
	return_home()

func rollback() -> void:
	state = State.MOVE
	var piece: Node3D = clock.pieces[part]
	var current := piece.global_transform
	var previous := angle
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(func(t: float):
		angle = previous * (1 - t)
		piece.global_transform = current.interpolate_with(original, t)
	, 0.0, 1.0, 0.21)
	await tween.finished
	piece.global_transform = original
	return_home()

func return_home() -> void:
	state = State.RETURN
	$Workshop.crane_assist(false)
	ui.guide = false
	ui.fraction = 0
	await camera.zoom(0, 0.62 + 0.2 * absf(wrapf(camera.yaw, -PI, PI)))
	camera.tracking = 0.0
	camera.update_view(0)
	update_job()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST] and is_node_ready():
		progress.save()
		if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
			gesture.cancel()
			release()

func point_at_part() -> void:
	var pos := mounting[part].origin
	var distance: float = camera.global_position.distance_to(pos)
	var scale_factor := clampf(0.48 / maxf(distance, 0.12), 0.75, 2.4)
	ui.front_visible = camera.position.z > pos.z
	ui.point(camera.unproject_position(pos), scale_factor)

func valid_tool() -> bool:
	var ps := _current_part_spec()
	var req := int(ps.get("tool", REQUIRED[part]))
	var alt := int(ps.get("alt_tool", -1))
	if tool == req:
		return true
	if alt >= 0 and tool == alt:
		if alt == 3 and not progress.owned.has("pliers"):
			return false
		return true
	return false
