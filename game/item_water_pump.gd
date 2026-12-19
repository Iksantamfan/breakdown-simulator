extends "res://game/item_base.gd"

# Item 33: Pompa air industri (Tingkat 4 - Industri)
# Skala metrik: 42 cm x 26 cm x 22 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Basahi & lumasi seal mekanis keramik sebelum dilepas/dipasang agar tidak kering atau tergores!

var wet_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan kaki pompa besi cor rata di meja y = 0.
	box(self, Vector3(0, 0.012, 0), Vector3(0.38, 0.024, 0.20), DARK_METAL)
	# Motor listrik bersirip di sisi kiri (-X).
	disc(self, Vector3(-0.075, 0.122, 0), 0.082, 0.21, TEAL, Vector3(0, 0, 90))
	for i in range(6):
		var a := i * TAU / 6.0
		box(self, Vector3(-0.075, 0.122 + sin(a) * 0.084, cos(a) * 0.084), Vector3(0.18, 0.008, 0.008), DARK_METAL)
	box(self, Vector3(-0.075, 0.216, 0), Vector3(0.088, 0.042, 0.076), INK)
	# Leher poros pompa + poros baja tahan karat.
	disc(self, Vector3(0.068, 0.122, 0), 0.042, 0.078, DARK_METAL, Vector3(0, 0, 90))
	disc(self, Vector3(0.115, 0.122, 0), 0.015, 0.080, CHROME, Vector3(0, 0, 90))
	# Lampu status pelumasan seal mekanis.
	var led := disc(self, Vector3(-0.155, 0.026, 0.082), 0.008, 0.005, RED, Vector3.ZERO)
	wet_led_mat = StandardMaterial3D.new()
	wet_led_mat.albedo_color = Color("f0a830")
	wet_led_mat.emission_enabled = true
	wet_led_mat.emission = Color("f0a830")
	wet_led_mat.emission_energy_multiplier = 0.85
	led.material_override = wet_led_mat

	# Komponen langka: Seal Keramik Silikon Karbida di pangkal poros.
	make_rare_accent(self, Vector3(0.095, 0.122, 0), 0.012, "SealKeramikSiC")

	# --- 5 Komponen Lepas Pasang ---
	# 0: Baut flensa rumah keong (volute)
	var flange_bolt := make_screw(self, Vector3(0.115, 0.185, 0.048), 0.009)
	pieces.append(flange_bolt)

	# 1: Rumah keong pompa (volute casing besi cor)
	var volute := group(self, "RumahKeongPompa", Vector3(0.135, 0.122, 0))
	disc(volute, Vector3(0, 0, 0), 0.092, 0.064, TEAL, Vector3(0, 0, 90))
	disc(volute, Vector3(0.036, 0, 0), 0.036, 0.038, DARK_METAL, Vector3(0, 0, 90))
	disc(volute, Vector3(0, 0.098, 0), 0.032, 0.056, TEAL, Vector3.ZERO)
	rim(volute, Vector3(0, 0.126, 0), 0.044, 0.008, DARK_METAL, Vector3.ZERO)
	pieces.append(volute)

	# 2: Impeller perunggu sentrifugal
	var impeller := group(self, "ImpellerPerunggu", Vector3(0.122, 0.122, 0))
	disc(impeller, Vector3.ZERO, 0.068, 0.022, COPPER, Vector3(0, 0, 90))
	for i in range(6):
		var a := i * TAU / 6.0
		box(impeller, Vector3(0.012, cos(a) * 0.036, sin(a) * 0.036), Vector3(0.014, 0.032, 0.006), GOLD, Vector3(rad_to_deg(a), 0, 0))
	pieces.append(impeller)

	# 3: Botol pelumas basah untuk seal mekanis (gunakan sebelum angkat seal!)
	var lube_bottle := group(self, "PelumasSealMekanis", Vector3(-0.08, 0.058, 0.082))
	disc(lube_bottle, Vector3(0, 0, 0), 0.022, 0.068, WIRE_B, Vector3.ZERO)
	disc(lube_bottle, Vector3(0, 0.042, 0), 0.008, 0.018, IVORY, Vector3.ZERO)
	pieces.append(lube_bottle)

	# 4: Seal mekanis keramik (tidak boleh kering atau tergores!)
	var mech_seal := group(self, "SealMekanisKeramik", Vector3(0.104, 0.122, 0))
	disc(mech_seal, Vector3.ZERO, 0.028, 0.018, IVORY, Vector3(0, 0, 90))
	rim(mech_seal, Vector3(0.008, 0, 0), 0.024, 0.004, INK, Vector3(0, 0, 90))
	rim(mech_seal, Vector3(-0.008, 0, 0), 0.024, 0.004, CHROME, Vector3(0, 0, 90))
	pieces.append(mech_seal)

	add_finish(20.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var wet := step >= 4 or bool(flags.get("seal_wetted", false))
	if wet_led_mat:
		var col := Color(SAFE_GREEN) if wet else Color("f0a830")
		wet_led_mat.albedo_color = col
		wet_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "water_pump",
		"index": 32,
		"name": "Pompa air industri",
		"icon": "pump",
		"tier": 4,
		"base_pay": 670,
		"base_xp": 520,
		"target_time": 88.0,
		"camera_center": Vector3(0.02, 0.135, 0.0),
		"camera_zoom": 1.22,
		"challenge": "Basahi seal mekanis keramik dengan pelumas dulu — jangan sampai kering atau tergores alat logam!",
		"order": [0, 1, 2, 3, 4, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Baut flensa volute",
				"material": "Baja tahan karat 14 mm",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci pas 14 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.020),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.44, 0.016, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Kendurkan",
				"verb_install": "Kencangkan",
				"special": "volute_bolt"
			},
			{
				"name": "Rumah keong (volute)",
				"material": "Besi cor · Crane Lv. 4 bantu",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Crane atas",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0.068, 0.018, 0),
				"grip_offset": Vector3(0.04, 0, 0),
				"slot": Vector3(0.44, 0.048, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "pump",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Tarik volute",
				"verb_install": "Pasang volute",
				"special": "pump_volute"
			},
			{
				"name": "Impeller perunggu",
				"material": "Perunggu cor seimbang",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci penahan poros",
				"rotary": true,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0.052, 0, 0),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(0.40, 0.022, -0.10),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "pump",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas impeller",
				"verb_install": "Kunci impeller",
				"special": "pump_impeller"
			},
			{
				"name": "Pelumas seal mekanis",
				"material": "Basahi permukaan keramik!",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan · Oles pelumas",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.036, 0.020),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.38, 0.038, 0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "pump",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Basahi seal",
				"verb_install": "Lumasi ulang",
				"special": "wet_seal",
				"sets_flag": "seal_wetted",
				"msg_remove": "Permukaan seal keramik terlumasi basah! Aman dilepas tanpa goresan."
			},
			{
				"name": "Seal mekanis keramik",
				"material": "Keramik presisi · Jangan kering!",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan bersih & basah",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0.048, 0, 0),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.42, 0.022, 0.14),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "pump",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Tarik seal basah",
				"verb_install": "Pasang seal basah",
				"special": "mechanical_seal",
				"needs_flag": "seal_wetted",
				"needs_flag_msg": "Basahi seal keramik dengan pelumas dulu agar tidak kering & tergores!",
				"wrong_msg": "Seal keramik bisa pecah kena logam! Gunakan Tangan bersih."
			}
		]
	}
