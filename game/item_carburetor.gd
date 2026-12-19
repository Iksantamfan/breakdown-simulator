extends "res://game/item_base.gd"

# Item 21: Karburator (Tingkat 3 - Kendaraan)
# Skala metrik: 18 cm x 20 cm x 14 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Kuras bensin lewat baut pembuangan dulu, lalu masukkan semua jet kecil ke nampan bersekat 1-5 agar tidak hilang.

var drain_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan logam uji karburator agar berdiri stabil di meja (y = 0.00 .. 0.022).
	box(self, Vector3(0, 0.009, 0), Vector3(0.18, 0.018, 0.13), DARK_METAL)
	box(self, Vector3(0, 0.022, -0.02), Vector3(0.09, 0.010, 0.07), STEEL)
	# Nampan bersekat 1-5 mini di sisi kiri alas untuk penanda jet.
	box(self, Vector3(-0.068, 0.020, 0.036), Vector3(0.036, 0.008, 0.044), INK)
	for s in range(4):
		box(self, Vector3(-0.068, 0.024, 0.020 + s * 0.010), Vector3(0.032, 0.004, 0.002), BRASS)

	# Badan utama karburator aluminium cor (venturi horizontal + menara skep).
	disc(self, Vector3(0, 0.105, 0), 0.036, 0.128, CHROME, Vector3(0, 0, 90))
	rim(self, Vector3(-0.062, 0.105, 0), 0.038, 0.006, DARK_METAL, Vector3(0, 0, 90))
	rim(self, Vector3(0.062, 0.105, 0), 0.038, 0.006, DARK_METAL, Vector3(0, 0, 90))
	disc(self, Vector3(0, 0.105, 0), 0.024, 0.132, INK, Vector3(0, 0, 90))
	# Menara silinder skep gas di atas venturi.
	disc(self, Vector3(0, 0.148, 0), 0.024, 0.056, STEEL, Vector3.ZERO)
	# Tuas choke samping + selang bensin + indikator status kuras bensin.
	box(self, Vector3(0.046, 0.124, 0.024), Vector3(0.016, 0.042, 0.010), RED, Vector3(0, 0, -18))
	disc(self, Vector3(-0.042, 0.128, 0.026), 0.006, 0.028, BRASS, Vector3(90, 0, 0))
	var led := disc(self, Vector3(0.056, 0.024, 0.044), 0.007, 0.005, RED, Vector3.ZERO)
	drain_led_mat = StandardMaterial3D.new()
	drain_led_mat.albedo_color = Color("e05336")
	drain_led_mat.emission_enabled = true
	drain_led_mat.emission = Color("e05336")
	drain_led_mat.emission_energy_multiplier = 0.85
	led.material_override = drain_led_mat

	# Komponen langka tersembunyi di ruang dalam karburator: Jet Utama Emas Terkalibrasi.
	var rare := make_rare_accent(self, Vector3(0.018, 0.072, 0.012), 0.0085, "JetUtamaEmas")
	disc(rare, Vector3(0, 0.006, 0), 0.004, 0.012, GOLD, Vector3.ZERO)

	# --- 5 Komponen Lepas Pasang ---
	# 0: Baut kuras bensin (di sisi bawah mangkuk, kuras bensin dulu!)
	var drain_bolt := make_screw(self, Vector3(0.036, 0.046, 0.034), 0.0075, Vector3(0, 35, 0))
	pieces.append(drain_bolt)

	# 1: Tutup skep & pegas gas (atas menara karburator)
	var top_cap := group(self, "TutupSkepGas", Vector3(0, 0.184, 0))
	disc(top_cap, Vector3(0, 0.004, 0), 0.027, 0.014, DARK_METAL, Vector3.ZERO)
	rim(top_cap, Vector3(0, 0.010, 0), 0.027, 0.004, CHROME, Vector3.ZERO)
	disc(top_cap, Vector3(0, 0.022, 0), 0.007, 0.024, BRASS, Vector3.ZERO)
	pieces.append(top_cap)

	# 2: Mangkuk pelampung (float bowl bawah)
	var bowl := group(self, "MangkukPelampung", Vector3(0, 0.056, 0))
	box(bowl, Vector3(0, 0, 0), Vector3(0.074, 0.048, 0.068), STEEL)
	box(bowl, Vector3(0, 0.025, 0), Vector3(0.078, 0.005, 0.072), INK)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			disc(bowl, Vector3(sx * 0.032, 0.022, sz * 0.028), 0.004, 0.010, CHROME, Vector3.ZERO)
	pieces.append(bowl)

	# 3: Pelampung & jarum bensin (di dalam mangkuk)
	var floater := group(self, "PelampungKarbu", Vector3(0, 0.068, 0.006))
	for sx in [-1, 1]:
		disc(floater, Vector3(sx * 0.018, 0, 0), 0.013, 0.022, IVORY, Vector3.ZERO)
	box(floater, Vector3(0, 0.006, -0.008), Vector3(0.042, 0.004, 0.008), BRASS)
	disc(floater, Vector3(0, -0.004, -0.008), 0.003, 0.014, COPPER, Vector3.ZERO)
	pieces.append(floater)

	# 4: Set jet utama & pilot (sangat kecil, masuk nampan sekat!)
	var jets := group(self, "JetUtamaPilot", Vector3(-0.012, 0.076, 0.014))
	disc(jets, Vector3(0, 0, 0), 0.0055, 0.020, BRASS, Vector3.ZERO)
	disc(jets, Vector3(0.015, -0.002, 0), 0.0038, 0.018, GOLD, Vector3.ZERO)
	box(jets, Vector3(0, 0.010, 0), Vector3(0.008, 0.002, 0.002), INK)
	pieces.append(jets)

	add_finish(20.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var drained := step >= 1 or bool(flags.get("fuel_drained", false))
	if drain_led_mat:
		var col := Color(SAFE_GREEN) if drained else Color("e05336")
		drain_led_mat.albedo_color = col
		drain_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "carburetor",
		"index": 20,
		"name": "Karburator",
		"icon": "carburetor",
		"tier": 3,
		"base_pay": 390,
		"base_xp": 350,
		"target_time": 66.0,
		"camera_center": Vector3(0.0, 0.105, 0.0),
		"challenge": "Kuras bensin lewat baut pembuangan dulu, lalu simpan jet kecil ke nampan bersekat 1–5.",
		"order": [0, 1, 2, 3, 4, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Baut kuras bensin",
				"material": "Kuras bensin dulu!",
				"tool": 0,
				"alt_tool": -1,
				"tool_label": "Obeng PH1 · Kuras",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.016),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.44, 0.016, -0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Kuras",
				"verb_install": "Tutup",
				"special": "drain_fuel",
				"sets_flag": "fuel_drained",
				"msg_remove": "Bensin terkuras habis. Mangkuk dan jet aman dibuka.",
				"msg_install": "Baut kuras bensin dikencangkan rapat."
			},
			{
				"name": "Tutup skep gas",
				"material": "Aluminium ulir halus",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Tang karet",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.032, 0),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.40, 0.020, 0.02),
				"slot_rot": Vector3.ZERO,
				"icon": "carburetor",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Putar lepas",
				"verb_install": "Pasang ulir",
				"special": "carb_cap",
				"needs_flag": "fuel_drained",
				"needs_flag_msg": "Kuras bensin dulu lewat baut pembuangan!"
			},
			{
				"name": "Mangkuk pelampung",
				"material": "Aluminium cor",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Obeng PH1 · 4 baut",
				"rotary": true,
				"large": true,
				"heavy": false,
				"lift_offset": Vector3(0, -0.028, 0.032),
				"grip_offset": Vector3(0.035, 0, 0),
				"slot": Vector3(0.36, 0.026, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "carburetor",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka mangkuk",
				"verb_install": "Pasang mangkuk",
				"special": "float_bowl",
				"needs_flag": "fuel_drained",
				"needs_flag_msg": "Mangkuk masih penuh bensin! Kuras dulu."
			},
			{
				"name": "Pelampung & jarum",
				"material": "Plastik ringan · Rapuh",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan bersarung",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, -0.022, 0.028),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.42, 0.018, 0.12),
				"slot_rot": Vector3.ZERO,
				"icon": "carburetor",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Angkat pelan",
				"verb_install": "Pasang pin",
				"special": "float_needle",
				"wrong_msg": "Pelampung mudah penyok! Angkat pakai Tangan saja."
			},
			{
				"name": "Jet utama & pilot",
				"material": "Kuningan · Nampan sekat",
				"tool": 1,
				"alt_tool": -1,
				"tool_label": "Obeng PH0 presisi",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, -0.018, 0.022),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.34, 0.018, -0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Simpan ke sekat",
				"verb_install": "Pasang jet",
				"special": "carb_jets",
				"sets_flag": "jets_sorted",
				"wrong_msg": "Alur jet kuningan bisa slek! Pakai obeng PH0 presisi.",
				"msg_remove": "Jet utama & pilot masuk nampan bersekat dengan aman.",
				"msg_install": "Jet utama & pilot terkalibrasi kembali."
			}
		]
	}
