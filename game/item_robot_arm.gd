extends "res://game/item_base.gd"

# Item 39: Lengan robot industri (Tingkat 4 - Industri)
# Skala metrik: 42 cm x 38 cm x 24 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Kunci rem sumbu sebelum ganti motor servo, lalu kalibrasi tiap sumbu J1-J3!

var cal_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Basis putar J1 (oranye-hitam robotik industri, rata y = 0).
	disc(self, Vector3(-0.06, 0.022, 0), 0.105, 0.044, DARK_METAL, Vector3.ZERO)
	disc(self, Vector3(-0.06, 0.068, 0), 0.072, 0.056, "d9732a", Vector3.ZERO)
	# Lengan bawah (J2) miring ke kanan atas.
	box(self, Vector3(-0.01, 0.175, 0), Vector3(0.062, 0.185, 0.064), "d9732a", Vector3(0, 0, -26))
	# Sendi siku (J3) & lengan depan.
	disc(self, Vector3(0.042, 0.255, 0), 0.042, 0.080, INK)
	box(self, Vector3(0.125, 0.245, 0), Vector3(0.145, 0.050, 0.052), "d9732a", Vector3(0, 0, -8))
	# Gripper mekanis di ujung lengan.
	box(self, Vector3(0.205, 0.235, 0), Vector3(0.028, 0.054, 0.056), DARK_METAL)
	for sy in [-1, 1]:
		box(self, Vector3(0.232, 0.235 + sy * 0.018, 0), Vector3(0.036, 0.009, 0.018), CHROME)
	# LED kalibrasi sumbu J1-J3.
	var led := disc(self, Vector3(-0.06, 0.072, 0.075), 0.010, 0.006, RED)
	cal_led_mat = StandardMaterial3D.new()
	cal_led_mat.albedo_color = Color("e83a2c")
	cal_led_mat.emission_enabled = true
	cal_led_mat.emission = Color("e83a2c")
	cal_led_mat.emission_energy_multiplier = 1.0
	led.material_override = cal_led_mat

	# Komponen langka: Encoder Optik 24-Bit di sendi bahu.
	make_rare_accent(self, Vector3(-0.052, 0.125, 0.034), 0.014, "EncoderOptik24Bit")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Kunci rem sumbu (wajib sebelum melepas motor!)
	var axis_brake := group(self, "KunciRemSumbu", Vector3(-0.128, 0.088, 0.032))
	box(axis_brake, Vector3.ZERO, Vector3(0.026, 0.042, 0.030), RED)
	box(axis_brake, Vector3(-0.016, 0, 0), Vector3(0.016, 0.014, 0.014), WIRE_Y)
	pieces.append(axis_brake)

	# 1: Penutup sendi bahu J2
	var j2_cov := group(self, "PenutupSendiBahu", Vector3(-0.052, 0.125, 0.052))
	disc(j2_cov, Vector3.ZERO, 0.044, 0.016, INK)
	make_screw(j2_cov, Vector3(-0.024, 0, 0.009), 0.006)
	make_screw(j2_cov, Vector3(0.024, 0, 0.009), 0.006)
	pieces.append(j2_cov)

	# 2: Harness kabel servo
	var harness := group(self, "HarnessKabelServo", Vector3(0.015, 0.195, 0.040))
	box(harness, Vector3.ZERO, Vector3(0.095, 0.018, 0.016), INK, Vector3(0, 0, 32))
	box(harness, Vector3(-0.036, -0.022, 0.004), Vector3(0.018, 0.018, 0.014), WIRE_B)
	pieces.append(harness)

	# 3: Motor servo utama J2 (berat)
	var servo := group(self, "MotorServoJ2", Vector3(-0.052, 0.125, 0.036))
	disc(servo, Vector3.ZERO, 0.034, 0.048, DARK_METAL)
	rim(servo, Vector3(0, 0, 0.022), 0.030, 0.005, COPPER)
	pieces.append(servo)

	# 4: Reducer harmonik presisi
	var reducer := group(self, "ReducerHarmonik", Vector3(0.042, 0.255, 0.046))
	disc(reducer, Vector3.ZERO, 0.032, 0.022, CHROME)
	rim(reducer, Vector3(0, 0, 0.010), 0.026, 0.004, GOLD)
	pieces.append(reducer)

	# 5: Modul kalibrasi encoder optik
	var enc := group(self, "KalibrasiEncoder", Vector3(0.042, 0.255, 0.062))
	box(enc, Vector3.ZERO, Vector3(0.038, 0.038, 0.012), PCB)
	disc(enc, Vector3(0, 0, 0.008), 0.010, 0.004, GOLD)
	pieces.append(enc)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 6 or bool(flags.get("axes_calibrated", false))
	if cal_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		cal_led_mat.albedo_color = col
		cal_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	disc(t, Vector3(0, 0.058, 0), 0.030, 0.010, GOLD)
	disc(t, Vector3(0, 0.058, 0.007), 0.022, 0.005, PCB)
	rim(t, Vector3(0, 0.058, 0.009), 0.016, 0.003, CHROME)

func get_spec() -> Dictionary:
	return {
		"id": "robot_arm",
		"index": 38,
		"name": "Lengan robot industri",
		"icon": "robot-arm",
		"tier": 4,
		"base_pay": 870,
		"base_xp": 660,
		"target_time": 96.0,
		"camera_center": Vector3(0.02, 0.16, 0.0),
		"camera_zoom": 1.30,
		"challenge": "Kunci rem sumbu sebelum membuka motor servo, lalu kalibrasi ulang tiap sumbu encoder optik.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Kunci rem sumbu",
				"material": "WAJIB · Cegah lengan jatuh",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Tang · Pengunci",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(-0.034, 0, 0.024),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.44, 0.020, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "robot-arm",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Kunci rem",
				"verb_install": "Lepas rem",
				"sets_flag": "axis_braked",
				"msg_remove": "Rem sumbu J1–J3 terkunci! Sendi bahu aman dibongkar."
			},
			{
				"name": "Penutup sendi bahu J2",
				"material": "Aluminium · 2 sekrup PH1",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.038),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.42, 0.018, -0.04),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Pasang",
				"needs_flag": "axis_braked",
				"needs_flag_msg": "Kunci rem sumbu dulu agar lengan robot tidak jatuh!"
			},
			{
				"name": "Harness kabel servo",
				"material": "Konektor sinyal rapuh",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "robot-arm",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Cabut",
				"verb_install": "Colokkan",
				"needs_flag": "axis_braked"
			},
			{
				"name": "Motor servo utama J2",
				"material": "Brushless torsi tinggi",
				"tool": 3,
				"alt_tool": 2,
				"tool_label": "Tang / Crane · Servo",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.056),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(0.44, 0.032, 0.05),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "robot-arm",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang",
				"needs_flag": "axis_braked"
			},
			{
				"name": "Reducer harmonik",
				"material": "Baja presisi zero-backlash",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.36, 0.020, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "robot-arm",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang"
			},
			{
				"name": "Modul kalibrasi encoder",
				"material": "Kalibrasi sumbu J1–J3",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.42, 0.016, -0.11),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Catat nol",
				"verb_install": "Kalibrasi sumbu",
				"sets_flag": "axes_calibrated",
				"msg_remove": "Posisi nol encoder optik tercatat.",
				"msg_install": "Semua sumbu J1–J3 terkalibrasi presisi 0,01°!"
			}
		]
	}
