extends "res://game/item_base.gd"

# Item 22: Rem cakram (Tingkat 3 - Kendaraan)
# Skala metrik: 29 cm x 28 cm x 14 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Gantung kaliper ke kait pengaman (jangan menjuntai di selang rem) & jaga kampas bersih dari minyak rem.

var hook_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan hub roda & tiang kait gantung kaliper di sisi kiri.
	box(self, Vector3(0, 0.009, 0), Vector3(0.28, 0.018, 0.14), DARK_METAL)
	box(self, Vector3(-0.115, 0.125, -0.03), Vector3(0.016, 0.23, 0.016), STEEL)
	box(self, Vector3(-0.092, 0.235, -0.015), Vector3(0.056, 0.012, 0.012), STEEL)
	# Kait S kuning untuk menggantung kaliper.
	rim(self, Vector3(-0.072, 0.214, -0.008), 0.014, 0.0035, GOLD, Vector3(90, 0, 0))
	# Dudukan poros hub belakang piringan.
	disc(self, Vector3(0.01, 0.145, -0.036), 0.044, 0.040, DARK_METAL)
	box(self, Vector3(0.01, 0.075, -0.044), Vector3(0.042, 0.12, 0.022), DARK_METAL)
	# Selang rem karet fleksibel yang tidak boleh ketarik.
	box(self, Vector3(0.085, 0.210, -0.022), Vector3(0.012, 0.095, 0.012), INK, Vector3(0, 0, 26))
	# Lampu status gantung kaliper.
	var led := disc(self, Vector3(-0.115, 0.022, 0.042), 0.008, 0.005, RED, Vector3.ZERO)
	hook_led_mat = StandardMaterial3D.new()
	hook_led_mat.albedo_color = Color("e05336")
	hook_led_mat.emission_enabled = true
	hook_led_mat.emission = Color("e05336")
	hook_led_mat.emission_energy_multiplier = 0.8
	led.material_override = hook_led_mat

	# Komponen langka: Kampas Keramik Karbon tersembunyi di balik kaliper.
	make_rare_accent(self, Vector3(0.01, 0.145, -0.012), 0.012, "KampasKeramikKarbon")

	# --- 5 Komponen Lepas Pasang ---
	# 0: Baut braket kaliper
	var bracket_bolt := make_screw(self, Vector3(0.088, 0.185, 0.024), 0.0085)
	pieces.append(bracket_bolt)

	# 1: Kaliper rem merah (diangkat & digantung ke kait agar tidak menjuntai!)
	var caliper := group(self, "KaliperRem", Vector3(0.084, 0.148, 0.006))
	box(caliper, Vector3(0, 0, 0), Vector3(0.068, 0.110, 0.052), RED)
	box(caliper, Vector3(-0.018, 0, 0.018), Vector3(0.036, 0.088, 0.020), DARK_METAL)
	disc(caliper, Vector3(0.014, 0.020, 0.028), 0.014, 0.008, CHROME)
	disc(caliper, Vector3(0.014, -0.020, 0.028), 0.014, 0.008, CHROME)
	pieces.append(caliper)

	# 2: Pin pengunci kampas
	var pad_pin := make_screw(self, Vector3(0.056, 0.148, 0.022), 0.0065)
	pieces.append(pad_pin)

	# 3: Sepasang kampas rem (tidak boleh kena minyak rem!)
	var pads := group(self, "KampasRem", Vector3(0.064, 0.148, 0.002))
	for sz in [-1, 1]:
		box(pads, Vector3(0, 0, sz * 0.011), Vector3(0.044, 0.056, 0.006), COPPER)
		box(pads, Vector3(0, 0, sz * 0.007), Vector3(0.040, 0.050, 0.004), INK)
	pieces.append(pads)

	# 4: Piringan cakram berventilasi
	var rotor := group(self, "PiringanCakram", Vector3(0.01, 0.145, 0.002))
	disc(rotor, Vector3.ZERO, 0.118, 0.010, CHROME)
	disc(rotor, Vector3.ZERO, 0.052, 0.016, DARK_METAL)
	rim(rotor, Vector3(0, 0, 0.006), 0.088, 0.002, STEEL)
	for i in range(6):
		var ang := i * TAU / 6.0
		disc(rotor, Vector3(cos(ang) * 0.034, sin(ang) * 0.034, 0.009), 0.005, 0.005, STEEL)
		disc(rotor, Vector3(cos(ang) * 0.088, sin(ang) * 0.088, 0.006), 0.006, 0.003, INK)
	pieces.append(rotor)

	add_finish(20.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var hung := step >= 2 or bool(flags.get("caliper_hung", false))
	if hook_led_mat:
		var col := Color(SAFE_GREEN) if hung else Color("e05336")
		hook_led_mat.albedo_color = col
		hook_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "disc_brake",
		"index": 21,
		"name": "Rem cakram",
		"icon": "disc-brake",
		"tier": 3,
		"base_pay": 405,
		"base_xp": 360,
		"target_time": 66.0,
		"camera_center": Vector3(0.01, 0.14, 0.0),
		"camera_zoom": 1.08,
		"challenge": "Gantung kaliper di kait agar selang rem tidak menjuntai, dan jaga kampas bebas minyak rem.",
		"order": [0, 1, 2, 3, 4, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Baut braket kaliper",
				"material": "Baja torsi 12 mm",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci / Tang torsi",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.020),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.42, 0.016, -0.06),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Kendurkan",
				"verb_install": "Kencangkan",
				"special": "caliper_bolt"
			},
			{
				"name": "Kaliper rem",
				"material": "Gantung di kait aman!",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan · Kait gantung",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0.036, 0.025, 0.030),
				"grip_offset": Vector3(0.034, 0, 0),
				"slot": Vector3(-0.072, 0.145, 0.012),
				"slot_rot": Vector3.ZERO,
				"icon": "disc-brake",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Gantung kaliper",
				"verb_install": "Pasang kaliper",
				"special": "hang_caliper",
				"sets_flag": "caliper_hung",
				"msg_remove": "Kaliper tergantung aman di kait! Selang rem bebas tarikan.",
				"msg_install": "Kaliper terpasang kembali di dudukan cakram."
			},
			{
				"name": "Pin pengunci kampas",
				"material": "Baja presisi",
				"tool": 1,
				"alt_tool": -1,
				"tool_label": "Obeng PH0 · Pin",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.36, 0.016, -0.06),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Tarik pin",
				"verb_install": "Kunci pin",
				"special": "pad_pin",
				"needs_flag": "caliper_hung",
				"needs_flag_msg": "Gantung kaliper dulu sebelum melepas pin kampas!"
			},
			{
				"name": "Kampas rem",
				"material": "Jaga kering dari minyak!",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan bersih",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0.025, 0, 0.025),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.42, 0.018, 0.08),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "disc-brake",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat bersih",
				"verb_install": "Susun kampas",
				"special": "clean_pads",
				"needs_flag": "caliper_hung",
				"sets_flag": "pads_clean",
				"wrong_msg": "Jangan pakai alat berminyak pada kampas! Pakai Tangan bersih.",
				"msg_remove": "Kampas rem bersih dari kontaminasi minyak rem."
			},
			{
				"name": "Piringan cakram",
				"material": "Baja ventilasi 240 mm",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Obeng / Kunci hub",
				"rotary": true,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.048),
				"grip_offset": Vector3(0.065, 0, 0),
				"slot": Vector3(0.38, 0.018, 0.06),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "disc-brake",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas cakram",
				"verb_install": "Pasang cakram",
				"special": "brake_rotor",
				"needs_flag": "caliper_hung"
			}
		]
	}
