extends "res://game/item_base.gd"

# Item 40: Mesin cuci industri (Tingkat 4 - Industri)
# Skala metrik: 42 cm x 38 cm x 28 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Drum baja berat butuh DUA titik sangga mekanis dulu dan alat angkat crane!

var prop_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Kabinet baja tahan karat mesin cuci industri (rata y = 0).
	box(self, Vector3(0, 0.014, 0), Vector3(0.40, 0.028, 0.26), DARK_METAL)
	box(self, Vector3(0, 0.19, -0.03), Vector3(0.38, 0.33, 0.18), CHROME)
	# Panel kontrol atas.
	box(self, Vector3(0, 0.335, 0.068), Vector3(0.36, 0.056, 0.026), INK)
	box(self, Vector3(-0.08, 0.335, 0.084), Vector3(0.10, 0.026, 0.004), "5ef2c8")
	# LED status dua titik sangga mekanis.
	var led := disc(self, Vector3(0.13, 0.335, 0.084), 0.010, 0.005, RED)
	prop_led_mat = StandardMaterial3D.new()
	prop_led_mat.albedo_color = Color("e83a2c")
	prop_led_mat.emission_enabled = true
	prop_led_mat.emission = Color("e83a2c")
	prop_led_mat.emission_energy_multiplier = 1.0
	led.material_override = prop_led_mat

	# Komponen langka: Bantalan Drum Baja Tahan Karat di pusat poros belakang.
	make_rare_accent(self, Vector3(0, 0.175, 0.02), 0.016, "BantalanDrumStainless")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Titik sangga mekanis kiri (WAJIB 1/2!)
	var prop_l := group(self, "SanggaKiri", Vector3(-0.145, 0.145, 0.088))
	box(prop_l, Vector3.ZERO, Vector3(0.028, 0.24, 0.028), WIRE_Y)
	box(prop_l, Vector3(0, 0.115, 0), Vector3(0.044, 0.016, 0.036), RED)
	pieces.append(prop_l)

	# 1: Titik sangga mekanis kanan (WAJIB 2/2!)
	var prop_r := group(self, "SanggaKanan", Vector3(0.145, 0.145, 0.088))
	box(prop_r, Vector3.ZERO, Vector3(0.028, 0.24, 0.028), WIRE_Y)
	box(prop_r, Vector3(0, 0.115, 0), Vector3(0.044, 0.016, 0.036), RED)
	pieces.append(prop_r)

	# 2: Pintu baja depan berjendela kaca
	var door := group(self, "PintuDrumDepan", Vector3(0, 0.175, 0.072))
	rim(door, Vector3.ZERO, 0.095, 0.016, DARK_METAL)
	disc(door, Vector3.ZERO, 0.082, 0.010, "a8d5e5")
	box(door, Vector3(0.088, 0, 0.012), Vector3(0.018, 0.048, 0.014), RED)
	pieces.append(door)

	# 3: Sabuk penggerak V-belt industri
	var belt := group(self, "SabukVBelt", Vector3(0, 0.175, 0.056))
	rim(belt, Vector3.ZERO, 0.074, 0.008, INK)
	pieces.append(belt)

	# 4: Drum baja industri berat (heavy -> crane Lv. 4/5 membantu!)
	var drum := group(self, "DrumBajaBerat", Vector3(0, 0.175, 0.038))
	disc(drum, Vector3.ZERO, 0.084, 0.095, STEEL)
	rim(drum, Vector3(0, 0, 0.046), 0.082, 0.006, CHROME)
	for i in range(6):
		var a := i * TAU / 6.0
		disc(drum, Vector3(cos(a) * 0.052, sin(a) * 0.052, 0.049), 0.007, 0.004, DARK_METAL)
	pieces.append(drum)

	# 5: Rakitan bantalan & seal air poros
	var bearing := group(self, "BantalanSealPoros", Vector3(0, 0.175, 0.026))
	rim(bearing, Vector3.ZERO, 0.036, 0.009, CHROME)
	disc(bearing, Vector3.ZERO, 0.020, 0.018, BRASS)
	pieces.append(bearing)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 2 or bool(flags.get("dual_props_set", false))
	if prop_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		prop_led_mat.albedo_color = col
		prop_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	rim(t, Vector3(0, 0.058, 0), 0.030, 0.008, CHROME)
	rim(t, Vector3(0, 0.058, 0.004), 0.020, 0.005, GOLD)
	disc(t, Vector3(0, 0.058, 0), 0.012, 0.016, STEEL)

func get_spec() -> Dictionary:
	return {
		"id": "ind_washer",
		"index": 39,
		"name": "Mesin cuci industri",
		"icon": "ind-washer",
		"tier": 4,
		"base_pay": 920,
		"base_xp": 700,
		"target_time": 98.0,
		"camera_center": Vector3(0.0, 0.18, 0.0),
		"camera_zoom": 1.34,
		"challenge": "Pasang dua titik sangga mekanis kiri dan kanan sebelum mengangkat drum baja berat dengan crane.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Titik sangga kiri",
				"material": "WAJIB 1/2 · Penyangga beban",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Crane · Sangga",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(-0.028, 0.016, 0.040),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.46, 0.022, 0.08),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "ind-washer",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Pasang sangga",
				"verb_install": "Lepas sangga",
				"sets_flag": "prop_left",
				"msg_remove": "Titik sangga kiri terpasang! Pasang titik sangga kanan agar seimbang."
			},
			{
				"name": "Titik sangga kanan",
				"material": "WAJIB 2/2 · Dua titik sangga",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Crane · Sangga",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0.028, 0.016, 0.040),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.46, 0.022, -0.04),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "ind-washer",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Pasang sangga",
				"verb_install": "Lepas sangga",
				"needs_flag": "prop_left",
				"sets_flag": "dual_props_set",
				"needs_flag_msg": "Pasang titik sangga kiri terlebih dahulu!",
				"msg_remove": "Dua titik sangga terkunci (hijau)! Drum berat aman diangkat crane."
			},
			{
				"name": "Pintu drum depan",
				"material": "Baja & kaca · Engsel PH1",
				"tool": 0,
				"rotary": true,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.056),
				"grip_offset": Vector3(0.036, 0, 0),
				"slot": Vector3(-0.38, 0.022, -0.10),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "ind-washer",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Pasang",
				"needs_flag": "dual_props_set",
				"needs_flag_msg": "Pasang kedua titik sangga mekanis dulu sebelum membuka drum!"
			},
			{
				"name": "Sabuk penggerak V-belt",
				"material": "Karet bertulang · Tang",
				"tool": 3,
				"alt_tool": 2,
				"tool_label": "Tang / Tangan",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.044),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "ind-washer",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"needs_flag": "dual_props_set"
			},
			{
				"name": "Drum baja berat",
				"material": "Stainless 85 kg · Crane bantu",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Crane / Tangan",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0.036, 0.080),
				"grip_offset": Vector3(0.040, 0, 0),
				"slot": Vector3(0.46, 0.054, 0.06),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "ind-washer",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat drum",
				"verb_install": "Turunkan drum",
				"needs_flag": "dual_props_set"
			},
			{
				"name": "Bantalan & seal poros",
				"material": "Baja tahan karat · PH0",
				"tool": 1,
				"alt_tool": 3,
				"tool_label": "Obeng PH0 / Tang",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.34, 0.018, -0.02),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang"
			}
		]
	}
