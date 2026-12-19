extends "res://game/item_base.gd"

# Item 32: Genset (Tingkat 4 - Industri)
# Skala metrik: 46 cm x 34 cm x 28 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Putus sumber bahaya berurutan: katup bensin -> aki negatif (-) -> aki positif (+) -> busi agar bebas percikan!

var spark_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Rangka pipa baja pelindung genset (duduk rata y = 0).
	box(self, Vector3(0, 0.010, 0), Vector3(0.44, 0.020, 0.26), INK)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			box(self, Vector3(sx * 0.205, 0.165, sz * 0.118), Vector3(0.018, 0.30, 0.018), RED)
	for sz in [-1, 1]:
		box(self, Vector3(0, 0.312, sz * 0.118), Vector3(0.428, 0.018, 0.018), RED)
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.205, 0.312, 0), Vector3(0.018, 0.018, 0.252), RED)
	# Tangki bahan bakar kuning di bagian atas.
	box(self, Vector3(-0.02, 0.278, 0), Vector3(0.32, 0.056, 0.19), WIRE_Y)
	disc(self, Vector3(-0.11, 0.310, 0), 0.022, 0.014, INK, Vector3.ZERO)
	# Blok mesin kanan & alternator silinder kiri.
	box(self, Vector3(0.08, 0.118, 0), Vector3(0.15, 0.16, 0.16), STEEL)
	disc(self, Vector3(-0.075, 0.118, 0), 0.072, 0.145, DARK_METAL, Vector3(0, 0, 90))
	# Aki starter 12V di sudut depan kanan.
	box(self, Vector3(0.125, 0.072, 0.078), Vector3(0.095, 0.085, 0.064), INK)
	# Lampu status bebas percikan.
	var led := disc(self, Vector3(-0.145, 0.165, 0.118), 0.009, 0.006, RED)
	spark_led_mat = StandardMaterial3D.new()
	spark_led_mat.albedo_color = Color("e83a2c")
	spark_led_mat.emission_enabled = true
	spark_led_mat.emission = Color("e83a2c")
	spark_led_mat.emission_energy_multiplier = 1.0
	led.material_override = spark_led_mat

	# Komponen langka: Busi Iridium Emas di dalam ruang stator/AVR.
	make_rare_accent(self, Vector3(-0.145, 0.118, 0), 0.012, "BusiIridiumEmas")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Katup bensin utama (putus bahan bakar dulu!)
	var fuel_valve := group(self, "KatupBensinGenset", Vector3(-0.02, 0.236, 0.098))
	disc(fuel_valve, Vector3.ZERO, 0.012, 0.016, BRASS)
	box(fuel_valve, Vector3(0, 0, 0.010), Vector3(0.028, 0.008, 0.006), RED)
	pieces.append(fuel_valve)

	# 1: Terminal aki negatif (-) hitam (lepas negatif dulu agar tidak korslet!)
	var batt_neg := group(self, "TerminalAkiNegatif", Vector3(0.098, 0.122, 0.078))
	disc(batt_neg, Vector3.ZERO, 0.011, 0.016, DARK_METAL, Vector3.ZERO)
	box(batt_neg, Vector3(-0.014, 0, 0), Vector3(0.024, 0.008, 0.012), INK)
	pieces.append(batt_neg)

	# 2: Terminal aki positif (+) merah
	var batt_pos := group(self, "TerminalAkiPositif", Vector3(0.152, 0.122, 0.078))
	disc(batt_pos, Vector3.ZERO, 0.011, 0.016, COPPER, Vector3.ZERO)
	box(batt_pos, Vector3(0.014, 0, 0), Vector3(0.024, 0.008, 0.012), RED)
	pieces.append(batt_pos)

	# 3: Busi pengapian (putus percikan!)
	var spark := group(self, "BusiGenset", Vector3(0.142, 0.195, 0.048))
	disc(spark, Vector3.ZERO, 0.009, 0.036, IVORY, Vector3(45, 0, 0))
	disc(spark, Vector3(0, 0.012, 0.012), 0.011, 0.012, CHROME, Vector3(45, 0, 0))
	pieces.append(spark)

	# 4: Penutup stator & AVR kiri
	var avr_cover := group(self, "PenutupStatorAVR", Vector3(-0.158, 0.118, 0))
	disc(avr_cover, Vector3.ZERO, 0.074, 0.026, RED, Vector3(0, 0, 90))
	rim(avr_cover, Vector3(-0.014, 0, 0), 0.062, 0.005, INK, Vector3(0, 0, 90))
	pieces.append(avr_cover)

	# 5: Modul AVR pengatur tegangan
	var avr := group(self, "ModulAVRGenset", Vector3(-0.148, 0.118, 0.012))
	box(avr, Vector3.ZERO, Vector3(0.022, 0.068, 0.088), PCB)
	disc(avr, Vector3(-0.012, 0.012, 0), 0.014, 0.016, WIRE_B, Vector3(0, 0, 90))
	pieces.append(avr)

	add_finish(20.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var safe := step >= 4 or bool(flags.get("spark_safe", false))
	if spark_led_mat:
		var col := Color(SAFE_GREEN) if safe else Color("e83a2c")
		spark_led_mat.albedo_color = col
		spark_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "genset",
		"index": 31,
		"name": "Genset",
		"icon": "genset",
		"tier": 4,
		"base_pay": 640,
		"base_xp": 500,
		"target_time": 86.0,
		"camera_center": Vector3(0.0, 0.165, 0.0),
		"camera_zoom": 1.26,
		"challenge": "Putus bensin, lalu aki negatif (-), positif (+), dan busi berurutan agar area bebas percikan.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Katup bensin utama",
				"material": "Langkah 1 · Putus bahan bakar",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan · Tutup bensin",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.020),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.46, 0.016, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "genset",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Tutup bensin",
				"verb_install": "Buka bensin",
				"special": "fuel_cutoff",
				"sets_flag": "fuel_off",
				"msg_remove": "Aliran bensin terputus! Lanjut lepas terminal aki negatif (-)."
			},
			{
				"name": "Terminal aki negatif (-)",
				"material": "Langkah 2 · Lepas (-) dulu!",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci 10 mm · Negatif",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.024, 0),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.42, 0.016, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas (-)",
				"verb_install": "Pasang (-)",
				"special": "batt_neg",
				"needs_flag": "fuel_off",
				"sets_flag": "batt_neg_off",
				"needs_flag_msg": "Putus katup bensin dulu sebelum menyentuh aki!",
				"msg_remove": "Kabel negatif (-) terputus aman tanpa percikan."
			},
			{
				"name": "Terminal aki positif (+)",
				"material": "Langkah 3 · Lepas (+)",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci 10 mm · Positif",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.024, 0),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.36, 0.016, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas (+)",
				"verb_install": "Pasang (+)",
				"special": "batt_pos",
				"needs_flag": "batt_neg_off",
				"sets_flag": "batt_pos_off",
				"needs_flag_msg": "Lepas terminal negatif (-) dulu agar tidak terjadi percikan!"
			},
			{
				"name": "Busi pengapian",
				"material": "Langkah 4 · Bebas percikan",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci busi 16 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.026, 0.026),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.44, 0.018, 0.06),
				"slot_rot": Vector3.ZERO,
				"icon": "genset",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas busi",
				"verb_install": "Pasang busi",
				"special": "spark_plug",
				"needs_flag": "batt_pos_off",
				"sets_flag": "spark_safe",
				"msg_remove": "Area genset 100% bebas percikan! Stator & AVR aman diservis."
			},
			{
				"name": "Penutup stator & AVR",
				"material": "Pelindung alternator",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Obeng PH1 · 4 baut",
				"rotary": true,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(-0.056, 0, 0),
				"grip_offset": Vector3(0.04, 0, 0),
				"slot": Vector3(0.44, 0.022, 0.08),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "genset",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka stator",
				"verb_install": "Tutup stator",
				"special": "stator_cover",
				"needs_flag": "spark_safe"
			},
			{
				"name": "Modul AVR tegangan",
				"material": "Elektronik sensitif",
				"tool": 1,
				"alt_tool": 2,
				"tool_label": "Obeng PH0 / Tangan",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(-0.044, 0, 0.020),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.38, 0.018, 0.14),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "genset",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat AVR",
				"verb_install": "Pasang AVR",
				"special": "avr_module",
				"needs_flag": "spark_safe"
			}
		]
	}
