extends "res://game/item_base.gd"

# Item 8: Rice cooker (Countertop electric rice cooker with look-alike wire tagging challenge)
# Metric scale: 21.4 cm diameter x 19.6 cm tall, resting flush on cutting mat (y = 0.004).
# Unique challenge: 3 kabel sensor berwarna sangat mirip (putih/abu/perak) — beri tag warna 1·2·3 sebelum dicabut!
var wire_tags: Array[Node3D] = []
var tag_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# 4 rubber feet resting flush on mat.
	for i in range(4):
		var a := TAU * i / 4.0 + PI / 4.0
		disc(self, Vector3(cos(a) * 0.076, 0.005, sin(a) * 0.076), 0.011, 0.010, INK, Vector3.ZERO)
	# Lower base skirt & main cylindrical ivory/teal cooker drum.
	disc(self, Vector3(0, 0.022, 0), 0.098, 0.026, DARK_METAL, Vector3.ZERO)
	disc(self, Vector3(0, 0.094, 0), 0.100, 0.122, IVORY, Vector3.ZERO)
	rim(self, Vector3(0, 0.154, 0), 0.100, 0.004, CHROME, Vector3.ZERO)
	# Decorative teal accent band around upper cylinder.
	disc(self, Vector3(0, 0.136, 0), 0.101, 0.022, TEAL, Vector3.ZERO)
	# Side carrying handles on left & right.
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.106, 0.120, 0), Vector3(0.016, 0.018, 0.044), DARK_METAL)
	# Hinged domed top lid with chrome steam vent cap & carrying arch.
	dome(self, Vector3(0, 0.154, 0), 0.098, 0.036, PLASTIC)
	disc(self, Vector3(0, 0.186, -0.018), 0.018, 0.012, CHROME, Vector3.ZERO)
	disc(self, Vector3(0, 0.192, -0.018), 0.007, 0.004, INK, Vector3.ZERO)
	box(self, Vector3(0, 0.172, 0.072), Vector3(0.038, 0.012, 0.020), TEAL)
	# Front recessed thermal sensor & wiring bay (behind Panel Kontrol).
	box(self, Vector3(0, 0.072, 0.088), Vector3(0.098, 0.078, 0.024), INK)
	# Internal green thermostat control PCB inside bay.
	box(self, Vector3(0, 0.056, 0.095), Vector3(0.084, 0.034, 0.005), PCB)
	# Copper thermal heater contact & thermostat spring mount.
	disc(self, Vector3(0.024, 0.088, 0.097), 0.014, 0.006, COPPER)
	# Hidden rare Platinum Ceramic Thermal Sensor inside bay!
	var rare := make_rare_accent(self, Vector3(-0.028, 0.090, 0.098), 0.010, "SensorKeramikPlatinum")
	disc(rare, Vector3(0, 0, 0.003), 0.0055, 0.003, PLASTIC)
	# Tag confirmation LED on upper bezel.
	var led := disc(self, Vector3(0.042, 0.136, 0.101), 0.0045, 0.003, RED)
	tag_led_mat = StandardMaterial3D.new()
	tag_led_mat.albedo_color = Color("d88b28")
	tag_led_mat.emission_enabled = true
	tag_led_mat.emission = Color("d88b28")
	tag_led_mat.emission_energy_multiplier = 0.8
	led.material_override = tag_led_mat

	# --- 4 Interactive Components ---
	# Piece 0: Sekrup panel bawah (PH1 rotary screw securing front control faceplate)
	var panel_screw := make_screw(self, Vector3(0.044, 0.042, 0.108), 0.0062)
	pieces.append(panel_screw)
	# Piece 1: Panel kontrol (Tangan / Tang large front Cook/Warm faceplate)
	var faceplate := group(self, "PanelKontrol", Vector3(0, 0.072, 0.103))
	box(faceplate, Vector3.ZERO, Vector3(0.104, 0.082, 0.008), DARK_METAL)
	box(faceplate, Vector3(0, 0.018, 0.005), Vector3(0.078, 0.024, 0.003), TEAL)
	# Cook / Warm pilot lamps & toggle lever.
	disc(faceplate, Vector3(-0.022, 0.018, 0.007), 0.0055, 0.003, RED)
	disc(faceplate, Vector3(0.022, 0.018, 0.007), 0.0055, 0.003, WIRE_Y)
	box(faceplate, Vector3(0, -0.016, 0.007), Vector3(0.036, 0.016, 0.008), IVORY)
	pieces.append(faceplate)
	# Piece 2: Kabel sensor mirip (Tangan — 3 near-identical pale wires that receive colored tags 1·2·3!)
	var harness := group(self, "KabelSensor", Vector3(-0.006, 0.068, 0.099))
	box(harness, Vector3(0, -0.014, 0), Vector3(0.036, 0.010, 0.008), PLASTIC)
	var pale_tones := ["e6e7e3", "d6dad8", "cbd0d2"]
	var tag_colors := [WIRE_R, WIRE_Y, WIRE_B]
	for i in range(3):
		var wx := -0.011 + i * 0.011
		disc(harness, Vector3(wx, 0.006, 0.001), 0.0024, 0.032, pale_tones[i], Vector3.ZERO)
		# Colored marker tag sleeve (hidden until player tags wires in step 2!).
		var tag := group(harness, "TagKabel%d" % (i + 1), Vector3(wx, 0.008, 0.001))
		disc(tag, Vector3.ZERO, 0.0044, 0.010, tag_colors[i], Vector3.ZERO)
		tag.visible = false
		wire_tags.append(tag)
	pieces.append(harness)
	# Piece 3: Sensor termal (PH0 precision thermal cutoff sensor screw inside heater bay)
	var sensor_screw := make_screw(self, Vector3(0.024, 0.088, 0.101), 0.0050)
	pieces.append(sensor_screw)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var tagged := bool(flags.get("wires_tagged", false)) or step >= 3
	for t in wire_tags:
		t.visible = tagged
	if tag_led_mat:
		var col := Color(SAFE_GREEN) if tagged else Color("d88b28")
		tag_led_mat.albedo_color = col
		tag_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "rice_cooker",
		"index": 7,
		"name": "Rice cooker",
		"icon": "rice-cooker",
		"base_pay": 140,
		"base_xp": 170,
		"camera_center": Vector3(0.0, 0.095, 0),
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
				"name": "Panel kontrol",
				"material": "Pelat kontrol",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.038),
				"grip_offset": Vector3(0.052, 0, 0),
				"slot": Vector3(0.35, 0.012, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "rice-cooker",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Kabel sensor",
				"reassemble_name": "Kabel label 1·2·3",
				"material": "Tandai 1·2·3",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.024),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "rice-cooker",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Tandai & cabut",
				"verb_install": "Pasang urut",
				"special": "tag_wires"
			},
			{
				"name": "Sensor termal",
				"material": "Termal rapuh",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.014),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.39, 0.016, 0.01),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			}
		]
	}
