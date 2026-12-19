extends "res://game/item_base.gd"

# Item 9: Gembok (Heavy brass cutaway padlock with numbered pin-and-spring sorting tray)
# Metric scale: 10.6 cm wide body x 16.8 cm tall (with shackle) x 4.4 cm deep, seated in lock vise on mat (y = 0.004).
# Unique challenge: Pin & pegas kecil disusun berurutan di nampan bernomor 1·2·3·4!
var slot_indicators: Array[MeshInstance3D] = []

func _ready() -> void:
	position.y = 0.004
	# Compact dark-steel lock vise cradle holding padlock upright on cutting mat.
	box(self, Vector3(0, 0.007, 0), Vector3(0.118, 0.014, 0.072), INK)
	for sz in [-1, 1]:
		box(self, Vector3(0, 0.022, sz * 0.025), Vector3(0.106, 0.016, 0.012), DARK_METAL)
	# Dedicated Numbered Pin Sorting Tray (Slots 1, 2, 3, 4) resting neatly to the left on cutting mat!
	var pin_tray := group(self, "NampanPinBernomor", Vector3(-0.165, 0.007, 0.055))
	box(pin_tray, Vector3.ZERO, Vector3(0.128, 0.012, 0.068), DARK_METAL)
	for i in range(4):
		var sx := -0.045 + i * 0.030
		box(pin_tray, Vector3(sx, 0.005, 0.004), Vector3(0.022, 0.005, 0.044), INK)
		var lbl := Label3D.new()
		pin_tray.add_child(lbl)
		lbl.text = str(i + 1)
		lbl.font = preload("res://assets/Barlow-Bold.ttf")
		lbl.font_size = 36
		lbl.pixel_size = 0.0005
		lbl.outline_size = 0
		lbl.modulate = Color(BRASS)
		lbl.rotation_degrees.x = -90
		lbl.position = Vector3(sx, 0.0085, -0.024)
		var marker := disc(pin_tray, Vector3(sx, 0.007, 0.024), 0.0038, 0.002, SAFE_GREEN, Vector3.ZERO)
		marker.visible = false
		slot_indicators.append(marker)
	# Heavy machined solid-brass padlock body (y = 0.014 .. 0.110).
	box(self, Vector3(0, 0.062, -0.004), Vector3(0.100, 0.094, 0.036), BRASS)
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.051, 0.062, -0.004), Vector3(0.006, 0.088, 0.032), COPPER)
	# Hardened chrome inverted-U shackle arching cleanly above body (top y ~ 0.166 m).
	for sx in [-1, 1]:
		disc(self, Vector3(sx * 0.028, 0.126, -0.004), 0.0082, 0.040, CHROME, Vector3.ZERO)
	# Segmented semicircular arch (upper half only, no dangling bottom ring).
	for k in range(11):
		var a := PI * float(k) / 10.0
		var ax := cos(a) * 0.028
		var ay := 0.142 + sin(a) * 0.024
		var seg := SphereMesh.new()
		seg.radius = 0.0083
		seg.height = 0.0166
		seg.radial_segments = 18
		seg.rings = 10
		part(self, seg, Vector3(ax, ay, -0.004), CHROME)
	# Internal pin-tumbler cutaway cavity (visible when front brass cover plate is removed!).
	box(self, Vector3(0, 0.064, 0.010), Vector3(0.082, 0.072, 0.014), INK)
	# Keyway plug cylinder on right & locking ball bearings at top.
	disc(self, Vector3(0.024, 0.064, 0.013), 0.016, 0.010, DARK_METAL)
	box(self, Vector3(0.024, 0.064, 0.0185), Vector3(0.004, 0.018, 0.003), INK)
	# 4 vertical pin chamber channels inside cavity.
	for i in range(4):
		var cy := 0.038 + i * 0.016
		box(self, Vector3(-0.012, cy, 0.014), Vector3(0.044, 0.009, 0.008), DARK_METAL)
	# Hidden rare Master Brass Key-Cylinder Core gleaming inside the right plug!
	var rare := make_rare_accent(self, Vector3(0.024, 0.064, 0.016), 0.012, "SilinderKuninganMaster")
	rim(rare, Vector3(0, 0, 0.003), 0.010, 0.0022, GOLD)

	# --- 4 Interactive Components ---
	# Piece 0: Sekrup pelat silinder (PH0 precision faceplate screw)
	var plate_screw := make_screw(self, Vector3(0.038, 0.094, 0.024), 0.0052)
	pieces.append(plate_screw)
	# Piece 1: Pelat penutup pin (Tangan / Tang front brass cutaway inspection plate)
	var cover := group(self, "PelatPenutupPin", Vector3(0, 0.064, 0.020))
	box(cover, Vector3.ZERO, Vector3(0.086, 0.076, 0.005), BRASS)
	box(cover, Vector3(0, 0, 0.003), Vector3(0.068, 0.058, 0.002), COPPER)
	disc(cover, Vector3(0.024, 0, 0.003), 0.013, 0.003, DARK_METAL)
	box(cover, Vector3(0.024, 0, 0.005), Vector3(0.0035, 0.014, 0.002), INK)
	pieces.append(cover)
	# Piece 2: Pin & pegas #1-#2 (PH0 fragile precision pin pair -> lands in numbered tray slots 1-2!)
	var pins_12 := group(self, "PinPegas12", Vector3(-0.012, 0.046, 0.017))
	for i in range(2):
		var py := -0.008 + i * 0.016
		disc(pins_12, Vector3(0.008, py, 0), 0.0034, 0.016, GOLD, Vector3(0, 0, 90))
		disc(pins_12, Vector3(-0.006, py, 0), 0.0034, 0.010, STEEL, Vector3(0, 0, 90))
		for c in range(3):
			rim(pins_12, Vector3(-0.014 - c * 0.0035, py, 0), 0.0030, 0.0009, COPPER, Vector3(0, 90, 0))
	pieces.append(pins_12)
	# Piece 3: Pin & pegas #3-#4 (PH0 fragile precision pin pair -> lands in numbered tray slots 3-4!)
	var pins_34 := group(self, "PinPegas34", Vector3(-0.012, 0.078, 0.017))
	for i in range(2):
		var py := -0.008 + i * 0.016
		disc(pins_34, Vector3(0.008, py, 0), 0.0034, 0.016, GOLD, Vector3(0, 0, 90))
		disc(pins_34, Vector3(-0.006, py, 0), 0.0034, 0.010, STEEL, Vector3(0, 0, 90))
		for c in range(3):
			rim(pins_34, Vector3(-0.014 - c * 0.0035, py, 0), 0.0030, 0.0009, COPPER, Vector3(0, 90, 0))
	pieces.append(pins_34)
	add_finish(24.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var s1 := step >= 3 and step < 6
	var s2 := step >= 4 and step < 5
	flags["pins_sorted_1"] = s1 or step >= 3
	flags["pins_sorted_2"] = s2 or step >= 4
	if slot_indicators.size() == 4:
		slot_indicators[0].visible = s1
		slot_indicators[1].visible = s1
		slot_indicators[2].visible = s2
		slot_indicators[3].visible = s2

func get_spec() -> Dictionary:
	return {
		"id": "padlock",
		"index": 8,
		"name": "Gembok",
		"icon": "padlock",
		"base_pay": 155,
		"base_xp": 180,
		"camera_center": Vector3(-0.03, 0.082, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Sekrup pelat",
				"material": "Kuningan",
				"tool": 1,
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
				"name": "Pelat silinder",
				"material": "Pelat kuningan",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.034),
				"grip_offset": Vector3(0.044, 0, 0),
				"slot": Vector3(0.32, 0.010, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "padlock",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Pin & pegas 1–2",
				"material": "Nampan slot 1·2",
				"tool": 1,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.022),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.195, 0.019, 0.062),
				"slot_rot": Vector3(-PI / 2, 0, PI / 2),
				"icon": "padlock",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Susun slot 1–2",
				"verb_install": "Pasang urut 1–2",
				"special": "sort_pins_1"
			},
			{
				"name": "Pin & pegas 3–4",
				"material": "Nampan slot 3·4",
				"tool": 1,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.022),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.135, 0.019, 0.062),
				"slot_rot": Vector3(-PI / 2, 0, PI / 2),
				"icon": "padlock",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Susun slot 3–4",
				"verb_install": "Pasang urut 3–4",
				"special": "sort_pins_2"
			}
		]
	}
