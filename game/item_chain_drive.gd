extends "res://game/item_base.gd"

# Item 26: Rantai & gir motor (Tingkat 3 - Kendaraan)
# Skala metrik: 42 cm x 20 cm x 14 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Hitung mata rantai & ukur kekencangan (25 mm) memakai pengukur dulu sebelum melepas klip dan gir.

var gauge_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan uji swingarm & poros gir depan-belakang, rata di y = 0.
	box(self, Vector3(0, 0.010, 0), Vector3(0.40, 0.020, 0.13), DARK_METAL)
	box(self, Vector3(0, 0.102, -0.036), Vector3(0.32, 0.044, 0.024), STEEL)
	# Gir depan 14T di kiri.
	disc(self, Vector3(-0.135, 0.102, -0.008), 0.036, 0.012, DARK_METAL)
	disc(self, Vector3(-0.135, 0.102, 0.0), 0.014, 0.024, CHROME)
	# Poros hub roda belakang di kanan.
	disc(self, Vector3(0.115, 0.102, -0.016), 0.032, 0.034, DARK_METAL)
	# Lampu status hitungan mata rantai.
	var led := disc(self, Vector3(0, 0.022, 0.048), 0.007, 0.005, RED, Vector3.ZERO)
	gauge_led_mat = StandardMaterial3D.new()
	gauge_led_mat.albedo_color = Color("f0a830")
	gauge_led_mat.emission_enabled = true
	gauge_led_mat.emission = Color("f0a830")
	gauge_led_mat.emission_energy_multiplier = 0.8
	led.material_override = gauge_led_mat

	# Komponen langka: Mata Rantai Emas O-Ring di dekat hub belakang.
	make_rare_accent(self, Vector3(0.115, 0.102, -0.004), 0.012, "MataRantaiEmas")

	# --- 5 Komponen Lepas Pasang ---
	# 0: Pengukur kekencangan & penghitung mata rantai
	var gauge := group(self, "PengukurRantai", Vector3(-0.01, 0.044, 0.022))
	box(gauge, Vector3(0, 0, 0), Vector3(0.088, 0.024, 0.008), WIRE_Y)
	for i in range(5):
		box(gauge, Vector3(-0.032 + i * 0.016, 0.006, 0.005), Vector3(0.002, 0.010, 0.002), INK)
	pieces.append(gauge)

	# 1: Klip master link sambungan rantai
	var master_clip := group(self, "KlipSambunganRantai", Vector3(-0.015, 0.148, 0.012))
	box(master_clip, Vector3(0, 0, 0), Vector3(0.028, 0.012, 0.008), GOLD)
	for sx in [-1, 1]:
		disc(master_clip, Vector3(sx * 0.008, 0, 0.004), 0.0032, 0.006, STEEL)
	pieces.append(master_clip)

	# 2: Rantai 428H (112 mata)
	var chain := group(self, "RantaiMotor428H", Vector3(-0.01, 0.102, 0.004))
	box(chain, Vector3(0, 0.048, 0), Vector3(0.25, 0.012, 0.014), DARK_METAL, Vector3(0, 0, 8))
	box(chain, Vector3(0, -0.048, 0), Vector3(0.25, 0.012, 0.014), DARK_METAL, Vector3(0, 0, -8))
	for i in range(9):
		disc(chain, Vector3(-0.11 + i * 0.028, 0.040 + i * 0.003, 0.008), 0.004, 0.005, BRASS)
		disc(chain, Vector3(-0.11 + i * 0.028, -0.040 - i * 0.003, 0.008), 0.004, 0.005, BRASS)
	pieces.append(chain)

	# 3: Baut pengunci gir belakang (4 baut)
	var sprocket_bolt := make_screw(self, Vector3(0.115, 0.132, 0.016), 0.008)
	pieces.append(sprocket_bolt)

	# 4: Gir belakang 42T baja
	var sprocket := group(self, "GirBelakang42T", Vector3(0.115, 0.102, 0.004))
	disc(sprocket, Vector3.ZERO, 0.072, 0.008, CHROME)
	disc(sprocket, Vector3.ZERO, 0.024, 0.012, DARK_METAL)
	for i in range(12):
		var a := i * TAU / 12.0
		box(sprocket, Vector3(cos(a) * 0.073, sin(a) * 0.073, 0), Vector3(0.010, 0.006, 0.007), STEEL, Vector3(0, 0, rad_to_deg(a)))
	pieces.append(sprocket)

	add_finish(20.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 1 or bool(flags.get("chain_counted", false))
	if gauge_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("f0a830")
		gauge_led_mat.albedo_color = col
		gauge_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "chain_drive",
		"index": 25,
		"name": "Rantai & gir motor",
		"icon": "chain",
		"tier": 3,
		"base_pay": 435,
		"base_xp": 380,
		"target_time": 70.0,
		"camera_center": Vector3(0.0, 0.10, 0.0),
		"camera_zoom": 1.15,
		"challenge": "Hitung 112 mata rantai & ukur kendur 25 mm sebelum melepas klip sambungan dan gir.",
		"order": [0, 1, 2, 3, 4, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Pengukur mata & kendur",
				"material": "Hitung 112 mata · 25 mm",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan · Ukur kendur",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.024, 0.024),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.42, 0.016, 0.10),
				"slot_rot": Vector3.ZERO,
				"icon": "chain",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Ukur & catat",
				"verb_install": "Cek ulang",
				"special": "count_chain",
				"sets_flag": "chain_counted",
				"msg_remove": "Tercatat 112 mata rantai dengan jarak main 25 mm. Siap dilepas!"
			},
			{
				"name": "Klip sambungan rantai",
				"material": "Baja pegas master link",
				"tool": 3,
				"alt_tool": 1,
				"tool_label": "Tang lancip",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.016, 0.022),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.42, 0.016, -0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Buka klip",
				"verb_install": "Kunci klip",
				"special": "master_link",
				"needs_flag": "chain_counted",
				"needs_flag_msg": "Hitung mata rantai dan ukur kekencangan dulu!"
			},
			{
				"name": "Rantai 428H",
				"material": "Baja O-Ring 112 mata",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan bersarung",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.044),
				"grip_offset": Vector3(0.06, 0, 0),
				"slot": Vector3(0.38, 0.018, -0.10),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "chain",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat rantai",
				"verb_install": "Pasang rantai",
				"special": "motor_chain",
				"needs_flag": "chain_counted"
			},
			{
				"name": "Baut gir belakang",
				"material": "Kunci 14 mm · 4 baut",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci sok 14 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.36, 0.016, -0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Kendurkan",
				"verb_install": "Kencangkan",
				"special": "sprocket_bolt"
			},
			{
				"name": "Gir belakang 42T",
				"material": "Baja karbon keras",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan bersarung",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.046),
				"grip_offset": Vector3(0.045, 0, 0),
				"slot": Vector3(0.40, 0.018, 0.09),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "chain",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas gir",
				"verb_install": "Pasang gir",
				"special": "rear_sprocket"
			}
		]
	}
