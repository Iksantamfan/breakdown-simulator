extends "res://game/item_base.gd"

# Item 3: Senter (Heavy-duty aluminum workshop flashlight with corroded battery challenge)
# Metric scale: 22.5 cm long x 7.4 cm reflector head diameter, seated on dark rubber cradle on mat (y = 0.004).
var battery_rust_nodes: Array[Node3D] = []
var rust_crust_visual: Node3D
var clean_contact_visual: Node3D

func _ready() -> void:
	position.y = 0.004
	# Low rubber cradle blocks keeping cylindrical flashlight steady on cutting mat.
	for cx in [-0.068, 0.052]:
		box(self, Vector3(cx, 0.007, 0), Vector3(0.018, 0.014, 0.064), INK)
		for sz in [-1, 1]:
			box(self, Vector3(cx, 0.018, sz * 0.025), Vector3(0.018, 0.014, 0.012), INK)
	var body_y := 0.044
	# Main anodized dark-teal/slate cylindrical tube (left to center-right) with openable front battery bay.
	disc(self, Vector3(-0.088, body_y, 0), 0.026, 0.026, DARK_METAL, Vector3(0, 0, 90))
	rim(self, Vector3(-0.098, body_y, 0), 0.025, 0.003, STEEL, Vector3(0, 0, 90))
	# Rear half & top/bottom shell surrounding the front-accessible battery compartment.
	box(self, Vector3(-0.028, body_y, -0.016), Vector3(0.106, 0.048, 0.018), TEAL)
	box(self, Vector3(-0.028, body_y + 0.022, 0.0), Vector3(0.106, 0.008, 0.046), TEAL)
	box(self, Vector3(-0.028, body_y - 0.022, 0.0), Vector3(0.106, 0.008, 0.046), TEAL)
	# Power switch button on top.
	box(self, Vector3(0.018, body_y + 0.029, 0), Vector3(0.024, 0.009, 0.016), INK)
	box(self, Vector3(0.018, body_y + 0.034, 0), Vector3(0.015, 0.005, 0.011), RED)
	# Interior battery bay backing & gleaming brass contact plate (under the rust layer).
	box(self, Vector3(-0.028, body_y, -0.005), Vector3(0.096, 0.036, 0.006), INK)
	clean_contact_visual = group(self, "KontakBersih", Vector3(-0.070, body_y, 0.004))
	box(clean_contact_visual, Vector3.ZERO, Vector3(0.008, 0.026, 0.020), BRASS)
	rim(clean_contact_visual, Vector3(0.006, 0, 0), 0.009, 0.0018, GOLD, Vector3(0, 0, 90))
	# Right-side contact pin.
	box(self, Vector3(0.016, body_y, 0.004), Vector3(0.006, 0.024, 0.018), BRASS)
	# Flared aluminum reflector head on right (x = 0.030..0.112).
	var neck := CylinderMesh.new()
	neck.top_radius = 0.036
	neck.bottom_radius = 0.027
	neck.height = 0.044
	neck.radial_segments = 48
	part(self, neck, Vector3(0.048, body_y, 0), DARK_METAL, Vector3(0, 0, -90))
	disc(self, Vector3(0.088, body_y, 0), 0.038, 0.038, TEAL, Vector3(0, 0, 90))
	rim(self, Vector3(0.106, body_y, 0), 0.037, 0.0045, STEEL, Vector3(0, 0, 90))
	# Bright silver parabolic reflector dish & lens face on right end.
	disc(self, Vector3(0.103, body_y, 0), 0.033, 0.005, CHROME, Vector3(0, 0, 90))
	rim(self, Vector3(0.105, body_y, 0), 0.024, 0.0025, IVORY, Vector3(0, 0, 90))
	# Hidden rare High-CRI Golden LED emitter visible inside reflector recess & front inspection port.
	var led := make_rare_accent(self, Vector3(0.082, body_y, 0.028), 0.0095, "LEDEmasHighCRI")
	disc(led, Vector3(0, 0, 0.0025), 0.0048, 0.003, IVORY)
	# --- 4 Interactive Components ---
	# Piece 0: Tutup baterai (Tangan / Tang ribbed aluminum side cover)
	var cover := group(self, "TutupBaterai", Vector3(-0.028, body_y, 0.024))
	box(cover, Vector3.ZERO, Vector3(0.100, 0.042, 0.006), DARK_METAL)
	for i in range(6):
		box(cover, Vector3(-0.036 + i * 0.014, 0, 0.0035), Vector3(0.005, 0.032, 0.0025), STEEL)
	box(cover, Vector3(0.042, 0, 0.0035), Vector3(0.008, 0.016, 0.003), BRASS)
	pieces.append(cover)
	# Piece 1: Baterai berkarat (Tang / Tangan corroded D-cell battery)
	var battery := group(self, "BateraiBerkarat", Vector3(-0.026, body_y, 0.008))
	disc(battery, Vector3.ZERO, 0.0155, 0.072, RED, Vector3(0, 0, 90))
	disc(battery, Vector3(0.024, 0, 0), 0.0158, 0.022, INK, Vector3(0, 0, 90))
	disc(battery, Vector3(0.038, 0, 0), 0.006, 0.006, BRASS, Vector3(0, 0, 90))
	disc(battery, Vector3(-0.036, 0, 0), 0.014, 0.003, STEEL, Vector3(0, 0, 90))
	# Visible orange-brown rust crust patches on the corroded end of battery.
	var rust_group := group(battery, "KaratBaterai", Vector3.ZERO)
	box(rust_group, Vector3(-0.030, 0.004, 0.013), Vector3(0.018, 0.012, 0.006), RUST)
	box(rust_group, Vector3(-0.022, -0.006, 0.014), Vector3(0.014, 0.010, 0.005), RUST)
	box(rust_group, Vector3(-0.034, -0.003, 0.010), Vector3(0.010, 0.016, 0.008), COPPER)
	battery_rust_nodes.append(rust_group)
	pieces.append(battery)
	# Piece 2: Kerak karat kontak (PH0 gentle precision scrape — fragile!)
	var crust := group(self, "KerakKarat", Vector3(-0.064, body_y, 0.014))
	rust_crust_visual = group(crust, "LapisanKarat", Vector3.ZERO)
	box(rust_crust_visual, Vector3(0, 0.003, 0), Vector3(0.011, 0.022, 0.007), RUST)
	box(rust_crust_visual, Vector3(0.004, -0.004, 0.002), Vector3(0.008, 0.014, 0.006), COPPER)
	# Clean brass contact retainer clip shown when reassembling (step >= 4).
	var retainer := group(crust, "KlipKontak", Vector3.ZERO)
	box(retainer, Vector3.ZERO, Vector3(0.009, 0.020, 0.004), BRASS)
	disc(retainer, Vector3(0, 0, 0.003), 0.0038, 0.003, GOLD)
	retainer.visible = false
	pieces.append(crust)
	# Piece 3: Sekrup reflektor (PH1 rotary screw on front flank of reflector head)
	var bezel_screw := make_screw(self, Vector3(0.082, body_y + 0.014, 0.037), 0.0065)
	pieces.append(bezel_screw)
	add_finish(22.0)

func apply_step_visuals(step: int, _flags: Dictionary) -> void:
	var cleaned := step >= 3
	for n in battery_rust_nodes:
		n.visible = not cleaned
	if pieces.size() >= 3:
		var crust := pieces[2]
		var r_vis := crust.get_node_or_null("LapisanKarat")
		var k_vis := crust.get_node_or_null("KlipKontak")
		if r_vis:
			r_vis.visible = step < 4
		if k_vis:
			k_vis.visible = step >= 4

func get_spec() -> Dictionary:
	return {
		"id": "flashlight",
		"index": 2,
		"name": "Senter",
		"icon": "flashlight",
		"base_pay": 85,
		"base_xp": 120,
		"camera_center": Vector3(0.0, 0.052, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Tutup baterai",
				"material": "Aluminium",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.048, 0, 0),
				"slot": Vector3(0.32, 0.010, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "flashlight",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Tutup",
				"special": ""
			},
			{
				"name": "Baterai karat",
				"reassemble_name": "Baterai bersih",
				"material": "Sel D",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.030),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.39, 0.022, 0.08),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "flashlight",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Keluarkan",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Kerak kontak",
				"reassemble_name": "Klip kontak",
				"material": "Kontak rapuh",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.016),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.36, 0.016, 0.01),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Bersihkan",
				"verb_install": "Kencangkan",
				"special": "clean_rust"
			},
			{
				"name": "Sekrup reflektor",
				"material": "Baja",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.014),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.42, 0.016, 0.01),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			}
		]
	}

func test_response(passed: bool, fault: String) -> void:
	var light := OmniLight3D.new()
	light.position = Vector3(0.13, 0.044, 0)
	light.omni_range = 0.34
	light.light_color = Color("fff1c2")
	add_child(light)
	var pulse := create_tween()
	for i in range(8):
		var power := 2.5 if passed else (0.0 if fault == "senter_mati" else 0.28)
		if not passed and fault == "senter_kedip" and i % 2 == 0:
			power = 2.2
		pulse.tween_property(light, "light_energy", power, 0.16)
	pulse.tween_property(light, "light_energy", 0.0, 0.22)
	pulse.tween_callback(light.queue_free)
