extends "res://game/item_base.gd"

# Item 41: Mesin pesawat piston (Tingkat 5 - Ekstrem)
# Skala metrik: 46 cm x 34 cm x 28 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Putus ground magneto dulu, urutan busi sesuai silinder 1-4, dan hitung semua baut!

var mag_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan uji mesin boxer 4-silinder pesawat (rata y = 0).
	box(self, Vector3(0, 0.014, 0), Vector3(0.42, 0.028, 0.24), INK)
	# Crankcase aluminium tengah.
	box(self, Vector3(0, 0.145, 0), Vector3(0.18, 0.16, 0.16), STEEL)
	# 4 Silinder berlawanan arah (boxer kiri & kanan) dengan sirip pendingin.
	for sx in [-1, 1]:
		for sz in [-0.042, 0.042]:
			disc(self, Vector3(sx * 0.145, 0.145, sz), 0.036, 0.12, DARK_METAL, Vector3(0, 0, 90))
			for f in range(4):
				rim(self, Vector3(sx * (0.11 + f * 0.024), 0.145, sz), 0.040, 0.004, CHROME, Vector3(0, 0, 90))
	# Hub baling-baling depan.
	disc(self, Vector3(0, 0.145, 0.11), 0.040, 0.055, CHROME)
	# LED ground magneto (Merah = magneto aktif -> Hijau = aman di-ground).
	var led := disc(self, Vector3(0, 0.21, 0.085), 0.010, 0.005, RED)
	mag_led_mat = StandardMaterial3D.new()
	mag_led_mat.albedo_color = Color("e83a2c")
	mag_led_mat.emission_enabled = true
	mag_led_mat.emission = Color("e83a2c")
	mag_led_mat.emission_energy_multiplier = 1.0
	led.material_override = mag_led_mat

	# Komponen langka: Magneto Ganda Dirgantara di puncak crankcase.
	make_rare_accent(self, Vector3(0, 0.185, -0.02), 0.015, "MagnetoGandaDirgantara")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Sakelar ground magneto (WAJIB diputus dulu agar busi tidak memicu!)
	var mag_sw := group(self, "SakelarGroundMagneto", Vector3(-0.075, 0.215, 0.078))
	box(mag_sw, Vector3.ZERO, Vector3(0.036, 0.032, 0.024), RED)
	box(mag_sw, Vector3(0, 0.014, 0.012), Vector3(0.012, 0.020, 0.012), WIRE_Y)
	pieces.append(mag_sw)

	# 1: Cowling pelindung atas mesin
	var cowl := group(self, "CowlingAtas", Vector3(0, 0.245, 0.0))
	box(cowl, Vector3.ZERO, Vector3(0.32, 0.026, 0.16), IVORY)
	box(cowl, Vector3(0, 0.014, 0), Vector3(0.30, 0.006, 0.030), RED)
	pieces.append(cowl)

	# 2: Set busi silinder 1–2 (kiri)
	var plugs_l := group(self, "BusiSilinder12", Vector3(-0.155, 0.205, 0.0))
	for sz in [-0.042, 0.042]:
		disc(plugs_l, Vector3(0, 0, sz), 0.008, 0.042, IVORY, Vector3.ZERO)
		disc(plugs_l, Vector3(0, -0.016, sz), 0.010, 0.014, STEEL, Vector3.ZERO)
	pieces.append(plugs_l)

	# 3: Set busi silinder 3–4 (kanan)
	var plugs_r := group(self, "BusiSilinder34", Vector3(0.155, 0.205, 0.0))
	for sz in [-0.042, 0.042]:
		disc(plugs_r, Vector3(0, 0, sz), 0.008, 0.042, IVORY, Vector3.ZERO)
		disc(plugs_r, Vector3(0, -0.016, sz), 0.010, 0.014, STEEL, Vector3.ZERO)
	pieces.append(plugs_r)

	# 4: Modul magneto ganda dirgantara
	var mag := group(self, "ModulMagnetoGanda", Vector3(0, 0.205, -0.045))
	box(mag, Vector3.ZERO, Vector3(0.095, 0.064, 0.068), DARK_METAL)
	disc(mag, Vector3(-0.026, 0.036, 0), 0.014, 0.012, COPPER, Vector3.ZERO)
	disc(mag, Vector3(0.026, 0.036, 0), 0.014, 0.012, COPPER, Vector3.ZERO)
	pieces.append(mag)

	# 5: Pelat penghitung baut FOD (verifikasi semua baut terhitung!)
	var count_plate := group(self, "PelatHitungBaut", Vector3(0.095, 0.068, 0.095))
	box(count_plate, Vector3.ZERO, Vector3(0.088, 0.056, 0.012), WIRE_Y)
	for i in range(4):
		disc(count_plate, Vector3(-0.027 + i * 0.018, 0, 0.009), 0.006, 0.006, STEEL)
	pieces.append(count_plate)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 1 or bool(flags.get("magneto_grounded", false))
	if mag_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		mag_led_mat.albedo_color = col
		mag_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	box(t, Vector3(0, 0.056, 0), Vector3(0.044, 0.036, 0.032), GOLD)
	disc(t, Vector3(-0.012, 0.078, 0), 0.008, 0.012, COPPER, Vector3.ZERO)
	disc(t, Vector3(0.012, 0.078, 0), 0.008, 0.012, COPPER, Vector3.ZERO)

func get_spec() -> Dictionary:
	return {
		"id": "piston_aero",
		"index": 40,
		"name": "Mesin pesawat piston",
		"icon": "piston-aero",
		"tier": 5,
		"base_pay": 980,
		"base_xp": 740,
		"target_time": 98.0,
		"camera_center": Vector3(0.0, 0.15, 0.0),
		"camera_zoom": 1.32,
		"challenge": "Putus ground magneto dulu, lepas busi urut silinder 1–4, dan verifikasi semua baut terhitung.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Sakelar ground magneto",
				"material": "WAJIB · Matikan pengapian dulu",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.026, 0.034),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.44, 0.018, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "piston-aero",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Putus ground",
				"verb_install": "Aktifkan",
				"sets_flag": "magneto_grounded",
				"msg_remove": "Magneto di-ground aman (hijau)! Busi dan cowling siap dibuka."
			},
			{
				"name": "Cowling pelindung atas",
				"material": "Aluminium dirgantara · PH1",
				"tool": 0,
				"rotary": true,
				"large": true,
				"lift_offset": Vector3(0, 0.056, 0),
				"grip_offset": Vector3(0.036, 0, 0),
				"slot": Vector3(0.44, 0.022, 0.05),
				"slot_rot": Vector3.ZERO,
				"icon": "piston-aero",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Pasang",
				"needs_flag": "magneto_grounded",
				"needs_flag_msg": "Putus sakelar ground magneto dulu sebelum membuka mesin pesawat!"
			},
			{
				"name": "Busi silinder 1–2 (kiri)",
				"material": "Urutan silinder 1–2 · Kunci busi",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci busi / PH1",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.044, 0),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.42, 0.016, -0.02),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang urut",
				"needs_flag": "magneto_grounded"
			},
			{
				"name": "Busi silinder 3–4 (kanan)",
				"material": "Urutan silinder 3–4 · Kunci busi",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci busi / PH1",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.044, 0),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.36, 0.016, -0.02),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang urut",
				"needs_flag": "magneto_grounded"
			},
			{
				"name": "Modul magneto ganda",
				"material": "Pengapian ganda dirgantara",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.048, 0),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.40, 0.024, -0.10),
				"slot_rot": Vector3.ZERO,
				"icon": "piston-aero",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Sinkronkan"
			},
			{
				"name": "Pelat penghitung baut",
				"material": "Audit nol baut tertinggal",
				"tool": 1,
				"alt_tool": 2,
				"tool_label": "Obeng PH0 / Tangan",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.34, 0.016, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "piston-aero",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Hitung baut",
				"verb_install": "Verifikasi 4/4",
				"sets_flag": "bolts_counted",
				"msg_remove": "Semua baut terdata di pelat audit dirgantara.",
				"msg_install": "Audit 100% baut terpasang lengkap tanpa sisa!"
			}
		]
	}
