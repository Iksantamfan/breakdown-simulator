extends "res://game/item_base.gd"

# Item 7: Blender (Kitchen countertop blender with sharp blade safety-guard challenge)
# Metric scale: 14.8 cm wide x 24.4 cm tall x 14.2 cm deep, resting flush on mat (y = 0.004).
# Unique challenge: Pisau tajam wajib dipasangi sarung pengaman sebelum unit pisau diangkat!
var blade_collar_visual: Node3D
var safe_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# 4 rubber feet & heavy tapered motor base (y = 0.0 .. 0.092).
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			disc(self, Vector3(sx * 0.048, 0.004, sz * 0.044), 0.009, 0.008, INK, Vector3.ZERO)
	var base_cyl := CylinderMesh.new()
	base_cyl.top_radius = 0.058
	base_cyl.bottom_radius = 0.068
	base_cyl.height = 0.082
	base_cyl.radial_segments = 48
	part(self, base_cyl, Vector3(0, 0.049, 0), TEAL)
	rim(self, Vector3(0, 0.090, 0), 0.058, 0.004, CHROME, Vector3.ZERO)
	# Front control panel strip with speed buttons & blade-guard status LED.
	box(self, Vector3(0, 0.048, 0.059), Vector3(0.068, 0.044, 0.010), DARK_METAL)
	for i in range(3):
		box(self, Vector3(-0.020 + i * 0.020, 0.042, 0.065), Vector3(0.012, 0.014, 0.005), IVORY if i > 0 else RED)
	var safe_led := disc(self, Vector3(0.022, 0.060, 0.065), 0.0046, 0.003, RED)
	safe_led_mat = StandardMaterial3D.new()
	safe_led_mat.albedo_color = Color("e03c2c")
	safe_led_mat.emission_enabled = true
	safe_led_mat.emission = Color("e03c2c")
	safe_led_mat.emission_energy_multiplier = 0.9
	safe_led.material_override = safe_led_mat
	# Motor drive coupling cavity (exposed beneath blade unit) + hidden rare 6-blade Titanium Crown!
	disc(self, Vector3(0, 0.095, 0), 0.048, 0.008, INK, Vector3.ZERO)
	var rare := make_rare_accent(self, Vector3(0, 0.104, 0.008), 0.013, "PisauTitanium6Bilah")
	for i in range(6):
		var wing := group(rare, "BilahTitanium", Vector3.ZERO)
		wing.rotation.z = TAU * i / 6.0
		box(wing, Vector3(0, 0.010, 0.002), Vector3(0.004, 0.012, 0.002), CHROME)
	# Open-front cutaway pitcher jar frame (rear & side ribs + handle on right) so blades are visible from front!
	rim(self, Vector3(0, 0.102, 0), 0.056, 0.005, DARK_METAL, Vector3.ZERO)
	rim(self, Vector3(0, 0.214, 0), 0.064, 0.0045, CHROME, Vector3.ZERO)
	# Rear semi-transparent acrylic-tinted pitcher wall & vertical measuring ribs.
	var jar_back := CylinderMesh.new()
	jar_back.top_radius = 0.063
	jar_back.bottom_radius = 0.053
	jar_back.height = 0.112
	jar_back.radial_segments = 48
	var jar_mesh := part(self, jar_back, Vector3(0, 0.158, 0), "bfd9e0")
	var jar_mat := StandardMaterial3D.new()
	jar_mat.albedo_color = Color(0.76, 0.88, 0.92, 0.26)
	jar_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	jar_mat.roughness = 0.12
	jar_mat.metallic = 0.08
	jar_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	jar_mesh.material_override = jar_mat
	for a_deg in [-135, -75, 75, 135]:
		var rib := group(self, "RusukGelas", Vector3(0, 0.158, 0))
		rib.rotation_degrees.y = a_deg
		box(rib, Vector3(0, 0, 0.057), Vector3(0.004, 0.110, 0.004), PLASTIC)
	# Ergonomic pitcher handle on right (+X).
	box(self, Vector3(0.072, 0.194, 0), Vector3(0.028, 0.012, 0.018), DARK_METAL)
	box(self, Vector3(0.070, 0.124, 0), Vector3(0.026, 0.012, 0.018), DARK_METAL)
	box(self, Vector3(0.084, 0.159, 0), Vector3(0.014, 0.078, 0.018), DARK_METAL)

	# --- 4 Interactive Components ---
	# Piece 0: Tutup blender (Tangan / Tang top rubber-sealed lid)
	var lid := group(self, "TutupBlender", Vector3(0, 0.222, 0.014))
	disc(lid, Vector3(0, 0, -0.014), 0.065, 0.014, INK, Vector3.ZERO)
	disc(lid, Vector3(0, 0.012, -0.014), 0.022, 0.014, TEAL, Vector3.ZERO)
	rim(lid, Vector3(0, 0.007, -0.014), 0.062, 0.003, CHROME, Vector3.ZERO)
	pieces.append(lid)
	# Piece 1: Sarung pengaman pisau (Tangan — safety rubber blade guard docked on left side of base!)
	var guard_sleeve := group(self, "SarungPengaman", Vector3(-0.074, 0.062, 0.026))
	box(guard_sleeve, Vector3.ZERO, Vector3(0.028, 0.022, 0.028), WIRE_Y)
	box(guard_sleeve, Vector3(0, 0, 0.014), Vector3(0.022, 0.008, 0.004), INK)
	rim(guard_sleeve, Vector3(0, 0.011, 0), 0.013, 0.003, RED, Vector3.ZERO)
	pieces.append(guard_sleeve)
	# Piece 2: Unit pisau tajam (Tangan / Tang — 4-wing sharp steel blades with snap-on safety guard collar!)
	var blade_unit := group(self, "UnitPisau", Vector3(0, 0.124, 0.018))
	disc(blade_unit, Vector3(0, -0.008, -0.018), 0.028, 0.014, DARK_METAL, Vector3.ZERO)
	disc(blade_unit, Vector3(0, 0.004, -0.018), 0.010, 0.022, CHROME, Vector3.ZERO)
	for i in range(4):
		var b := group(blade_unit, "BilahTajam", Vector3(0, 0.005, -0.018))
		b.rotation_degrees.y = i * 90 + 25
		box(b, Vector3(0.024, 0.004 if i % 2 == 0 else -0.003, 0), Vector3(0.036, 0.0025, 0.011), CHROME, Vector3(14 if i % 2 == 0 else -14, 0, 0))
	# Protective yellow safety collar (becomes visible around the sharp blades once Sarung Pengaman is fitted!).
	blade_collar_visual = group(blade_unit, "PelindungTerpasang", Vector3(0, 0.005, -0.018))
	rim(blade_collar_visual, Vector3.ZERO, 0.036, 0.006, WIRE_Y, Vector3.ZERO)
	for i in range(4):
		var cap := group(blade_collar_visual, "TutupBilah", Vector3.ZERO)
		cap.rotation_degrees.y = i * 90 + 25
		box(cap, Vector3(0.024, 0.004 if i % 2 == 0 else -0.003, 0), Vector3(0.040, 0.007, 0.015), WIRE_Y)
	blade_collar_visual.visible = false
	pieces.append(blade_unit)
	# Piece 3: Sekrup kopling motor (PH1 rotary coupler screw at center of motor deck)
	var coupler_screw := make_screw(self, Vector3(0, 0.104, 0.036), 0.0072)
	pieces.append(coupler_screw)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var guarded := step >= 2 and step < 7
	flags["blade_guard_fitted"] = guarded or step >= 2
	if blade_collar_visual:
		blade_collar_visual.visible = guarded
	if safe_led_mat:
		var col := Color(SAFE_GREEN) if guarded else Color("e03c2c")
		safe_led_mat.albedo_color = col
		safe_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "blender",
		"index": 6,
		"name": "Blender",
		"icon": "blender",
		"base_pay": 130,
		"base_xp": 160,
		"camera_center": Vector3(0.0, 0.125, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Tutup blender",
				"material": "Karet segel",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0.044, 0.016),
				"grip_offset": Vector3(0.056, 0, 0),
				"slot": Vector3(0.35, 0.018, 0.12),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "blender",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Sarung pengaman",
				"reassemble_name": "Sarung pisau",
				"material": "Pelindung tajam",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.022, 0.022),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.39, 0.018, 0.08),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "shield-check",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Pasang sarung",
				"verb_install": "Simpan sarung",
				"special": "fit_blade_guard"
			},
			{
				"name": "Unit pisau tajam",
				"material": "Baja 4-bilah",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0.052, 0.026),
				"grip_offset": Vector3(0.036, 0, 0),
				"slot": Vector3(0.35, 0.024, -0.02),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "blender",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Angkat aman",
				"verb_install": "Pasang aman",
				"special": "sharp_blade"
			},
			{
				"name": "Sekrup kopling",
				"material": "Poros baja",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.016),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.42, 0.016, 0.01),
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
