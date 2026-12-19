extends "res://game/item_base.gd"

# Item 27: Radiator mobil (Tingkat 3 - Kendaraan)
# Skala metrik: 42 cm x 30 cm x 14 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Sistem mulai panas & bertekanan (LED merah) — buang tekanan dulu dan tunggu suhu turun ke hijau sebelum buka tutup & selang!

var heat_level := 1.0
var cooling_active := false
var temp_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Tangki bawah & rangka radiator mobil berdiri stabil di meja (y = 0.00 .. 0.28).
	box(self, Vector3(0, 0.016, 0), Vector3(0.40, 0.032, 0.082), INK)
	box(self, Vector3(0, 0.258, 0), Vector3(0.40, 0.032, 0.082), INK)
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.192, 0.138, 0), Vector3(0.018, 0.214, 0.072), DARK_METAL)
	# Kisi sirip pendingin aluminium di tengah.
	box(self, Vector3(0, 0.138, -0.004), Vector3(0.365, 0.210, 0.044), STEEL)
	for i in range(9):
		box(self, Vector3(0, 0.048 + i * 0.022, 0.019), Vector3(0.358, 0.004, 0.006), CHROME)
	# Indikator suhu & tekanan di sudut kiri atas (Merah 95°C -> Kuning -> Hijau 35°C!).
	var led := disc(self, Vector3(-0.145, 0.260, 0.044), 0.010, 0.006, RED)
	temp_led_mat = StandardMaterial3D.new()
	temp_led_mat.albedo_color = Color("e83a2c")
	temp_led_mat.emission_enabled = true
	temp_led_mat.emission = Color("e83a2c")
	temp_led_mat.emission_energy_multiplier = 1.1
	led.material_override = temp_led_mat

	# Komponen langka: Sirip Tembaga Murni di balik selubung kipas.
	make_rare_accent(self, Vector3(-0.08, 0.138, 0.022), 0.013, "SiripTembagaMurni")

	# --- 5 Komponen Lepas Pasang ---
	# 0: Katup buang tekanan & penguras (buka dulu agar tekanan hilang & radiator mendingin!)
	var bleed := group(self, "KatupBuangTekanan", Vector3(-0.155, 0.018, 0.046))
	disc(bleed, Vector3.ZERO, 0.011, 0.014, BRASS)
	box(bleed, Vector3(0, 0, 0.009), Vector3(0.024, 0.006, 0.006), RED)
	pieces.append(bleed)

	# 1: Tutup radiator 1.1 bar (hanya aman dibuka saat dingin!)
	var cap := group(self, "TutupRadiator", Vector3(0.125, 0.282, 0))
	disc(cap, Vector3(0, 0, 0), 0.026, 0.014, CHROME, Vector3.ZERO)
	box(cap, Vector3(0, 0.005, 0), Vector3(0.062, 0.006, 0.016), CHROME)
	disc(cap, Vector3(0, 0.009, 0), 0.014, 0.003, WIRE_Y, Vector3.ZERO)
	pieces.append(cap)

	# 2: Klem selang radiator atas
	var clamp_ring := group(self, "KlemSelangAtas", Vector3(-0.115, 0.245, 0.052))
	rim(clamp_ring, Vector3.ZERO, 0.022, 0.0045, STEEL)
	box(clamp_ring, Vector3(0, 0.024, 0), Vector3(0.014, 0.010, 0.010), BRASS)
	pieces.append(clamp_ring)

	# 3: Selang karet radiator atas
	var hose := group(self, "SelangRadiatorAtas", Vector3(-0.115, 0.245, 0.072))
	disc(hose, Vector3(0, 0, 0), 0.020, 0.068, INK)
	pieces.append(hose)

	# 4: Kipas & selubung pendingin
	var fan_shroud := group(self, "KipasRadiator", Vector3(0.02, 0.138, 0.036))
	box(fan_shroud, Vector3(0, 0, 0), Vector3(0.24, 0.19, 0.016), DARK_METAL)
	disc(fan_shroud, Vector3(0, 0, 0.006), 0.078, 0.010, INK)
	for i in range(5):
		var a := i * TAU / 5.0
		box(fan_shroud, Vector3(cos(a) * 0.042, sin(a) * 0.042, 0.012), Vector3(0.058, 0.016, 0.005), TEAL, Vector3(0, 0, rad_to_deg(a)))
	pieces.append(fan_shroud)

	add_finish(20.0)
	_refresh_temp_visuals()

func _process(delta: float) -> void:
	if cooling_active and heat_level > 0.0:
		heat_level = maxf(0.0, heat_level - delta / 1.15)
		_refresh_temp_visuals()

func is_cooled() -> bool:
	return heat_level <= 0.05

func gate_open(step_idx: int, part_idx: int) -> bool:
	if part_idx == 0:
		return true
	if step_idx >= 5:
		return true
	return is_cooled()

func gate_message(_step_idx: int, _part_idx: int) -> String:
	return "Radiator masih panas & bertekanan! Tunggu indikator suhu berubah hijau."

func _refresh_temp_visuals() -> void:
	if temp_led_mat:
		var col: Color
		if heat_level > 0.55:
			col = Color("e83a2c")
		elif heat_level > 0.05:
			col = Color("f0a830")
		else:
			col = Color(SAFE_GREEN)
		temp_led_mat.albedo_color = col
		temp_led_mat.emission = col

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	if step == 0:
		heat_level = 1.0
		cooling_active = false
		flags["radiator_cooled"] = false
	elif step >= 1:
		cooling_active = true
		flags["radiator_cooled"] = is_cooled()
	_refresh_temp_visuals()

func get_spec() -> Dictionary:
	return {
		"id": "radiator",
		"index": 26,
		"name": "Radiator mobil",
		"icon": "radiator",
		"tier": 3,
		"base_pay": 450,
		"base_xp": 390,
		"target_time": 68.0,
		"camera_center": Vector3(0.0, 0.145, 0.0),
		"camera_zoom": 1.18,
		"challenge": "Buang tekanan lewat katup dan tunggu indikator suhu jadi hijau sebelum membuka tutup & selang.",
		"order": [0, 1, 2, 3, 4, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Katup buang tekanan",
				"material": "Buang tekanan & dinginkan!",
				"tool": 2,
				"alt_tool": 0,
				"tool_label": "Tangan · Katup buang",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.44, 0.016, -0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "radiator",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buang tekanan",
				"verb_install": "Tutup katup",
				"special": "vent_gas",
				"sets_flag": "pressure_bled",
				"msg_remove": "Tekanan dibuang! Tunggu indikator suhu radiator mendingin ke hijau."
			},
			{
				"name": "Tutup radiator 1.1 bar",
				"material": "Buka hanya saat dingin",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan bersarung",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.030, 0),
				"grip_offset": Vector3(0.025, 0, 0),
				"slot": Vector3(-0.38, 0.016, -0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "radiator",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Buka dingin",
				"verb_install": "Kunci tutup",
				"special": "radiator_cap",
				"needs_flag": "pressure_bled"
			},
			{
				"name": "Klem selang atas",
				"material": "Pegas baja penjepit",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Tang penjepit klem",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.024),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.42, 0.016, 0.06),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka klem",
				"verb_install": "Jepit klem",
				"special": "hose_clamp"
			},
			{
				"name": "Selang radiator atas",
				"material": "Karet EPDM tahan panas",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan · Tarik lurus",
				"rotary": false,
				"large": true,
				"heavy": false,
				"lift_offset": Vector3(0, 0, 0.048),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.42, 0.022, 0.14),
				"slot_rot": Vector3.ZERO,
				"icon": "radiator",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Cabut selang",
				"verb_install": "Pasang selang",
				"special": "radiator_hose"
			},
			{
				"name": "Kipas & selubung",
				"material": "Motor kipas 12V",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Obeng PH1 · 4 baut",
				"rotary": true,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.052),
				"grip_offset": Vector3(0.065, 0, 0),
				"slot": Vector3(0.42, 0.018, 0.08),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "radiator",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Angkat kipas",
				"verb_install": "Pasang kipas",
				"special": "radiator_fan"
			}
		]
	}
