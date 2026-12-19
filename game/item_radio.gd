extends "res://game/item_base.gd"

# Item 4: Radio (Retro portable AM/FM transistor radio with wire-order photo challenge)
# Metric scale: 22.4 cm wide x 14.4 cm tall x 7.4 cm deep, resting on cutting mat (y = 0.004).
var needle: MeshInstance3D
var photo_badge: MeshInstance3D

func _ready() -> void:
	position.y = 0.004
	# 4 rubber feet resting flush on mat.
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			disc(self, Vector3(sx * 0.092, 0.004, sz * 0.024), 0.009, 0.008, INK, Vector3.ZERO)
	# Main warm ivory & dark teal retro cabinet.
	box(self, Vector3(0, 0.076, -0.004), Vector3(0.224, 0.136, 0.068), TEAL)
	box(self, Vector3(0, 0.076, 0.032), Vector3(0.214, 0.126, 0.006), IVORY)
	# Brushed chrome outer trim top & bottom.
	box(self, Vector3(0, 0.145, 0), Vector3(0.226, 0.006, 0.072), CHROME)
	box(self, Vector3(0, 0.009, 0), Vector3(0.226, 0.006, 0.072), CHROME)
	# Telescoping silver antenna angled up-right.
	var ant := group(self, "Antena", Vector3(0.088, 0.148, -0.016))
	ant.rotation_degrees.z = -18
	disc(ant, Vector3(0, 0.042, 0), 0.0032, 0.084, CHROME, Vector3.ZERO)
	disc(ant, Vector3(0, 0.086, 0), 0.0052, 0.008, CHROME, Vector3.ZERO)
	# Right side: AM/FM frequency dial window & rotary control knobs.
	box(self, Vector3(0.054, 0.104, 0.036), Vector3(0.086, 0.038, 0.004), INK)
	box(self, Vector3(0.054, 0.104, 0.0382), Vector3(0.078, 0.030, 0.002), "f4d28b")
	for i in range(11):
		box(self, Vector3(0.020 + i * 0.0068, 0.104, 0.0396), Vector3(0.0014, 0.014 if i % 2 == 0 else 0.008, 0.001), INK)
	# Red tuning needle.
	needle = box(self, Vector3(0.061, 0.104, 0.0402), Vector3(0.0024, 0.026, 0.0012), RED)
	# Tuning & volume knobs on lower-right.
	for kx in [0.032, 0.076]:
		disc(self, Vector3(kx, 0.052, 0.040), 0.015, 0.014, DARK_METAL)
		rim(self, Vector3(kx, 0.052, 0.045), 0.014, 0.002, CHROME)
		box(self, Vector3(kx, 0.058, 0.048), Vector3(0.0025, 0.008, 0.002), IVORY)
	# Left side interior cavity: speaker cone, green PCB, 3 color-coded wires, rare transistor!
	box(self, Vector3(-0.048, 0.076, 0.026), Vector3(0.098, 0.108, 0.014), INK)
	# Speaker cone & magnet center.
	disc(self, Vector3(-0.052, 0.092, 0.031), 0.034, 0.006, DARK_METAL)
	rim(self, Vector3(-0.052, 0.092, 0.034), 0.032, 0.003, STEEL)
	dome(self, Vector3(-0.052, 0.092, 0.032), 0.012, 0.008, INK)
	# Green circuit board below speaker.
	box(self, Vector3(-0.048, 0.040, 0.031), Vector3(0.090, 0.032, 0.004), PCB)
	# Capacitors & copper tuning coil on PCB.
	disc(self, Vector3(-0.024, 0.044, 0.036), 0.0055, 0.009, WIRE_B)
	disc(self, Vector3(-0.038, 0.044, 0.036), 0.0055, 0.009, DARK_METAL)
	disc(self, Vector3(-0.012, 0.034, 0.035), 0.006, 0.007, COPPER)
	# Hidden rare vintage gold-capped Germanium Transistor on PCB.
	var rare := make_rare_accent(self, Vector3(-0.078, 0.048, 0.035), 0.0078, "TransistorGermanium")
	box(rare, Vector3(0, 0, -0.001), Vector3(0.022, 0.008, 0.003), CHROME)
	# Photo confirmation indicator dot on upper-left rim (turns green once photo taken).
	photo_badge = disc(self, Vector3(-0.088, 0.132, 0.037), 0.0042, 0.003, SAFE_GREEN)
	photo_badge.visible = false
	# --- 4 Interactive Components ---
	# Piece 0: Sekrup panel (PH1 rotary screw holding speaker grille)
	var panel_screw := make_screw(self, Vector3(-0.008, 0.124, 0.041), 0.0062)
	pieces.append(panel_screw)
	# Piece 1: Panel speaker (Tangan / Tang large perforated speaker grille)
	var grille := group(self, "PanelSpeaker", Vector3(-0.048, 0.076, 0.038))
	box(grille, Vector3.ZERO, Vector3(0.104, 0.114, 0.005), DARK_METAL)
	# Horizontal retro metallic grille louvers.
	for i in range(9):
		box(grille, Vector3(0, -0.044 + i * 0.011, 0.003), Vector3(0.094, 0.0035, 0.0025), CHROME)
	box(grille, Vector3(0, 0, 0.0035), Vector3(0.026, 0.014, 0.0025), BRASS)
	pieces.append(grille)
	# Piece 2: Kabel speaker Merah-Kuning-Biru (Tangan — Photo wire order before unplugging!)
	var harness := group(self, "KabelSpeaker", Vector3(-0.052, 0.056, 0.037))
	# White plastic connector header + 3 clearly separated color-coded wires (Merah, Kuning, Biru).
	box(harness, Vector3(0, -0.010, 0), Vector3(0.028, 0.009, 0.007), PLASTIC)
	var wire_colors := [WIRE_R, WIRE_Y, WIRE_B]
	for i in range(3):
		var wx := -0.009 + i * 0.009
		disc(harness, Vector3(wx, 0.008, 0.001), 0.0024, 0.030, wire_colors[i], Vector3.ZERO)
		disc(harness, Vector3(wx, 0.022, 0.001), 0.0032, 0.004, BRASS)
	pieces.append(harness)
	# Piece 3: Sekrup terminal (PH0 precision terminal screw on PCB)
	var term_screw := make_screw(self, Vector3(-0.078, 0.032, 0.037), 0.0048)
	pieces.append(term_screw)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	if photo_badge:
		photo_badge.visible = bool(flags.get("wires_photographed", false)) or step >= 3

func get_spec() -> Dictionary:
	return {
		"id": "radio",
		"index": 3,
		"name": "Radio",
		"icon": "radio",
		"base_pay": 95,
		"base_xp": 130,
		"camera_center": Vector3(0.0, 0.082, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Sekrup panel",
				"material": "Baja",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.014),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Panel speaker",
				"material": "Kisi logam",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.052, 0, 0),
				"slot": Vector3(0.35, 0.010, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "radio",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Kabel speaker",
				"reassemble_name": "Kabel M-K-B",
				"material": "Foto M·K·B",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.022),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "radio",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Foto & lepas",
				"verb_install": "Pasang",
				"special": "photo_wires"
			},
			{
				"name": "Sekrup terminal",
				"material": "Kuningan",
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
	var tuning := create_tween().set_trans(Tween.TRANS_SINE)
	tuning.tween_property(needle, "position:x", 0.022, 0.25)
	tuning.tween_property(needle, "position:x", 0.088, 0.53)
	tuning.tween_property(needle, "position:x", 0.061, 0.24)
	if not passed:
		for i in range(4):
			tuning.tween_property(needle, "position:x", 0.057 if i % 2 == 0 else 0.061, 0.08)
