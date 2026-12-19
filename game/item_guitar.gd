extends "res://game/item_base.gd"

# Item 12: Gitar listrik (Electric guitar service body on cushioned luthier cradle)
# Metric scale: 34 cm wide x 17.5 cm tall x 9.5 cm deep, seated flush on mat (y = 0.004).
# Unique challenge: Urutan kabel pickup dicatat sebelum dilepas, jangan sampai bodi pernis tergores!
var wire_note_card: Node3D

func _ready() -> void:
	position.y = 0.004
	# Padded luthier stand cradle resting flush on mat (y = 0.0 .. 0.024).
	box(self, Vector3(0, 0.007, 0), Vector3(0.24, 0.014, 0.088), INK)
	for sx in [-0.09, 0.09]:
		box(self, Vector3(sx, 0.020, 0), Vector3(0.024, 0.014, 0.078), TEAL)
	# Glossy sunburst-red double-cutaway electric guitar body resting tilted upright toward +Z!
	var body := group(self, "BodiGitar", Vector3(0, 0.098, -0.008))
	box(body, Vector3(-0.025, 0, 0), Vector3(0.185, 0.132, 0.036), RED)
	disc(body, Vector3(-0.105, 0, 0), 0.068, 0.036, RED)
	disc(body, Vector3(0.056, 0.026, 0), 0.044, 0.036, RED)
	disc(body, Vector3(0.056, -0.028, 0), 0.038, 0.036, RED)
	# Cream perimeter binding accent & maple guitar neck stub extending to +X.
	box(body, Vector3(0.128, 0.006, 0.004), Vector3(0.084, 0.036, 0.016), "d9b382")
	box(body, Vector3(0.128, 0.006, 0.013), Vector3(0.082, 0.034, 0.004), INK)
	for f in range(5):
		box(body, Vector3(0.095 + f * 0.016, 0.006, 0.0155), Vector3(0.0022, 0.032, 0.002), CHROME)
	# Chrome tremolo bridge & 6 guitar strings running along X.
	box(body, Vector3(-0.105, 0.006, 0.021), Vector3(0.028, 0.052, 0.008), CHROME)
	for s in range(6):
		var sy := -0.012 + s * 0.0072
		box(body, Vector3(0.022, sy, 0.025), Vector3(0.245, 0.0013, 0.0013), STEEL)
	# Volume & Tone chrome control knobs on lower front.
	for kx in [-0.072, -0.038]:
		disc(body, Vector3(kx, -0.044, 0.023), 0.010, 0.010, CHROME)
		rim(body, Vector3(kx, -0.044, 0.028), 0.009, 0.0018, INK)
	# Routed internal electronics pickup cavity (revealed when Pickguard is lifted!).
	box(body, Vector3(-0.018, 0.004, 0.012), Vector3(0.095, 0.068, 0.010), INK)
	# Color-coded soldered pickup wires (Red, Yellow, Blue) inside cavity.
	box(body, Vector3(-0.020, 0.020, 0.017), Vector3(0.072, 0.004, 0.002), WIRE_R)
	box(body, Vector3(-0.020, 0.006, 0.017), Vector3(0.072, 0.004, 0.002), WIRE_Y)
	box(body, Vector3(-0.020, -0.008, 0.017), Vector3(0.072, 0.004, 0.002), WIRE_B)
	# Visual wiring diagram note card (pops up once pickup wires are logged!).
	wire_note_card = group(self, "CatatanKabel", Vector3(0.115, 0.148, 0.024))
	box(wire_note_card, Vector3.ZERO, Vector3(0.048, 0.034, 0.004), IVORY)
	box(wire_note_card, Vector3(0, 0.008, 0.003), Vector3(0.034, 0.004, 0.002), WIRE_R)
	box(wire_note_card, Vector3(0, 0.0, 0.003), Vector3(0.034, 0.004, 0.002), WIRE_Y)
	box(wire_note_card, Vector3(0, -0.008, 0.003), Vector3(0.034, 0.004, 0.002), WIRE_B)
	wire_note_card.hide()
	# Hidden rare Vintage Alnico Gold Pickup Coil inside cavity (tucked behind closed pickguard)!
	var rare := make_rare_accent(self, Vector3(-0.045, 0.098, 0.010), 0.011, "PickupAlnicoVintage")
	box(rare, Vector3(0, 0, 0.002), Vector3(0.010, 0.022, 0.003), COPPER)

	# --- 4 Interactive Components ---
	# Piece 0: Sekrup pickguard (PH1 rotary screw)
	var pg_screw := make_screw(self, Vector3(0.036, 0.132, 0.025), 0.0056)
	pieces.append(pg_screw)
	# Piece 1: Pelat pickguard (Tangan / Tang large ivory pearloid pickguard — scratch-sensitive!)
	var pickguard := group(self, "PelatPickguard", Vector3(-0.014, 0.098, 0.021))
	box(pickguard, Vector3.ZERO, Vector3(0.124, 0.088, 0.005), IVORY)
	box(pickguard, Vector3(0.038, 0.024, 0), Vector3(0.048, 0.036, 0.005), IVORY)
	# Humbucker slot outline
	box(pickguard, Vector3(-0.016, 0.008, 0.003), Vector3(0.024, 0.048, 0.003), DARK_METAL)
	pieces.append(pickguard)
	# Piece 2: Kabel pickup (Tangan, non-rotary — catat urutan kabel & lepas konektor solder!)
	var harness := group(self, "KabelPickup", Vector3(0.018, 0.086, 0.012))
	box(harness, Vector3.ZERO, Vector3(0.026, 0.022, 0.005), DARK_METAL)
	box(harness, Vector3(-0.006, 0.006, 0.003), Vector3(0.008, 0.004, 0.002), WIRE_R)
	box(harness, Vector3(0.0, 0.0, 0.003), Vector3(0.008, 0.004, 0.002), WIRE_Y)
	box(harness, Vector3(0.006, -0.006, 0.003), Vector3(0.008, 0.004, 0.002), WIRE_B)
	pieces.append(harness)
	# Piece 3: Baut pickup (PH0 precision pickup height screw)
	var pu_screw := make_screw(self, Vector3(-0.016, 0.116, 0.014), 0.0048)
	rim(pu_screw, Vector3(0, 0, -0.001), 0.0064, 0.0012, BRASS)
	pieces.append(pu_screw)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var logged := step >= 3 or bool(flags.get("pickup_logged", false))
	if wire_note_card:
		wire_note_card.visible = logged

func get_spec() -> Dictionary:
	return {
		"id": "guitar",
		"index": 11,
		"name": "Gitar listrik",
		"icon": "guitar",
		"tier": 2,
		"base_pay": 205,
		"base_xp": 220,
		"target_time": 46.0,
		"camera_center": Vector3(0.0, 0.095, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Sekrup pickguard",
				"material": "Baja krom",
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
				"name": "Pelat pickguard",
				"material": "Akrilik anti-gores",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.038),
				"grip_offset": Vector3(0.056, 0, 0),
				"slot": Vector3(0.35, 0.014, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "guitar",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Angkat halus",
				"verb_install": "Pasang rapi",
				"special": "scratch_guard"
			},
			{
				"name": "Kabel pickup",
				"reassemble_name": "Solder kabel",
				"material": "Catat urutan M·K·B",
				"tool": 2,
				"alt_tool": -1,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.024),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "guitar",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Catat & lepas",
				"verb_install": "Pasang urut",
				"special": "log_pickup_wires"
			},
			{
				"name": "Baut pickup",
				"material": "Kuningan mikro",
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
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Setel",
				"special": ""
			}
		]
	}
