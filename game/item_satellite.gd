extends "res://game/item_base.gd"

# Item 44: Satelit latihan (Tingkat 5 - Ekstrem)
# Skala metrik: 52 cm x 30 cm x 24 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Panel surya dilipat berurutan (kiri lalu kanan) dan kabel harness tidak boleh terjepit!

var sat_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan uji ruang bersih (cleanroom stand, rata y = 0).
	disc(self, Vector3(0, 0.012, 0), 0.088, 0.024, CHROME, Vector3.ZERO)
	disc(self, Vector3(0, 0.055, 0), 0.028, 0.068, DARK_METAL, Vector3.ZERO)
	# Bodi kubus satelit berlapis foil emas MLI (multi-layer insulation).
	box(self, Vector3(0, 0.165, 0), Vector3(0.155, 0.155, 0.145), GOLD)
	# Antena parabola komunikasi di atas.
	disc(self, Vector3(0, 0.258, 0), 0.052, 0.012, IVORY, Vector3(18, 0, 0))
	disc(self, Vector3(0, 0.276, 0.008), 0.006, 0.032, CHROME, Vector3(18, 0, 0))
	# LED status harness & lipatan panel surya.
	var led := disc(self, Vector3(0, 0.215, 0.076), 0.009, 0.005, RED)
	sat_led_mat = StandardMaterial3D.new()
	sat_led_mat.albedo_color = Color("e83a2c")
	sat_led_mat.emission_enabled = true
	sat_led_mat.emission = Color("e83a2c")
	sat_led_mat.emission_energy_multiplier = 1.0
	led.material_override = sat_led_mat

	# Komponen langka: Sel Surya Multi-Sambungan di dalam transponder.
	make_rare_accent(self, Vector3(0, 0.165, 0.04), 0.014, "SelSuryaMultiSambungan")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Kunci engsel panel surya
	var latch := group(self, "KunciEngselPanel", Vector3(-0.082, 0.218, 0.048))
	box(latch, Vector3.ZERO, Vector3(0.022, 0.030, 0.022), RED)
	disc(latch, Vector3(0, 0, 0.012), 0.007, 0.008, CHROME)
	pieces.append(latch)

	# 1: Panel surya lipat kiri (urutan 1)
	var solar_l := group(self, "PanelSuryaKiri", Vector3(-0.175, 0.165, 0))
	box(solar_l, Vector3.ZERO, Vector3(0.165, 0.095, 0.010), "1b3a66")
	for c in range(3):
		box(solar_l, Vector3(-0.052 + c * 0.052, 0, 0.006), Vector3(0.044, 0.082, 0.003), WIRE_B)
	pieces.append(solar_l)

	# 2: Panel surya lipat kanan (urutan 2)
	var solar_r := group(self, "PanelSuryaKanan", Vector3(0.175, 0.165, 0))
	box(solar_r, Vector3.ZERO, Vector3(0.165, 0.095, 0.010), "1b3a66")
	for c in range(3):
		box(solar_r, Vector3(-0.052 + c * 0.052, 0, 0.006), Vector3(0.044, 0.082, 0.003), WIRE_B)
	pieces.append(solar_r)

	# 3: Pemandu kabel harness (tidak boleh terjepit!)
	var harness := group(self, "KabelHarnessSatelit", Vector3(0, 0.125, 0.078))
	box(harness, Vector3(-0.025, 0, 0), Vector3(0.056, 0.012, 0.010), WIRE_R)
	box(harness, Vector3(0.025, 0.012, 0), Vector3(0.056, 0.012, 0.010), WIRE_Y)
	box(harness, Vector3(0, -0.012, 0), Vector3(0.042, 0.014, 0.014), IVORY)
	pieces.append(harness)

	# 4: Panel termal MLI depan
	var mli := group(self, "PanelTermalMLI", Vector3(0, 0.165, 0.074))
	box(mli, Vector3.ZERO, Vector3(0.132, 0.115, 0.010), GOLD)
	make_screw(mli, Vector3(-0.050, 0.044, 0.006), 0.005)
	make_screw(mli, Vector3(0.050, -0.044, 0.006), 0.005)
	pieces.append(mli)

	# 5: Modul transponder inti
	var trans := group(self, "ModulTransponder", Vector3(0, 0.165, 0.052))
	box(trans, Vector3.ZERO, Vector3(0.088, 0.072, 0.028), PCB)
	box(trans, Vector3(0, 0, 0.016), Vector3(0.038, 0.038, 0.006), GOLD)
	pieces.append(trans)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 4 or bool(flags.get("harness_clear", false))
	if sat_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("e83a2c")
		sat_led_mat.albedo_color = col
		sat_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	box(t, Vector3(0, 0.058, 0), Vector3(0.056, 0.036, 0.008), WIRE_B)
	box(t, Vector3(0, 0.058, 0.005), Vector3(0.048, 0.028, 0.003), GOLD)

func get_spec() -> Dictionary:
	return {
		"id": "satellite",
		"index": 43,
		"name": "Satelit latihan",
		"icon": "satellite",
		"tier": 5,
		"base_pay": 1160,
		"base_xp": 860,
		"target_time": 100.0,
		"camera_center": Vector3(0.0, 0.16, 0.0),
		"camera_zoom": 1.36,
		"challenge": "Buka kunci engsel, lipat panel surya kiri lalu kanan berurutan, dan jaga kabel harness agar tidak terjepit.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Kunci engsel panel",
				"material": "WAJIB · Buka pengunci lipat",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.44, 0.016, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Buka kunci",
				"verb_install": "Kunci engsel",
				"sets_flag": "solar_unlocked",
				"msg_remove": "Pengunci panel surya terbuka! Lipat panel kiri dulu, lalu kanan."
			},
			{
				"name": "Panel surya kiri (1/2)",
				"material": "Sel surya rapuh · Lipat urut 1",
				"tool": 2,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(-0.048, 0.022, 0.032),
				"grip_offset": Vector3(0.034, 0, 0),
				"slot": Vector3(-0.44, 0.018, -0.06),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "satellite",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lipat & lepas",
				"verb_install": "Bentangkan",
				"needs_flag": "solar_unlocked",
				"sets_flag": "solar_l_done",
				"needs_flag_msg": "Buka kunci engsel panel surya dulu sebelum melipatnya!"
			},
			{
				"name": "Panel surya kanan (2/2)",
				"material": "Sel surya rapuh · Lipat urut 2",
				"tool": 2,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0.048, 0.022, 0.032),
				"grip_offset": Vector3(0.034, 0, 0),
				"slot": Vector3(0.45, 0.018, 0.05),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "satellite",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lipat & lepas",
				"verb_install": "Bentangkan",
				"needs_flag": "solar_l_done",
				"needs_flag_msg": "Lipat panel surya kiri dulu agar seimbang!"
			},
			{
				"name": "Kabel harness satelit",
				"material": "Jalur kabel · Jangan terjepit",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.038),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "satellite",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Rapikan & cabut",
				"verb_install": "Tata rapi",
				"sets_flag": "harness_clear",
				"msg_remove": "Kabel harness terbebas tanpa terjepit (indikator hijau)!"
			},
			{
				"name": "Panel termal MLI emas",
				"material": "Foil Kapton · Sekrup PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.044),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(-0.36, 0.016, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "satellite",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Pasang"
			},
			{
				"name": "Modul transponder inti",
				"material": "PCB ruang angkasa · Tangan",
				"tool": 2,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.042),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.42, 0.018, -0.10),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "satellite",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Tarik",
				"verb_install": "Pasang"
			}
		]
	}
