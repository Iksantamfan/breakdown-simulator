extends "res://game/item_base.gd"

# Item 5: Kipas angin (Retro tabletop electric fan with fragile sequential plastic clips)
# Metric scale: 21.0 cm guard diameter x 26.2 cm total height, resting flush on cutting mat (y = 0.004).
var rotor: Node3D

func _ready() -> void:
	position.y = 0.004
	# Heavy enamel tabletop base resting flush on mat.
	disc(self, Vector3(0, 0.006, 0.005), 0.074, 0.012, INK, Vector3.ZERO)
	disc(self, Vector3(0, 0.018, 0.005), 0.068, 0.018, TEAL, Vector3.ZERO)
	rim(self, Vector3(0, 0.026, 0.005), 0.065, 0.003, CHROME, Vector3.ZERO)
	# 3 tactile speed buttons on front of base.
	for i in range(3):
		box(self, Vector3(-0.020 + i * 0.020, 0.029, 0.044), Vector3(0.012, 0.007, 0.012), IVORY if i > 0 else RED)
	# Angled neck stand rising to motor housing.
	box(self, Vector3(0, 0.072, -0.016), Vector3(0.026, 0.098, 0.026), DARK_METAL, Vector3(12, 0, 0))
	var hub_y := 0.152
	# Cylindrical motor housing behind cage.
	disc(self, Vector3(0, hub_y, -0.042), 0.040, 0.072, TEAL)
	dome(self, Vector3(0, hub_y, -0.078), 0.039, 0.026, TEAL)
	# Oscillation pin on top of motor housing.
	disc(self, Vector3(0, hub_y + 0.046, -0.052), 0.007, 0.018, CHROME, Vector3.ZERO)
	# Rear safety wire cage.
	rim(self, Vector3(0, hub_y, 0.016), 0.100, 0.0032, STEEL)
	rim(self, Vector3(0, hub_y, 0.004), 0.072, 0.0022, STEEL)
	rim(self, Vector3(0, hub_y, -0.002), 0.044, 0.0022, STEEL)
	for i in range(8):
		var spoke := group(self, "RujiBelakang", Vector3(0, hub_y, 0.006))
		spoke.rotation.z = TAU * i / 8.0
		box(spoke, Vector3(0, 0.050, 0), Vector3(0.0024, 0.100, 0.0024), STEEL)
	# Hidden rare pure-copper wound stator core inside the rotor hub!
	var stator := make_rare_accent(self, Vector3(0, hub_y, 0.018), 0.022, "KumparanTembagaMurni")
	for i in range(6):
		var coil := group(stator, "Kumparan", Vector3.ZERO)
		coil.rotation.z = TAU * i / 6.0
		box(coil, Vector3(0, 0.015, 0.004), Vector3(0.008, 0.011, 0.008), COPPER)
	# 3-blade fan rotor mounted on motor shaft.
	rotor = group(self, "BalingBaling", Vector3(0, hub_y, 0.032))
	disc(rotor, Vector3.ZERO, 0.020, 0.016, DARK_METAL)
	for i in range(3):
		var blade := group(rotor, "DaunKipas", Vector3.ZERO)
		blade.rotation.z = TAU * i / 3.0 + 0.35
		var panel := box(blade, Vector3(0, 0.052, 0), Vector3(0.036, 0.074, 0.003), TEAL, Vector3(0, 16, 0))
		panel.position.x = 0.006
	# --- 4 Interactive Components ---
	# Piece 0: Klip rapuh #1 (Tangan, fragile top clip at 12 o'clock)
	var clip1 := group(self, "KlipAtas", Vector3(0, hub_y + 0.101, 0.028))
	box(clip1, Vector3.ZERO, Vector3(0.022, 0.014, 0.018), PLASTIC)
	box(clip1, Vector3(0, 0.003, 0.009), Vector3(0.014, 0.004, 0.004), RED)
	pieces.append(clip1)
	# Piece 1: Klip rapuh #2 (Tangan, fragile right clip at 3 o'clock — sequential!)
	var clip2 := group(self, "KlipKanan", Vector3(0.101, hub_y, 0.028))
	box(clip2, Vector3.ZERO, Vector3(0.014, 0.022, 0.018), PLASTIC)
	box(clip2, Vector3(0.003, 0, 0.009), Vector3(0.004, 0.014, 0.004), RED)
	pieces.append(clip2)
	# Piece 2: Jaring depan (Tangan / Tang large front wire guard)
	var guard := group(self, "JaringDepan", Vector3(0, hub_y, 0.044))
	rim(guard, Vector3(0, 0, -0.016), 0.100, 0.0036, CHROME)
	rim(guard, Vector3(0, 0, 0.002), 0.080, 0.0024, CHROME)
	rim(guard, Vector3(0, 0, 0.008), 0.056, 0.0024, CHROME)
	rim(guard, Vector3(0, 0, 0.011), 0.034, 0.0024, CHROME)
	for i in range(8):
		var sp := group(guard, "RujiDepan", Vector3.ZERO)
		sp.rotation.z = TAU * i / 8.0
		box(sp, Vector3(0, 0.050, 0.004), Vector3(0.0022, 0.100, 0.0022), CHROME)
	# Center emblem medallion on front cage.
	disc(guard, Vector3(0, 0, 0.013), 0.022, 0.006, TEAL)
	rim(guard, Vector3(0, 0, 0.015), 0.021, 0.002, BRASS)
	pieces.append(guard)
	# Piece 3: Mur baling-baling (PH1 rotary center spinner nut/screw)
	var spinner := make_screw(self, Vector3(0, hub_y, 0.043), 0.011)
	rim(spinner, Vector3(0, 0, -0.001), 0.013, 0.002, BRASS)
	pieces.append(spinner)
	add_finish(22.0)

func apply_step_visuals(step: int, _flags: Dictionary) -> void:
	if rotor:
		# Subtle visual cue: rotor nudges free when spinner nut is removed.
		rotor.position.z = 0.037 if step == 4 else 0.032

func get_spec() -> Dictionary:
	return {
		"id": "fan",
		"index": 4,
		"name": "Kipas angin",
		"icon": "fan",
		"base_pay": 110,
		"base_xp": 140,
		"camera_center": Vector3(0.0, 0.145, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Klip atas #1",
				"material": "Plastik rapuh",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.016, 0.016),
				"grip_offset": Vector3(0.012, 0, 0),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "fan",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Buka pelan",
				"verb_install": "Kaitkan",
				"special": "fragile_clip"
			},
			{
				"name": "Klip kanan #2",
				"material": "Plastik rapuh",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0.016, 0, 0.016),
				"grip_offset": Vector3(0.012, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "fan",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Buka pelan",
				"verb_install": "Kaitkan",
				"special": "fragile_clip"
			},
			{
				"name": "Jaring depan",
				"material": "Kawat baja",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.044),
				"grip_offset": Vector3(0.095, 0, 0),
				"slot": Vector3(0.36, 0.022, 0.11),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "fan",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Mur baling",
				"material": "Poros motor",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.016),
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
	spin.tween_property(rotor, "rotation:z", TAU * (4.0 if passed else 0.65), 1.3).as_relative()
