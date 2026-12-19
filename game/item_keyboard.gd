extends "res://game/item_base.gd"

# Item 19: Keyboard mekanik (65% aluminum mechanical keyboard with hot-swap switches & bent-pin repair!)
# Metric scale: 33 cm wide x 7.5 cm tall x 13.5 cm deep, seated flush on mat (y = 0.004).
# Unique challenge: Switch hot-swap dilepas & pin tembaga bengkok diluruskan pelan tanpa patah!
var bent_pin: MeshInstance3D

func _ready() -> void:
	position.y = 0.004
	# Machined aluminum angled lower case resting flush on mat (y = 0.0 .. 0.026).
	box(self, Vector3(0, 0.012, 0), Vector3(0.324, 0.024, 0.124), DARK_METAL)
	# Internal PCB & gleaming brass switch mounting plate.
	box(self, Vector3(0, 0.025, 0), Vector3(0.308, 0.004, 0.108), PCB)
	box(self, Vector3(0, 0.029, 0), Vector3(0.304, 0.003, 0.104), BRASS)
	# Rows of crisp PBT keycaps (leaving center-right socket open for our interactive hot-swap switch!).
	for row in range(4):
		var kz := -0.036 + row * 0.024
		for col in range(11):
			# Reserve (row 1, col 5) for our interactive keycap + hot-swap switch!
			if row == 1 and col == 5:
				continue
			var kx := -0.130 + col * 0.026
			var kcol: String = IVORY
			if col == 0 or col == 10:
				kcol = TEAL
			elif row == 0 and col == 0:
				kcol = RED
			elif row == 3 and col >= 3 and col <= 7:
				continue
			box(self, Vector3(kx, 0.041, kz), Vector3(0.020, 0.014, 0.020), kcol)
	# Wide teal spacebar on bottom row!
	box(self, Vector3(0.0, 0.041, 0.036), Vector3(0.122, 0.014, 0.020), TEAL)
	# Hot-swap socket cradle under target key (row 1, col 5 -> x=0.0, z=-0.012).
	box(self, Vector3(0.0, 0.031, -0.012), Vector3(0.020, 0.004, 0.020), INK)
	# Hidden rare Gold Tactile Switch Module seated beside hot-swap bay!
	var rare := make_rare_accent(self, Vector3(0.026, 0.032, -0.012), 0.009, "SwitchEmasTaktil")
	box(rare, Vector3(0, 0.004, 0), Vector3(0.008, 0.006, 0.008), RED)

	# --- 4 Interactive Components ---
	# Piece 0: Keycap utama (Tangan / Tang accent red ESC/target keycap)
	var keycap := group(self, "KeycapUtama", Vector3(0.0, 0.049, -0.012))
	box(keycap, Vector3.ZERO, Vector3(0.021, 0.014, 0.021), RED)
	box(keycap, Vector3(0, 0.0075, 0), Vector3(0.016, 0.002, 0.016), IVORY)
	pieces.append(keycap)
	# Piece 1: Sekrup bingkai atas (PH1 chassis screw on front-right frame)
	var frame_screw := make_screw(self, Vector3(0.144, 0.038, 0.048), 0.0052, Vector3(-90, 0, 0))
	pieces.append(frame_screw)
	# Piece 2: Switch hot-swap (Tangan / Tang translucent mechanical switch housing + stem)
	var sw := group(self, "SwitchHotSwap", Vector3(0.0, 0.038, -0.012))
	box(sw, Vector3.ZERO, Vector3(0.018, 0.012, 0.018), PLASTIC)
	box(sw, Vector3(0, 0.009, 0), Vector3(0.007, 0.008, 0.007), TEAL)
	pieces.append(sw)
	# Piece 3: Pin switch bengkok (Tangan / Tang fragile copper contact pin — visually straightens!)
	var pin_grp := group(self, "PinSwitchBengkok", Vector3(0.0, 0.033, -0.012))
	box(pin_grp, Vector3(-0.004, 0.002, 0), Vector3(0.0025, 0.012, 0.0025), COPPER)
	bent_pin = box(pin_grp, Vector3(0.004, 0.002, 0), Vector3(0.0025, 0.012, 0.0025), GOLD, Vector3(0, 0, 34))
	pieces.append(pin_grp)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var straightened := step >= 4
	if straightened:
		flags["pins_straightened"] = true
	if bent_pin:
		bent_pin.rotation_degrees = Vector3.ZERO if straightened else Vector3(0, 0, 34)

func get_spec() -> Dictionary:
	return {
		"id": "keyboard",
		"index": 18,
		"name": "Keyboard mekanik",
		"icon": "keyboard",
		"tier": 2,
		"base_pay": 310,
		"base_xp": 290,
		"target_time": 48.0,
		"camera_center": Vector3(0.0, 0.044, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Keycap utama",
				"material": "PBT double-shot",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.032, 0.010),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "keyboard",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Cabut",
				"verb_install": "Tekan pasang",
				"special": ""
			},
			{
				"name": "Sekrup bingkai",
				"material": "Baja M2.5",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Switch hot-swap",
				"material": "Soket PCB rapuh",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.030, 0.008),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(0.35, 0.014, 0.12),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "keyboard",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Tarik lurus",
				"verb_install": "Tekan soket",
				"special": "hotswap_switch"
			},
			{
				"name": "Pin switch bengkok",
				"reassemble_name": "Pin switch lurus",
				"material": "Tembaga · Luruskan pelan",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.024, 0.008),
				"grip_offset": Vector3(0.012, 0, 0),
				"slot": Vector3(-0.39, 0.016, 0.01),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "keyboard",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Luruskan pelan",
				"verb_install": "Uji kontak",
				"special": "straighten_pins"
			}
		]
	}
