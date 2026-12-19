extends "res://game/item_base.gd"

# Item 23: Transmisi CVT (Tingkat 3 - Kendaraan)
# Skala metrik: 38 cm x 20 cm x 14 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Susun roller searah putaran dan jangan tukar ring spacer saat membongkar variator CVT.

var align_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Bak transmisi CVT aluminium cor berbentuk oval panjang, rata di meja y = 0.
	box(self, Vector3(0, 0.010, 0), Vector3(0.34, 0.020, 0.13), DARK_METAL)
	box(self, Vector3(0, 0.095, -0.042), Vector3(0.28, 0.150, 0.036), STEEL)
	disc(self, Vector3(-0.125, 0.098, -0.042), 0.078, 0.038, STEEL)
	disc(self, Vector3(0.125, 0.098, -0.042), 0.072, 0.038, STEEL)
	# Poros engkol kiri (variator) & poros kopling ganda kanan.
	disc(self, Vector3(-0.115, 0.098, 0.0), 0.014, 0.088, CHROME)
	disc(self, Vector3(0.115, 0.098, -0.006), 0.054, 0.044, DARK_METAL)
	rim(self, Vector3(0.115, 0.098, 0.018), 0.052, 0.006, STEEL)
	# Indikator arah susunan roller.
	var led := disc(self, Vector3(0, 0.022, 0.048), 0.0075, 0.005, RED, Vector3.ZERO)
	align_led_mat = StandardMaterial3D.new()
	align_led_mat.albedo_color = Color("f0a830")
	align_led_mat.emission_enabled = true
	align_led_mat.emission = Color("f0a830")
	align_led_mat.emission_energy_multiplier = 0.75
	led.material_override = align_led_mat

	# Komponen langka: Roller Tungsten Seimbang di balik rumah variator.
	make_rare_accent(self, Vector3(-0.115, 0.098, -0.018), 0.012, "RollerTungsten")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Baut penutup bak CVT
	var cover_bolt := make_screw(self, Vector3(0.0, 0.142, 0.056), 0.0075)
	pieces.append(cover_bolt)

	# 1: Penutup bak CVT
	var cover := group(self, "TutupBakCVT", Vector3(0, 0.098, 0.038))
	box(cover, Vector3(0, 0, 0), Vector3(0.26, 0.132, 0.018), DARK_METAL)
	disc(cover, Vector3(-0.118, 0, 0), 0.068, 0.020, DARK_METAL)
	disc(cover, Vector3(0.118, 0, 0), 0.064, 0.020, DARK_METAL)
	box(cover, Vector3(0, 0, 0.011), Vector3(0.16, 0.018, 0.004), CHROME)
	pieces.append(cover)

	# 2: Mur & kipas puli depan
	var pulley_nut := group(self, "KipasPuliDepan", Vector3(-0.115, 0.098, 0.022))
	disc(pulley_nut, Vector3.ZERO, 0.056, 0.012, CHROME)
	for i in range(8):
		var a := i * TAU / 8.0
		box(pulley_nut, Vector3(cos(a) * 0.036, sin(a) * 0.036, 0.008), Vector3(0.024, 0.004, 0.006), STEEL, Vector3(0, 0, rad_to_deg(a)))
	disc(pulley_nut, Vector3(0, 0, 0.012), 0.012, 0.010, BRASS)
	pieces.append(pulley_nut)

	# 3: Ring spacer puli (tidak boleh tertukar!)
	var spacer := group(self, "RingSpacerCVT", Vector3(-0.115, 0.098, 0.012))
	rim(spacer, Vector3.ZERO, 0.019, 0.0045, GOLD)
	rim(spacer, Vector3(0, 0, -0.005), 0.016, 0.0035, COPPER)
	pieces.append(spacer)

	# 4: Sabuk V-belt karet bergerigi
	var vbelt := group(self, "SabukVBelt", Vector3(0, 0.098, 0.004))
	box(vbelt, Vector3(0, 0.048, 0), Vector3(0.23, 0.012, 0.018), INK)
	box(vbelt, Vector3(0, -0.048, 0), Vector3(0.23, 0.012, 0.018), INK)
	rim(vbelt, Vector3(-0.115, 0, 0), 0.048, 0.009, INK)
	rim(vbelt, Vector3(0.115, 0, 0), 0.048, 0.009, INK)
	pieces.append(vbelt)

	# 5: Rumah roller & 6 roller searah
	var rollers := group(self, "SetRollerCVT", Vector3(-0.115, 0.098, -0.008))
	disc(rollers, Vector3.ZERO, 0.052, 0.016, STEEL)
	for i in range(6):
		var a := i * TAU / 6.0
		disc(rollers, Vector3(cos(a) * 0.032, sin(a) * 0.032, 0.008), 0.009, 0.012, TEAL if i % 2 == 0 else BRASS)
	pieces.append(rollers)

	add_finish(20.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 6 or bool(flags.get("rollers_aligned", false))
	if align_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("f0a830")
		align_led_mat.albedo_color = col
		align_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "cvt",
		"index": 22,
		"name": "Transmisi CVT",
		"icon": "cvt",
		"tier": 3,
		"base_pay": 420,
		"base_xp": 370,
		"target_time": 68.0,
		"camera_center": Vector3(0.0, 0.098, 0.0),
		"camera_zoom": 1.12,
		"challenge": "Catat posisi ring spacer agar tidak tertukar dan susun 6 roller CVT searah putaran.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Baut tutup CVT",
				"material": "Baut 8 mm · 8 titik",
				"tool": 0,
				"alt_tool": -1,
				"tool_label": "Obeng / Kunci T 8 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.44, 0.016, -0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas baut",
				"verb_install": "Pasang baut",
				"special": "cvt_bolt"
			},
			{
				"name": "Penutup bak CVT",
				"material": "Aluminium cor",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan · Angkat lurus",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.048),
				"grip_offset": Vector3(0.08, 0, 0),
				"slot": Vector3(0.42, 0.018, 0.08),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "cvt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka tutup",
				"verb_install": "Tutup bak",
				"special": "cvt_cover"
			},
			{
				"name": "Kipas puli depan",
				"material": "Mur 22 mm · Tahan puli",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci sok / Tang puli",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.028),
				"grip_offset": Vector3(0.032, 0, 0),
				"slot": Vector3(-0.40, 0.018, 0.04),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "cvt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas puli",
				"verb_install": "Kencangkan puli",
				"special": "cvt_pulley"
			},
			{
				"name": "Ring spacer puli",
				"material": "Jangan tertukar urutan!",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan · Tandai ring",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.020),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.34, 0.016, -0.08),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Tandai & ambil",
				"verb_install": "Susun ring",
				"special": "cvt_spacer",
				"sets_flag": "ring_marked",
				"wrong_msg": "Ring spacer tipis mudah bengkok! Ambil pakai Tangan.",
				"msg_remove": "Urutan ring spacer dicatat agar tidak tertukar saat pasang."
			},
			{
				"name": "Sabuk V-belt",
				"material": "Karet aramid bergerigi",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan bersarung",
				"rotary": false,
				"large": true,
				"heavy": false,
				"lift_offset": Vector3(0, 0, 0.038),
				"grip_offset": Vector3(0.06, 0, 0),
				"slot": Vector3(0.38, 0.018, -0.10),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "cvt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas V-belt",
				"verb_install": "Pasang V-belt",
				"special": "cvt_belt",
				"needs_flag": "ring_marked"
			},
			{
				"name": "Set roller searah",
				"material": "6 roller · Susun searah",
				"tool": 1,
				"alt_tool": 2,
				"tool_label": "Alat susun / Tangan",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.026),
				"grip_offset": Vector3(0.028, 0, 0),
				"slot": Vector3(-0.42, 0.018, 0.14),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "cvt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Susun searah",
				"verb_install": "Pasang searah",
				"special": "cvt_rollers",
				"sets_flag": "rollers_aligned",
				"msg_remove": "6 roller tersusun searah di nampan, bebas aus miring.",
				"msg_install": "Semua roller terpasang searah dengan ring yang tepat."
			}
		]
	}
