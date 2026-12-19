extends "res://game/item_base.gd"

# Item 42: Jet mini (Tingkat 5 - Ekstrem)
# Skala metrik: 46 cm x 24 cm x 24 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Hitungan benda asing (FOD) ketat — inspeksi intake dulu, tidak ada alat boleh tertinggal!

var fod_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan uji turbin jet mini (rata y = 0).
	box(self, Vector3(0, 0.012, 0), Vector3(0.38, 0.024, 0.18), INK)
	for sx in [-0.11, 0.11]:
		box(self, Vector3(sx, 0.068, 0), Vector3(0.024, 0.095, 0.14), DARK_METAL)
	# Nozel exhaust belakang (baja panas kebiruan).
	disc(self, Vector3(-0.18, 0.135, 0), 0.048, 0.10, "495c68", Vector3(0, 0, 90))
	rim(self, Vector3(-0.228, 0.135, 0), 0.046, 0.005, COPPER, Vector3(0, 0, 90))
	# Lampu status FOD-clear (Merah -> Hijau).
	var led := disc(self, Vector3(0.16, 0.028, 0.075), 0.010, 0.006, RED, Vector3.ZERO)
	fod_led_mat = StandardMaterial3D.new()
	fod_led_mat.albedo_color = Color("e83a2c")
	fod_led_mat.emission_enabled = true
	fod_led_mat.emission = Color("e83a2c")
	fod_led_mat.emission_energy_multiplier = 1.0
	led.material_override = fod_led_mat

	# Komponen langka: Bilah Turbin Inconel di pusat poros belakang.
	make_rare_accent(self, Vector3(-0.08, 0.135, 0), 0.016, "BilahTurbinInconel")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Kisi inspeksi FOD intake (WAJIB cek benda asing dulu!)
	var fod_screen := group(self, "KisiInspeksiFOD", Vector3(0.185, 0.135, 0))
	rim(fod_screen, Vector3.ZERO, 0.074, 0.008, WIRE_Y, Vector3(0, 0, 90))
	for i in range(4):
		box(fod_screen, Vector3(0.004, 0, 0), Vector3(0.004, 0.135, 0.005), STEEL, Vector3(i * 45.0, 0, 0))
	pieces.append(fod_screen)

	# 1: Kerucut hidung kompresor (spinner)
	var spinner := group(self, "KerucutKompresor", Vector3(0.155, 0.135, 0))
	dome(spinner, Vector3.ZERO, 0.032, 0.042, RED)
	spinner.rotation_degrees.z = -90
	pieces.append(spinner)

	# 2: Casing luar turbin aluminium
	var casing := group(self, "CasingTurbinJet", Vector3(0.01, 0.135, 0))
	disc(casing, Vector3.ZERO, 0.078, 0.24, CHROME, Vector3(0, 0, 90))
	for sx in [-0.09, 0.09]:
		rim(casing, Vector3(sx, 0, 0), 0.080, 0.005, RED, Vector3(0, 0, 90))
	pieces.append(casing)

	# 3: Roda kompresor sentrifugal billet
	var comp_wheel := group(self, "RodaKompresorJet", Vector3(0.105, 0.135, 0))
	disc(comp_wheel, Vector3.ZERO, 0.056, 0.032, STEEL, Vector3(0, 0, 90))
	for i in range(6):
		var b := group(comp_wheel, "BilahK_%d" % i, Vector3.ZERO)
		b.rotation_degrees.x = i * 60.0
		box(b, Vector3(0.006, 0.032, 0), Vector3(0.020, 0.034, 0.005), CHROME)
	pieces.append(comp_wheel)

	# 4: Ruang bakar annular (combustion chamber)
	var comb := group(self, "RuangBakarAnnular", Vector3(-0.005, 0.135, 0))
	disc(comb, Vector3.ZERO, 0.060, 0.11, COPPER, Vector3(0, 0, 90))
	for i in range(6):
		var a := i * TAU / 6.0
		disc(comb, Vector3(0, cos(a) * 0.058, sin(a) * 0.058), 0.008, 0.012, INK)
	pieces.append(comb)

	# 5: Roda turbin Inconel tahan panas
	var turb_wheel := group(self, "RodaTurbinInconel", Vector3(-0.105, 0.135, 0))
	disc(turb_wheel, Vector3.ZERO, 0.052, 0.024, DARK_METAL, Vector3(0, 0, 90))
	rim(turb_wheel, Vector3.ZERO, 0.050, 0.006, GOLD, Vector3(0, 0, 90))
	pieces.append(turb_wheel)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 1 or bool(flags.get("fod_cleared", false))
	if fod_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		fod_led_mat.albedo_color = col
		fod_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	disc(t, Vector3(0, 0.058, 0), 0.030, 0.012, GOLD)
	for i in range(8):
		var b := group(t, "Blade", Vector3(0, 0.058, 0))
		b.rotation_degrees.z = i * 45.0
		box(b, Vector3(0, 0.032, 0), Vector3(0.007, 0.012, 0.010), CHROME)

func get_spec() -> Dictionary:
	return {
		"id": "mini_jet",
		"index": 41,
		"name": "Jet mini",
		"icon": "mini-jet",
		"tier": 5,
		"base_pay": 1040,
		"base_xp": 780,
		"target_time": 98.0,
		"camera_center": Vector3(0.0, 0.135, 0.0),
		"camera_zoom": 1.30,
		"challenge": "Inspeksi benda asing (FOD) di intake dulu — tidak boleh ada sekrup atau alat tertinggal di turbin!",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Kisi inspeksi FOD intake",
				"material": "WAJIB · Cek intake bebas FOD",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0.042, 0, 0),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.44, 0.018, 0.08),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "mini-jet",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Inspeksi FOD",
				"verb_install": "Verifikasi bersih",
				"sets_flag": "fod_cleared",
				"msg_remove": "Intake bebas benda asing (FOD clear)! Kompresor aman dibuka."
			},
			{
				"name": "Kerucut hidung kompresor",
				"material": "Aluminium CNC · Ulir kiri PH1",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0.040, 0, 0),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.42, 0.022, -0.02),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Putar lepas",
				"verb_install": "Kencangkan",
				"needs_flag": "fod_cleared",
				"needs_flag_msg": "Lakukan inspeksi FOD intake dulu sebelum membuka turbin jet!"
			},
			{
				"name": "Casing luar turbin",
				"material": "Paduan dirgantara · PH1",
				"tool": 0,
				"rotary": true,
				"large": true,
				"lift_offset": Vector3(0, 0.068, 0),
				"grip_offset": Vector3(0.038, 0, 0),
				"slot": Vector3(0.45, 0.048, 0.05),
				"slot_rot": Vector3.ZERO,
				"icon": "mini-jet",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat casing",
				"verb_install": "Tutup casing",
				"needs_flag": "fod_cleared"
			},
			{
				"name": "Roda kompresor sentrifugal",
				"material": "Billet 120.000 RPM · Rapuh",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Tang karet",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0.046, 0.024, 0),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.36, 0.024, 0.08),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "mini-jet",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Tarik lurus",
				"verb_install": "Pasang seimbang",
				"wrong_msg": "Bilah kompresor jet sangat tajam & presisi! Gunakan Tangan/Tang karet."
			},
			{
				"name": "Ruang bakar annular",
				"material": "Inconel tahan 900 °C",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.052, 0),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(-0.38, 0.036, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "mini-jet",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang"
			},
			{
				"name": "Roda turbin Inconel",
				"material": "Superalloy · PH0 presisi",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(-0.040, 0.020, 0),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.34, 0.022, -0.02),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "mini-jet",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang"
			}
		]
	}
