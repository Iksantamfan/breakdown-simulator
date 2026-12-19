extends "res://game/item_base.gd"

# Item 46: Kapsul latihan (Tingkat 5 - Ekstrem)
# Skala metrik: 36 cm x 34 cm x 36 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Samakan tekanan katup dulu, lalu periksa segel pintu palka dan katup tekanan berlapis!

var seal_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Perisai panas & alas bawah kapsul kerucut (rata y = 0).
	disc(self, Vector3(0, 0.018, 0), 0.145, 0.036, DARK_METAL, Vector3.ZERO)
	# Badan kapsul bertingkat (putih keramik + pita hitam termal).
	disc(self, Vector3(0, 0.095, 0), 0.132, 0.12, IVORY, Vector3.ZERO)
	disc(self, Vector3(0, 0.190, 0), 0.104, 0.088, IVORY, Vector3.ZERO)
	disc(self, Vector3(0, 0.258, 0), 0.070, 0.056, INK, Vector3.ZERO)
	rim(self, Vector3(0, 0.286, 0), 0.056, 0.007, CHROME, Vector3.ZERO)
	# Jendela samping kapsul.
	for sx in [-1, 1]:
		disc(self, Vector3(sx * 0.112, 0.155, 0.052), 0.022, 0.010, "3b6c8c", Vector3(0, sx * 65, 0))
	# LED status tekanan kabin & segel palka.
	var led := disc(self, Vector3(0, 0.228, 0.098), 0.010, 0.005, RED)
	seal_led_mat = StandardMaterial3D.new()
	seal_led_mat.albedo_color = Color("e83a2c")
	seal_led_mat.emission_enabled = true
	seal_led_mat.emission = Color("e83a2c")
	seal_led_mat.emission_energy_multiplier = 1.0
	led.material_override = seal_led_mat

	# Komponen langka: Katup Tekanan Titanium di dalam bingkai palka.
	make_rare_accent(self, Vector3(0, 0.135, 0.075), 0.015, "KatupTekananTitanium")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Katup penyama tekanan kabin (WAJIB dibuka dulu!)
	var eq_valve := group(self, "KatupPenyamaTekanan", Vector3(-0.072, 0.182, 0.096))
	disc(eq_valve, Vector3.ZERO, 0.016, 0.018, WIRE_Y)
	box(eq_valve, Vector3(0, 0, 0.012), Vector3(0.028, 0.008, 0.008), RED)
	pieces.append(eq_valve)

	# 1: Tuas pengunci palka berlapis
	var latch := group(self, "TuasPengunciPalka", Vector3(0.056, 0.140, 0.132))
	box(latch, Vector3.ZERO, Vector3(0.024, 0.052, 0.018), RED)
	disc(latch, Vector3(0, 0.022, 0.010), 0.010, 0.008, CHROME)
	pieces.append(latch)

	# 2: Pintu palka kapsul (hatch)
	var hatch := group(self, "PintuPalkaKapsul", Vector3(0, 0.135, 0.125))
	box(hatch, Vector3.ZERO, Vector3(0.092, 0.105, 0.018), CHROME)
	disc(hatch, Vector3(0, 0.016, 0.011), 0.024, 0.006, "5ef2c8")
	pieces.append(hatch)

	# 3: Segel ganda palka (lapisan luar & dalam)
	var seal := group(self, "SegelGandaPalka", Vector3(0, 0.135, 0.112))
	rim(seal, Vector3.ZERO, 0.052, 0.007, WIRE_B)
	rim(seal, Vector3(0, 0, 0.006), 0.044, 0.005, WIRE_Y)
	pieces.append(seal)

	# 4: Katup tekanan berlapis dalam
	var inner_v := group(self, "KatupTekananBerlapis", Vector3(0, 0.135, 0.096))
	disc(inner_v, Vector3.ZERO, 0.028, 0.020, BRASS)
	rim(inner_v, Vector3(0, 0, 0.010), 0.024, 0.004, STEEL)
	pieces.append(inner_v)

	# 5: Panel instrumen kabin latihan
	var dash := group(self, "PanelInstrumenKabin", Vector3(0, 0.135, 0.080))
	box(dash, Vector3.ZERO, Vector3(0.072, 0.062, 0.018), INK)
	box(dash, Vector3(0, 0.010, 0.011), Vector3(0.052, 0.024, 0.004), PCB)
	pieces.append(dash)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 1 or bool(flags.get("pressure_equalized", false))
	if seal_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		seal_led_mat.albedo_color = col
		seal_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	disc(t, Vector3(0, 0.056, 0), 0.028, 0.018, GOLD)
	rim(t, Vector3(0, 0.056, 0.010), 0.024, 0.005, CHROME)
	disc(t, Vector3(0, 0.056, 0.012), 0.010, 0.008, WIRE_B)

func get_spec() -> Dictionary:
	return {
		"id": "capsule",
		"index": 45,
		"name": "Kapsul latihan",
		"icon": "capsule",
		"tier": 5,
		"base_pay": 1320,
		"base_xp": 940,
		"target_time": 100.0,
		"camera_center": Vector3(0.0, 0.15, 0.02),
		"camera_zoom": 1.34,
		"challenge": "Samakan tekanan kabin lewat katup penyama dulu, lalu periksa segel ganda palka dan katup tekanan berlapis.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Katup penyama tekanan",
				"material": "WAJIB · Samakan tekanan kabin",
				"tool": 3,
				"alt_tool": 2,
				"tool_label": "Tang / Tangan · Katup",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.44, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "capsule",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Samakan tekanan",
				"verb_install": "Tutup katup",
				"special": "vent_gas",
				"sets_flag": "pressure_equalized",
				"msg_remove": "Tekanan kabin 1 atm seimbang (hijau)! Pintu palka aman dibuka."
			},
			{
				"name": "Tuas pengunci palka",
				"material": "Titanium · Mekanisme 6-titik",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.42, 0.018, -0.02),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "capsule",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Buka kunci",
				"verb_install": "Kunci palka",
				"needs_flag": "pressure_equalized",
				"needs_flag_msg": "Samakan tekanan kabin dulu lewat katup penyama!"
			},
			{
				"name": "Pintu palka kapsul",
				"material": "Baja-aluminium berat · Crane",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Crane · Palka",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.062),
				"grip_offset": Vector3(0.032, 0, 0),
				"slot": Vector3(0.45, 0.024, 0.05),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "capsule",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat palka",
				"verb_install": "Pasang palka",
				"needs_flag": "pressure_equalized"
			},
			{
				"name": "Segel ganda palka",
				"material": "2 lapis karet silikon · Rapuh",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.044),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "capsule",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Periksa segel",
				"verb_install": "Pasang berlapis",
				"sets_flag": "hatch_sealed",
				"msg_install": "Segel ganda palka & katup tekanan lolos uji kedap!"
			},
			{
				"name": "Katup tekanan berlapis",
				"material": "Kuningan-titanium · PH1",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.36, 0.018, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Uji katup"
			},
			{
				"name": "Panel instrumen kabin",
				"material": "Avionik kabin · PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.42, 0.016, -0.10),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "capsule",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang"
			}
		]
	}
