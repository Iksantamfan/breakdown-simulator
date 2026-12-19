extends "res://game/item_base.gd"

# Item 15: Konsol game (Desktop game console with thermal paste renewal & mapped screw lengths)
# Metric scale: 28 cm wide x 10.5 cm tall x 20 cm deep, seated flush on mat (y = 0.004).
# Unique challenge: Pasta termal lama dibersihkan & diganti baru, baut beda panjang dipetakan!
var paste_mat: StandardMaterial3D
var screw_map_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Rubber feet & lower matte console chassis resting flush on mat (y = 0.0 .. 0.052).
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			disc(self, Vector3(sx * 0.112, 0.003, sz * 0.072), 0.010, 0.006, INK, Vector3.ZERO)
	box(self, Vector3(0, 0.028, 0), Vector3(0.264, 0.044, 0.178), DARK_METAL)
	# Front disc slot, USB ports & glowing teal console power strip.
	box(self, Vector3(-0.048, 0.028, 0.090), Vector3(0.105, 0.005, 0.004), INK)
	var power_bar := box(self, Vector3(0.068, 0.028, 0.090), Vector3(0.072, 0.005, 0.004), TEAL)
	if surfaces.has(TEAL):
		pass
	var led_m := StandardMaterial3D.new()
	led_m.albedo_color = Color("35d2cc")
	led_m.emission_enabled = true
	led_m.emission = Color("35d2cc")
	led_m.emission_energy_multiplier = 0.9
	power_bar.material_override = led_m
	# Internal console motherboard PCB, cooling blower fan & APU silicon die (exposed when lid lifted!).
	box(self, Vector3(0, 0.052, 0), Vector3(0.244, 0.006, 0.160), PCB)
	# Radial cooling fan on left side of motherboard
	disc(self, Vector3(-0.068, 0.058, -0.012), 0.042, 0.012, INK, Vector3.ZERO)
	for i in range(6):
		var b := group(self, "KipasKonsol", Vector3(-0.068, 0.060, -0.012))
		b.rotation.y = TAU * i / 6.0
		box(b, Vector3(0.020, 0, 0), Vector3(0.032, 0.005, 0.008), DARK_METAL)
	# APU silicon substrate on center-right
	box(self, Vector3(0.032, 0.057, 0.006), Vector3(0.044, 0.004, 0.044), DARK_METAL)
	box(self, Vector3(0.032, 0.060, 0.006), Vector3(0.024, 0.003, 0.024), CHROME)
	# Small screw-length magnetic map strip next to console front-right (glows green once mapped!)
	var map_card := box(self, Vector3(0.118, 0.008, 0.108), Vector3(0.054, 0.004, 0.026), IVORY)
	screw_map_mat = StandardMaterial3D.new()
	screw_map_mat.albedo_color = Color(IVORY)
	map_card.material_override = screw_map_mat
	# Hidden rare Gold GPU Die Module gleaming beside APU!
	var rare := make_rare_accent(self, Vector3(0.088, 0.060, -0.024), 0.013, "ChipGPUEmas")
	box(rare, Vector3(0, 0.003, 0), Vector3(0.018, 0.003, 0.018), DARK_METAL)

	# --- 4 Interactive Components ---
	# Piece 0: Baut panjang M3 (PH1 rotary chassis screw — mapped by length!)
	var long_screw := make_screw(self, Vector3(0.104, 0.080, 0.066), 0.0062, Vector3(-90, 0, 0))
	pieces.append(long_screw)
	# Piece 1: Tutup casing (Tangan / Tang large dual-tone ivory & teal console shell)
	var shell := group(self, "TutupCasing", Vector3(0, 0.074, 0))
	box(shell, Vector3.ZERO, Vector3(0.268, 0.024, 0.182), IVORY)
	box(shell, Vector3(-0.072, 0.013, 0), Vector3(0.092, 0.004, 0.172), DARK_METAL)
	box(shell, Vector3(0.062, 0.013, 0.068), Vector3(0.095, 0.004, 0.010), TEAL)
	pieces.append(shell)
	# Piece 2: Heatsink tembaga (PH0 screw-mounted copper heatpipe heatsink over APU)
	var heatsink := group(self, "HeatsinkTembaga", Vector3(0.032, 0.070, 0.006))
	box(heatsink, Vector3.ZERO, Vector3(0.066, 0.012, 0.064), COPPER)
	for i in range(4):
		box(heatsink, Vector3(-0.022 + i * 0.014, 0.008, 0), Vector3(0.004, 0.006, 0.060), CHROME)
	pieces.append(heatsink)
	# Piece 3: Pasta termal (Tangan, non-rotary — bersihkan pasta kering & oles baru!)
	var paste := group(self, "PastaTermal", Vector3(0.032, 0.063, 0.006))
	var pmesh := disc(paste, Vector3.ZERO, 0.012, 0.003, "80878a", Vector3.ZERO)
	paste_mat = StandardMaterial3D.new()
	paste_mat.albedo_color = Color("7b8285")
	paste_mat.roughness = 0.85
	pmesh.material_override = paste_mat
	pieces.append(paste)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	if step >= 1:
		flags["screws_mapped"] = true
	if step >= 4:
		flags["paste_renewed"] = true
	if screw_map_mat:
		screw_map_mat.albedo_color = Color("a7e3c4") if step >= 1 else Color(IVORY)
	if paste_mat:
		# Turns from dry chalky grey to smooth fresh silver-cyan thermal compound upon reassembly!
		if step >= 4:
			paste_mat.albedo_color = Color("b6d8e8")
			paste_mat.roughness = 0.25
			paste_mat.metallic = 0.35
		else:
			paste_mat.albedo_color = Color("7b8285")
			paste_mat.roughness = 0.85
			paste_mat.metallic = 0.05

func get_spec() -> Dictionary:
	return {
		"id": "console",
		"index": 14,
		"name": "Konsol game",
		"icon": "console",
		"tier": 2,
		"base_pay": 250,
		"base_xp": 250,
		"target_time": 48.0,
		"camera_center": Vector3(0.0, 0.062, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Baut panjang M3",
				"material": "Peta panjang baut",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Petakan & lepas",
				"verb_install": "Pasang sesuai peta",
				"special": "map_screws"
			},
			{
				"name": "Tutup casing",
				"material": "ABS dual-tone",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0.044, 0.015),
				"grip_offset": Vector3(0.095, 0, 0),
				"slot": Vector3(0.35, 0.016, 0.12),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "console",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Tutup",
				"special": ""
			},
			{
				"name": "Heatsink tembaga",
				"material": "Tembaga & krom",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.028, 0.010),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "console",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang rata",
				"special": ""
			},
			{
				"name": "Pasta termal",
				"reassemble_name": "Pasta termal baru",
				"material": "Kompon termal APU",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.022, 0.008),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.39, 0.016, 0.01),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "console",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Bersihkan lama",
				"verb_install": "Oleskan baru",
				"special": "thermal_paste"
			}
		]
	}
