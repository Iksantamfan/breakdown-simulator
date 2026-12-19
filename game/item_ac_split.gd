extends "res://game/item_base.gd"

# Item 34: AC split (Tingkat 4 - Industri)
# Skala metrik: 46 cm x 32 cm x 20 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Tampung refrigeran R32 ke tabung recovery sampai indikator 0 bar (hijau) sebelum melepas pipa & katup ekspansi!

var gas_level := 1.0
var recovering_active := false
var recovery_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Bodi unit outdoor AC split (putih/abu industri) + tabung recovery hijau di kanan.
	box(self, Vector3(-0.04, 0.148, 0), Vector3(0.36, 0.296, 0.17), PLASTIC)
	box(self, Vector3(-0.04, 0.012, 0), Vector3(0.38, 0.024, 0.19), DARK_METAL)
	# Sirip kondensor belakang.
	box(self, Vector3(-0.04, 0.152, -0.072), Vector3(0.32, 0.24, 0.024), STEEL)
	# Kompresor rotary di ruang dalam kanan.
	disc(self, Vector3(0.065, 0.115, 0.010), 0.042, 0.165, INK, Vector3.ZERO)
	# Tabung recovery refrigeran hijau berdiri rata di meja sisi kanan (+X).
	disc(self, Vector3(0.185, 0.088, 0.015), 0.044, 0.176, SAFE_GREEN, Vector3.ZERO)
	rim(self, Vector3(0.185, 0.178, 0.015), 0.028, 0.006, WIRE_Y, Vector3.ZERO)
	# Lampu status recovery refrigeran (Merah = ada gas -> Hijau = tertampung 100%!).
	var led := disc(self, Vector3(0.112, 0.268, 0.088), 0.010, 0.006, RED)
	recovery_led_mat = StandardMaterial3D.new()
	recovery_led_mat.albedo_color = Color("e83a2c")
	recovery_led_mat.emission_enabled = true
	recovery_led_mat.emission = Color("e83a2c")
	recovery_led_mat.emission_energy_multiplier = 1.1
	led.material_override = recovery_led_mat

	# Komponen langka: Katup Ekspansi Perak di dalam ruang kompresor.
	make_rare_accent(self, Vector3(0.065, 0.215, 0.028), 0.012, "KatupEkspansiPerak")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Katup recovery refrigeran (tampung gas ke tabung hijau dulu!)
	var rec_valve := group(self, "KatupRecoveryAC", Vector3(0.185, 0.194, 0.015))
	disc(rec_valve, Vector3.ZERO, 0.014, 0.022, BRASS, Vector3.ZERO)
	box(rec_valve, Vector3(0, 0.012, 0), Vector3(0.036, 0.008, 0.010), WIRE_B)
	pieces.append(rec_valve)

	# 1: Penutup kisi kipas depan
	var grille := group(self, "KisiKipasAC", Vector3(-0.085, 0.155, 0.092))
	disc(grille, Vector3.ZERO, 0.105, 0.012, DARK_METAL)
	for r in [0.040, 0.072, 0.102]:
		rim(grille, Vector3(0, 0, 0.006), r, 0.003, CHROME)
	pieces.append(grille)

	# 2: Bilah kipas kondensor
	var fan_blade := group(self, "BilahKipasAC", Vector3(-0.085, 0.155, 0.064))
	disc(fan_blade, Vector3.ZERO, 0.026, 0.018, INK)
	for i in range(3):
		var a := i * TAU / 3.0
		box(fan_blade, Vector3(cos(a) * 0.056, sin(a) * 0.056, 0.004), Vector3(0.072, 0.030, 0.006), DARK_METAL, Vector3(18, 0, rad_to_deg(a)))
	pieces.append(fan_blade)

	# 3: Kapasitor start-run
	var cap := group(self, "KapasitorAC", Vector3(0.068, 0.238, 0.048))
	disc(cap, Vector3.ZERO, 0.018, 0.054, CHROME, Vector3.ZERO)
	box(cap, Vector3(0, 0.030, 0), Vector3(0.016, 0.008, 0.008), WIRE_R)
	pieces.append(cap)

	# 4: Pipa servis tembaga
	var copper_pipe := group(self, "PipaServisTembaga", Vector3(0.145, 0.095, 0.052))
	disc(copper_pipe, Vector3.ZERO, 0.012, 0.042, COPPER, Vector3(0, 0, 90))
	disc(copper_pipe, Vector3(0.022, 0, 0), 0.014, 0.016, BRASS, Vector3(0, 0, 90))
	pieces.append(copper_pipe)

	# 5: Katup ekspansi presisi
	var exp_valve := group(self, "KatupEkspansiAC", Vector3(0.092, 0.185, 0.048))
	box(exp_valve, Vector3.ZERO, Vector3(0.028, 0.032, 0.024), BRASS)
	disc(exp_valve, Vector3(0, 0.022, 0), 0.014, 0.014, CHROME, Vector3.ZERO)
	pieces.append(exp_valve)

	add_finish(20.0)
	_refresh_recovery_visuals()

func _process(delta: float) -> void:
	if recovering_active and gas_level > 0.0:
		gas_level = maxf(0.0, gas_level - delta / 1.1)
		_refresh_recovery_visuals()

func is_recovered() -> bool:
	return gas_level <= 0.05

func gate_open(step_idx: int, part_idx: int) -> bool:
	if part_idx == 0 or step_idx >= 6:
		return true
	return is_recovered()

func gate_message(_step_idx: int, _part_idx: int) -> String:
	return "Refrigeran masih di sirkuit! Tunggu tabung recovery selesai menampung (hijau)."

func _refresh_recovery_visuals() -> void:
	if recovery_led_mat:
		var col: Color
		if gas_level > 0.55:
			col = Color("e83a2c")
		elif gas_level > 0.05:
			col = Color("f0a830")
		else:
			col = Color(SAFE_GREEN)
		recovery_led_mat.albedo_color = col
		recovery_led_mat.emission = col

func apply_step_visuals(step: int, _flags: Dictionary) -> void:
	if step == 0:
		gas_level = 1.0
		recovering_active = false
	elif step >= 1:
		recovering_active = true
	_refresh_recovery_visuals()

func get_spec() -> Dictionary:
	return {
		"id": "ac_split",
		"index": 33,
		"name": "AC split",
		"icon": "ac-split",
		"tier": 4,
		"base_pay": 700,
		"base_xp": 540,
		"target_time": 90.0,
		"camera_center": Vector3(0.0, 0.155, 0.0),
		"camera_zoom": 1.28,
		"challenge": "Tampung refrigeran ke tabung recovery sampai indikator hijau sebelum melepas pipa & katup.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Katup recovery refrigeran",
				"material": "Tampung gas ke tabung!",
				"tool": 3,
				"alt_tool": 2,
				"tool_label": "Tang / Manifold recovery",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.024, 0),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.46, 0.018, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "ac-split",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Tampung gas",
				"verb_install": "Isi ulang gas",
				"special": "vent_gas",
				"sets_flag": "refrigerant_recovered",
				"msg_remove": "Refrigeran ditampung ke tabung hijau! Tunggu indikator 0 bar (hijau)."
			},
			{
				"name": "Kisi pelindung kipas",
				"material": "Baja berlapis anti-karat",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Obeng PH1 · 4 sekrup",
				"rotary": true,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.052),
				"grip_offset": Vector3(0.06, 0, 0),
				"slot": Vector3(0.46, 0.018, 0.09),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "ac-split",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka kisi",
				"verb_install": "Pasang kisi",
				"special": "ac_grille",
				"needs_flag": "refrigerant_recovered"
			},
			{
				"name": "Bilah kipas kondensor",
				"material": "Polimer seimbang",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan · Putar mur kiri",
				"rotary": true,
				"large": true,
				"heavy": false,
				"lift_offset": Vector3(0, 0, 0.048),
				"grip_offset": Vector3(0.04, 0, 0),
				"slot": Vector3(0.44, 0.022, -0.10),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "ac-split",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas bilah",
				"verb_install": "Pasang bilah",
				"special": "ac_fan"
			},
			{
				"name": "Kapasitor start-run",
				"material": "35 µF · Pastikan kosong",
				"tool": 1,
				"alt_tool": 2,
				"tool_label": "Obeng isolasi / Tangan",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.032, 0.024),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.42, 0.028, 0.06),
				"slot_rot": Vector3.ZERO,
				"icon": "ac-split",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Cabut kapasitor",
				"verb_install": "Pasang kapasitor",
				"special": "ac_capacitor"
			},
			{
				"name": "Pipa servis tembaga",
				"material": "Flare nut kuningan",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci flare 19 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0.030, 0, 0.018),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.38, 0.018, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas flare",
				"verb_install": "Kencangkan flare",
				"special": "copper_flare"
			},
			{
				"name": "Katup ekspansi",
				"material": "Kuningan presisi kapiler",
				"tool": 1,
				"alt_tool": 3,
				"tool_label": "Kunci presisi PH0",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.42, 0.020, 0.14),
				"slot_rot": Vector3.ZERO,
				"icon": "ac-split",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas katup",
				"verb_install": "Kalibrasi katup",
				"special": "expansion_valve"
			}
		]
	}
