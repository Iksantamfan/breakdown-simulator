extends "res://game/item_base.gd"

# Item 13: Drone (Quadcopter drone seated on landing skids, tilted slightly forward for clear access)
# Metric scale: 30 cm span x 13.5 cm tall x 22 cm deep, seated flush on mat (y = 0.004).
# Unique challenge: Baling-baling CW (oranye) & CCW (teal) punya arah putar beda, tidak boleh tertukar!
var status_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Twin landing skids resting flush on mat (y = 0.0 .. 0.036).
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.056, 0.005, 0), Vector3(0.008, 0.010, 0.145), DARK_METAL)
		box(self, Vector3(sx * 0.048, 0.024, 0.042), Vector3(0.008, 0.036, 0.008), DARK_METAL, Vector3(0, 0, -sx * 16))
		box(self, Vector3(sx * 0.048, 0.024, -0.042), Vector3(0.008, 0.036, 0.008), DARK_METAL, Vector3(0, 0, -sx * 16))
	# Central carbon-fiber airframe body & front 2-axis camera gimbal (facing +Z).
	box(self, Vector3(0, 0.054, 0), Vector3(0.094, 0.030, 0.132), INK)
	# Front stabilized gimbal camera pod
	disc(self, Vector3(0, 0.046, 0.076), 0.015, 0.022, DARK_METAL)
	disc(self, Vector3(0, 0.046, 0.087), 0.010, 0.004, "254c68")
	rim(self, Vector3(0, 0.046, 0.088), 0.012, 0.0022, CHROME)
	# Four diagonal rotor arms + brushless motor bells.
	var arm_coords := [
		Vector3(-0.105, 0.068, 0.072),
		Vector3(0.105, 0.068, 0.072),
		Vector3(-0.105, 0.068, -0.072),
		Vector3(0.105, 0.068, -0.072)
	]
	for idx in range(4):
		var p: Vector3 = arm_coords[idx]
		var yaw_deg := -36.0 if (p.x * p.z > 0) else 36.0
		box(self, Vector3(p.x * 0.55, 0.058, p.z * 0.55), Vector3(0.132, 0.012, 0.018), DARK_METAL, Vector3(0, yaw_deg, 0))
		disc(self, p, 0.015, 0.022, COPPER if idx < 2 else STEEL, Vector3.ZERO)
		disc(self, p + Vector3(0, 0.012, 0), 0.016, 0.005, INK, Vector3.ZERO)
	# Rear fixed propellers (already seated for visual context)
	for rear_p in [arm_coords[2], arm_coords[3]]:
		box(self, rear_p + Vector3(0, 0.018, 0), Vector3(0.108, 0.003, 0.012), INK, Vector3(0, 22, 0))
		box(self, rear_p + Vector3(0, 0.018, 0), Vector3(0.014, 0.004, 0.013), TEAL if rear_p.x < 0 else RED, Vector3(0, 22, 0))
	# Internal Flight Controller PCB & ESC bay (exposed when top canopy is lifted!).
	box(self, Vector3(0, 0.068, 0), Vector3(0.074, 0.006, 0.096), PCB)
	box(self, Vector3(0, 0.073, -0.014), Vector3(0.026, 0.005, 0.026), INK)
	# Status LED on front nose (Amber during calibration -> Green when CW/CCW synced)
	var led := box(self, Vector3(0, 0.066, 0.068), Vector3(0.028, 0.006, 0.004), SAFE_GREEN)
	status_led_mat = StandardMaterial3D.new()
	status_led_mat.albedo_color = Color(SAFE_GREEN)
	status_led_mat.emission_enabled = true
	status_led_mat.emission = Color(SAFE_GREEN)
	status_led_mat.emission_energy_multiplier = 0.9
	led.material_override = status_led_mat
	# Hidden rare Carbon Brushless ESC gold module inside body!
	var rare := make_rare_accent(self, Vector3(0.018, 0.075, 0.018), 0.012, "ESCKarbonBrushless")
	box(rare, Vector3(0, 0.003, 0), Vector3(0.016, 0.003, 0.016), DARK_METAL)

	# --- 4 Interactive Components ---
	# Piece 0: Baling-baling CW (Front-left, RED stripe, rotary CW!)
	var prop_cw := group(self, "BalingCW", arm_coords[0] + Vector3(0, 0.020, 0))
	prop_cw.rotation_degrees = Vector3(-90, 0, 0)
	disc(prop_cw, Vector3.ZERO, 0.009, 0.008, RED)
	box(prop_cw, Vector3(0, 0, 0.001), Vector3(0.114, 0.013, 0.003), INK)
	box(prop_cw, Vector3(-0.048, 0, 0.002), Vector3(0.016, 0.013, 0.003), RED)
	box(prop_cw, Vector3(0.048, 0, 0.002), Vector3(0.016, 0.013, 0.003), RED)
	pieces.append(prop_cw)
	# Piece 1: Baling-baling CCW (Front-right, TEAL stripe, rotary CCW!)
	var prop_ccw := group(self, "BalingCCW", arm_coords[1] + Vector3(0, 0.020, 0))
	prop_ccw.rotation_degrees = Vector3(-90, 0, 0)
	disc(prop_ccw, Vector3.ZERO, 0.009, 0.008, TEAL)
	box(prop_ccw, Vector3(0, 0, 0.001), Vector3(0.114, 0.013, 0.003), INK)
	box(prop_ccw, Vector3(-0.048, 0, 0.002), Vector3(0.016, 0.013, 0.003), TEAL)
	box(prop_ccw, Vector3(0.048, 0, 0.002), Vector3(0.016, 0.013, 0.003), TEAL)
	pieces.append(prop_ccw)
	# Piece 2: Cangkang atas (Tangan / Tang large aerodynamic canopy)
	var canopy := group(self, "CangkangAtas", Vector3(0, 0.088, 0.004))
	box(canopy, Vector3.ZERO, Vector3(0.092, 0.022, 0.128), IVORY)
	box(canopy, Vector3(0, 0.012, -0.006), Vector3(0.068, 0.008, 0.092), TEAL)
	box(canopy, Vector3(0, 0.002, 0.065), Vector3(0.056, 0.010, 0.004), RED)
	pieces.append(canopy)
	# Piece 3: Sekrup flight ctrl (PH0 micro screw on internal flight controller)
	var fc_screw := make_screw(self, Vector3(-0.018, 0.076, 0.026), 0.0048, Vector3(-90, 0, 0))
	pieces.append(fc_screw)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	if step >= 2:
		flags["props_marked"] = true
	if step >= 7:
		flags["props_matched"] = true
	if status_led_mat:
		var col := Color("f0a830") if (step >= 1 and step < 7) else Color(SAFE_GREEN)
		status_led_mat.albedo_color = col
		status_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "drone",
		"index": 12,
		"name": "Drone",
		"icon": "drone",
		"tier": 2,
		"base_pay": 220,
		"base_xp": 230,
		"target_time": 48.0,
		"camera_center": Vector3(0.0, 0.072, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Baling-baling CW",
				"reassemble_name": "Rotor CW (Merah)",
				"material": "Karbon searah CW",
				"tool": 2,
				"alt_tool": 3,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.026),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "drone",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Tandai & lepas",
				"verb_install": "Pasang CW",
				"special": "prop_cw"
			},
			{
				"name": "Baling-baling CCW",
				"reassemble_name": "Rotor CCW (Teal)",
				"material": "Karbon lawan CCW",
				"tool": 2,
				"alt_tool": 3,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.026),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "drone",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Tandai & lepas",
				"verb_install": "Pasang CCW",
				"special": "prop_ccw"
			},
			{
				"name": "Cangkang atas",
				"material": "Polikarbonat",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0.044, 0.012),
				"grip_offset": Vector3(0.046, 0, 0),
				"slot": Vector3(0.35, 0.016, 0.12),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "drone",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Tutup",
				"special": ""
			},
			{
				"name": "Sekrup flight ctrl",
				"material": "Baja mikro M2",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.39, 0.016, 0.01),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Kencangkan",
				"special": ""
			}
		]
	}
