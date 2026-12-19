extends "res://game/item_base.gd"

# Item 45: Roket latihan tanpa bahan bakar (Tingkat 5 - Ekstrem)
# Skala metrik: 26 cm x 46 cm x 26 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Verifikasi tangki latihan kosong tanpa bahan bakar, buka pengunci panel inspeksi & cek segel tekanan!

var inert_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan peluncur latihan + sirip ekor 4 arah (rata y = 0).
	disc(self, Vector3(0, 0.010, 0), 0.098, 0.020, DARK_METAL, Vector3.ZERO)
	# Nozel bawah roket latihan.
	disc(self, Vector3(0, 0.048, 0), 0.036, 0.056, INK, Vector3.ZERO)
	rim(self, Vector3(0, 0.022, 0), 0.038, 0.005, COPPER, Vector3.ZERO)
	# Badan silinder utama roket latihan (putih-merah-hitam).
	disc(self, Vector3(0, 0.215, 0), 0.068, 0.28, IVORY, Vector3.ZERO)
	rim(self, Vector3(0, 0.115, 0), 0.070, 0.006, INK, Vector3.ZERO)
	rim(self, Vector3(0, 0.315, 0), 0.070, 0.006, RED, Vector3.ZERO)
	# 4 Sirip stabilisator bawah.
	for i in range(4):
		var fin := group(self, "Sirip_%d" % i, Vector3(0, 0.092, 0))
		fin.rotation_degrees.y = i * 90.0 + 45.0
		box(fin, Vector3(0.088, 0, 0), Vector3(0.052, 0.088, 0.008), RED, Vector3(0, 0, -18))
	# Kerucut hidung (fairing) atas.
	dome(self, Vector3(0, 0.355, 0), 0.068, 0.092, RED)
	# LED verifikasi tangki kosong (inert).
	var led := disc(self, Vector3(0, 0.325, 0.071), 0.009, 0.005, RED)
	inert_led_mat = StandardMaterial3D.new()
	inert_led_mat.albedo_color = Color("e83a2c")
	inert_led_mat.emission_enabled = true
	inert_led_mat.emission = Color("e83a2c")
	inert_led_mat.emission_energy_multiplier = 1.0
	led.material_override = inert_led_mat

	# Komponen langka: Nozel Komposit Karbon di ruang avionik.
	make_rare_accent(self, Vector3(0, 0.215, 0.035), 0.015, "NozelKompositKarbon")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Katup verifikasi tangki kosong (WAJIB cek inert dulu!)
	var inert_v := group(self, "KatupVerifikasiKosong", Vector3(-0.058, 0.145, 0.044))
	disc(inert_v, Vector3.ZERO, 0.012, 0.018, WIRE_Y)
	box(inert_v, Vector3(0, 0, 0.011), Vector3(0.024, 0.007, 0.007), SAFE_GREEN)
	pieces.append(inert_v)

	# 1: Pengunci panel inspeksi atas (3 baut)
	var lock_top := group(self, "PengunciPanelAtas", Vector3(0, 0.278, 0.072))
	box(lock_top, Vector3.ZERO, Vector3(0.082, 0.018, 0.010), DARK_METAL)
	for sx in [-0.028, 0.0, 0.028]:
		make_screw(lock_top, Vector3(sx, 0, 0.006), 0.005)
	pieces.append(lock_top)

	# 2: Pengunci panel inspeksi bawah (3 baut)
	var lock_bot := group(self, "PengunciPanelBawah", Vector3(0, 0.152, 0.072))
	box(lock_bot, Vector3.ZERO, Vector3(0.082, 0.018, 0.010), DARK_METAL)
	for sx in [-0.028, 0.0, 0.028]:
		make_screw(lock_bot, Vector3(sx, 0, 0.006), 0.005)
	pieces.append(lock_bot)

	# 3: Panel inspeksi badan roket
	var panel := group(self, "PanelInspeksiRoket", Vector3(0, 0.215, 0.068))
	box(panel, Vector3.ZERO, Vector3(0.086, 0.110, 0.012), CHROME)
	box(panel, Vector3(0, 0, 0.008), Vector3(0.064, 0.014, 0.003), RED)
	pieces.append(panel)

	# 4: Cincin segel tekanan ganda
	var seal := group(self, "SegelTekananRoket", Vector3(0, 0.215, 0.056))
	rim(seal, Vector3.ZERO, 0.044, 0.006, WIRE_B)
	rim(seal, Vector3(0, 0, 0.005), 0.038, 0.004, INK)
	pieces.append(seal)

	# 5: Modul avionik & telemetri latihan
	var avio := group(self, "ModulAvionikLatihan", Vector3(0, 0.215, 0.042))
	box(avio, Vector3.ZERO, Vector3(0.064, 0.082, 0.024), PCB)
	box(avio, Vector3(0, 0.014, 0.014), Vector3(0.032, 0.026, 0.005), GOLD)
	pieces.append(avio)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 1 or bool(flags.get("tank_inert", false))
	if inert_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		inert_led_mat.albedo_color = col
		inert_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	disc(t, Vector3(0, 0.046, 0), 0.024, 0.038, INK, Vector3.ZERO)
	rim(t, Vector3(0, 0.066, 0), 0.022, 0.005, GOLD, Vector3.ZERO)
	disc(t, Vector3(0, 0.078, 0), 0.014, 0.016, COPPER, Vector3.ZERO)

func get_spec() -> Dictionary:
	return {
		"id": "rocket",
		"index": 44,
		"name": "Roket latihan",
		"icon": "rocket",
		"tier": 5,
		"base_pay": 1240,
		"base_xp": 900,
		"target_time": 100.0,
		"camera_center": Vector3(0.0, 0.21, 0.0),
		"camera_zoom": 1.38,
		"challenge": "Verifikasi modul latihan tanpa bahan bakar dulu, lalu lepas 6 pengunci panel inspeksi & periksa segel tekanan.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Katup verifikasi inert",
				"material": "WAJIB · Pastikan tanpa bahan bakar",
				"tool": 2,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.44, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "rocket",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Verifikasi inert",
				"verb_install": "Segel katup",
				"sets_flag": "tank_inert",
				"msg_remove": "Tangki latihan terkonfirmasi 0% bahan bakar (hijau)! Panel inspeksi siap dibuka."
			},
			{
				"name": "Pengunci panel atas (3x)",
				"material": "Titanium · 3 sekrup PH1",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.034),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.42, 0.016, -0.02),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas 3 pengunci",
				"verb_install": "Kunci torsi",
				"needs_flag": "tank_inert",
				"needs_flag_msg": "Verifikasi katup tangki inert dulu sebelum membuka panel roket!"
			},
			{
				"name": "Pengunci panel bawah (3x)",
				"material": "Titanium · 3 sekrup PH1",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.034),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.36, 0.016, -0.02),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas 3 pengunci",
				"verb_install": "Kunci torsi",
				"needs_flag": "tank_inert"
			},
			{
				"name": "Panel inspeksi badan",
				"material": "Aluminium-litium dirgantara",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Tang karet",
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.054),
				"grip_offset": Vector3(0.030, 0, 0),
				"slot": Vector3(0.44, 0.020, 0.05),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "rocket",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat panel",
				"verb_install": "Tutup panel"
			},
			{
				"name": "Cincin segel tekanan",
				"material": "Fluorosilikon · Jangan sobek",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.044),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "rocket",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Periksa segel",
				"verb_install": "Segel tekanan",
				"sets_flag": "pressure_sealed",
				"msg_install": "Segel tekanan roket terpasang kedap sempurna!"
			},
			{
				"name": "Modul avionik latihan",
				"material": "Komputer terbang · PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.042),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.42, 0.018, -0.10),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "rocket",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Tarik",
				"verb_install": "Pasang"
			}
		]
	}
