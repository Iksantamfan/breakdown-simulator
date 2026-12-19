extends "res://game/item_base.gd"

# Item 14: Kamera (Classic mirrorless/DSLR camera with bayonet lens & delicate CMOS sensor)
# Metric scale: 18 cm wide x 14.5 cm tall x 13 cm deep, seated flush on mat (y = 0.004).
# Unique challenge: Lensa dan sensor tidak boleh disentuh jari langsung — pakai blower & sarung tangan!
var dust_group: Node3D

func _ready() -> void:
	position.y = 0.004
	# Matte magnesium camera body resting flush on mat (y = 0.0 .. 0.112).
	box(self, Vector3(0, 0.054, -0.012), Vector3(0.162, 0.108, 0.068), INK)
	# Brushed silver classic top plate & textured leatherette grip on right (-X in camera front view).
	box(self, Vector3(0, 0.112, -0.012), Vector3(0.162, 0.018, 0.066), CHROME)
	box(self, Vector3(-0.066, 0.054, 0.002), Vector3(0.036, 0.102, 0.068), DARK_METAL)
	# Pentaprism viewfinder hump & hot-shoe mount on top center.
	box(self, Vector3(0.004, 0.132, -0.010), Vector3(0.056, 0.026, 0.058), CHROME)
	box(self, Vector3(0.004, 0.146, -0.012), Vector3(0.026, 0.005, 0.026), STEEL)
	# Shutter speed dial, mode dial, and red shutter release button.
	disc(self, Vector3(-0.048, 0.125, -0.008), 0.013, 0.010, DARK_METAL, Vector3.ZERO)
	disc(self, Vector3(-0.064, 0.123, 0.014), 0.007, 0.006, RED, Vector3.ZERO)
	disc(self, Vector3(0.056, 0.125, -0.008), 0.014, 0.010, DARK_METAL, Vector3.ZERO)
	# Recessed chrome bayonet mount ring & delicate iridescent blue-green CMOS sensor inside!
	rim(self, Vector3(0.004, 0.058, 0.024), 0.036, 0.004, CHROME)
	box(self, Vector3(0.004, 0.058, 0.021), Vector3(0.044, 0.030, 0.004), "1c5a6e")
	if surfaces.has("1c5a6e"):
		surfaces["1c5a6e"].metallic = 0.85
		surfaces["1c5a6e"].roughness = 0.08
	# Hidden rare Optical Prism Crystal gleaming beside sensor frame!
	var rare := make_rare_accent(self, Vector3(0.004, 0.082, 0.024), 0.009, "LensaPrismaOptik")
	box(rare, Vector3(0, 0, 0.002), Vector3(0.014, 0.006, 0.004), CHROME)

	# --- 4 Interactive Components ---
	# Piece 0: Cincin pengunci bayonet (Tangan, rotary bayonet release ring)
	var mount_ring := group(self, "CincinBayonet", Vector3(0.004, 0.058, 0.036))
	rim(mount_ring, Vector3.ZERO, 0.038, 0.0045, CHROME)
	box(mount_ring, Vector3(-0.041, 0, 0), Vector3(0.008, 0.012, 0.008), RED)
	pieces.append(mount_ring)
	# Piece 1: Unit lensa (Tangan / Tang large optical barrel — fragile, handle by grip only!)
	var lens := group(self, "UnitLensa", Vector3(0.004, 0.058, 0.058))
	disc(lens, Vector3.ZERO, 0.036, 0.052, DARK_METAL)
	rim(lens, Vector3(0, 0, 0.010), 0.037, 0.003, INK)
	rim(lens, Vector3(0, 0, -0.010), 0.037, 0.0025, GOLD)
	disc(lens, Vector3(0, 0, 0.025), 0.028, 0.004, "24527a")
	rim(lens, Vector3(0, 0, 0.027), 0.032, 0.003, INK)
	pieces.append(lens)
	# Piece 2: Debu sensor / Blower udara (Tangan, non-rotary — semprot blower tanpa sentuh sensor!)
	dust_group = group(self, "DebuSensor", Vector3(0.004, 0.058, 0.027))
	for dp in [Vector3(-0.010, 0.006, 0), Vector3(0.008, -0.005, 0), Vector3(-0.003, -0.008, 0), Vector3(0.012, 0.005, 0)]:
		disc(dust_group, dp, 0.0032, 0.002, IVORY)
	pieces.append(dust_group)
	# Piece 3: Sekrup dudukan sensor (PH0 precision mount screw beside bayonet)
	var mount_screw := make_screw(self, Vector3(0.046, 0.088, 0.024), 0.0048)
	pieces.append(mount_screw)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var blown := step >= 3
	if blown:
		flags["sensor_blown"] = true
	if dust_group:
		dust_group.visible = step < 3

func get_spec() -> Dictionary:
	return {
		"id": "camera",
		"index": 13,
		"name": "Kamera",
		"icon": "camera",
		"tier": 2,
		"base_pay": 235,
		"base_xp": 240,
		"target_time": 48.0,
		"camera_center": Vector3(0.0, 0.070, 0.01),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Cincin bayonet",
				"material": "Baja pengunci",
				"tool": 2,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0.036, 0, 0),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "camera",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Putar lepas",
				"verb_install": "Kunci",
				"special": ""
			},
			{
				"name": "Unit lensa",
				"material": "Optik kaca · Jangan sentuh",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.048),
				"grip_offset": Vector3(0.038, 0, 0),
				"slot": Vector3(0.35, 0.038, 0.11),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "camera",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat tepi",
				"verb_install": "Pasang rapat",
				"special": "no_touch_lens"
			},
			{
				"name": "Debu sensor",
				"reassemble_name": "Uji bersih sensor",
				"material": "Blower udara · Bebas sentuh",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.026),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "camera",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Semprot blower",
				"verb_install": "Cek optik",
				"special": "blower_clean"
			},
			{
				"name": "Sekrup dudukan",
				"material": "Baja mikro optik",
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
				"verb_install": "Kalibrasi",
				"special": ""
			}
		]
	}
