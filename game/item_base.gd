extends "res://game/parts.gd"

const GOLD := "f0be4a"
const COPPER := "c86c36"
const RUST := "9b441f"
const PCB := "1f6b47"
const WIRE_R := "c9342b"
const WIRE_Y := "e8ba3a"
const WIRE_B := "2e7bb8"
const CHROME := "d7dfe3"
const PLASTIC := "dde2df"
const DARK_METAL := "2d373d"
const SAFE_GREEN := "38b56c"

var pieces: Array[Node3D] = []
var rare_node: Node3D

func make_screw(parent: Node3D, pos: Vector3, radius: float, rot := Vector3.ZERO) -> Node3D:
	var node := group(parent, "Sekrup", pos)
	node.rotation_degrees = rot
	var shaft_len := radius * 1.5
	disc(node, Vector3(0, 0, -shaft_len * 0.48), radius * 0.48, shaft_len, STEEL)
	disc(node, Vector3.ZERO, radius, radius * 0.40, STEEL)
	rim(node, Vector3(0, 0, radius * 0.12), radius * 0.91, radius * 0.08, STEEL)
	for i in range(4):
		rim(node, Vector3(0, 0, -radius * (0.30 + 0.22 * i)), radius * 0.49, radius * 0.06, STEEL)
	for a in [0, 90]:
		box(node, Vector3(0, 0, radius * 0.22), Vector3(radius * 1.38, radius * 0.28, radius * 0.06), INK, Vector3(0, 0, a))
	return node

func make_rare_accent(parent: Node3D, pos: Vector3, radius: float, label := "KomponenLangka") -> Node3D:
	var node := group(parent, label, pos)
	disc(node, Vector3.ZERO, radius, radius * 0.45, GOLD)
	rim(node, Vector3(0, 0, radius * 0.20), radius * 0.88, radius * 0.14, COPPER)
	if surfaces.has(GOLD):
		var mat: StandardMaterial3D = surfaces[GOLD]
		mat.metallic = 0.88
		mat.roughness = 0.18
		mat.emission_enabled = true
		mat.emission = Color("a67b1f")
		mat.emission_energy_multiplier = 0.45
	rare_node = node
	return node

func get_spec() -> Dictionary:
	return {}

func apply_step_visuals(_step: int, _flags: Dictionary) -> void:
	pass
