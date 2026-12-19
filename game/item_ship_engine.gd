extends "res://game/item_base.gd"

# Item 49: Mesin kapal (Tingkat 5 - Ekstrem)
# Skala metrik: 50 cm x 34 cm x 26 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Poros engkol besar harus diangkat crane bengkel, lalu celah bantalan utama diukur presisi!

var gauge_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Blok bawah mesin diesel kapal (hijau-biru marinir berat, rata y = 0).
	box(self, Vector3(0, 0.018, 0), Vector3(0.48, 0.036, 0.24), DARK_METAL)
	box(self, Vector3(0, 0.135, -0.02), Vector3(0.44, 0.20, 0.18), "2a5961")
	# 3 Kepala silinder marinir di atas blok.
	for sx in [-0.13, 0.0, 0.13]:
		box(self, Vector3(sx, 0.258, -0.02), Vector3(0.105, 0.055, 0.15), DARK_METAL)
		disc(self, Vector3(sx, 0.292, -0.02), 0.022, 0.018, COPPER, Vector3.ZERO)
	# Roda gila (flywheel) besar di kanan.
	disc(self, Vector3(0.245, 0.135, -0.01), 0.095, 0.028, INK, Vector3(0, 0, 90))
	rim(self, Vector3(0.258, 0.135, -0.01), 0.088, 0.006, WIRE_Y, Vector3(0, 0, 90))
	# LED pengukuran celah bantalan utama.
	var led := disc(self, Vector3(-0.18, 0.215, 0.075), 0.010, 0.005, RED)
	gauge_led_mat = StandardMaterial3D.new()
	gauge_led_mat.albedo_color = Color("e83a2c")
	gauge_led_mat.emission_enabled = true
	gauge_led_mat.emission = Color("e83a2c")
	gauge_led_mat.emission_energy_multiplier = 1.0
	led.material_override = gauge_led_mat

	# Komponen langka: Bantalan Utama Perunggu Marinir di dasar jurnal poros.
	make_rare_accent(self, Vector3(0, 0.120, 0.015), 0.016, "BantalanPerungguMarinir")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Tutup inspeksi crankcase samping
	var side_cov := group(self, "TutupInspeksiSamping", Vector3(0, 0.130, 0.082))
	box(side_cov, Vector3.ZERO, Vector3(0.32, 0.125, 0.018), STEEL)
	for sx in [-0.13, 0.0, 0.13]:
		make_screw(side_cov, Vector3(sx, 0.044, 0.010), 0.006)
		make_screw(side_cov, Vector3(sx, -0.044, 0.010), 0.006)
	pieces.append(side_cov)

	# 1: Baut tutup bantalan utama torsi berat
	var cap_bolts := group(self, "BautBantalanUtama", Vector3(0, 0.165, 0.062))
	for sx in [-0.11, 0.0, 0.11]:
		make_screw(cap_bolts, Vector3(sx, 0, 0), 0.009)
	pieces.append(cap_bolts)

	# 2: Tutup bantalan baja tempa (heavy)
	var caps := group(self, "TutupBantalanBaja", Vector3(0, 0.135, 0.052))
	for sx in [-0.11, 0.0, 0.11]:
		box(caps, Vector3(sx, 0, 0), Vector3(0.048, 0.054, 0.036), DARK_METAL)
	pieces.append(caps)

	# 3: Poros engkol besar kapal (heavy -> crane Lv. 4/5 wajib bantu!)
	var crank := group(self, "PorosEngkolBesar", Vector3(0, 0.130, 0.022))
	disc(crank, Vector3.ZERO, 0.024, 0.36, CHROME, Vector3(0, 0, 90))
	for sx in [-0.11, 0.0, 0.11]:
		box(crank, Vector3(sx, 0.018, 0), Vector3(0.034, 0.068, 0.052), STEEL)
	pieces.append(crank)

	# 4: Alat ukur celah bantalan (feeler / plastigauge)
	var gauge := group(self, "PengukurCelahBantalan", Vector3(-0.08, 0.118, 0.056))
	box(gauge, Vector3.ZERO, Vector3(0.092, 0.016, 0.022), WIRE_Y)
	box(gauge, Vector3(0.048, 0, 0), Vector3(0.038, 0.006, 0.012), CHROME)
	pieces.append(gauge)

	# 5: Bantalan utama perunggu marinir
	var shell := group(self, "BantalanPerunggu", Vector3(0, 0.118, 0.028))
	for sx in [-0.11, 0.0, 0.11]:
		rim(shell, Vector3(sx, 0, 0), 0.028, 0.007, COPPER, Vector3(0, 0, 90))
	pieces.append(shell)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 5 or bool(flags.get("bearing_measured", false))
	if gauge_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		gauge_led_mat.albedo_color = col
		gauge_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	rim(t, Vector3(0, 0.056, 0), 0.030, 0.009, COPPER)
	rim(t, Vector3(0, 0.056, 0.005), 0.022, 0.005, GOLD)
	disc(t, Vector3(0, 0.056, 0), 0.012, 0.014, CHROME)

func get_spec() -> Dictionary:
	return {
		"id": "ship_engine",
		"index": 48,
		"name": "Mesin kapal",
		"icon": "ship-engine",
		"tier": 5,
		"base_pay": 1620,
		"base_xp": 1100,
		"target_time": 104.0,
		"camera_center": Vector3(0.0, 0.15, 0.0),
		"camera_zoom": 1.38,
		"challenge": "Buka tutup crankcase, angkat poros engkol raksasa memakai crane bengkel, lalu ukur celah bantalan utama.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Tutup inspeksi crankcase",
				"material": "Baja marinir · 6 baut PH1",
				"tool": 0,
				"rotary": true,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.056),
				"grip_offset": Vector3(0.038, 0, 0),
				"slot": Vector3(0.46, 0.022, 0.06),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "ship-engine",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Pasang"
			},
			{
				"name": "Baut bantalan utama",
				"material": "Baja torsi 420 Nm · Kunci sok",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci torsi / PH1",
				"rotary": true,
				"large": false,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.034),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.44, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Kendurkan",
				"verb_install": "Torsi 420 Nm"
			},
			{
				"name": "Tutup bantalan baja",
				"material": "Berat · Crane bengkel bantu",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Crane / Tangan",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0.026, 0.054),
				"grip_offset": Vector3(0.030, 0, 0),
				"slot": Vector3(-0.42, 0.026, -0.04),
				"slot_rot": Vector3.ZERO,
				"icon": "ship-engine",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Angkat tutup",
				"verb_install": "Pasang tutup"
			},
			{
				"name": "Poros engkol besar",
				"material": "Baja tempa 320 kg · Crane!",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Crane bengkel · Poros",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0.072, 0.056),
				"grip_offset": Vector3(0.044, 0, 0),
				"slot": Vector3(0.46, 0.048, -0.06),
				"slot_rot": Vector3.ZERO,
				"icon": "ship-engine",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat crane",
				"verb_install": "Turunkan crane",
				"sets_flag": "crank_lifted",
				"msg_remove": "Poros engkol besar terangkat mulus dengan crane bengkel!"
			},
			{
				"name": "Pengukur celah bantalan",
				"material": "Ukur toleransi 0,08 mm",
				"tool": 1,
				"alt_tool": 2,
				"tool_label": "PH0 / Tangan · Feeler gauge",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "ship-engine",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Ukur celah",
				"verb_install": "Verifikasi 0,08 mm",
				"needs_flag": "crank_lifted",
				"sets_flag": "bearing_measured",
				"msg_remove": "Celah bantalan utama terukur 0,08 mm sesuai spesifikasi (hijau)!"
			},
			{
				"name": "Bantalan utama perunggu",
				"material": "Perunggu marinir · Presisi",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.036, 0.036),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.36, 0.020, -0.10),
				"slot_rot": Vector3.ZERO,
				"icon": "ship-engine",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang"
			}
		]
	}
