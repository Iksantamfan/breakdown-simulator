extends "res://game/item_base.gd"

# Metric scale: 1 unit = 1 meter. Case diameter 18 cm, total height ~23.5 cm.
const S := 0.10

var bells: Array[Node3D] = []
var striker: Node3D
var second_hand: Node3D
var alarm_spring: Node3D

func _ready() -> void:
	position.y = 0.116
	movement()
	disc(self, Vector3.ZERO, 0.90 * S, 0.56 * S, TEAL)
	rim(self, Vector3(0, 0, -0.24) * S, 0.86 * S, 0.055 * S, TEAL)
	rim(self, Vector3(0, 0, 0.26) * S, 0.87 * S, 0.048 * S, TEAL)
	disc(self, Vector3(0, 0, 0.29) * S, 0.81 * S, 0.05 * S, INK)
	for s in [-1, 1]:
		var foot := group(self, "Kaki", Vector3(s * 0.46, -0.915, 0) * S)
		foot.rotation_degrees.z = s * 20
		disc(foot, Vector3.ZERO, 0.075 * S, 0.35 * S, BRASS, Vector3.ZERO)
		disc(foot, Vector3(0, -0.17, 0) * S, 0.09 * S, 0.035 * S, INK, Vector3.ZERO)
		var bell := group(self, "Bel", Vector3(s * 0.56, 0.85, 0) * S)
		bells.append(bell)
		bell.rotation_degrees.z = -s * 31
		disc(bell, Vector3(0, 0.01, 0) * S, 0.045 * S, 0.66 * S, BRASS, Vector3.ZERO)
		dome(bell, Vector3.ZERO, 0.38 * S, 0.30 * S, TEAL)
		rim(bell, Vector3.ZERO, 0.38 * S, 0.024 * S, BRASS, Vector3.ZERO)
		disc(bell, Vector3(0, 0.32, 0) * S, 0.07 * S, 0.06 * S, BRASS, Vector3.ZERO)
		pieces.append(screw(Vector3(s * 0.61, 0.50, 0.44) * S, 0.066 * S))
	striker = group(self, "Pemukul", Vector3(0, 0.89, 0) * S)
	disc(striker, Vector3(0, 0.11, 0) * S, 0.026 * S, 0.26 * S, STEEL, Vector3.ZERO)
	disc(striker, Vector3(0, 0.23, 0) * S, 0.072 * S, 0.24 * S, BRASS, Vector3(0, 0, 90))
	gear(Vector3(-0.26, 0.03, 0.33) * S, 0.34 * S)
	gear(Vector3(0.31, 0.16, 0.33) * S, 0.23 * S)
	gear(Vector3(0.23, -0.31, 0.33) * S, 0.21 * S)
	# Hidden rare ruby jewel escapement wheel visible when dial is lifted.
	var ruby := make_rare_accent(self, Vector3(-0.26, 0.03, 0.352) * S, 0.095 * S, "RodaRubiAntik")
	disc(ruby, Vector3(0, 0, 0.0022), 0.048 * S, 0.012 * S, RED)
	var dial := group(self, "MukaJam", Vector3(0, 0, 0.406) * S)
	pieces.append(dial)
	pieces.append(screw(Vector3(-0.26, 0.03, 0.369) * S, 0.045 * S))
	disc(dial, Vector3.ZERO, 0.84 * S, 0.038 * S, BRASS)
	for s in [-1, 1]:
		disc(dial, Vector3(s * 0.61, 0.50, 0.02) * S, 0.038 * S, 0.004 * S, INK)
	disc(dial, Vector3(0, 0, 0.02) * S, 0.725 * S, 0.022 * S, IVORY)
	rim(dial, Vector3(0, 0, 0.03) * S, 0.726 * S, 0.012 * S, INK)
	for i in range(60):
		var mark := group(dial, "Indeks", Vector3.ZERO)
		mark.rotation.z = -TAU * i / 60
		var major := i % 5 == 0
		box(mark, Vector3(0, 0.661, 0.034) * S, Vector3(0.017 if major else 0.007, 0.067 if major else 0.029, 0.005) * S, INK)
		if major:
			var num := Label3D.new()
			dial.add_child(num)
			num.text = str(12 if not i else i / 5)
			num.font = preload("res://assets/BarlowCondensed-Bold.ttf")
			num.font_size = 72
			num.pixel_size = 0.0028 * S
			num.outline_size = 0
			num.modulate = Color(INK)
			num.position = mark.transform.basis.y * (0.53 * S) + Vector3(0, 0, 0.04 * S)
	for hand in [[54, 0.35, 0.044, INK], [-59, 0.445, 0.031, INK], [-163, 0.455, 0.012, RED]]:
		var pivot := group(dial, "Jarum", Vector3(0, 0, 0.063 if hand[3] == RED else 0.05) * S)
		pivot.rotation_degrees.z = hand[0]
		if hand[3] == RED:
			second_hand = pivot
		box(pivot, Vector3(0, hand[1] / 2.0 - 0.055, 0) * S, Vector3(hand[2], hand[1] + 0.11, 0.01) * S, hand[3])
	disc(dial, Vector3(0, 0, 0.08) * S, 0.054 * S, 0.034 * S, BRASS)
	add_finish(24.0)

func get_spec() -> Dictionary:
	return {
		"id": "clock",
		"index": 0,
		"name": "Jam weker",
		"icon": "alarm-clock",
		"base_pay": 65,
		"base_xp": 100,
		"camera_center": Vector3(0, 0.125, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Sekrup kiri",
				"material": "Baja",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.012),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.42, 0.017, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Sekrup kanan",
				"material": "Baja",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.012),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.36, 0.017, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Muka jam",
				"material": "Pelat",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.081, 0, 0),
				"slot": Vector3(0.35, 0.012, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "alarm-clock",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Sekrup poros",
				"material": "Baja",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.012),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.39, 0.017, 0.01),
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

func screw(pos: Vector3, radius: float) -> Node3D:
	var node := group(self, "Sekrup", pos)
	disc(node, Vector3(0, 0, -0.046) * S, radius * 0.48, 0.10 * S, STEEL)
	disc(node, Vector3.ZERO, radius, 0.026 * S, STEEL)
	rim(node, Vector3(0, 0, 0.008) * S, radius * 0.91, 0.005 * S, STEEL)
	for i in range(6):
		rim(node, Vector3(0, 0, -0.02 - 0.013 * i) * S, radius * 0.49, 0.004 * S, STEEL)
	for a in [0, 90]:
		box(node, Vector3(0, 0, 0.014) * S, Vector3(radius * 1.4, radius * 0.28, 0.003 * S), INK, Vector3(0, 0, a))
	return node

func gear(pos: Vector3, radius: float) -> void:
	var wheel := group(self, "RodaGigi", pos)
	rim(wheel, Vector3.ZERO, radius * 0.88, 0.026 * S, BRASS)
	disc(wheel, Vector3.ZERO, 0.086 * S, 0.042 * S, BRASS)
	for i in range(24):
		var tooth := group(wheel, "Gigi", Vector3.ZERO)
		tooth.rotation.z = TAU * i / 24
		box(tooth, Vector3(0, radius, 0), Vector3(0.032, 0.048, 0.032) * S, BRASS)
		if i % 4 == 0:
			box(tooth, Vector3(0, radius * 0.42, 0), Vector3(0.045 * S, radius * 0.84, 0.024 * S), BRASS)

func fastener(parent: Node3D, p: Vector3, r: float) -> void:
	disc(parent, p, r, 0.014 * S, STEEL)
	box(parent, p + Vector3(0, 0, 0.008) * S, Vector3(1.6 * r, 0.008 * S, 0.002 * S), INK, Vector3(0, 0, 37))

func spring(parent: Node3D, p: Vector3, radius: float) -> void:
	# Flat spiral ribbon on a winding arbor.
	var strip := ImmediateMesh.new()
	strip.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(281):
		var u := float(i) / 280
		var v := Vector3(cos(u * TAU * 7), sin(u * TAU * 7), 0)
		strip.surface_set_normal(Vector3.BACK)
		strip.surface_add_vertex(v * (0.018 * S + u * radius))
		strip.surface_add_vertex(v * (0.025 * S + u * radius))
	strip.surface_end()
	var coil := part(parent, strip, p, STEEL)
	var metal: StandardMaterial3D = surfaces[STEEL].duplicate()
	metal.cull_mode = BaseMaterial3D.CULL_DISABLED
	coil.material_override = metal

func movement() -> void:
	var plate := group(self, "Kaliber", Vector3(0, 0, 0.304) * S)
	disc(plate, Vector3.ZERO, 0.789 * S, 0.008 * S, "62503b")
	disc(plate, Vector3(0, 0, 0.005) * S, 0.706 * S, 0.004 * S, "344049")
	for r in [0.694, 0.726, 0.781]:
		rim(plate, Vector3(0, 0, 0.006) * S, r * S, 0.007 * S, BRASS)
	for i in range(12):
		var pos := Vector3(cos(i * PI / 6), sin(i * PI / 6), 0)
		disc(plate, pos * (0.748 * S) + Vector3(0, 0, 0.008) * S, 0.023 * S, 0.005 * S, INK)
		fastener(plate, pos * (0.748 * S) + Vector3(0, 0, 0.01) * S, 0.018 * S)
	for center in [Vector3(-0.26, 0.03, 0), Vector3(0.31, 0.16, 0), Vector3(0.23, -0.31, 0)]:
		var c: Vector3 = center * S
		disc(plate, c + Vector3(0, 0, 0.01) * S, 0.125 * S, 0.009 * S, "9e643f")
		disc(plate, c + Vector3(0, 0, 0.033) * S, 0.047 * S, 0.039 * S, STEEL)
		rim(plate, c + Vector3(0, 0, 0.045) * S, 0.064 * S, 0.007 * S, INK)
		disc(plate, c + Vector3(0, 0, 0.054) * S, 0.025 * S, 0.005 * S, INK)
		if center.x > 0:
			fastener(plate, c + Vector3(0, 0, 0.053) * S, 0.03 * S)
	for entry in [[0.015, 0.475, 0.176], [-0.215, -0.455, 0.154], [0.57, -0.09, 0.074]]:
		var hub := Vector3(entry[0], entry[1], 0.019) * S
		var r: float = entry[2] * S
		var assembly := group(plate, "Per", hub)
		if not alarm_spring:
			alarm_spring = assembly
		disc(assembly, Vector3.ZERO, r, 0.01 * S, INK)
		rim(assembly, Vector3.ZERO, r, 0.014 * S, BRASS)
		spring(assembly, Vector3(0, 0, 0.007) * S, r - 0.03 * S)
		fastener(assembly, Vector3(0, 0, 0.02) * S, 0.026 * S)
	for row in [[-0.394, 0.432, 0.32, 31], [0.375, 0.448, 0.27, -41], [0.514, -0.278, 0.212, 67], [-0.488, -0.314, 0.21, 55]]:
		var bridge := group(plate, "Jembatan", Vector3(row[0], row[1], 0.026) * S)
		bridge.rotation_degrees.z = row[3]
		box(bridge, Vector3.ZERO, Vector3(row[2], 0.068, 0.019) * S, BRASS)
		box(bridge, Vector3(0, 0, 0.01) * S, Vector3(row[2] * 0.63, 0.012, 0.002) * S, INK)
		for s in [-1, 1]:
			var end := Vector3(row[2] * s * 0.5, 0, 0) * S
			disc(bridge, end, 0.047 * S, 0.021 * S, BRASS)
			fastener(bridge, end + Vector3(0, 0, 0.013) * S, 0.026 * S)
	# Rear cover, winding keys, vents and battery hatch.
	var rear := group(self, "TutupBelakang", Vector3(0, 0, -0.28) * S)
	rear.rotation.y = PI
	disc(rear, Vector3.ZERO, 0.805 * S, 0.048 * S, "194c50")
	rim(rear, Vector3(0, 0, 0.029) * S, 0.776 * S, 0.014 * S, STEEL)
	for i in range(8):
		var a := TAU * i / 8
		fastener(rear, Vector3(cos(a) * 0.716, sin(a) * 0.716, 0.029) * S, 0.032 * S)
	for s in [-1, 1]:
		var knob := group(rear, "Pemutar", Vector3(0.326 * s, 0.107, 0.04) * S)
		disc(knob, Vector3.ZERO, 0.168 * S, 0.043 * S, INK)
		rim(knob, Vector3(0, 0, 0.027) * S, 0.141 * S, 0.012 * S, BRASS)
		disc(knob, Vector3(0, 0, 0.067) * S, 0.061 * S, 0.113 * S, STEEL)
		box(knob, Vector3(0, 0, 0.119) * S, Vector3(0.269, 0.063, 0.049) * S, BRASS, Vector3(0, 0, 31 * s))
	for i in range(7):
		box(rear, Vector3((i - 3) * 0.06, 0.476, 0.026) * S, Vector3(0.028, 0.19 - 0.02 * abs(i - 3), 0.01) * S, INK)
	box(rear, Vector3(0, -0.355, 0.045) * S, Vector3(0.806, 0.314, 0.048) * S, INK)
	box(rear, Vector3(0, -0.355, 0.069) * S, Vector3(0.764, 0.276, 0.015) * S, TEAL)
	for i in range(4):
		box(rear, Vector3(0, -0.37 + 0.022 * i, 0.08) * S, Vector3(0.17, 0.01, 0.007) * S, INK)

func test_response(passed: bool, fault: String) -> void:
	# A weak, isolated click before repair. Alternating bell strikes after.
	var swing := create_tween()
	var strikes := 10 if passed else 1
	for i in range(strikes):
		var side := -1 if i % 2 == 0 else 1
		var bell := bells[i % 2]
		var rest := bell.rotation.z
		swing.tween_property(striker, "rotation:z", -side * (0.63 if passed else 0.13), 0.047)
		if passed:
			swing.tween_property(bell, "rotation:z", rest + side * 0.115, 0.025)
			swing.tween_property(bell, "rotation:z", rest, 0.045).set_trans(Tween.TRANS_BACK)
	swing.tween_property(striker, "rotation:z", 0.0, 0.08)
	var tween := create_tween()
	for tick in range(6):
		if passed or fault != "clock_jarum_macet":
			tween.tween_property(second_hand, "rotation:z", -TAU / 60, 0.07).as_relative()
		else:
			tween.tween_property(second_hand, "rotation:z", -0.03, 0.035).as_relative()
			tween.tween_property(second_hand, "rotation:z", 0.03, 0.035).as_relative()
		tween.tween_interval(0.18)

# Ujung per terangkat dari poros. Pelat menutupi bagian koil yang terlepas.
func broken_spring(marker: Node3D) -> void:
	alarm_spring.add_child(marker)
	marker.position.z = 0.0032
	marker.scale = Vector3.ONE * 0.36
	disc(marker, Vector3.ZERO, 0.021, 0.001, INK)
	disc(marker, Vector3.BACK * 0.001, 0.006, 0.003, BRASS)
	for i in range(42):
		var a := i * 0.155
		var radius := 0.011 + i * 0.00025
		var pos := Vector3(cos(a), sin(a), 0) * radius
		pos.z = 0.002 + maxf(0.0, 8.0 - i) * 0.001
		box(marker, pos, Vector3(0.0026, 0.0037, 0.0018), STEEL, Vector3(0, 0, rad_to_deg(a)))
	box(marker, Vector3(0.005, -0.004, 0.003), Vector3(0.008, 0.002, 0.003), BRASS, Vector3(0, 0, -45))
