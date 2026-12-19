extends "res://game/item_base.gd"

# Item 11: Sepeda (Tabletop bicycle rear drivetrain & chain tension service assembly)
# Metric scale: 32 cm wide x 23.5 cm tall x 11 cm deep, seated flush on mat (y = 0.004).
# Unique challenge: Tegangan rantai diukur dulu pakai pengukur tegangan sebelum melepas pelindung & gir!
var tension_led_mat: StandardMaterial3D
var tension_needle: Node3D

func _ready() -> void:
	position.y = 0.004
	# Heavy steel tabletop drivetrain cradle base resting flush at local y = 0.0.
	box(self, Vector3(0, 0.008, 0), Vector3(0.28, 0.016, 0.105), DARK_METAL)
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.105, 0.068, -0.024), Vector3(0.022, 0.112, 0.022), INK)
		box(self, Vector3(sx * 0.105, 0.018, 0), Vector3(0.036, 0.014, 0.085), DARK_METAL)
	# Tubular red bicycle rear-triangle stays & horizontal chainstay connecting crank to rear hub.
	disc(self, Vector3(0, 0.118, -0.024), 0.011, 0.224, RED, Vector3(0, 0, 90))
	disc(self, Vector3(-0.045, 0.165, -0.024), 0.010, 0.145, RED, Vector3(0, 0, -40))
	disc(self, Vector3(0.055, 0.165, -0.024), 0.010, 0.135, RED, Vector3(0, 0, 35))
	# Rear tire rim arc & spokes (compact 20 cm wheel section mounted on left hub at x = -0.095).
	var rear_hub := group(self, "HubBelakang", Vector3(-0.092, 0.118, -0.010))
	rim(rear_hub, Vector3.ZERO, 0.088, 0.014, INK)
	rim(rear_hub, Vector3.ZERO, 0.072, 0.005, CHROME)
	disc(rear_hub, Vector3.ZERO, 0.016, 0.036, STEEL)
	for i in range(8):
		var sp := group(rear_hub, "Jari", Vector3.ZERO)
		sp.rotation.z = TAU * i / 8.0
		box(sp, Vector3(0, 0.040, 0), Vector3(0.0022, 0.068, 0.0022), CHROME)
	# Front crankset spindle & pedal arm on right (+X = +0.095).
	var crank := group(self, "PorosEngkol", Vector3(0.092, 0.118, -0.008))
	disc(crank, Vector3.ZERO, 0.018, 0.036, DARK_METAL)
	box(crank, Vector3(0.022, -0.036, -0.026), Vector3(0.014, 0.078, 0.010), STEEL, Vector3(0, 0, 22))
	box(crank, Vector3(0.036, -0.072, -0.038), Vector3(0.034, 0.012, 0.024), INK)
	# Chain tension diagnostic status lamp on upper stay bridge (Amber = unmeasured -> Green = measured!).
	box(self, Vector3(0.005, 0.198, -0.012), Vector3(0.054, 0.028, 0.020), INK)
	var led := disc(self, Vector3(0.020, 0.198, 0.000), 0.0065, 0.004, "f0a830")
	tension_led_mat = StandardMaterial3D.new()
	tension_led_mat.albedo_color = Color("f0a830")
	tension_led_mat.emission_enabled = true
	tension_led_mat.emission = Color("f0a830")
	tension_led_mat.emission_energy_multiplier = 0.95
	led.material_override = tension_led_mat
	tension_needle = group(self, "JarumTegang", Vector3(-0.008, 0.198, 0.001))
	box(tension_needle, Vector3(0, 0.004, 0), Vector3(0.003, 0.012, 0.003), IVORY)
	# Hidden rare Titanium Cassette Sprocket gleaming behind the chain guard!
	var rare := make_rare_accent(self, Vector3(-0.092, 0.118, 0.014), 0.016, "RodaGigiTitanium")
	rim(rare, Vector3(0, 0, 0.002), 0.014, 0.003, CHROME)

	# --- 4 Interactive Components (accessible along +Z) ---
	# Piece 0: Pengukur tegangan rantai (Tangan, non-rotary — ukur tegangan rantai dulu!)
	var gauge := group(self, "PengukurTegangan", Vector3(0.002, 0.072, 0.044))
	box(gauge, Vector3.ZERO, Vector3(0.068, 0.028, 0.012), TEAL)
	box(gauge, Vector3(0, 0, 0.007), Vector3(0.046, 0.014, 0.003), IVORY)
	box(gauge, Vector3(-0.010, 0, 0.009), Vector3(0.003, 0.012, 0.002), RED)
	disc(gauge, Vector3(0.024, 0, 0.007), 0.005, 0.004, BRASS)
	pieces.append(gauge)
	# Piece 1: Baut pelindung gir (PH1 rotary bolt securing chain guard)
	var guard_bolt := make_screw(self, Vector3(0.092, 0.118, 0.042), 0.0072)
	pieces.append(guard_bolt)
	# Piece 2: Pelindung rantai (Tangan / Tang large metal chainguard)
	var guard := group(self, "PelindungRantai", Vector3(0.002, 0.118, 0.036))
	box(guard, Vector3(0, 0, 0), Vector3(0.215, 0.056, 0.008), TEAL)
	disc(guard, Vector3(0.090, 0, 0), 0.046, 0.008, TEAL)
	disc(guard, Vector3(-0.094, 0, 0), 0.030, 0.008, TEAL)
	box(guard, Vector3(0, 0.014, 0.005), Vector3(0.160, 0.008, 0.003), IVORY)
	pieces.append(guard)
	# Piece 3: Rantai & gir (Tangan / Tang chainring + linked chain cassette)
	var drivetrain := group(self, "RantaiDanGir", Vector3(0.002, 0.118, 0.022))
	disc(drivetrain, Vector3(0.090, 0, 0), 0.038, 0.008, STEEL)
	rim(drivetrain, Vector3(0.090, 0, 0.002), 0.034, 0.004, DARK_METAL)
	disc(drivetrain, Vector3(-0.094, 0, 0), 0.022, 0.008, STEEL)
	# Upper & lower segmented chain runs
	for i in range(11):
		var cx := -0.092 + i * 0.0185
		box(drivetrain, Vector3(cx, 0.026 + i * 0.0011, 0), Vector3(0.014, 0.007, 0.007), INK)
		box(drivetrain, Vector3(cx, -0.026 - i * 0.0011, 0), Vector3(0.014, 0.007, 0.007), INK)
	pieces.append(drivetrain)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var measured := step >= 1
	if measured:
		flags["chain_measured"] = true
	if tension_led_mat:
		var col := Color(SAFE_GREEN) if measured else Color("f0a830")
		tension_led_mat.albedo_color = col
		tension_led_mat.emission = col
	if tension_needle:
		tension_needle.rotation_degrees.z = -35.0 if measured else 32.0

func get_spec() -> Dictionary:
	return {
		"id": "bike",
		"index": 10,
		"name": "Sepeda",
		"icon": "bike",
		"tier": 2,
		"base_pay": 190,
		"base_xp": 210,
		"target_time": 46.0,
		"camera_center": Vector3(0.0, 0.115, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Alat ukur rantai",
				"reassemble_name": "Kalibrasi rantai",
				"material": "Pengukur tegangan",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.026),
				"grip_offset": Vector3(0.032, 0, 0),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bike",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Ukur",
				"verb_install": "Uji ulang",
				"special": "measure_chain"
			},
			{
				"name": "Baut pelindung gir",
				"material": "Baja M6",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.015),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Pelindung rantai",
				"material": "Pelat enamel",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.042),
				"grip_offset": Vector3(0.085, 0, 0),
				"slot": Vector3(0.35, 0.016, 0.11),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bike",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Rantai & gir",
				"material": "Baja drivetrain",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.075, 0, 0),
				"slot": Vector3(-0.39, 0.016, -0.02),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "cog",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Setel & pasang",
				"special": "chain_set"
			}
		]
	}
