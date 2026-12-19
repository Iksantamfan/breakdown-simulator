extends "res://game/item_base.gd"

# Item 47: Robot humanoid (Tingkat 5 - Ekstrem)
# Skala metrik: 28 cm x 44 cm x 18 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Susun & servis servo berurutan dari kaki ke kepala, lalu kalibrasi berdiri seimbang!

var stance_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Pelat uji keseimbangan & kaki robot humanoid (rata y = 0).
	box(self, Vector3(0, 0.008, 0), Vector3(0.24, 0.016, 0.16), DARK_METAL)
	for sx in [-0.055, 0.055]:
		box(self, Vector3(sx, 0.026, 0.01), Vector3(0.052, 0.020, 0.092), INK)
		box(self, Vector3(sx, 0.105, 0), Vector3(0.036, 0.125, 0.042), IVORY)
		box(self, Vector3(sx, 0.210, 0), Vector3(0.042, 0.088, 0.048), CHROME)
	# Pinggul & rangka torso.
	box(self, Vector3(0, 0.258, 0), Vector3(0.145, 0.042, 0.064), DARK_METAL)
	box(self, Vector3(0, 0.325, 0), Vector3(0.155, 0.098, 0.072), IVORY)
	# Lengan kiri & kanan.
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.105, 0.295, 0), Vector3(0.032, 0.125, 0.036), CHROME)
	# Visor LED kalibrasi berdiri di kepala.
	var visor := box(self, Vector3(0, 0.405, 0.036), Vector3(0.068, 0.016, 0.006), RED)
	stance_led_mat = StandardMaterial3D.new()
	stance_led_mat.albedo_color = Color("e83a2c")
	stance_led_mat.emission_enabled = true
	stance_led_mat.emission = Color("e83a2c")
	stance_led_mat.emission_energy_multiplier = 1.0
	visor.material_override = stance_led_mat

	# Komponen langka: Aktuator Servo Harmonik Emas di rongga dada.
	make_rare_accent(self, Vector3(0, 0.325, 0.020), 0.015, "AktuatorServoEmas")

	# --- 6 Komponen Lepas Pasang (urutan kaki -> kepala!) ---
	# 0: Pengunci daya baterai punggung
	var pwr := group(self, "KunciDayaBaterai", Vector3(-0.082, 0.258, 0.038))
	box(pwr, Vector3.ZERO, Vector3(0.024, 0.028, 0.018), RED)
	box(pwr, Vector3(0, 0, 0.011), Vector3(0.012, 0.012, 0.008), WIRE_Y)
	pieces.append(pwr)

	# 1: Servo pergelangan kaki (urutan 1: bawah)
	var ankle := group(self, "ServoKaki", Vector3(0, 0.062, 0.032))
	for sx in [-0.055, 0.055]:
		disc(ankle, Vector3(sx, 0, 0), 0.018, 0.024, WIRE_B)
	pieces.append(ankle)

	# 2: Servo pinggul & paha (urutan 2: tengah-bawah)
	var hip := group(self, "ServoPinggul", Vector3(0, 0.215, 0.036))
	for sx in [-0.055, 0.055]:
		disc(hip, Vector3(sx, 0, 0), 0.022, 0.026, COPPER)
	pieces.append(hip)

	# 3: Pelat pelindung dada torso (urutan 3: tengah)
	var chest := group(self, "PelatDadaTorso", Vector3(0, 0.325, 0.042))
	box(chest, Vector3.ZERO, Vector3(0.135, 0.082, 0.014), IVORY)
	box(chest, Vector3(0, 0, 0.009), Vector3(0.056, 0.024, 0.004), WIRE_B)
	pieces.append(chest)

	# 4: Unit servo bahu kiri-kanan (urutan 4: atas)
	var shoulder := group(self, "ServoBahu", Vector3(0, 0.352, 0.018))
	for sx in [-0.095, 0.095]:
		disc(shoulder, Vector3(sx, 0, 0), 0.020, 0.028, DARK_METAL)
	pieces.append(shoulder)

	# 5: Modul kepala & sensor kalibrasi berdiri (urutan 5: puncak!)
	var head := group(self, "ModulKepalaSensor", Vector3(0, 0.405, 0))
	box(head, Vector3.ZERO, Vector3(0.082, 0.064, 0.068), IVORY)
	box(head, Vector3(0, 0.034, 0), Vector3(0.032, 0.010, 0.032), CHROME)
	pieces.append(head)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 6 or bool(flags.get("stance_calibrated", false))
	if stance_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		stance_led_mat.albedo_color = col
		stance_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	disc(t, Vector3(0, 0.056, 0), 0.028, 0.020, GOLD)
	rim(t, Vector3(0, 0.056, 0.010), 0.024, 0.005, WIRE_B)
	disc(t, Vector3(0, 0.056, 0.012), 0.010, 0.008, CHROME)

func get_spec() -> Dictionary:
	return {
		"id": "humanoid",
		"index": 46,
		"name": "Robot humanoid",
		"icon": "humanoid",
		"tier": 5,
		"base_pay": 1400,
		"base_xp": 980,
		"target_time": 102.0,
		"camera_center": Vector3(0.0, 0.22, 0.0),
		"camera_zoom": 1.38,
		"challenge": "Putus daya, susun servo berurutan dari kaki ke kepala (kaki → pinggul → dada → bahu → kepala) & kalibrasi berdiri.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Pengunci daya baterai",
				"material": "WAJIB · Putus daya 48V dulu",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.034),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.44, 0.016, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "humanoid",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Putus daya",
				"verb_install": "Aktifkan",
				"sets_flag": "power_off",
				"msg_remove": "Daya 48V terputus! Mulai servis servo berurutan dari kaki ke kepala."
			},
			{
				"name": "Servo pergelangan kaki",
				"material": "Urutan 1/5 · Basis berdiri",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.038),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.42, 0.016, -0.02),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas kaki",
				"verb_install": "Susun kaki",
				"needs_flag": "power_off",
				"sets_flag": "ankle_done",
				"needs_flag_msg": "Putus pengunci daya 48V dulu sebelum melepas servo!"
			},
			{
				"name": "Servo pinggul & paha",
				"material": "Urutan 2/5 · Torsi tinggi",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.040),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.36, 0.018, -0.02),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas pinggul",
				"verb_install": "Susun pinggul",
				"needs_flag": "ankle_done"
			},
			{
				"name": "Pelat dada torso",
				"material": "Urutan 3/5 · Penutup inti",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Tang karet",
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.052),
				"grip_offset": Vector3(0.030, 0, 0),
				"slot": Vector3(0.44, 0.018, 0.05),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "humanoid",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka dada",
				"verb_install": "Tutup dada"
			},
			{
				"name": "Unit servo bahu",
				"material": "Urutan 4/5 · Harmonik PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.040),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.36, 0.018, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "humanoid",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas bahu",
				"verb_install": "Susun bahu"
			},
			{
				"name": "Modul kepala & kalibrasi",
				"material": "Urutan 5/5 · Kalibrasi berdiri",
				"tool": 1,
				"alt_tool": 2,
				"tool_label": "PH0 / Tangan · Kalibrasi",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.048, 0),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.42, 0.034, -0.10),
				"slot_rot": Vector3.ZERO,
				"icon": "humanoid",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat kepala",
				"verb_install": "Kalibrasi berdiri",
				"sets_flag": "stance_calibrated",
				"msg_install": "Kalibrasi berdiri seimbang (visor hijau)! Semua servo kaki–kepala sinkron."
			}
		]
	}
