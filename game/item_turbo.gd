extends "res://game/item_base.gd"

# Item 28: Turbo (Tingkat 3 - Kendaraan)
# Skala metrik: 26 cm x 22 cm x 20 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Bilah kompresor turbo sangat rapuh — tidak boleh terkena alat logam keras saat membuka keong & roda bilah!

func _ready() -> void:
	position.y = 0.004
	# Dudukan baja turbo rata di meja (y = 0.00 .. 0.020).
	box(self, Vector3(0, 0.010, 0), Vector3(0.22, 0.020, 0.16), DARK_METAL)
	box(self, Vector3(0, 0.052, -0.02), Vector3(0.075, 0.068, 0.075), STEEL)
	# Rumah turbin gas buang belakang (besi cor coklat gelap / karat panas).
	disc(self, Vector3(0, 0.125, -0.052), 0.064, 0.048, RUST)
	rim(self, Vector3(0, 0.125, -0.052), 0.062, 0.016, "6e3622")
	# Cartridge oli tengah (CHRA) + pipa oli kuningan.
	disc(self, Vector3(0, 0.125, -0.010), 0.036, 0.042, DARK_METAL)
	disc(self, Vector3(0, 0.172, -0.010), 0.008, 0.032, BRASS, Vector3.ZERO)
	# Backplate kompresor tempat roda bilah duduk.
	disc(self, Vector3(0, 0.125, 0.014), 0.058, 0.010, STEEL)

	# Komponen langka: Roda Kompresor Billet di poros tengah.
	make_rare_accent(self, Vector3(0, 0.125, 0.018), 0.012, "RodaKompresorBillet")

	# --- 5 Komponen Lepas Pasang ---
	# 0: Aktuator wastegate samping
	var wastegate := group(self, "AktuatorWastegate", Vector3(0.082, 0.155, -0.018))
	disc(wastegate, Vector3(0, 0, 0), 0.024, 0.036, BRASS, Vector3(0, 0, 90))
	box(wastegate, Vector3(-0.028, -0.026, -0.018), Vector3(0.006, 0.058, 0.006), CHROME, Vector3(0, 0, 22))
	pieces.append(wastegate)

	# 1: Klem V-band pengunci rumah keong
	var vband := group(self, "KlemVBandTurbo", Vector3(0, 0.125, 0.020))
	rim(vband, Vector3.ZERO, 0.062, 0.007, STEEL)
	box(vband, Vector3(0, 0.066, 0), Vector3(0.028, 0.012, 0.012), BRASS)
	pieces.append(vband)

	# 2: Rumah keong kompresor aluminium poles
	var snail := group(self, "RumahKeongKompresor", Vector3(0, 0.125, 0.044))
	rim(snail, Vector3(0, 0, 0), 0.058, 0.022, CHROME)
	disc(snail, Vector3(0, 0, 0.016), 0.036, 0.016, CHROME)
	disc(snail, Vector3(0, 0, 0.022), 0.024, 0.010, INK)
	disc(snail, Vector3(-0.062, 0.042, 0), 0.018, 0.052, CHROME, Vector3(0, 0, 90))
	pieces.append(snail)

	# 3: Mur pengunci poros kompresor (ulir halus presisi)
	var shaft_nut := make_screw(self, Vector3(0, 0.125, 0.046), 0.0075)
	pieces.append(shaft_nut)

	# 4: Roda bilah kompresor (sangat rapuh! Dilarang kena alat keras!)
	var wheel := group(self, "RodaBilahKompresor", Vector3(0, 0.125, 0.032))
	disc(wheel, Vector3(0, 0, -0.006), 0.040, 0.010, CHROME)
	disc(wheel, Vector3(0, 0, 0.004), 0.012, 0.016, GOLD)
	for i in range(8):
		var a := i * TAU / 8.0
		box(wheel, Vector3(cos(a) * 0.024, sin(a) * 0.024, 0.002), Vector3(0.028, 0.003, 0.012), CHROME, Vector3(22, 0, rad_to_deg(a)))
	pieces.append(wheel)

	add_finish(20.0)

func get_spec() -> Dictionary:
	return {
		"id": "turbo",
		"index": 27,
		"name": "Turbo",
		"icon": "turbo",
		"tier": 3,
		"base_pay": 470,
		"base_xp": 410,
		"target_time": 66.0,
		"camera_center": Vector3(0.0, 0.125, 0.0),
		"camera_zoom": 1.06,
		"challenge": "Bilah kompresor aluminium sangat rapuh — jauhkan alat keras dan angkat lurus pakai Tangan.",
		"order": [0, 1, 2, 3, 4, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Aktuator wastegate",
				"material": "Baut braket 10 mm",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Obeng / Kunci 10 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0.028, 0.018, 0),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.42, 0.024, -0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "turbo",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas aktuator",
				"verb_install": "Pasang aktuator",
				"special": "wastegate"
			},
			{
				"name": "Klem V-band keong",
				"material": "Baja tahan karat",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci / Tang V-band",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.026),
				"grip_offset": Vector3(0.048, 0, 0),
				"slot": Vector3(-0.40, 0.018, 0.04),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka V-band",
				"verb_install": "Kunci V-band",
				"special": "vband_clamp",
				"sets_flag": "vband_open"
			},
			{
				"name": "Rumah keong kompresor",
				"material": "Aluminium poles · Tarik lurus",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan · Tarik lurus",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.056),
				"grip_offset": Vector3(0.052, 0, 0),
				"slot": Vector3(0.38, 0.032, 0.06),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "turbo",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Tarik lurus",
				"verb_install": "Pasang keong",
				"special": "compressor_housing",
				"needs_flag": "vband_open",
				"wrong_msg": "Jangan congkel rumah keong dengan logam! Tarik lurus pakai Tangan."
			},
			{
				"name": "Mur poros kompresor",
				"material": "Ulir presisi seimbang",
				"tool": 1,
				"alt_tool": -1,
				"tool_label": "Kunci presisi PH0",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.022),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.34, 0.016, -0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Kendurkan presisi",
				"verb_install": "Kencangkan torsi",
				"special": "turbo_nut",
				"wrong_msg": "Poros turbo bisa tidak seimbang! Pakai kunci presisi PH0."
			},
			{
				"name": "Roda bilah kompresor",
				"material": "Bilah tipis · Bebas alat keras!",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan bersarung lembut",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.044),
				"grip_offset": Vector3(0.032, 0, 0),
				"slot": Vector3(-0.40, 0.022, 0.14),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "turbo",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat bilah aman",
				"verb_install": "Pasang bilah",
				"special": "turbo_blades",
				"sets_flag": "blades_safe",
				"wrong_msg": "Bilah kompresor rapuh! Jangan kena alat keras, pakai Tangan!",
				"msg_remove": "Bilah kompresor terangkat utuh tanpa bengkok sedikit pun!"
			}
		]
	}
