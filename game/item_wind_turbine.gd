extends "res://game/item_base.gd"

# Item 38: Turbin angin kecil (Tingkat 4 - Industri)
# Skala metrik: 46 cm x 42 cm x 24 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Kunci rem rotor, lepas baut hub torsi menyilang, dan seimbangkan bilah turbin!

var balance_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan tiang menara turbin (baja abu-abu, rata y = 0).
	disc(self, Vector3(0, 0.012, -0.02), 0.095, 0.024, DARK_METAL, Vector3.ZERO)
	disc(self, Vector3(0, 0.125, -0.02), 0.030, 0.21, CHROME, Vector3.ZERO)
	# Nacelle (rumah generator atas).
	box(self, Vector3(0, 0.235, -0.025), Vector3(0.11, 0.095, 0.18), IVORY)
	# Sirip ekor pengarah angin di belakang nacelle.
	box(self, Vector3(0, 0.255, -0.145), Vector3(0.010, 0.11, 0.09), RED)
	# Lampu keseimbangan bilah (Merah -> Hijau saat seimbang).
	var led := disc(self, Vector3(0.058, 0.235, 0.02), 0.009, 0.006, RED, Vector3(0, 90, 0))
	balance_led_mat = StandardMaterial3D.new()
	balance_led_mat.albedo_color = Color("e83a2c")
	balance_led_mat.emission_enabled = true
	balance_led_mat.emission = Color("e83a2c")
	balance_led_mat.emission_energy_multiplier = 1.0
	led.material_override = balance_led_mat

	# Komponen langka: Bantalan Hub Keramik Hibrida di poros depan.
	make_rare_accent(self, Vector3(0, 0.235, 0.068), 0.015, "BantalanHubKeramik")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Rem pengunci rotor (kunci DULU agar bilah tidak berputar!)
	var lock_pin := group(self, "RemPengunciRotor", Vector3(-0.062, 0.235, 0.015))
	box(lock_pin, Vector3.ZERO, Vector3(0.024, 0.036, 0.036), RED)
	disc(lock_pin, Vector3(-0.016, 0, 0), 0.008, 0.022, WIRE_Y, Vector3(0, 0, 90))
	pieces.append(lock_pin)

	# 1: Kerucut hidung hub aerodinamis (nose cone)
	var cone := group(self, "KerucutHidungHub", Vector3(0, 0.235, 0.105))
	dome(cone, Vector3.ZERO, 0.040, 0.048, RED)
	rim(cone, Vector3(0, 0, -0.004), 0.039, 0.004, IVORY)
	pieces.append(cone)

	# 2: Baut hub torsi menyilang A (kiri-atas & kanan-bawah)
	var bolt_a := group(self, "BautHubSilangA", Vector3(-0.022, 0.254, 0.088))
	make_screw(bolt_a, Vector3.ZERO, 0.009)
	pieces.append(bolt_a)

	# 3: Baut hub torsi menyilang B (kanan-bawah)
	var bolt_b := group(self, "BautHubSilangB", Vector3(0.022, 0.216, 0.088))
	make_screw(bolt_b, Vector3.ZERO, 0.009)
	pieces.append(bolt_b)

	# 4: Rakitan 3 bilah turbin seimbang (berat & lebar)
	var blades := group(self, "RakitanBilahTurbin", Vector3(0, 0.235, 0.078))
	disc(blades, Vector3.ZERO, 0.034, 0.022, DARK_METAL)
	for i in range(3):
		var arm := group(blades, "Bilah_%d" % i, Vector3.ZERO)
		arm.rotation_degrees.z = i * 120.0 + 30.0
		box(arm, Vector3(0, 0.095, 0), Vector3(0.024, 0.145, 0.008), IVORY, Vector3(0, 12, 0))
		box(arm, Vector3(0, 0.158, 0), Vector3(0.022, 0.022, 0.009), RED, Vector3(0, 12, 0))
	pieces.append(blades)

	# 5: Stator generator magnet permanen
	var stator := group(self, "StatorGenerator", Vector3(0, 0.235, 0.056))
	rim(stator, Vector3.ZERO, 0.034, 0.008, COPPER)
	disc(stator, Vector3.ZERO, 0.022, 0.018, STEEL)
	pieces.append(stator)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 5 or bool(flags.get("blades_balanced", false))
	if balance_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		balance_led_mat.albedo_color = col
		balance_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	rim(t, Vector3(0, 0.058, 0), 0.028, 0.006, GOLD)
	disc(t, Vector3(0, 0.058, 0), 0.014, 0.016, CHROME)
	for i in range(6):
		var a := i * TAU / 6.0
		disc(t, Vector3(cos(a) * 0.021, 0.058 + sin(a) * 0.021, 0), 0.004, 0.010, IVORY)

func get_spec() -> Dictionary:
	return {
		"id": "wind_turbine",
		"index": 37,
		"name": "Turbin angin kecil",
		"icon": "wind-turbine",
		"tier": 4,
		"base_pay": 840,
		"base_xp": 640,
		"target_time": 94.0,
		"camera_center": Vector3(0.0, 0.21, 0.02),
		"camera_zoom": 1.34,
		"challenge": "Kunci rem rotor dulu, lepas baut hub dengan torsi menyilang, lalu seimbangkan rakitan 3 bilah.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Rem pengunci rotor",
				"material": "WAJIB · Hentikan putaran rotor",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Tang · Pengunci",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(-0.036, 0, 0.020),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.44, 0.020, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "wind-turbine",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Kunci rem",
				"verb_install": "Lepas rem",
				"sets_flag": "rotor_locked",
				"msg_remove": "Rotor terkunci aman! Kerucut hub dan baut menyilang siap dibuka."
			},
			{
				"name": "Kerucut hidung hub",
				"material": "Fiberglass aerodinamis",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.048),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(-0.42, 0.026, -0.04),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "wind-turbine",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"needs_flag": "rotor_locked",
				"needs_flag_msg": "Kunci rem rotor dulu agar bilah tidak berputar saat dikerjakan!"
			},
			{
				"name": "Baut hub menyilang A",
				"material": "Torsi silang · Langkah 1/2",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci torsi / PH1",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.024),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Kendurkan",
				"verb_install": "Torsi silang",
				"needs_flag": "rotor_locked"
			},
			{
				"name": "Baut hub menyilang B",
				"material": "Torsi silang · Langkah 2/2",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci torsi / PH1",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.024),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.36, 0.016, -0.02),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Kendurkan",
				"verb_install": "Torsi silang",
				"needs_flag": "rotor_locked"
			},
			{
				"name": "Rakitan 3 bilah seimbang",
				"material": "Komposit · Seimbangkan bilah",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Crane · Bilah",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0.024, 0.068),
				"grip_offset": Vector3(0.038, 0, 0),
				"slot": Vector3(0.46, 0.028, 0.06),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "wind-turbine",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat bilah",
				"verb_install": "Seimbangkan",
				"sets_flag": "blades_balanced",
				"msg_remove": "Rakitan bilah diangkat seimbang tanpa getaran.",
				"msg_install": "Bilah turbin diseimbangkan sempurna (indikator hijau)!"
			},
			{
				"name": "Stator generator magnet",
				"material": "Kumparan tembaga · PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.36, 0.018, -0.10),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "wind-turbine",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang"
			}
		]
	}
