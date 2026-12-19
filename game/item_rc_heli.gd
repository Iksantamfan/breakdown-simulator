extends "res://game/item_base.gd"

# Item 43: Helikopter RC (Tingkat 5 - Ekstrem)
# Skala metrik: 48 cm x 24 cm x 20 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Putus baterai LiPo dulu, lalu setel rata swashplate dan gyro 6-sumbu sebelum motor hidup!

var gyro_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Skid pendaratan aluminium (rata y = 0).
	for sz in [-0.068, 0.068]:
		disc(self, Vector3(0.02, 0.008, sz), 0.007, 0.24, CHROME, Vector3(0, 0, 90))
	for sx in [-0.04, 0.08]:
		box(self, Vector3(sx, 0.036, 0), Vector3(0.012, 0.056, 0.135), DARK_METAL)
	# Rangka karbon utama + boom ekor panjang + rotor ekor.
	box(self, Vector3(0.03, 0.095, 0), Vector3(0.16, 0.075, 0.062), INK)
	disc(self, Vector3(-0.13, 0.105, 0), 0.012, 0.22, DARK_METAL, Vector3(0, 0, 90))
	box(self, Vector3(-0.235, 0.115, 0), Vector3(0.032, 0.065, 0.008), RED)
	disc(self, Vector3(-0.235, 0.105, 0.016), 0.028, 0.005, WIRE_Y)
	# LED kalibrasi gyro & swashplate rata (Merah -> Hijau).
	var led := disc(self, Vector3(0.03, 0.095, 0.034), 0.009, 0.005, RED)
	gyro_led_mat = StandardMaterial3D.new()
	gyro_led_mat.albedo_color = Color("e83a2c")
	gyro_led_mat.emission_enabled = true
	gyro_led_mat.emission = Color("e83a2c")
	gyro_led_mat.emission_energy_multiplier = 1.0
	led.material_override = gyro_led_mat

	# Komponen langka: Gyro 6-Sumbu Titanium di rangka karbon.
	make_rare_accent(self, Vector3(-0.02, 0.115, 0), 0.013, "Gyro6SumbuTitanium")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Konektor pengaman baterai LiPo (WAJIB cabut dulu!)
	var lipo := group(self, "KonektorLiPo", Vector3(0.105, 0.068, 0.034))
	box(lipo, Vector3.ZERO, Vector3(0.036, 0.024, 0.024), WIRE_Y)
	box(lipo, Vector3(-0.016, 0, 0), Vector3(0.018, 0.010, 0.010), RED)
	pieces.append(lipo)

	# 1: Kanopi aerodinamis fiberglass
	var canopy := group(self, "KanopiHeli", Vector3(0.125, 0.105, 0))
	dome(canopy, Vector3.ZERO, 0.056, 0.115, WIRE_B)
	canopy.rotation_degrees.z = -90
	box(canopy, Vector3(0.01, 0.02, 0), Vector3(0.044, 0.044, 0.068), INK)
	pieces.append(canopy)

	# 2: Bilah rotor utama karbon (lebar 44 cm)
	var rotor := group(self, "BilahRotorUtama", Vector3(0.03, 0.210, 0))
	disc(rotor, Vector3.ZERO, 0.018, 0.022, CHROME, Vector3.ZERO)
	box(rotor, Vector3(0, 0, 0), Vector3(0.42, 0.008, 0.028), INK)
	for sx in [-0.19, 0.19]:
		box(rotor, Vector3(sx, 0.002, 0), Vector3(0.035, 0.009, 0.028), RED)
	pieces.append(rotor)

	# 3: Unit swashplate aluminium CNC (harus disetel rata!)
	var swash := group(self, "UnitSwashplate", Vector3(0.03, 0.168, 0))
	disc(swash, Vector3.ZERO, 0.034, 0.012, WIRE_B, Vector3.ZERO)
	rim(swash, Vector3(0, 0.004, 0), 0.032, 0.004, CHROME, Vector3.ZERO)
	pieces.append(swash)

	# 4: Modul gyro 6-sumbu presisi
	var gyro := group(self, "ModulGyro6Sumbu", Vector3(-0.025, 0.138, 0))
	box(gyro, Vector3.ZERO, Vector3(0.038, 0.018, 0.038), GOLD)
	box(gyro, Vector3(0, 0.011, 0), Vector3(0.024, 0.004, 0.024), PCB)
	pieces.append(gyro)

	# 5: Poros utama baja keras (main shaft)
	var shaft := group(self, "PorosUtamaHeli", Vector3(0.03, 0.145, 0))
	disc(shaft, Vector3.ZERO, 0.007, 0.115, CHROME, Vector3.ZERO)
	disc(shaft, Vector3(0, -0.042, 0), 0.036, 0.010, IVORY, Vector3.ZERO)
	pieces.append(shaft)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 5 or bool(flags.get("swash_leveled", false))
	if gyro_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		gyro_led_mat.albedo_color = col
		gyro_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	box(t, Vector3(0, 0.056, 0), Vector3(0.042, 0.018, 0.042), GOLD)
	rim(t, Vector3(0, 0.068, 0), 0.022, 0.004, WIRE_B, Vector3.ZERO)

func get_spec() -> Dictionary:
	return {
		"id": "rc_heli",
		"index": 42,
		"name": "Helikopter RC",
		"icon": "rc-heli",
		"tier": 5,
		"base_pay": 1100,
		"base_xp": 820,
		"target_time": 98.0,
		"camera_center": Vector3(0.0, 0.125, 0.0),
		"camera_zoom": 1.32,
		"challenge": "Cabut konektor LiPo dulu, lalu setel rata swashplate dan kalibrasi gyro 6-sumbu sebelum motor hidup.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Konektor baterai LiPo",
				"material": "WAJIB · Putus daya rotor dulu",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.038),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.44, 0.016, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "rc-heli",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Cabut LiPo",
				"verb_install": "Sambungkan",
				"sets_flag": "lipo_disconnected",
				"msg_remove": "Baterai LiPo terputus! Rotor utama aman disentuh."
			},
			{
				"name": "Kanopi aerodinamis",
				"material": "Fiberglass ringan · Klip tangan",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0.048, 0.022, 0),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(-0.42, 0.030, -0.04),
				"slot_rot": Vector3.ZERO,
				"icon": "rc-heli",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"needs_flag": "lipo_disconnected",
				"needs_flag_msg": "Cabut konektor baterai LiPo dulu agar motor tidak menyala mendadak!"
			},
			{
				"name": "Bilah rotor utama",
				"material": "Serat karbon · Baut hub PH1",
				"tool": 0,
				"rotary": true,
				"large": true,
				"lift_offset": Vector3(0, 0.056, 0),
				"grip_offset": Vector3(0.034, 0, 0),
				"slot": Vector3(0.45, 0.016, 0.06),
				"slot_rot": Vector3.ZERO,
				"icon": "rc-heli",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"needs_flag": "lipo_disconnected"
			},
			{
				"name": "Unit swashplate CNC",
				"material": "Setel rata 0° · PH0 presisi",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.044, 0),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "rc-heli",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Setel rata 0°",
				"sets_flag": "swash_leveled",
				"msg_install": "Swashplate rata 0° sempurna (indikator gyro hijau)!"
			},
			{
				"name": "Modul gyro 6-sumbu",
				"material": "Sensor IMU · Jangan guncang",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.042, 0),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.36, 0.016, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "rc-heli",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Kalibrasi gyro"
			},
			{
				"name": "Poros utama & gir",
				"material": "Baja presisi · PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.056, 0),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.42, 0.022, -0.10),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Tarik",
				"verb_install": "Pasang"
			}
		]
	}
