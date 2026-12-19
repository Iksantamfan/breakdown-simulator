extends "res://game/item_base.gd"

# Item 25: Suspensi depan motor (Tingkat 3 - Kendaraan)
# Skala metrik: 46 cm x 19 cm x 14 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Tekan pegas pakai kompresor khusus sebelum buka tutup preload, dan ukur takaran oli 120 ml.

var oil_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Ragum penjepit tabung fork di alas kerja (rata y = 0).
	box(self, Vector3(0, 0.010, 0), Vector3(0.42, 0.020, 0.13), DARK_METAL)
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.12, 0.055, -0.01), Vector3(0.045, 0.080, 0.075), STEEL)
	# Tabung luar fork (outer tube emas anodize) terpasang horizontal.
	disc(self, Vector3(-0.06, 0.105, -0.01), 0.028, 0.24, GOLD, Vector3(0, 0, 90))
	box(self, Vector3(-0.185, 0.105, -0.01), Vector3(0.042, 0.068, 0.052), DARK_METAL)
	disc(self, Vector3(-0.185, 0.105, -0.01), 0.014, 0.058, INK)
	# Gelas ukur oli 120 ml di depan ragum + lampu indikator takaran.
	var led := disc(self, Vector3(0.155, 0.022, 0.045), 0.007, 0.005, RED, Vector3.ZERO)
	oil_led_mat = StandardMaterial3D.new()
	oil_led_mat.albedo_color = Color("f0a830")
	oil_led_mat.emission_enabled = true
	oil_led_mat.emission = Color("f0a830")
	oil_led_mat.emission_energy_multiplier = 0.8
	led.material_override = oil_led_mat

	# Komponen langka: Pegas Progresif Titanium di dalam tabung fork.
	make_rare_accent(self, Vector3(0.02, 0.105, -0.01), 0.011, "PegasProgresifTitanium")

	# --- 5 Komponen Lepas Pasang ---
	# 0: Alat kompresor pegas khusus (dipasang/diputar dulu agar tutup preload tidak melenting!)
	var compressor := group(self, "KompresorPegas", Vector3(0.175, 0.105, 0.018))
	box(compressor, Vector3(0, 0, 0), Vector3(0.070, 0.016, 0.016), RED)
	box(compressor, Vector3(-0.032, 0, -0.014), Vector3(0.012, 0.056, 0.036), DARK_METAL)
	disc(compressor, Vector3(0.036, 0, 0), 0.012, 0.016, CHROME, Vector3(0, 0, 90))
	pieces.append(compressor)

	# 1: Tutup preload atas
	var top_cap := group(self, "TutupPreload", Vector3(0.185, 0.105, -0.01))
	disc(top_cap, Vector3.ZERO, 0.024, 0.022, COPPER, Vector3(0, 0, 90))
	disc(top_cap, Vector3(0.014, 0, 0), 0.012, 0.010, BRASS, Vector3(0, 0, 90))
	pieces.append(top_cap)

	# 2: Pegas spiral suspensi
	var spring := group(self, "PegasSuspensi", Vector3(0.115, 0.105, -0.01))
	for i in range(7):
		rim(spring, Vector3(-0.045 + i * 0.015, 0, 0), 0.016, 0.0032, STEEL, Vector3(0, 0, 90))
	pieces.append(spring)

	# 3: Gelas takar oli fork 120 ml
	var oil_cup := group(self, "TakaranOli120ml", Vector3(0.10, 0.052, 0.044))
	disc(oil_cup, Vector3(0, 0, 0), 0.022, 0.064, PLASTIC, Vector3.ZERO)
	disc(oil_cup, Vector3(0, -0.008, 0), 0.019, 0.042, WIRE_Y, Vector3.ZERO)
	rim(oil_cup, Vector3(0, 0.014, 0), 0.0225, 0.002, RED, Vector3.ZERO)
	pieces.append(oil_cup)

	# 4: Batang as krom & seal oli
	var stanchion := group(self, "BatangForkKrom", Vector3(0.085, 0.105, -0.01))
	disc(stanchion, Vector3.ZERO, 0.019, 0.19, CHROME, Vector3(0, 0, 90))
	disc(stanchion, Vector3(-0.032, 0, 0), 0.025, 0.014, INK, Vector3(0, 0, 90))
	pieces.append(stanchion)

	add_finish(20.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var measured := step >= 4 or bool(flags.get("oil_measured", false))
	if oil_led_mat:
		var col := Color(SAFE_GREEN) if measured else Color("f0a830")
		oil_led_mat.albedo_color = col
		oil_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "fork",
		"index": 24,
		"name": "Suspensi depan motor",
		"icon": "fork",
		"tier": 3,
		"base_pay": 430,
		"base_xp": 375,
		"target_time": 70.0,
		"camera_center": Vector3(0.0, 0.095, 0.0),
		"camera_zoom": 1.18,
		"challenge": "Tekan pegas pakai kompresor khusus sebelum buka tutup preload, lalu ukur oli 120 ml.",
		"order": [0, 1, 2, 3, 4, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Kompresor pegas khusus",
				"material": "Tahan tekanan pegas!",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci kompresor pegas",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0.025, 0.018, 0.025),
				"grip_offset": Vector3(0.028, 0, 0),
				"slot": Vector3(-0.44, 0.018, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "fork",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Tekan pegas",
				"verb_install": "Lepas kompresor",
				"special": "compress_spring",
				"sets_flag": "spring_compressed",
				"msg_remove": "Pegas tertahan kompresor khusus! Tutup preload aman dibuka."
			},
			{
				"name": "Tutup preload atas",
				"material": "Aluminium anodize",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci sok 17 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0.032, 0, 0),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.42, 0.018, -0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Buka tutup",
				"verb_install": "Kencangkan tutup",
				"special": "preload_cap",
				"needs_flag": "spring_compressed",
				"needs_flag_msg": "Tekan pegas pakai kompresor dulu agar tutup tidak melenting!"
			},
			{
				"name": "Pegas suspensi",
				"material": "Baja pegas ulir",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan bersarung",
				"rotary": false,
				"large": true,
				"heavy": false,
				"lift_offset": Vector3(0.055, 0.020, 0),
				"grip_offset": Vector3(0.04, 0, 0),
				"slot": Vector3(0.38, 0.022, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "fork",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Tarik pegas",
				"verb_install": "Masukkan pegas",
				"special": "fork_spring",
				"needs_flag": "spring_compressed"
			},
			{
				"name": "Takaran oli 120 ml",
				"material": "Ukur tepat 120 ml SAE 10W",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan · Gelas ukur",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.034, 0.022),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.34, 0.036, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "fork",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Ukur 120 ml",
				"verb_install": "Tuang 120 ml",
				"special": "measure_oil",
				"sets_flag": "oil_measured",
				"msg_remove": "Takaran oli 120 ml terukur pas di gelas ukur!",
				"msg_install": "Oli fork 120 ml dituang merata tanpa gelembung."
			},
			{
				"name": "Batang krom & seal",
				"material": "Krom halus · Jangan tergores",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan bersih",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0.060, 0.020, 0),
				"grip_offset": Vector3(0.05, 0, 0),
				"slot": Vector3(0.40, 0.024, 0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "fork",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Tarik batang",
				"verb_install": "Pasang batang",
				"special": "fork_stanchion",
				"needs_flag": "oil_measured",
				"wrong_msg": "Batang krom mudah baret dan bikin seal bocor! Pakai Tangan."
			}
		]
	}
