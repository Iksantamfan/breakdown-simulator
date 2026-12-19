extends "res://game/item_base.gd"

# Item 18: Speaker bluetooth (Portable cylindrical/stadium Bluetooth speaker with strong neodymium magnet!)
# Metric scale: 24 cm wide x 12.5 cm tall x 10.5 cm deep, seated flush on mat (y = 0.004).
# Unique challenge: Magnet neodymium kuat menarik sekrup lepas — bersihkan & amankan area kerja!
var magnet_ring_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Wide rubber damping foot resting flush on mat (y = 0.0 .. 0.012).
	box(self, Vector3(0, 0.006, 0), Vector3(0.190, 0.012, 0.082), INK)
	# Stadium-profile acoustic speaker body (central cylinder + end passive bass radiators).
	disc(self, Vector3(0, 0.062, 0), 0.052, 0.196, TEAL, Vector3(0, 0, 90))
	for sx in [-1, 1]:
		disc(self, Vector3(sx * 0.104, 0.062, 0), 0.048, 0.016, DARK_METAL, Vector3(0, 0, 90))
		rim(self, Vector3(sx * 0.112, 0.062, 0), 0.040, 0.005, RED, Vector3(0, 0, 90))
	# Top tactile silicone control bar (Power, Vol-, Play, Vol+, Bluetooth LED).
	box(self, Vector3(0, 0.114, 0), Vector3(0.124, 0.008, 0.026), INK)
	for i in range(4):
		disc(self, Vector3(-0.042 + i * 0.028, 0.119, 0), 0.006, 0.004, IVORY if i != 2 else RED, Vector3.ZERO)
	# Internal dual-driver acoustic baffle cavity (exposed when acoustic grille is lifted!).
	box(self, Vector3(0, 0.062, 0.036), Vector3(0.172, 0.074, 0.022), DARK_METAL)
	# Left passive woofer cone
	disc(self, Vector3(-0.046, 0.062, 0.048), 0.029, 0.008, INK)
	rim(self, Vector3(-0.046, 0.062, 0.051), 0.028, 0.004, STEEL)
	dome(self, Vector3(-0.046, 0.062, 0.051), 0.011, 0.008, DARK_METAL)
	# Magnetic field indicator ring around right high-power Neodymium driver bay!
	var mring := MeshInstance3D.new()
	var tmesh := TorusMesh.new()
	tmesh.inner_radius = 0.027
	tmesh.outer_radius = 0.033
	mring.mesh = tmesh
	mring.position = Vector3(0.046, 0.062, 0.050)
	mring.rotation_degrees = FRONT
	magnet_ring_mat = StandardMaterial3D.new()
	magnet_ring_mat.albedo_color = Color("e85038")
	magnet_ring_mat.emission_enabled = true
	magnet_ring_mat.emission = Color("e85038")
	magnet_ring_mat.emission_energy_multiplier = 0.65
	mring.material_override = magnet_ring_mat
	add_child(mring)
	# Hidden rare Gold Neodymium Core gleaming inside the driver housing!
	var rare := make_rare_accent(self, Vector3(0.046, 0.062, 0.047), 0.013, "DriverNeodymiumEmas")
	rim(rare, Vector3(0, 0, 0.002), 0.011, 0.0025, CHROME)

	# --- 4 Interactive Components ---
	# Piece 0: Baut kisi depan (PH1 rotary screw — secured away from magnetic zone first!)
	var grille_screw := make_screw(self, Vector3(-0.082, 0.062, 0.058), 0.0056)
	pieces.append(grille_screw)
	# Piece 1: Kisi akustik (Tangan / Tang large perforated front speaker grille)
	var grille := group(self, "KisiAkustik", Vector3(0, 0.062, 0.055))
	box(grille, Vector3.ZERO, Vector3(0.178, 0.080, 0.006), DARK_METAL)
	for i in range(9):
		box(grille, Vector3(-0.072 + i * 0.018, 0, 0.004), Vector3(0.004, 0.068, 0.002), STEEL)
	box(grille, Vector3(0, 0, 0.005), Vector3(0.028, 0.014, 0.002), BRASS)
	pieces.append(grille)
	# Piece 2: Baut driver magnet (PH0 precision magnet-frame screw — hold steady against magnetic pull!)
	var mag_screw := make_screw(self, Vector3(0.072, 0.082, 0.053), 0.0050)
	pieces.append(mag_screw)
	# Piece 3: Unit driver magnet (Tangan / Tang strong neodymium magnet coil assembly)
	var driver := group(self, "UnitDriverMagnet", Vector3(0.046, 0.062, 0.051))
	disc(driver, Vector3.ZERO, 0.028, 0.010, INK)
	rim(driver, Vector3(0, 0, 0.004), 0.026, 0.004, CHROME)
	disc(driver, Vector3(0, 0, 0.006), 0.012, 0.005, COPPER)
	pieces.append(driver)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	if step >= 1:
		flags["magnet_zone_clear"] = true
	if magnet_ring_mat:
		var col := Color(SAFE_GREEN) if step >= 1 else Color("e85038")
		magnet_ring_mat.albedo_color = col
		magnet_ring_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "speaker",
		"index": 17,
		"name": "Speaker bluetooth",
		"icon": "speaker",
		"tier": 2,
		"base_pay": 295,
		"base_xp": 280,
		"target_time": 48.0,
		"camera_center": Vector3(0.0, 0.064, 0.008),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Baut kisi depan",
				"material": "Amankan jauh dari magnet",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.015),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Amankan & lepas",
				"verb_install": "Pasang",
				"special": "clear_magnetic_area"
			},
			{
				"name": "Kisi akustik",
				"material": "Jaring baja",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.042),
				"grip_offset": Vector3(0.072, 0, 0),
				"slot": Vector3(0.35, 0.014, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "speaker",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Baut driver magnet",
				"material": "Area medan magnet kuat",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.015),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Lepas mantap",
				"verb_install": "Kencangkan",
				"special": ""
			},
			{
				"name": "Unit driver magnet",
				"material": "Neodymium kuat",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.026, 0, 0),
				"slot": Vector3(-0.39, 0.016, 0.01),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "speaker",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Angkat lurus",
				"verb_install": "Pasang pusat",
				"special": "strong_magnet"
			}
		]
	}
