extends "res://game/item_base.gd"

# Item 16: Laptop (Slim aluminum laptop on service mat, opened for bottom-chassis maintenance)
# Metric scale: 31 cm wide x 8.5 cm tall (including tilted screen lid) x 21 cm deep, seated flush on mat (y = 0.004).
# Unique challenge: Kabel fleksibel rapuh & pengunci ZIF kecil dibuka pelan pakai alat plastik (Tangan)!
var latch_bar: Node3D

func _ready() -> void:
	position.y = 0.004
	# Rubber anti-slip feet & brushed aluminum base chassis resting flush on mat (y = 0.0 .. 0.024).
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			disc(self, Vector3(sx * 0.132, 0.0025, sz * 0.082), 0.009, 0.005, INK, Vector3.ZERO)
	box(self, Vector3(0, 0.014, 0), Vector3(0.300, 0.018, 0.196), CHROME)
	# Slightly angled display lid tucked behind hinge at -Z for unmistakable laptop silhouette!
	var lid := group(self, "LayarBelakang", Vector3(0, 0.022, -0.098))
	lid.rotation_degrees.x = -24.0
	box(lid, Vector3(0, 0.036, -0.006), Vector3(0.300, 0.072, 0.008), DARK_METAL)
	box(lid, Vector3(0, 0.036, -0.001), Vector3(0.284, 0.058, 0.003), "1e3142")
	# Internal laptop motherboard, Li-ion battery pack, dual fans & delicate copper ribbon cable!
	box(self, Vector3(0, 0.024, -0.004), Vector3(0.278, 0.004, 0.174), PCB)
	# Large black rectangular battery cells at front
	box(self, Vector3(-0.020, 0.029, 0.044), Vector3(0.190, 0.008, 0.058), INK)
	box(self, Vector3(-0.020, 0.0335, 0.044), Vector3(0.160, 0.002, 0.018), TEAL)
	# Twin cooling blowers at rear
	for fx in [-0.078, 0.078]:
		disc(self, Vector3(fx, 0.030, -0.044), 0.030, 0.008, DARK_METAL, Vector3.ZERO)
		rim(self, Vector3(fx, 0.034, -0.044), 0.024, 0.003, STEEL, Vector3.ZERO)
	# Copper heatpipe linking fans
	box(self, Vector3(0, 0.032, -0.044), Vector3(0.145, 0.005, 0.012), COPPER)
	# Fragile orange-copper ribbon flex cable running from motherboard to trackpad!
	box(self, Vector3(0.096, 0.028, 0.034), Vector3(0.022, 0.002, 0.068), COPPER)
	# Hidden rare NVMe Pro Gold M.2 SSD gleaming beside cooling pipe!
	var rare := make_rare_accent(self, Vector3(-0.008, 0.032, -0.010), 0.012, "SSDNVMePro")
	box(rare, Vector3(0, 0.002, 0), Vector3(0.046, 0.003, 0.014), DARK_METAL)

	# --- 4 Interactive Components ---
	# Piece 0: Sekrup dasar (PH0 precision bottom chassis screw)
	var base_screw := make_screw(self, Vector3(-0.118, 0.042, 0.072), 0.0052, Vector3(-90, 0, 0))
	pieces.append(base_screw)
	# Piece 1: Panel bawah (Tangan / Tang large aluminum service cover)
	var bottom_panel := group(self, "PanelBawah", Vector3(0, 0.039, 0))
	box(bottom_panel, Vector3.ZERO, Vector3(0.296, 0.006, 0.192), STEEL)
	for v in range(6):
		box(bottom_panel, Vector3(-0.088 + v * 0.035, 0.0035, -0.056), Vector3(0.022, 0.002, 0.018), INK)
	pieces.append(bottom_panel)
	# Piece 2: Kunci kabel fleksibel (Tangan ONLY — fragile ZIF plastic flip latch!)
	latch_bar = group(self, "KunciFlexZIF", Vector3(0.096, 0.032, 0.016))
	box(latch_bar, Vector3.ZERO, Vector3(0.028, 0.006, 0.012), IVORY)
	box(latch_bar, Vector3(0, 0.004, -0.003), Vector3(0.024, 0.004, 0.005), RED)
	pieces.append(latch_bar)
	# Piece 3: Modul SSD & kipas (PH0 precision retaining screw & heatsink shield)
	var ssd_mod := group(self, "ModulSSD", Vector3(0.028, 0.034, -0.010))
	box(ssd_mod, Vector3.ZERO, Vector3(0.056, 0.006, 0.020), DARK_METAL)
	box(ssd_mod, Vector3(0, 0.004, 0), Vector3(0.044, 0.002, 0.010), TEAL)
	disc(ssd_mod, Vector3(0.024, 0.004, 0), 0.0035, 0.003, STEEL, Vector3.ZERO)
	pieces.append(ssd_mod)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	if step >= 3:
		flags["flex_unlocked"] = true

func get_spec() -> Dictionary:
	return {
		"id": "laptop",
		"index": 15,
		"name": "Laptop",
		"icon": "laptop",
		"tier": 2,
		"base_pay": 265,
		"base_xp": 260,
		"target_time": 48.0,
		"camera_center": Vector3(0.0, 0.045, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Sekrup dasar",
				"material": "Baja mikro M2",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Panel bawah",
				"material": "Aluminium tipis",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0.042, 0.012),
				"grip_offset": Vector3(0.105, 0, 0),
				"slot": Vector3(0.36, 0.012, 0.12),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "laptop",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Tutup",
				"special": ""
			},
			{
				"name": "Kunci kabel fleksibel",
				"material": "ZIF rapuh · Alat plastik",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.022, 0.008),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "laptop",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Buka pelan",
				"verb_install": "Kunci rapat",
				"special": "flex_latch"
			},
			{
				"name": "Modul SSD & kipas",
				"material": "PCB NVMe",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.024, 0.008),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.39, 0.016, 0.01),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			}
		]
	}
