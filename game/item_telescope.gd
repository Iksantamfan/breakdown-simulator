extends "res://game/item_base.gd"

# Item 50: Teleskop observatorium (Tingkat 5 - Ekstrem · Barang Puncak #50!)
# Skala metrik: 48 cm x 38 cm x 28 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Cermin utama parabolik TIDAK BOLEH disentuh! Bersihkan debu hanya memakai blower optik!

var optics_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan ekuatorial berat observatorium (rata y = 0).
	disc(self, Vector3(0, 0.014, 0), 0.115, 0.028, DARK_METAL, Vector3.ZERO)
	box(self, Vector3(0, 0.095, 0), Vector3(0.068, 0.14, 0.078), INK)
	# Lengan garpu penopang tabung optik.
	for sz in [-0.075, 0.075]:
		box(self, Vector3(0, 0.175, sz), Vector3(0.044, 0.125, 0.018), DARK_METAL)
	# Tabung optik utama (putih observatorium + cincin emas).
	var tube := group(self, "TabungOptik", Vector3(0, 0.225, 0))
	tube.rotation_degrees.z = 24.0
	disc(tube, Vector3(0, 0, 0), 0.088, 0.34, IVORY, Vector3(0, 0, 90))
	rim(tube, Vector3(0.165, 0, 0), 0.090, 0.006, GOLD, Vector3(0, 0, 90))
	rim(tube, Vector3(-0.165, 0, 0), 0.090, 0.006, DARK_METAL, Vector3(0, 0, 90))
	# Cermin utama parabolik reflektif di dalam dasar tabung (jangan disentuh!).
	disc(tube, Vector3(-0.12, 0, 0), 0.076, 0.012, "b8e4f5", Vector3(0, 0, 90))
	# LED kebersihan optik.
	var led := disc(self, Vector3(0, 0.095, 0.044), 0.010, 0.005, RED)
	optics_led_mat = StandardMaterial3D.new()
	optics_led_mat.albedo_color = Color("e83a2c")
	optics_led_mat.emission_enabled = true
	optics_led_mat.emission = Color("e83a2c")
	optics_led_mat.emission_energy_multiplier = 1.0
	led.material_override = optics_led_mat

	# Komponen langka: Cermin Parabolik Berlapis Emas di dasar tabung optik.
	make_rare_accent(self, Vector3(-0.08, 0.19, 0), 0.018, "CerminParabolikEmas")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Penutup debu aperture depan
	var cap := group(self, "PenutupAperture", Vector3(0.158, 0.296, 0))
	cap.rotation_degrees.z = 24.0
	disc(cap, Vector3.ZERO, 0.090, 0.018, INK, Vector3(0, 0, 90))
	rim(cap, Vector3(0.008, 0, 0), 0.086, 0.004, GOLD, Vector3(0, 0, 90))
	pieces.append(cap)

	# 1: Cincin penahan cermin sekunder
	var ring := group(self, "CincinCerminSekunder", Vector3(0.138, 0.286, 0))
	ring.rotation_degrees.z = 24.0
	rim(ring, Vector3.ZERO, 0.082, 0.008, CHROME, Vector3(0, 0, 90))
	pieces.append(ring)

	# 2: Spider cermin sekunder (4 bilah tipis)
	var spider := group(self, "SpiderCerminSekunder", Vector3(0.118, 0.278, 0))
	spider.rotation_degrees.z = 24.0
	disc(spider, Vector3.ZERO, 0.022, 0.024, DARK_METAL, Vector3(0, 0, 90))
	for a in [0, 90]:
		box(spider, Vector3.ZERO, Vector3(0.008, 0.155, 0.004), INK, Vector3(a, 0, 0))
	pieces.append(spider)

	# 3: Blower udara optik (WAJIB untuk membersihkan debu tanpa menyentuh cermin utama!)
	var blower := group(self, "BlowerUdaraOptik", Vector3(0.02, 0.235, 0.095))
	dome(blower, Vector3(0, -0.012, 0), 0.024, 0.036, WIRE_B)
	disc(blower, Vector3(0, 0.024, 0), 0.005, 0.034, CHROME, Vector3.ZERO)
	pieces.append(blower)

	# 4: Sel penyangga belakang cermin utama (pegang dari bingkai belakang!)
	var cell := group(self, "SelPenyanggaCermin", Vector3(-0.155, 0.156, 0))
	cell.rotation_degrees.z = 24.0
	disc(cell, Vector3.ZERO, 0.084, 0.026, DARK_METAL, Vector3(0, 0, 90))
	for i in range(3):
		var a := i * TAU / 3.0
		disc(cell, Vector3(-0.016, cos(a) * 0.056, sin(a) * 0.056), 0.009, 0.014, BRASS, Vector3(0, 0, 90))
	pieces.append(cell)

	# 5: Unit fokuser & kolimator presisi
	var focuser := group(self, "UnitFokuserPresisi", Vector3(0.045, 0.268, 0.092))
	disc(focuser, Vector3.ZERO, 0.024, 0.042, DARK_METAL)
	disc(focuser, Vector3(0.028, 0, 0), 0.014, 0.016, GOLD, Vector3(0, 0, 90))
	disc(focuser, Vector3(-0.028, 0, 0), 0.014, 0.016, GOLD, Vector3(0, 0, 90))
	pieces.append(focuser)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 4 or bool(flags.get("mirror_untouched", false))
	if optics_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		optics_led_mat.albedo_color = col
		optics_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	disc(t, Vector3(0, 0.058, 0), 0.034, 0.012, GOLD)
	rim(t, Vector3(0, 0.058, 0.006), 0.032, 0.004, CHROME)
	disc(t, Vector3(0, 0.058, 0.008), 0.026, 0.004, "b8e4f5")

func get_spec() -> Dictionary:
	return {
		"id": "telescope",
		"index": 49,
		"name": "Teleskop observatorium",
		"icon": "telescope",
		"tier": 5,
		"base_pay": 1800,
		"base_xp": 1200,
		"target_time": 105.0,
		"camera_center": Vector3(0.0, 0.20, 0.0),
		"camera_zoom": 1.38,
		"challenge": "Cermin utama parabolik tidak boleh disentuh jari atau alat keras — bersihkan debu hanya memakai blower optik!",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Penutup debu aperture",
				"material": "Buka tabung optik · Tangan",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0.048, 0.022, 0),
				"grip_offset": Vector3(0.030, 0, 0),
				"slot": Vector3(0.44, 0.020, 0.06),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "telescope",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Buka",
				"verb_install": "Tutup"
			},
			{
				"name": "Cincin cermin sekunder",
				"material": "Aluminium anodisasi · PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0.044, 0.020, 0),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(-0.44, 0.016, 0.08),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang"
			},
			{
				"name": "Spider cermin sekunder",
				"material": "Optik sangat rapuh · Tangan",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0.048, 0.022, 0),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(-0.42, 0.020, -0.04),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "telescope",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat hati-hati",
				"verb_install": "Sejajarkan"
			},
			{
				"name": "Blower udara optik",
				"material": "WAJIB · Tiup debu tanpa sentuh cermin!",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.028, 0.036),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.36, 0.020, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "telescope",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Tiup debu cermin",
				"verb_install": "Uji bersih optik",
				"special": "blower_clean",
				"sets_flag": "mirror_untouched",
				"wrong_msg": "Jangan sentuh cermin utama dengan alat logam! Gunakan blower udara (Tangan).",
				"msg_remove": "Debu cermin utama bersih total hanya dengan blower (indikator hijau)!"
			},
			{
				"name": "Sel penyangga cermin",
				"material": "Pegang bingkai belakang · PH1",
				"tool": 0,
				"rotary": true,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(-0.056, -0.022, 0),
				"grip_offset": Vector3(0.032, 0, 0),
				"slot": Vector3(-0.42, 0.030, -0.10),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "telescope",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas sel",
				"verb_install": "Kolimasi cermin",
				"needs_flag": "mirror_untouched",
				"needs_flag_msg": "Tiup debu cermin utama dengan blower dulu sebelum melepas sel penyangga!"
			},
			{
				"name": "Unit fokuser presisi",
				"material": "Mikrometer optik · PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.038),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.34, 0.018, -0.02),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "telescope",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Kalibrasi fokus"
			}
		]
	}
