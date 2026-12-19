extends "res://game/item_base.gd"

# Item 35: Hidrolik forklift (Tingkat 4 - Industri)
# Skala metrik: 42 cm x 38 cm x 22 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Sangga beban dengan penyangga mekanis DULU (jangan percaya hidrolik saja!), lalu buang tekanan baru bongkar silinder!

var prop_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Pelat dasar tiang mast forklift (kuning-hitam industri, rata y = 0).
	box(self, Vector3(0, 0.012, 0), Vector3(0.38, 0.024, 0.20), INK)
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.145, 0.195, -0.02), Vector3(0.034, 0.35, 0.056), WIRE_Y)
	# Beban blok baja di bagian atas tiang yang harus disangga mekanis!
	box(self, Vector3(0, 0.345, -0.02), Vector3(0.34, 0.048, 0.12), DARK_METAL)
	box(self, Vector3(0, 0.345, 0.044), Vector3(0.32, 0.016, 0.006), RED)
	# Tabung silinder hidrolik utama di tengah (oranye-kuning berat).
	disc(self, Vector3(0, 0.135, 0.015), 0.044, 0.22, "d9732a", Vector3.ZERO)
	rim(self, Vector3(0, 0.244, 0.015), 0.046, 0.006, INK, Vector3.ZERO)
	# Lampu status penyangga beban mekanis (Merah = bahaya -> Hijau = tersangga mekanis!).
	var led := disc(self, Vector3(-0.145, 0.028, 0.082), 0.009, 0.005, RED, Vector3.ZERO)
	prop_led_mat = StandardMaterial3D.new()
	prop_led_mat.albedo_color = Color("e83a2c")
	prop_led_mat.emission_enabled = true
	prop_led_mat.emission = Color("e83a2c")
	prop_led_mat.emission_energy_multiplier = 1.0
	led.material_override = prop_led_mat

	# Komponen langka: Piston Krom Keras di puncak tabung hidrolik.
	make_rare_accent(self, Vector3(0, 0.236, 0.015), 0.013, "PistonKromKeras")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Penyangga beban mekanis baja (pasang/kunci DULU sebelum sentuh hidrolik!)
	var prop_bar := group(self, "PenyanggaMekanis", Vector3(-0.088, 0.175, 0.032))
	box(prop_bar, Vector3.ZERO, Vector3(0.026, 0.29, 0.026), RED)
	box(prop_bar, Vector3(0, 0.135, 0), Vector3(0.044, 0.018, 0.036), WIRE_Y)
	box(prop_bar, Vector3(0, -0.135, 0), Vector3(0.044, 0.018, 0.036), WIRE_Y)
	pieces.append(prop_bar)

	# 1: Katup buang tekanan hidrolik
	var relief := group(self, "KatupBuangHidrolik", Vector3(0.056, 0.068, 0.046))
	disc(relief, Vector3.ZERO, 0.013, 0.020, BRASS)
	box(relief, Vector3(0, 0, 0.012), Vector3(0.028, 0.008, 0.008), WIRE_Y)
	pieces.append(relief)

	# 2: Selang hidrolik bertekanan tinggi
	var hose := group(self, "SelangHidrolik", Vector3(0.074, 0.125, 0.036))
	disc(hose, Vector3(0, 0, 0), 0.012, 0.115, INK, Vector3(0, 0, -18))
	disc(hose, Vector3(-0.020, -0.048, 0), 0.015, 0.018, BRASS, Vector3(0, 0, 90))
	pieces.append(hose)

	# 3: Mur kelenjar (gland nut) atas silinder
	var gland := group(self, "MurKelenjarSilinder", Vector3(0, 0.252, 0.015))
	disc(gland, Vector3.ZERO, 0.042, 0.024, DARK_METAL, Vector3.ZERO)
	for i in range(4):
		var a := i * TAU / 4.0
		disc(gland, Vector3(cos(a) * 0.032, 0.014, sin(a) * 0.032), 0.005, 0.006, STEEL, Vector3.ZERO)
	pieces.append(gland)

	# 4: Batang piston krom keras (berat -> crane Lv. 4 membantu!)
	var rod := group(self, "BatangPistonKrom", Vector3(0, 0.285, 0.015))
	disc(rod, Vector3.ZERO, 0.022, 0.14, CHROME, Vector3.ZERO)
	disc(rod, Vector3(0, -0.058, 0), 0.036, 0.022, STEEL, Vector3.ZERO)
	pieces.append(rod)

	# 5: Seal wiper & O-ring tekanan tinggi
	var seal_pack := group(self, "SealTekananHidrolik", Vector3(0, 0.246, 0.015))
	rim(seal_pack, Vector3(0, 0.004, 0), 0.028, 0.0045, WIRE_B, Vector3.ZERO)
	rim(seal_pack, Vector3(0, -0.004, 0), 0.028, 0.0045, INK, Vector3.ZERO)
	pieces.append(seal_pack)

	add_finish(20.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var propped := step >= 1 or bool(flags.get("load_propped", false))
	if prop_led_mat:
		var col := Color(SAFE_GREEN) if propped else Color("e83a2c")
		prop_led_mat.albedo_color = col
		prop_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "forklift_hyd",
		"index": 34,
		"name": "Hidrolik forklift",
		"icon": "forklift",
		"tier": 4,
		"base_pay": 750,
		"base_xp": 580,
		"target_time": 92.0,
		"camera_center": Vector3(0.0, 0.185, 0.0),
		"camera_zoom": 1.32,
		"challenge": "Kunci penyangga beban mekanis dulu — jangan percaya hidrolik saja — lalu buang tekanan sebelum bongkar.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Penyangga beban mekanis",
				"material": "WAJIB · Sangga beban dulu!",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Crane · Penyangga",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(-0.025, 0.020, 0.044),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.46, 0.024, 0.06),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "forklift",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Kunci penyangga",
				"verb_install": "Lepas penyangga",
				"special": "mechanical_prop",
				"sets_flag": "load_propped",
				"msg_remove": "Beban tersangga kokoh secara mekanis! Aman membuang tekanan hidrolik."
			},
			{
				"name": "Katup buang hidrolik",
				"material": "Buang tekanan 200 bar",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci pas · Katup relief",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.022),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.44, 0.016, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Buang tekanan",
				"verb_install": "Tutup katup",
				"special": "vent_gas",
				"needs_flag": "load_propped",
				"sets_flag": "hyd_bled",
				"needs_flag_msg": "Bahaya! Sangga beban secara mekanis dulu sebelum menyentuh katup hidrolik!",
				"msg_remove": "Tekanan hidrolik nol! Selang & silinder aman dibuka."
			},
			{
				"name": "Selang hidrolik",
				"material": "Selang kawat baja 2-lapis",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci pas 22 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0.036, 0, 0.026),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.36, 0.020, -0.09),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "forklift",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas selang",
				"verb_install": "Kencangkan selang",
				"special": "hyd_hose",
				"needs_flag": "hyd_bled"
			},
			{
				"name": "Mur kelenjar (gland nut)",
				"material": "Baja tempa · Torsi berat",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci kait gland nut",
				"rotary": true,
				"large": false,
				"heavy": true,
				"lift_offset": Vector3(0, 0.038, 0),
				"grip_offset": Vector3(0.034, 0, 0),
				"slot": Vector3(-0.40, 0.020, 0.14),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Putar gland nut",
				"verb_install": "Kunci gland nut",
				"special": "gland_nut",
				"needs_flag": "hyd_bled"
			},
			{
				"name": "Batang piston krom",
				"material": "Berat · Crane Lv. 4 bantu",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Crane atas",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0.072, 0),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(0.44, 0.034, 0.06),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "forklift",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat piston",
				"verb_install": "Turunkan piston",
				"special": "hyd_piston",
				"needs_flag": "hyd_bled",
				"wrong_msg": "Batang krom keras tidak boleh tergores! Angkat lurus pakai Tangan/Crane."
			},
			{
				"name": "Seal wiper & O-ring",
				"material": "Poliuretan tekanan tinggi",
				"tool": 1,
				"alt_tool": 2,
				"tool_label": "Pengait seal PH0 / Tangan",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.036, 0),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.34, 0.016, 0.14),
				"slot_rot": Vector3.ZERO,
				"icon": "forklift",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas seal",
				"verb_install": "Pasang seal baru",
				"special": "hyd_seals",
				"needs_flag": "hyd_bled"
			}
		]
	}
