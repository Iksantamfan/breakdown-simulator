extends "res://game/item_base.gd"

# Item 37: Lift barang (Tingkat 4 - Industri)
# Skala metrik: 44 cm x 34 cm x 24 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Periksa kabel baja dan kunci rem pengaman DULU sebelum membuka panel motor & drum!

var brake_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Pelat rangka katrol lift barang (baja berat, rata y = 0).
	box(self, Vector3(0, 0.014, 0), Vector3(0.42, 0.028, 0.22), DARK_METAL)
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.175, 0.145, 0), Vector3(0.032, 0.25, 0.18), WIRE_Y)
	# Motor penggerak kiri & rumah gearbox.
	disc(self, Vector3(-0.11, 0.15, -0.01), 0.068, 0.14, "354952", Vector3(0, 0, 90))
	for i in range(5):
		rim(self, Vector3(-0.15 + i * 0.02, 0.15, -0.01), 0.070, 0.004, INK, Vector3(0, 0, 90))
	# Lampu status rem pengaman (Merah = tidak terkunci -> Hijau = rem pengaman aktif).
	var led := disc(self, Vector3(-0.175, 0.245, 0.095), 0.010, 0.006, RED)
	brake_led_mat = StandardMaterial3D.new()
	brake_led_mat.albedo_color = Color("e83a2c")
	brake_led_mat.emission_enabled = true
	brake_led_mat.emission = Color("e83a2c")
	brake_led_mat.emission_energy_multiplier = 1.0
	led.material_override = brake_led_mat

	# Komponen langka: Kampas Rem Pengaman Keramik di dalam kopling rem.
	make_rare_accent(self, Vector3(0.08, 0.15, 0.01), 0.014, "KampasRemKeramik")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Pengukur ketegangan kabel baja (cek DULU!)
	var cable_chk := group(self, "KabelBajaUtama", Vector3(0.01, 0.22, 0.055))
	for i in range(4):
		disc(cable_chk, Vector3(-0.045 + i * 0.03, 0, 0), 0.006, 0.12, STEEL, Vector3.ZERO)
	box(cable_chk, Vector3(0, 0.045, 0.008), Vector3(0.115, 0.018, 0.014), WIRE_Y)
	pieces.append(cable_chk)

	# 1: Pengunci rem pengaman mekanis (WAJIB sebelum buka panel!)
	var safety_brake := group(self, "RemPengaman", Vector3(0.115, 0.215, 0.072))
	box(safety_brake, Vector3.ZERO, Vector3(0.042, 0.048, 0.030), RED)
	box(safety_brake, Vector3(0, 0.032, 0.006), Vector3(0.018, 0.032, 0.012), CHROME)
	pieces.append(safety_brake)

	# 2: Panel kontrol utama
	var panel := group(self, "PanelKontrolLift", Vector3(-0.08, 0.145, 0.092))
	box(panel, Vector3.ZERO, Vector3(0.145, 0.145, 0.018), DARK_METAL)
	box(panel, Vector3(0, 0.02, 0.011), Vector3(0.095, 0.045, 0.004), PCB)
	make_screw(panel, Vector3(-0.055, 0.055, 0.010), 0.006)
	make_screw(panel, Vector3(0.055, -0.055, 0.010), 0.006)
	pieces.append(panel)

	# 3: Drum penggulung kabel baja (berat -> crane bantu!)
	var drum := group(self, "DrumPenggulung", Vector3(0.04, 0.15, -0.01))
	disc(drum, Vector3.ZERO, 0.062, 0.13, STEEL, Vector3(0, 0, 90))
	for i in range(6):
		rim(drum, Vector3(-0.05 + i * 0.02, 0, 0), 0.064, 0.005, DARK_METAL, Vector3(0, 0, 90))
	pieces.append(drum)

	# 4: Kopling rem darurat elektromagnetik
	var clutch := group(self, "KoplingRemDarurat", Vector3(0.115, 0.145, 0.01))
	disc(clutch, Vector3.ZERO, 0.048, 0.032, COPPER, Vector3(0, 0, 90))
	rim(clutch, Vector3(0.014, 0, 0), 0.044, 0.006, INK, Vector3(0, 0, 90))
	pieces.append(clutch)

	# 5: Sensor batas beban (load cell)
	var sensor := group(self, "SensorBatasBeban", Vector3(0.01, 0.068, 0.068))
	box(sensor, Vector3.ZERO, Vector3(0.068, 0.032, 0.028), CHROME)
	box(sensor, Vector3(0, 0, 0.016), Vector3(0.036, 0.012, 0.004), WIRE_B)
	pieces.append(sensor)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var safe := step >= 2 or bool(flags.get("brake_checked", false))
	if brake_led_mat:
		var col := Color(SAFE_GREEN) if safe else Color("e83a2c")
		brake_led_mat.albedo_color = col
		brake_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	disc(t, Vector3(0, 0.056, 0), 0.032, 0.014, GOLD)
	rim(t, Vector3(0, 0.056, 0.008), 0.026, 0.005, RED)
	disc(t, Vector3(0, 0.056, 0.010), 0.012, 0.006, CHROME)

func get_spec() -> Dictionary:
	return {
		"id": "cargo_lift",
		"index": 36,
		"name": "Lift barang",
		"icon": "cargo-lift",
		"tier": 4,
		"base_pay": 810,
		"base_xp": 620,
		"target_time": 94.0,
		"camera_center": Vector3(0.0, 0.145, 0.0),
		"camera_zoom": 1.28,
		"challenge": "Periksa kabel baja dan kunci rem pengaman dulu sebelum membuka panel kontrol dan drum katrol.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Inspeksi kabel baja",
				"material": "WAJIB · Cek serabut kabel dulu",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan · Inspeksi kabel",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.026, 0.038),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.44, 0.020, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "cargo-lift",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Periksa",
				"verb_install": "Pasang",
				"sets_flag": "cable_checked",
				"msg_remove": "Kabel baja utuh tanpa serabut putus! Lanjut kunci rem pengaman."
			},
			{
				"name": "Rem pengaman mekanis",
				"material": "WAJIB · Kunci sebelum buka panel",
				"tool": 3,
				"alt_tool": 2,
				"tool_label": "Tang / Tangan · Pengunci rem",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.42, 0.020, -0.04),
				"slot_rot": Vector3.ZERO,
				"icon": "cargo-lift",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Kunci rem",
				"verb_install": "Lepas kunci",
				"needs_flag": "cable_checked",
				"sets_flag": "brake_checked",
				"needs_flag_msg": "Periksa kondisi kabel baja dulu sebelum mengunci rem pengaman!",
				"msg_remove": "Rem pengaman terkunci (hijau)! Panel kontrol aman dibuka."
			},
			{
				"name": "Panel kontrol lift",
				"material": "Baja · 2 sekrup PH1",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.042),
				"grip_offset": Vector3(0.028, 0, 0),
				"slot": Vector3(-0.36, 0.018, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Tutup",
				"needs_flag": "brake_checked",
				"needs_flag_msg": "Bahaya! Kunci rem pengaman dulu sebelum membuka panel lift!"
			},
			{
				"name": "Drum penggulung kabel",
				"material": "Baja berat · Crane Lv. 4 bantu",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Crane atas",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0.068, 0.020),
				"grip_offset": Vector3(0.036, 0, 0),
				"slot": Vector3(0.44, 0.048, 0.05),
				"slot_rot": Vector3.ZERO,
				"icon": "cargo-lift",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Angkat drum",
				"verb_install": "Turunkan drum",
				"needs_flag": "brake_checked"
			},
			{
				"name": "Kopling rem darurat",
				"material": "Tembaga & kampas keramik",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci / Tang",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0.042, 0, 0.020),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.42, 0.022, -0.11),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "cargo-lift",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"needs_flag": "brake_checked"
			},
			{
				"name": "Sensor batas beban",
				"material": "Load cell presisi · PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.34, 0.018, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Kalibrasi"
			}
		]
	}
