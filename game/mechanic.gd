extends "res://game/parts.gd"

# Metric scale: 1 unit = 1 meter.
# Local +Z runs from the seated bit to the back of the driver.
const RUBBER := "17202a"
const FABRIC := "394856"
const TRIM := "ae5636"
const SLEEVE := "223747"
const HS := 0.135
const FLOOR_Y := -0.88
const BODY_POS := Vector3(0.21, FLOOR_Y, 0.50)
const BODY_YAW := 0.30
const UPPER_LEN := 0.31
const FOREARM_LEN := 0.29

var tools: Array[Node3D] = []
var palm: Node3D
var pinch: Node3D
var index := 0
var edge := false
var approach := 0.0
var grip_offset := Vector3(0.081, 0, 0)

func _ready() -> void:
	for i in range(4):
		tools.append(group(self, "Alat", Vector3.ZERO))
	for i in range(2):
		driver(tools[i], i == 1)
	pliers(tools[3])
	palm = group(self, "SarungTangan", Vector3.ZERO)
	grip(palm)
	pinch = group(self, "Jepit", Vector3.ZERO)
	bare_grip(pinch)
	add_finish(20.0)
	hide()

func oval(root: Node3D, p: Vector3, radii: Vector3, tint: String) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 1
	mesh.height = 2
	mesh.radial_segments = 20
	mesh.rings = 10
	var node := part(root, mesh, p, tint)
	node.scale = radii
	return node

func link(root: Node3D, a: Vector3, b: Vector3, radius: float, tint: String) -> void:
	var dir := b - a
	var length := dir.length()
	if length < 0.0001:
		return
	var node := oval(root, (a + b) * 0.5, Vector3(radius, length * 0.5 + radius * 0.72, radius), tint)
	node.quaternion = Quaternion(Vector3.UP, dir / length)

func driver(root: Node3D, small: bool) -> void:
	var width := (0.009 if small else 0.014) * HS
	var accent := "247f88" if small else "ae4228"
	for a in [0, 90]:
		box(root, Vector3(0, 0, 0.025) * HS, Vector3(width * 3.1, width, 0.05 * HS), STEEL, Vector3(0, 0, a))
	disc(root, Vector3(0, 0, 0.268) * HS, width * 1.45, 0.46 * HS, STEEL)
	disc(root, Vector3(0, 0, 0.46) * HS, 0.044 * HS, 0.12 * HS, INK)
	rim(root, Vector3(0, 0, 0.415) * HS, 0.043 * HS, 0.005 * HS, STEEL)
	disc(root, Vector3(0, 0, 0.525) * HS, 0.087 * HS, 0.06 * HS, accent)
	disc(root, Vector3(0, 0, 0.752) * HS, 0.077 * HS, 0.42 * HS, RUBBER)
	for i in range(8):
		var rib := group(root, "Grip", Vector3.ZERO)
		rib.rotation.z = i * TAU / 8
		oval(rib, Vector3(0.073, 0, 0.752) * HS, Vector3(0.009, 0.018, 0.19) * HS, accent)
	oval(root, Vector3(0, 0, 0.96) * HS, Vector3(0.077, 0.077, 0.045) * HS, accent)

func pliers(root: Node3D) -> void:
	for side in [-1, 1]:
		var arm := group(root, "Rahang", Vector3.ZERO)
		box(arm, Vector3(0, side * 0.036, 0.058) * HS, Vector3(0.07, 0.022, 0.116) * HS, RUBBER)
		link(arm, Vector3(0, side * 0.05, 0.01) * HS, Vector3(0, 0, 0.24) * HS, 0.03 * HS, STEEL)
		link(arm, Vector3(0, 0, 0.24) * HS, Vector3(0, -side * 0.065, 0.415) * HS, 0.033 * HS, STEEL)
		link(arm, Vector3(0, -side * 0.065, 0.37) * HS, Vector3(0, -side * 0.08, 0.85) * HS, 0.045 * HS, TRIM)
	disc(root, Vector3(0, 0, 0.24) * HS, 0.065 * HS, 0.09 * HS, STEEL, Vector3(0, 0, 90))
	disc(root, Vector3(0, 0, 0.24) * HS, 0.029 * HS, 0.095 * HS, INK, Vector3(0, 0, 90))

func sleeve(root: Node3D, wrist: Vector3) -> void:
	var joint := group(root, "Manset", wrist)
	joint.quaternion = Quaternion(Vector3.BACK, Vector3(0.82, -0.26, 0.51).normalized())
	disc(joint, Vector3(0, 0, 0.06) * HS, 0.134 * HS, 0.18 * HS, RUBBER)
	for i in range(6):
		rim(joint, Vector3(0, 0, 0.015 + i * 0.018) * HS, 0.134 * HS, 0.006 * HS, FABRIC)
	var sleeve_root := group(joint, "Lengan", Vector3.ZERO)
	var fabric := CylinderMesh.new()
	fabric.top_radius = 0.228 * HS
	fabric.bottom_radius = 0.158 * HS
	fabric.height = 1.35 * HS
	part(sleeve_root, fabric, Vector3(0, 0, 0.8) * HS, SLEEVE, FRONT)
	rim(sleeve_root, Vector3(0, 0, 0.14) * HS, 0.154 * HS, 0.012 * HS, TRIM)
	rim(sleeve_root, Vector3(0, 0, 0.19) * HS, 0.159 * HS, 0.006 * HS, FABRIC)
	for i in range(4):
		var fold := oval(sleeve_root, Vector3(0, 0, 0.27 + i * 0.16) * HS, Vector3(0.177 + i * 0.008, 0.174 + i * 0.009, 0.061) * HS, SLEEVE)
		fold.rotation.y = 0.24 if i % 2 else -0.17

func grip(root: Node3D) -> void:
	sleeve(root, Vector3(0.22, -0.075, 0.09) * HS)
	oval(root, Vector3(0.13, 0, 0.005) * HS, Vector3(0.129, 0.149, 0.2) * HS, FABRIC)
	oval(root, Vector3(0.115, -0.037, 0.03) * HS, Vector3(0.12, 0.125, 0.17) * HS, RUBBER)
	for i in range(4):
		var z := -0.129 + i * 0.086
		var r := (0.046 - i * 0.002) * HS
		link(root, Vector3(0.137, 0.069, z) * HS, Vector3(-0.035, 0.116, z) * HS, r, FABRIC)
		link(root, Vector3(-0.035, 0.116, z) * HS, Vector3(-0.111, 0.033, z) * HS, r, FABRIC)
		link(root, Vector3(-0.111, 0.033, z) * HS, Vector3(-0.079, -0.056, z) * HS, r, RUBBER)
		oval(root, Vector3(-0.06, 0.114, z) * HS, Vector3(0.046 * HS, 0.023 * HS, r * 0.78), RUBBER)
	link(root, Vector3(0.14, -0.08, 0.12) * HS, Vector3(-0.058, -0.108, -0.074) * HS, 0.064 * HS, FABRIC)
	link(root, Vector3(-0.058, -0.108, -0.074) * HS, Vector3(-0.109, -0.04, -0.153) * HS, 0.053 * HS, RUBBER)

func bare_grip(root: Node3D) -> void:
	sleeve(root, Vector3(0.30, -0.055, 0.075) * HS)
	oval(root, Vector3(0.208, 0, 0.06) * HS, Vector3(0.149, 0.19, 0.105) * HS, FABRIC)
	for i in range(4):
		var y := 0.124 - i * 0.082
		link(root, Vector3(0.19, y, 0.028) * HS, Vector3(0.10, y, -0.05) * HS, 0.044 * HS, FABRIC)
		link(root, Vector3(0.10, y, -0.05) * HS, Vector3(-0.014, y, -0.065) * HS, 0.04 * HS, RUBBER)
	link(root, Vector3(0.192, -0.09, 0.096) * HS, Vector3(0.07, -0.04, 0.114) * HS, 0.067 * HS, FABRIC)
	link(root, Vector3(0.07, -0.04, 0.114) * HS, Vector3(-0.05, 0.02, 0.074) * HS, 0.052 * HS, RUBBER)

func equip(tool: int, dial: bool, custom_grip := Vector3(0.081, 0, 0)) -> void:
	index = tool
	edge = dial
	grip_offset = custom_grip
	for i in range(tools.size()):
		tools[i].visible = i == index
	pinch.visible = tool == 2
	palm.visible = not pinch.visible
	palm.position.z = (0.634 if tool == 3 else 0.757) * HS
	show()

func follow(piece: Transform3D, angle: float) -> void:
	var basis_at_grip := piece.basis if edge else piece.basis * Basis(Vector3.BACK, -angle)
	var anchor := grip_offset if edge else Vector3(0, 0, 0.0014)
	global_transform = Transform3D(basis_at_grip, piece * anchor)
	if index == 3 and edge:
		rotate_object_local(Vector3.UP, PI / 2)
		rotate_object_local(Vector3.BACK, -PI / 2)
		translate_object_local(Vector3(0, 0, -0.042 * HS))
	translate_object_local(Vector3(0, 0, approach))
	tools[index].rotation.z = angle
	# Limit wrist travel as the handle rolls through the fingers.
	palm.rotation.z = 0.29 * sin(angle * 2)

var body: Node3D
var shoulder: Node3D
var upper: MeshInstance3D
var forearm: MeshInstance3D
var elbow: Node3D

func limb(root: Node3D, a: Vector3, b: Vector3, radius: float, tint: String) -> MeshInstance3D:
	var dir := b - a
	var length := dir.length()
	var cap := CapsuleMesh.new()
	cap.radius = radius
	cap.height = maxf(length + radius * 2.0, radius * 2.02)
	cap.radial_segments = 20
	cap.rings = 8
	var node := part(root, cap, (a + b) * 0.5, tint)
	if length >= 0.0001:
		node.quaternion = Quaternion(Vector3.UP, dir / length)
	return node

func make_body(parent: Node3D) -> void:
	# Human-proportioned mechanic (~1.73 m tall) standing on FLOOR_Y (-0.88 m) clear of bench edge (z = 0.34).
	body = group(parent, "Mekanik", BODY_POS)
	body.rotation.y = BODY_YAW
	# Boots resting flush on local y = 0.0 (FLOOR_Y = -0.88 m) with relaxed workshop stance.
	for side in [-1, 1]:
		var s: float = side
		var sx: float = s * 0.125
		var boot := group(body, "Sepatu", Vector3(sx, 0.0, 0.0))
		boot.rotation.y = -s * 0.12
		box(boot, Vector3(0, 0.014, -0.032), Vector3(0.096, 0.028, 0.235), INK)
		box(boot, Vector3(0, 0.056, -0.016), Vector3(0.088, 0.058, 0.195), RUBBER)
		oval(boot, Vector3(0, 0.048, -0.106), Vector3(0.044, 0.034, 0.048), RUBBER)
		# Smooth capsule calves and thighs (work trousers, no pinched ball-joints).
		var ankle := Vector3(sx, 0.085, 0.010)
		var knee := Vector3(s * 0.120, 0.485, -0.008)
		var hip := Vector3(s * 0.104, 0.885, -0.006)
		limb(body, ankle, knee, 0.052, RUBBER)
		limb(body, knee, hip, 0.068, RUBBER)
	# Tailored pelvis / hips transitioning smoothly from trousers to waist.
	var hips := CylinderMesh.new()
	hips.top_radius = 0.153
	hips.bottom_radius = 0.160
	hips.height = 0.175
	hips.radial_segments = 32
	var pelvis := part(body, hips, Vector3(0, 0.905, -0.008), RUBBER)
	pelvis.scale = Vector3(1.0, 1.0, 0.64)
	oval(body, Vector3(0, 0.845, -0.008), Vector3(0.160, 0.078, 0.102), RUBBER)
	# Fitted waist belt (flush with jacket hem, no protruding flange).
	var belt_mesh := CylinderMesh.new()
	belt_mesh.top_radius = 0.158
	belt_mesh.bottom_radius = 0.158
	belt_mesh.height = 0.038
	belt_mesh.radial_segments = 32
	var belt := part(body, belt_mesh, Vector3(0, 0.985, -0.009), INK)
	belt.scale = Vector3(1.0, 1.0, 0.645)
	# Work-jacket torso with subtle forward lean toward the bench.
	var jacket := CylinderMesh.new()
	jacket.top_radius = 0.192
	jacket.bottom_radius = 0.155
	jacket.height = 0.40
	jacket.radial_segments = 32
	var torso := part(body, jacket, Vector3(0, 1.185, -0.016), SLEEVE)
	torso.scale = Vector3(1.0, 1.0, 0.635)
	torso.rotation.x = -0.045
	oval(body, Vector3(0, 1.365, -0.025), Vector3(0.204, 0.096, 0.118), SLEEVE)
	# Flat canvas overall straps hugging the jacket back flush (aligned to elliptical back contour).
	for side in [-1, 1]:
		var s: float = side
		var strap_x := s * 0.090
		box(body, Vector3(strap_x, 1.185, 0.075), Vector3(0.032, 0.365, 0.012), RUBBER, Vector3(-2.4, s * 14.0, 0))
		box(body, Vector3(strap_x, 1.385, 0.018), Vector3(0.032, 0.016, 0.125), RUBBER, Vector3(16.0, 0, 0))
		box(body, Vector3(strap_x, 1.245, 0.083), Vector3(0.036, 0.020, 0.008), STEEL, Vector3(-2.4, s * 14.0, 0))
	# Neck and collar.
	disc(body, Vector3(0, 1.445, -0.034), 0.072, 0.06, FABRIC, Vector3.ZERO)
	# Head (~1.73 m total standing height to top of cap).
	var head := group(body, "Kepala", Vector3(0, 1.575, -0.055))
	head.rotation.x = -0.34
	var skin := "96563a"
	oval(head, Vector3.ZERO, Vector3(0.094, 0.118, 0.102), skin)
	oval(head, Vector3(0, 0.025, 0.028), Vector3(0.098, 0.102, 0.094), "281e1c")
	oval(head, Vector3(0, -0.015, -0.096), Vector3(0.019, 0.026, 0.020), skin)
	# Workshop cap, visor, safety glasses and ear protectors.
	oval(head, Vector3(0, 0.052, 0), Vector3(0.106, 0.080, 0.116), SLEEVE)
	oval(head, Vector3(0, 0.039, -0.102), Vector3(0.101, 0.008, 0.078), FABRIC)
	oval(head, Vector3(0, 0.010, -0.078), Vector3(0.089, 0.025, 0.039), RUBBER)
	for s in [-1, 1]:
		box(head, Vector3(s * 0.086, 0.011, -0.038), Vector3(0.010, 0.013, 0.098), RUBBER)
		for i in range(3):
			disc(head, Vector3(s * (0.094 + 0.0125 * i), 0.004, 0.005), 0.050 - 0.007 * i, 0.017, [RUBBER, TRIM, INK][i], Vector3(0, 0, 90))
		rim(head, Vector3(s * 0.128, 0.004, 0.005), 0.025, 0.0025, FABRIC, Vector3(0, 0, 90))
	disc(head, Vector3(0, 0.130, 0), 0.013, 0.010, TRIM, Vector3.ZERO)
	# Left arm braces cleanly on top of workbench surface (local y = 0.88 -> world y = 0.0).
	var l_shoulder := Vector3(-0.195, 1.36, -0.025)
	var l_elbow := Vector3(-0.27, 1.115, -0.115)
	var l_wrist := Vector3(-0.24, 0.914, -0.32)
	limb(body, l_shoulder, l_elbow, 0.044, SLEEVE)
	limb(body, l_elbow, l_wrist, 0.037, SLEEVE)
	disc(body, Vector3(-0.24, 0.910, -0.32), 0.031, 0.036, RUBBER)
	rim(body, Vector3(-0.24, 0.913, -0.305), 0.035, 0.0035, TRIM)
	oval(body, Vector3(-0.24, 0.900, -0.365), Vector3(0.040, 0.018, 0.046), RUBBER)
	for i in range(4):
		var fx := -0.266 + 0.018 * i
		link(body, Vector3(fx, 0.896, -0.375), Vector3(fx, 0.891, -0.430), 0.009, RUBBER)
	# Right arm driven by 2-bone analytical IK with seamless capsule segments.
	shoulder = group(body, "Bahu", Vector3(0.195, 1.36, -0.025))
	elbow = group(body, "Siku", Vector3(0.265, 1.10, -0.09))
	upper = limb(body, shoulder.position, elbow.position, 0.044, SLEEVE)
	forearm = limb(body, elbow.position, Vector3(0.16, 0.97, -0.26), 0.037, SLEEVE)
	add_finish(12.0)
	body.hide()

func span(node: MeshInstance3D, a: Vector3, b: Vector3, width: float) -> void:
	var dir := b - a
	var length := dir.length()
	if length < 0.0001:
		return
	node.position = (a + b) * 0.5
	node.quaternion = Quaternion(Vector3.UP, dir / length)
	var cap := node.mesh as CapsuleMesh
	if cap:
		cap.radius = width
		cap.height = maxf(length + width * 2.0, width * 2.02)
		node.scale = Vector3.ONE
	else:
		node.scale = Vector3(width, length * 0.5 + width * 0.45, width)

func connect_arm() -> void:
	if not body or not body.visible:
		return
	var wrist: Vector3 = body.to_local((pinch if index == 2 else palm).get_node("Manset").global_position)
	var origin: Vector3 = shoulder.position
	var to_wrist := wrist - origin
	var max_reach := UPPER_LEN + FOREARM_LEN - 0.004
	var dist := clampf(to_wrist.length(), 0.08, max_reach)
	var dir := to_wrist.normalized() if to_wrist.length_squared() > 0.00001 else Vector3.DOWN
	var a := (UPPER_LEN * UPPER_LEN - FOREARM_LEN * FOREARM_LEN + dist * dist) / (2.0 * dist)
	var h := sqrt(maxf(0.0, UPPER_LEN * UPPER_LEN - a * a))
	var pole := Vector3(0.68, -0.58, 0.44)
	var bend := pole - dir * pole.dot(dir)
	bend = bend.normalized() if bend.length_squared() > 0.0001 else Vector3.RIGHT
	var joint := origin + dir * a + bend * h
	# Keep elbow comfortably above the tabletop surface (local y = 0.88).
	joint.y = maxf(joint.y, 0.945)
	elbow.position = joint
	span(upper, origin, joint, 0.044)
	span(forearm, joint, wrist, 0.037)
