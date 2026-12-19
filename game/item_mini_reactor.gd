extends "res://game/item_base.gd"

# Item 48: Reaktor mini fiksi (Tingkat 5 - Ekstrem)
# Skala metrik: 32 cm x 34 cm x 32 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Murni fiksi aman — matikan medan penahan, lalu lepas 3 perisai berlapis berurutan (luar -> tengah -> dalam)!

var field_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Alas heksagonal unit fiksi (rata y = 0).
	disc(self, Vector3(0, 0.016, 0), 0.135, 0.032, DARK_METAL, Vector3.ZERO)
	rim(self, Vector3(0, 0.034, 0), 0.130, 0.006, WIRE_Y, Vector3.ZERO)
	# 3 Pilar penopang luar.
	for i in range(3):
		var a := i * TAU / 3.0 + 0.5
		box(self, Vector3(cos(a) * 0.115, 0.145, sin(a) * 0.115), Vector3(0.024, 0.24, 0.024), INK)
	# Penutup atas unit fiksi.
	disc(self, Vector3(0, 0.275, 0), 0.125, 0.024, DARK_METAL, Vector3.ZERO)
	# LED medan penahan fiksi (Cyan menyala -> Hijau aman saat dimatikan).
	var led := disc(self, Vector3(0, 0.275, 0.126), 0.011, 0.006, "5ef2c8")
	field_led_mat = StandardMaterial3D.new()
	field_led_mat.albedo_color = Color("5ef2c8")
	field_led_mat.emission_enabled = true
	field_led_mat.emission = Color("5ef2c8")
	field_led_mat.emission_energy_multiplier = 1.2
	led.material_override = field_led_mat

	# Komponen langka: Kristal Resonansi Fiksi di pusat inti.
	make_rare_accent(self, Vector3(0, 0.155, 0), 0.018, "KristalResonansiFiksi")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Sakelar medan penahan fiksi (WAJIB matikan dulu!)
	var sw := group(self, "SakelarMedanPenahan", Vector3(-0.088, 0.056, 0.088))
	box(sw, Vector3.ZERO, Vector3(0.034, 0.036, 0.024), WIRE_Y)
	box(sw, Vector3(0, 0, 0.014), Vector3(0.014, 0.018, 0.010), RED)
	pieces.append(sw)

	# 1: Perisai luar (lapisan 1/3)
	var shield1 := group(self, "PerisaiLuar", Vector3(0, 0.155, 0.088))
	box(shield1, Vector3.ZERO, Vector3(0.135, 0.165, 0.018), DARK_METAL)
	box(shield1, Vector3(0, 0, 0.011), Vector3(0.115, 0.018, 0.004), WIRE_Y)
	pieces.append(shield1)

	# 2: Perisai tengah magnetik (lapisan 2/3)
	var shield2 := group(self, "PerisaiTengah", Vector3(0, 0.155, 0.064))
	box(shield2, Vector3.ZERO, Vector3(0.105, 0.138, 0.016), COPPER)
	rim(shield2, Vector3(0, 0, 0.009), 0.036, 0.005, GOLD)
	pieces.append(shield2)

	# 3: Perisai dalam kaca-kuarsa (lapisan 3/3)
	var shield3 := group(self, "PerisaiDalamKuarsa", Vector3(0, 0.155, 0.042))
	disc(shield3, Vector3.ZERO, 0.048, 0.125, "8ce8ff", Vector3.ZERO)
	rim(shield3, Vector3(0, 0.058, 0), 0.050, 0.005, CHROME, Vector3.ZERO)
	pieces.append(shield3)

	# 4: Koil pendingin plasma fiksi
	var coil := group(self, "KoilPendinginFiksi", Vector3(0, 0.155, 0))
	for sy in [-0.042, 0.0, 0.042]:
		rim(coil, Vector3(0, sy, 0), 0.062, 0.007, WIRE_B, Vector3.ZERO)
	pieces.append(coil)

	# 5: Inti kristal resonansi fiksi aman
	var core := group(self, "IntiKristalFiksi", Vector3(0, 0.155, 0))
	box(core, Vector3.ZERO, Vector3(0.036, 0.068, 0.036), "5ef2c8", Vector3(0, 45, 0))
	rim(core, Vector3(0, 0, 0), 0.030, 0.004, GOLD, Vector3.ZERO)
	pieces.append(core)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 4 or bool(flags.get("shields_ordered", false))
	if field_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("5ef2c8")
		field_led_mat.albedo_color = col
		field_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	box(t, Vector3(0, 0.060, 0), Vector3(0.026, 0.052, 0.026), "5ef2c8", Vector3(0, 45, 0))
	rim(t, Vector3(0, 0.060, 0), 0.024, 0.005, GOLD, Vector3.ZERO)

func get_spec() -> Dictionary:
	return {
		"id": "mini_reactor",
		"index": 47,
		"name": "Reaktor mini fiksi",
		"icon": "mini-reactor",
		"tier": 5,
		"base_pay": 1500,
		"base_xp": 1040,
		"target_time": 102.0,
		"camera_center": Vector3(0.0, 0.155, 0.0),
		"camera_zoom": 1.34,
		"challenge": "Unit fiksi aman. Matikan medan penahan dulu, lalu lepas 3 perisai berlapis secara berurutan (luar ke tengah ke dalam).",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Sakelar medan penahan",
				"material": "WAJIB · Nonaktifkan medan fiksi",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.44, 0.016, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "mini-reactor",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Matikan medan",
				"verb_install": "Aktifkan",
				"sets_flag": "field_off",
				"msg_remove": "Medan penahan fiksi nonaktif! Lepas 3 perisai berlapis berurutan."
			},
			{
				"name": "Perisai luar (1/3)",
				"material": "Lapisan 1/3 · Baja-komposit PH1",
				"tool": 0,
				"rotary": true,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.054),
				"grip_offset": Vector3(0.030, 0, 0),
				"slot": Vector3(0.44, 0.022, 0.05),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "mini-reactor",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas lapis 1",
				"verb_install": "Pasang lapis 1",
				"needs_flag": "field_off",
				"sets_flag": "shield_1_done",
				"needs_flag_msg": "Matikan sakelar medan penahan fiksi terlebih dahulu!"
			},
			{
				"name": "Perisai tengah (2/3)",
				"material": "Lapisan 2/3 · Tembaga magnetik",
				"tool": 3,
				"alt_tool": 2,
				"tool_label": "Tang / Tangan · Lapis 2",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.052),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(-0.42, 0.018, -0.04),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "mini-reactor",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas lapis 2",
				"verb_install": "Pasang lapis 2",
				"needs_flag": "shield_1_done",
				"sets_flag": "shield_2_done"
			},
			{
				"name": "Perisai dalam kuarsa (3/3)",
				"material": "Lapisan 3/3 · Kuarsa rapuh",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.058, 0.028),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.36, 0.030, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "mini-reactor",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat lapis 3",
				"verb_install": "Pasang lapis 3",
				"needs_flag": "shield_2_done",
				"sets_flag": "shields_ordered",
				"msg_remove": "Ketiga perisai berlapis terlepas urut aman (indikator hijau)!"
			},
			{
				"name": "Koil pendingin plasma",
				"material": "Superkonduktor fiksi · PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.056, 0),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(-0.36, 0.022, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas koil",
				"verb_install": "Pasang koil"
			},
			{
				"name": "Inti kristal fiksi aman",
				"material": "Kristal resonansi · Tangan",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.056, 0),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.42, 0.024, -0.10),
				"slot_rot": Vector3.ZERO,
				"icon": "mini-reactor",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat kristal",
				"verb_install": "Pasang kristal"
			}
		]
	}
