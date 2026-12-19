extends "res://game/item_base.gd"

# Item 17: HP (Smartphone on angled ESD suction cradle with swollen-battery safety path!)
# Metric scale: 16 cm wide x 11.5 cm tall x 11 cm deep, seated flush on mat (y = 0.004).
# Unique challenge: Baterai kembung wajib lewat jalur aman (tarik tab perekat dulu, jangan tusuk/paksa!).
var warning_led_mat: StandardMaterial3D
var battery_mesh: MeshInstance3D

func _ready() -> void:
	position.y = 0.004
	# ESD silicone repair cradle resting flush on mat (y = 0.0 .. 0.024) holding phone at ergonomic tilt.
	box(self, Vector3(0, 0.008, 0), Vector3(0.148, 0.016, 0.098), DARK_METAL)
	box(self, Vector3(0, 0.017, 0.036), Vector3(0.132, 0.006, 0.016), TEAL)
	box(self, Vector3(0, 0.062, -0.026), Vector3(0.116, 0.092, 0.018), DARK_METAL, Vector3(22, 0, 0))
	# Sleek aluminum smartphone frame seated in cradle (facing +Z with slight upward tilt).
	var phone_root := group(self, "BingkaiHP", Vector3(0, 0.094, 0.002))
	phone_root.rotation_degrees.x = -22.0
	box(phone_root, Vector3.ZERO, Vector3(0.088, 0.164, 0.014), STEEL)
	box(phone_root, Vector3(0, 0, 0.003), Vector3(0.082, 0.156, 0.010), INK)
	# Compact L-shaped logic board PCB on upper-right inside chassis.
	box(phone_root, Vector3(0.018, 0.038, 0.007), Vector3(0.038, 0.066, 0.004), PCB)
	# Safety status indicator LED on cradle base (Amber = Swollen Battery Hazard -> Green = Safe Replaced).
	var led := disc(self, Vector3(0.056, 0.017, 0.046), 0.0055, 0.003, "f0a830")
	warning_led_mat = StandardMaterial3D.new()
	warning_led_mat.albedo_color = Color("f0a830")
	warning_led_mat.emission_enabled = true
	warning_led_mat.emission = Color("f0a830")
	warning_led_mat.emission_energy_multiplier = 1.0
	led.material_override = warning_led_mat
	# Hidden rare Periscope Gold Camera Module inside upper logic bay!
	var rare := make_rare_accent(phone_root, Vector3(-0.020, 0.056, 0.009), 0.010, "ModulKameraPeriskop")
	disc(rare, Vector3(0, 0, 0.003), 0.006, 0.003, "1c5a6e")

	# --- 4 Interactive Components ---
	# Piece 0: Sekrup bawah (PH0 micro pentalobe/bottom screw at bottom bezel)
	var bot_screw := make_screw(phone_root, Vector3(0.0, -0.072, 0.019), 0.0046)
	pieces.append(bot_screw)
	# Piece 1: Layar depan (Tangan ONLY — fragile OLED glass assembly!)
	var screen := group(phone_root, "LayarDepan", Vector3(0, 0, 0.017))
	box(screen, Vector3.ZERO, Vector3(0.083, 0.158, 0.004), INK)
	box(screen, Vector3(0, 0.002, 0.0022), Vector3(0.076, 0.146, 0.0015), "1b2c38")
	box(screen, Vector3(0, 0.068, 0.0032), Vector3(0.022, 0.004, 0.001), DARK_METAL)
	pieces.append(screen)
	# Piece 2: Tab perekat aman (Tangan ONLY — pull safe adhesive release strips first!)
	var pull_tab := group(phone_root, "TabPerekatAman", Vector3(-0.016, -0.056, 0.010))
	box(pull_tab, Vector3.ZERO, Vector3(0.044, 0.014, 0.003), IVORY)
	box(pull_tab, Vector3(0, 0, 0.0020), Vector3(0.036, 0.005, 0.0015), SAFE_GREEN)
	pieces.append(pull_tab)
	# Piece 3: Baterai kembung (Tangan ONLY — pillowed swollen pouch! Never puncture with metal tools!)
	var battery := group(phone_root, "BateraiKembung", Vector3(-0.012, -0.010, 0.009))
	battery_mesh = box(battery, Vector3.ZERO, Vector3(0.048, 0.082, 0.007), DARK_METAL)
	# Visible pillowed bulge dome on swollen battery + amber hazard stripe (clears closed glass!)
	dome(battery, Vector3(0, 0, 0.002), 0.018, 0.0045, DARK_METAL)
	box(battery, Vector3(0, 0.022, 0.0042), Vector3(0.042, 0.010, 0.0015), "f0a830")
	pieces.append(battery)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	if step >= 3:
		flags["battery_safe_path"] = true
	var replaced := step >= 5
	if warning_led_mat:
		var col := Color(SAFE_GREEN) if replaced else Color("f0a830")
		warning_led_mat.albedo_color = col
		warning_led_mat.emission = col
	if battery_mesh:
		# Fresh replacement battery is flat and slim!
		battery_mesh.scale = Vector3(1.0, 1.0, 0.55 if replaced else 1.15)

func get_spec() -> Dictionary:
	return {
		"id": "phone",
		"index": 16,
		"name": "HP",
		"icon": "phone",
		"tier": 2,
		"base_pay": 280,
		"base_xp": 270,
		"target_time": 48.0,
		"camera_center": Vector3(0.0, 0.072, 0.006),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Sekrup bawah",
				"material": "Baja mikro",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.014),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Layar depan",
				"material": "Kaca OLED rapuh",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.044, 0, 0),
				"slot": Vector3(0.35, 0.012, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "phone",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat lembut",
				"verb_install": "Tutup rapat",
				"special": ""
			},
			{
				"name": "Tab perekat aman",
				"reassemble_name": "Perekat baru",
				"material": "Jalur aman baterai",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.024),
				"grip_offset": Vector3(0.020, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "phone",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Tarik pelan",
				"verb_install": "Tempel",
				"special": "safe_battery_tab"
			},
			{
				"name": "Baterai kembung",
				"reassemble_name": "Baterai sehat",
				"material": "Li-Po · Jangan tusuk!",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.028),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.39, 0.016, 0.01),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "phone",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat aman",
				"verb_install": "Pasang baru",
				"special": "swollen_battery"
			}
		]
	}
