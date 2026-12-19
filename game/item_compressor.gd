extends "res://game/item_base.gd"

# Item 31: Kompresor udara (Tingkat 4 - Industri)
# Skala metrik: 46 cm x 34 cm x 24 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Tangki bertekanan 120 PSI (LED merah) — buka katup buang dan tunggu tekanan turun ke 0 PSI (hijau) sebelum melepas fitting!

var pressure_level := 1.0
var bleeding_active := false
var pressure_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Kaki karet + tangki silinder merah horizontal (y = 0.00 .. 0.16).
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			box(self, Vector3(sx * 0.15, 0.012, sz * 0.068), Vector3(0.038, 0.024, 0.036), INK)
	disc(self, Vector3(0, 0.095, 0), 0.078, 0.40, RED, Vector3(0, 0, 90))
	for sx in [-1, 1]:
		disc(self, Vector3(sx * 0.20, 0.095, 0), 0.072, 0.014, RED, Vector3(0, 0, 90))
	# Dudukan pelat atas tangki + motor penggerak kiri.
	box(self, Vector3(0, 0.178, 0), Vector3(0.32, 0.014, 0.14), DARK_METAL)
	disc(self, Vector3(-0.085, 0.232, 0), 0.046, 0.115, DARK_METAL, Vector3(0, 0, 90))
	# Blok silinder kompresor kanan.
	box(self, Vector3(0.085, 0.228, 0), Vector3(0.088, 0.082, 0.088), STEEL)
	for i in range(4):
		box(self, Vector3(0.085, 0.202 + i * 0.016, 0), Vector3(0.098, 0.005, 0.098), DARK_METAL)
	# Manometer tekanan + lampu status 120 PSI -> 0 PSI.
	disc(self, Vector3(-0.015, 0.215, 0.074), 0.022, 0.010, IVORY)
	rim(self, Vector3(-0.015, 0.215, 0.079), 0.022, 0.003, CHROME)
	var led := disc(self, Vector3(-0.015, 0.215, 0.082), 0.009, 0.004, RED)
	pressure_led_mat = StandardMaterial3D.new()
	pressure_led_mat.albedo_color = Color("e83a2c")
	pressure_led_mat.emission_enabled = true
	pressure_led_mat.emission = Color("e83a2c")
	pressure_led_mat.emission_energy_multiplier = 1.1
	led.material_override = pressure_led_mat

	# Komponen langka: Katup Reed Baja Pegas di puncak silinder.
	make_rare_accent(self, Vector3(0.085, 0.270, 0), 0.012, "KatupReedBajaPegas")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Katup buang tekanan tangki (buka dulu!)
	var drain_valve := group(self, "KatupBuangTangki", Vector3(0.155, 0.095, 0.082))
	disc(drain_valve, Vector3.ZERO, 0.012, 0.018, BRASS)
	box(drain_valve, Vector3(0, 0, 0.012), Vector3(0.032, 0.008, 0.008), WIRE_Y)
	pieces.append(drain_valve)

	# 1: Fitting selang kuningan bertekanan
	var fitting := group(self, "FittingKuningan", Vector3(0.025, 0.215, 0.056))
	disc(fitting, Vector3.ZERO, 0.012, 0.026, BRASS)
	disc(fitting, Vector3(0, 0, 0.014), 0.008, 0.014, GOLD)
	pieces.append(fitting)

	# 2: Pelindung sabuk kipas
	var guard := group(self, "PelindungSabuk", Vector3(0.0, 0.232, -0.074))
	box(guard, Vector3.ZERO, Vector3(0.24, 0.105, 0.022), WIRE_Y)
	box(guard, Vector3(0, 0, -0.008), Vector3(0.22, 0.088, 0.010), DARK_METAL)
	pieces.append(guard)

	# 3: Filter udara masuk
	var air_filter := group(self, "FilterUdaraKompresor", Vector3(0.152, 0.285, 0))
	disc(air_filter, Vector3.ZERO, 0.026, 0.038, INK, Vector3(0, 0, 90))
	rim(air_filter, Vector3(0.018, 0, 0), 0.024, 0.004, CHROME, Vector3(0, 0, 90))
	pieces.append(air_filter)

	# 4: Kepala silinder kompresor
	var cyl_head := group(self, "KepalaKompresor", Vector3(0.085, 0.294, 0))
	box(cyl_head, Vector3.ZERO, Vector3(0.094, 0.032, 0.094), CHROME)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			disc(cyl_head, Vector3(sx * 0.036, 0.018, sz * 0.036), 0.006, 0.008, STEEL, Vector3.ZERO)
	pieces.append(cyl_head)

	# 5: Pelat katup reed (presisi & tipis)
	var reed := group(self, "PelatKatupReed", Vector3(0.085, 0.274, 0))
	box(reed, Vector3.ZERO, Vector3(0.082, 0.006, 0.082), BRASS)
	box(reed, Vector3(0, 0.004, 0), Vector3(0.044, 0.003, 0.018), CHROME)
	pieces.append(reed)

	add_finish(20.0)
	_refresh_pressure_visuals()

func _process(delta: float) -> void:
	if bleeding_active and pressure_level > 0.0:
		pressure_level = maxf(0.0, pressure_level - delta / 1.1)
		_refresh_pressure_visuals()

func is_depressurized() -> bool:
	return pressure_level <= 0.05

func gate_open(step_idx: int, part_idx: int) -> bool:
	if part_idx == 0 or step_idx >= 6:
		return true
	return is_depressurized()

func gate_message(_step_idx: int, _part_idx: int) -> String:
	return "Tangki masih bertekanan! Tunggu manometer turun ke 0 PSI (hijau)."

func _refresh_pressure_visuals() -> void:
	if pressure_led_mat:
		var col: Color
		if pressure_level > 0.55:
			col = Color("e83a2c")
		elif pressure_level > 0.05:
			col = Color("f0a830")
		else:
			col = Color(SAFE_GREEN)
		pressure_led_mat.albedo_color = col
		pressure_led_mat.emission = col

func apply_step_visuals(step: int, _flags: Dictionary) -> void:
	if step == 0:
		pressure_level = 1.0
		bleeding_active = false
	elif step >= 1:
		bleeding_active = true
	_refresh_pressure_visuals()

func get_spec() -> Dictionary:
	return {
		"id": "compressor",
		"index": 30,
		"name": "Kompresor udara",
		"icon": "compressor",
		"tier": 4,
		"base_pay": 610,
		"base_xp": 480,
		"target_time": 84.0,
		"camera_center": Vector3(0.0, 0.165, 0.0),
		"camera_zoom": 1.24,
		"challenge": "Buang seluruh tekanan tangki 120 PSI sampai manometer 0 PSI (hijau) sebelum membuka fitting.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Katup buang tekanan",
				"material": "120 PSI ke 0 PSI dulu!",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan · Katup buang",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.020),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.46, 0.016, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "compressor",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Buang tekanan",
				"verb_install": "Tutup katup",
				"special": "vent_gas",
				"sets_flag": "tank_depressurized",
				"msg_remove": "Udara terbuang! Tunggu indikator tekanan tangki jadi hijau (0 PSI)."
			},
			{
				"name": "Fitting selang kuningan",
				"material": "Buka hanya saat 0 PSI",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci pas 17 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.024),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.40, 0.016, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas fitting",
				"verb_install": "Kencangkan fitting",
				"special": "brass_fitting",
				"needs_flag": "tank_depressurized"
			},
			{
				"name": "Pelindung sabuk kipas",
				"material": "Pelat baja pengaman",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Obeng PH1 · 4 baut",
				"rotary": true,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0.032, -0.044),
				"grip_offset": Vector3(0.06, 0, 0),
				"slot": Vector3(0.46, 0.020, -0.10),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "compressor",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka pelindung",
				"verb_install": "Pasang pelindung",
				"special": "belt_guard"
			},
			{
				"name": "Filter udara masuk",
				"material": "Elemen saring debu",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan bersarung",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0.034, 0, 0),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.44, 0.026, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "compressor",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Putar filter",
				"verb_install": "Pasang filter",
				"special": "air_filter"
			},
			{
				"name": "Kepala silinder kompresor",
				"material": "Aluminium bersirip · Berat",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci sok 12 mm / Crane",
				"rotary": true,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0.056, 0),
				"grip_offset": Vector3(0.044, 0, 0),
				"slot": Vector3(0.42, 0.022, 0.10),
				"slot_rot": Vector3.ZERO,
				"icon": "compressor",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Angkat kepala",
				"verb_install": "Pasang kepala",
				"special": "comp_head"
			},
			{
				"name": "Pelat katup reed",
				"material": "Baja pegas tipis · Rapuh",
				"tool": 1,
				"alt_tool": 2,
				"tool_label": "Alat presisi / Tangan",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.036, 0),
				"grip_offset": Vector3(0.034, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.10),
				"slot_rot": Vector3.ZERO,
				"icon": "compressor",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat katup",
				"verb_install": "Pasang katup",
				"special": "reed_valve",
				"wrong_msg": "Lidah katup reed sangat tipis! Jangan dipaksa dengan alat besar."
			}
		]
	}
