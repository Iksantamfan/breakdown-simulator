extends "res://game/item_base.gd"

# Item 2: Korek gas kosong (Workshop windproof refillable gas lighter)
# Metric scale: ~8.6 cm wide x 15.2 cm tall x 4.4 cm deep, seated flush on mat (y = 0.004).
var gauge_mat: StandardMaterial3D
var lock_indicator: MeshInstance3D
var lock_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Rubber foot pad resting flush on cutting mat.
	box(self, Vector3(0, 0.004, 0), Vector3(0.084, 0.008, 0.044), INK)
	# Heavy lower brass & deep-red enamel body.
	box(self, Vector3(0, 0.048, 0), Vector3(0.086, 0.080, 0.042), RED)
	box(self, Vector3(0, 0.089, 0), Vector3(0.088, 0.008, 0.044), BRASS)
	box(self, Vector3(0, 0.010, 0), Vector3(0.088, 0.006, 0.044), BRASS)
	# Brushed steel grip panels on both sides.
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.0435, 0.048, 0), Vector3(0.004, 0.068, 0.032), STEEL)
	# Front fuel sight window & pressure status dot (red = pressurized, green = vented/empty).
	box(self, Vector3(0.004, 0.048, 0.0215), Vector3(0.020, 0.048, 0.004), INK)
	box(self, Vector3(0.004, 0.048, 0.0225), Vector3(0.012, 0.040, 0.003), "40545a")
	var gauge := disc(self, Vector3(-0.022, 0.064, 0.022), 0.0065, 0.004, RED)
	gauge_mat = StandardMaterial3D.new()
	gauge_mat.albedo_color = Color("e03c2c")
	gauge_mat.emission_enabled = true
	gauge_mat.emission = Color("e03c2c")
	gauge_mat.emission_energy_multiplier = 0.9
	gauge.material_override = gauge_mat
	# Safety lock indicator LED near latch.
	lock_indicator = disc(self, Vector3(0.026, 0.076, 0.022), 0.0048, 0.004, RED)
	lock_mat = StandardMaterial3D.new()
	lock_mat.albedo_color = Color("d88b28")
	lock_mat.emission_enabled = true
	lock_mat.emission = Color("d88b28")
	lock_mat.emission_energy_multiplier = 0.7
	lock_indicator.material_override = lock_mat
	# Hinged flip-lid open backward so the wind guard & burner are unobstructed.
	var hinge := group(self, "TutupAtas", Vector3(0, 0.092, -0.021))
	hinge.rotation_degrees.x = -112
	disc(hinge, Vector3(0, 0, 0), 0.0055, 0.056, BRASS, Vector3(0, 0, 90))
	box(hinge, Vector3(0, 0.024, 0.021), Vector3(0.086, 0.046, 0.042), RED)
	box(hinge, Vector3(0, 0.003, 0.021), Vector3(0.088, 0.006, 0.044), BRASS)
	# Internal burner deck (exposed when wind guard is lifted).
	box(self, Vector3(0, 0.096, 0), Vector3(0.072, 0.010, 0.032), DARK_METAL)
	# Knurled flint spark wheel on right.
	var wheel := group(self, "RodaBatuApi", Vector3(0.020, 0.116, 0.0))
	disc(wheel, Vector3.ZERO, 0.013, 0.008, STEEL)
	rim(wheel, Vector3.ZERO, 0.0125, 0.0022, BRASS)
	for i in range(12):
		var notch := group(wheel, "Gerigi", Vector3.ZERO)
		notch.rotation.z = TAU * i / 12.0
		box(notch, Vector3(0, 0.013, 0), Vector3(0.0022, 0.0028, 0.009), INK)
	# Copper gas tube & piezo spark tip.
	disc(self, Vector3(-0.014, 0.112, 0.0), 0.0055, 0.028, COPPER, Vector3.ZERO)
	box(self, Vector3(0.004, 0.114, 0.0), Vector3(0.004, 0.026, 0.004), STEEL)
	box(self, Vector3(0.001, 0.127, 0.0), Vector3(0.012, 0.003, 0.003), STEEL)
	# Hidden rare golden multi-jet brass nozzle nestled at burner core.
	var rare := make_rare_accent(self, Vector3(-0.014, 0.128, 0.0), 0.0085, "NozelKuninganEmas")
	rare.rotation_degrees.x = -90
	disc(rare, Vector3(0, 0, 0.004), 0.0045, 0.006, COPPER)
	# --- 4 Interactive Components ---
	# Piece 0: Katup buang gas (PH0 rotary screw on front-lower-left)
	var valve := make_screw(self, Vector3(-0.022, 0.032, 0.023), 0.0062)
	rim(valve, Vector3(0, 0, -0.001), 0.0082, 0.0015, BRASS)
	pieces.append(valve)
	# Piece 1: Kunci pengaman (Tangan linear pull/toggle latch on front-right)
	var latch := group(self, "KunciPengaman", Vector3(0.026, 0.056, 0.024))
	box(latch, Vector3.ZERO, Vector3(0.016, 0.022, 0.008), INK)
	box(latch, Vector3(0, 0, 0.0045), Vector3(0.012, 0.016, 0.004), RED)
	for i in range(3):
		box(latch, Vector3(0, -0.004 + i * 0.004, 0.007), Vector3(0.009, 0.0015, 0.002), IVORY)
	pieces.append(latch)
	# Piece 2: Pelindung angin (Tang / Tangan large perforated wind chimney)
	var guard := group(self, "PelindungAngin", Vector3(0, 0.118, 0.0))
	box(guard, Vector3(0, 0, 0.016), Vector3(0.064, 0.044, 0.003), CHROME)
	box(guard, Vector3(0, 0, -0.016), Vector3(0.064, 0.044, 0.003), CHROME)
	for sx in [-1, 1]:
		box(guard, Vector3(sx * 0.031, 0, 0), Vector3(0.003, 0.044, 0.034), CHROME)
	# Ventilation holes across chimney front.
	for col in range(4):
		for row in range(2):
			disc(guard, Vector3(-0.019 + col * 0.0125, -0.007 + row * 0.014, 0.0176), 0.0032, 0.0018, INK)
	# Top chamfered rim.
	box(guard, Vector3(0, 0.022, 0.016), Vector3(0.066, 0.003, 0.004), BRASS)
	box(guard, Vector3(0, 0.022, -0.016), Vector3(0.066, 0.003, 0.004), BRASS)
	pieces.append(guard)
	# Piece 3: Sekrup pemantik (PH0 precision igniter retainer screw inside burner deck)
	var igniter_screw := make_screw(self, Vector3(-0.014, 0.105, 0.011), 0.0048)
	pieces.append(igniter_screw)
	add_finish(24.0)

func apply_step_visuals(step: int, _flags: Dictionary) -> void:
	var vented := step >= 1 and step < 8
	if gauge_mat:
		var col := Color(SAFE_GREEN) if vented else Color("e03c2c")
		gauge_mat.albedo_color = col
		gauge_mat.emission = col
	var locked := step >= 2 and step < 7
	if lock_mat:
		var lcol := Color(SAFE_GREEN) if locked else Color("d88b28")
		lock_mat.albedo_color = lcol
		lock_mat.emission = lcol

func get_spec() -> Dictionary:
	return {
		"id": "lighter",
		"index": 1,
		"name": "Korek gas",
		"icon": "flame",
		"base_pay": 75,
		"base_xp": 110,
		"camera_center": Vector3(0, 0.088, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Katup gas",
				"material": "Kuningan",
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
				"verb_remove": "Kosongkan",
				"verb_install": "Tutup",
				"special": "vent_gas"
			},
			{
				"name": "Kunci pengaman",
				"material": "Tuas aman",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0.012, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "flame",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Kunci",
				"verb_install": "Buka kunci",
				"special": "safety_lock"
			},
			{
				"name": "Pelindung angin",
				"material": "Baja",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0.044, 0.018),
				"grip_offset": Vector3(0.032, 0, 0),
				"slot": Vector3(0.32, 0.022, 0.11),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "flame",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Sekrup pemantik",
				"material": "Baja",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.014),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.39, 0.016, 0.01),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			}
		]
	}

func test_response(passed: bool, _fault: String) -> void:
	var spin := create_tween().set_trans(Tween.TRANS_SINE)
	spin.tween_property(get_node("RodaBatuApi"), "rotation:z", TAU * (4.0 if passed else 0.65), 1.3).as_relative()
