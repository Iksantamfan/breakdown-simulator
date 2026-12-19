extends "res://game/parts.gd"

# Physical 3D Customer character (~1.70 m human metric scale).
# Walks in from the left workshop entrance to the counter behind the workbench (clear of z = -0.42),
# waits with subtle idle animation & parcel, reacts on completion or failure, and walks back out.

signal arrived_at_counter
signal departed(succeeded: bool)

enum State { HIDDEN, ENTERING, WAITING, REACTING, LEAVING }

const FLOOR_Y := -0.88
const ENTER_POS := Vector3(-2.22, FLOOR_Y, -0.94)
const COUNTER_POS := Vector3(-0.46, FLOOR_Y, -0.94)
const EXIT_POS := Vector3(-2.22, FLOOR_Y, -0.94)
# Slot 2 (aktif di Bengkel Lv. 3+): berdiri di konter sebelah kanan dan memakai pintu kanan.
# Slot 3 (aktif di Markas Breakdown Lv. 5): antrean VIP di sebelah kiri konter.
const COUNTER_POS_2 := Vector3(0.14, FLOOR_Y, -0.94)
const ENTER_POS_2 := Vector3(1.40, FLOOR_Y, -0.94)
const COUNTER_POS_3 := Vector3(-0.98, FLOOR_Y, -0.94)
const ENTER_POS_3 := Vector3(-2.22, FLOOR_Y, -0.94)
const WALK_SPEED := 1.05

# Distinct clothing & appearance presets per customer index:
# [jacket, pants, shirt, skin, hair, parcel]
const PALETTES := [
	["7c4a32", "2a3542", "d9d4c7", "a46b4b", "231d1a", "8f6d4a"], # Pak Budi (brown jacket)
	["8c3743", "2b2d38", "efe7d8", "b57c5a", "1e1817", "60757d"], # Ibu Sari (burgundy coat)
	["2e615c", "262f36", "e0e6e4", "9d6446", "1a1716", "9a734c"], # Mas Dito (teal casual jacket)
	["3e4f69", "242830", "dce2e8", "8f593c", "3a3634", "7c5c3e"], # Pak Hendra (slate blazer)
	["8f6530", "2f343d", "f2eadb", "b8815e", "261d19", "4e6b66"], # Mbak Rina (ochre cardigan)
	["4b3c5e", "262a33", "e8e2d5", "9e6748", "1d1919", "8a623c"]  # Pak Arman (plum workshop coat)
]

var impatient := false
var state := State.HIDDEN
var customer_name := ""
var palette_idx := 0
var walk_phase := 0.0
var idle_time := 0.0
var react_timer := 0.0
var react_success := true
var current_yaw := PI * 0.5
var target_yaw := PI * 0.5
var slot_index := 0
var home_pos := COUNTER_POS
var exit_pos := EXIT_POS
var start_delay := 0.0

var rig_root: Node3D
var torso_pivot: Node3D
var head_pivot: Node3D
var mouth: MeshInstance3D
var left_hip: Node3D
var right_hip: Node3D
var left_knee: Node3D
var right_knee: Node3D
var left_shoulder: Node3D
var right_shoulder: Node3D
var parcel: Node3D

static func counter_for(slot: int) -> Vector3:
	if slot <= 0:
		return COUNTER_POS
	if slot == 1:
		return COUNTER_POS_2
	if slot == 3:
		return Vector3(0.73, FLOOR_Y, -0.94)
	return COUNTER_POS_3

static func entry_for(slot: int) -> Vector3:
	if slot <= 0:
		return ENTER_POS
	if slot == 1:
		return ENTER_POS_2
	if slot == 3:
		return ENTER_POS_2
	return ENTER_POS_3

func _ready() -> void:
	position = ENTER_POS
	visible = false
	_rebuild_mesh(0)

func oval(root: Node3D, p: Vector3, radii: Vector3, tint: String) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 18
	mesh.rings = 10
	var node := part(root, mesh, p, tint)
	node.scale = radii
	return node

func limb(root: Node3D, a: Vector3, b: Vector3, radius: float, tint: String) -> MeshInstance3D:
	var dir := b - a
	var length := dir.length()
	var cap := CapsuleMesh.new()
	cap.radius = radius
	cap.height = maxf(length + radius * 2.0, radius * 2.02)
	cap.radial_segments = 18
	cap.rings = 6
	var node := part(root, cap, (a + b) * 0.5, tint)
	if length >= 0.0001:
		node.quaternion = Quaternion(Vector3.UP, dir / length)
	return node

func _rebuild_mesh(p_idx: int) -> void:
	palette_idx = p_idx % PALETTES.size()
	if rig_root:
		remove_child(rig_root)
		rig_root.queue_free()
	surfaces.clear()
	var pal: Array = PALETTES[palette_idx]
	var col_jacket: String = pal[0]
	var col_pants: String = pal[1]
	var col_shirt: String = pal[2]
	var col_skin: String = pal[3]
	var col_hair: String = pal[4]
	var col_parcel: String = pal[5]

	# Local +Z faces forward (toward the workbench & mechanic when yaw = 0).
	# Total height: foot bottom at y = 0.00 -> top of hair at y = 1.70 m.
	rig_root = group(self, "PelangganRig", Vector3.ZERO)

	# Articulated Legs (hips at y = 0.86, knees at -0.40, soles resting at y = 0.00)
	left_hip = group(rig_root, "PinggulKiri", Vector3(-0.098, 0.86, 0.0))
	right_hip = group(rig_root, "PinggulKanan", Vector3(0.098, 0.86, 0.0))
	for pair in [[left_hip, true], [right_hip, false]]:
		var hip: Node3D = pair[0]
		var is_left: bool = pair[1]
		limb(hip, Vector3(0, 0.0, 0), Vector3(0, -0.40, 0), 0.062, col_pants)
		var knee := group(hip, "LututKiri" if is_left else "LututKanan", Vector3(0, -0.40, 0))
		limb(knee, Vector3(0, 0.0, 0), Vector3(0, -0.39, 0), 0.047, col_pants)
		# Shoe resting flush on local y = -0.46 relative to knee -> 0.86 - 0.40 - 0.46 = 0.00!
		box(knee, Vector3(0, -0.446, 0.028), Vector3(0.092, 0.028, 0.225), INK)
		box(knee, Vector3(0, -0.412, 0.016), Vector3(0.084, 0.046, 0.185), "3b2f2a")
		oval(knee, Vector3(0, -0.418, 0.098), Vector3(0.042, 0.028, 0.044), "3b2f2a")
		if is_left:
			left_knee = knee
		else:
			right_knee = knee

	# Pelvis & Upper Body Torso (pivots subtly with breathing / stride bob)
	torso_pivot = group(rig_root, "BadanPelanggan", Vector3(0, 0.86, 0))
	var pelv_mesh := CylinderMesh.new()
	pelv_mesh.top_radius = 0.148
	pelv_mesh.bottom_radius = 0.154
	pelv_mesh.height = 0.16
	pelv_mesh.radial_segments = 28
	var pelv := part(torso_pivot, pelv_mesh, Vector3(0, 0.03, 0), col_pants)
	pelv.scale = Vector3(1.0, 1.0, 0.66)
	# Belt
	var belt_mesh := CylinderMesh.new()
	belt_mesh.top_radius = 0.152
	belt_mesh.bottom_radius = 0.152
	belt_mesh.height = 0.034
	belt_mesh.radial_segments = 28
	var belt := part(torso_pivot, belt_mesh, Vector3(0, 0.115, 0), INK)
	belt.scale = Vector3(1.0, 1.0, 0.67)
	# Jacket torso + inner shirt collar
	var torso_mesh := CylinderMesh.new()
	torso_mesh.top_radius = 0.184
	torso_mesh.bottom_radius = 0.150
	torso_mesh.height = 0.39
	torso_mesh.radial_segments = 28
	var jacket := part(torso_pivot, torso_mesh, Vector3(0, 0.315, 0), col_jacket)
	jacket.scale = Vector3(1.0, 1.0, 0.64)
	oval(torso_pivot, Vector3(0, 0.49, 0), Vector3(0.194, 0.084, 0.114), col_jacket)
	# Front open shirt placket & lapels for realistic silhouette
	box(torso_pivot, Vector3(0, 0.33, 0.096), Vector3(0.068, 0.34, 0.022), col_shirt)
	for sx in [-1, 1]:
		box(torso_pivot, Vector3(sx * 0.054, 0.41, 0.100), Vector3(0.038, 0.16, 0.018), col_jacket, Vector3(0, 0, -sx * 12))
	# Neck & Head (center at 0.86 + 0.70 = 1.56 m; top of hair = 1.70 m!)
	disc(torso_pivot, Vector3(0, 0.56, 0.005), 0.056, 0.075, col_skin, Vector3.ZERO)
	head_pivot = group(torso_pivot, "KepalaPelanggan", Vector3(0, 0.70, 0.010))
	oval(head_pivot, Vector3.ZERO, Vector3(0.090, 0.114, 0.098), col_skin)
	# Hair cap (top reaches local +0.14 -> world y = 0.86 + 0.70 + 0.14 = 1.70 m)
	oval(head_pivot, Vector3(0, 0.044, -0.012), Vector3(0.096, 0.096, 0.102), col_hair)
	# Nose & subtle eyes facing +Z
	oval(head_pivot, Vector3(0, -0.008, 0.094), Vector3(0.016, 0.022, 0.018), col_skin)
	for sx in [-1, 1]:
		oval(head_pivot, Vector3(sx * 0.034, 0.018, 0.086), Vector3(0.011, 0.009, 0.008), INK)
		box(head_pivot, Vector3(sx * 0.034, 0.036, 0.088), Vector3(0.028, 0.006, 0.006), col_hair)
		oval(head_pivot, Vector3(sx * 0.090, 0.0, -0.005), Vector3(0.014, 0.024, 0.016), col_skin)

	mouth = box(head_pivot, Vector3(0, -0.042, 0.091), Vector3(0.036, 0.005, 0.005), "623827")
	if palette_idx in [0, 3]:
		box(head_pivot, Vector3(0, 0.018, 0.105), Vector3(0.029, 0.005, 0.004), INK)
		for side in [-1, 1]:
			rim(head_pivot, Vector3(side * 0.035, 0.018, 0.104), 0.026, 0.0035, INK)
	elif palette_idx in [1, 4]:
		oval(head_pivot, Vector3(0, 0.064, -0.098), Vector3(0.062, 0.066, 0.065), col_hair)
		for side in [-1, 1]:
			oval(head_pivot, Vector3(side * 0.083, 0.014, -0.024), Vector3(0.022, 0.111, 0.057), col_hair)
	else:
		disc(head_pivot, Vector3(0, 0.079, 0), 0.106, 0.044, col_jacket, Vector3.ZERO)
		oval(head_pivot, Vector3(0, 0.06, 0.087), Vector3(0.091, 0.008, 0.080), col_jacket)
	# Articulated Arms (shoulders at y = 0.86 + 0.48 = 1.34 m; forearms angle inward to hold parcel sides!)
	left_shoulder = group(torso_pivot, "BahuKiri", Vector3(-0.195, 0.48, 0.0))
	right_shoulder = group(torso_pivot, "BahuKanan", Vector3(0.195, 0.48, 0.0))
	for pair in [[left_shoulder, -1], [right_shoulder, 1]]:
		var sh: Node3D = pair[0]
		var s: float = pair[1]
		limb(sh, Vector3(0, 0, 0), Vector3(s * 0.01, -0.25, 0.02), 0.042, col_jacket)
		limb(sh, Vector3(s * 0.01, -0.25, 0.02), Vector3(-s * 0.068, -0.42, 0.14), 0.035, col_jacket)
		oval(sh, Vector3(-s * 0.080, -0.44, 0.17), Vector3(0.032, 0.036, 0.030), col_skin)

	# Small repair parcel carried securely between both hands in front of waist (clear of bench!)
	parcel = group(torso_pivot, "PaketPelanggan", Vector3(0, 0.17, 0.21))
	box(parcel, Vector3.ZERO, Vector3(0.22, 0.13, 0.15), col_parcel)
	box(parcel, Vector3(0, 0.002, 0), Vector3(0.224, 0.022, 0.154), IVORY)
	box(parcel, Vector3(0, 0.067, 0), Vector3(0.09, 0.006, 0.06), TEAL)
	add_finish(14.0)

func arrive(cname: String, index := 0, slot := 0, delay := 0.0) -> void:
	impatient = false
	customer_name = cname
	_rebuild_mesh(index)
	slot_index = slot
	home_pos = counter_for(slot)
	exit_pos = entry_for(slot)
	position = exit_pos
	start_delay = delay
	var walk_dir := home_pos - position
	current_yaw = atan2(walk_dir.x, walk_dir.z)
	target_yaw = current_yaw
	rotation.y = current_yaw
	walk_phase = 0.0
	idle_time = 0.0
	state = State.ENTERING
	if parcel:
		parcel.visible = true
	visible = delay <= 0.0
	_apply_pose(0.0)

# Pindah ke slot lain (misalnya slot 2 maju ke konter saat slot 1 selesai).
func move_to(slot: int) -> void:
	slot_index = slot
	home_pos = counter_for(slot)
	exit_pos = entry_for(slot)
	if state == State.WAITING:
		state = State.ENTERING
		walk_phase = 0.0

func snap_to_counter(cname: String, index := 0, slot := 0) -> void:
	impatient = false
	customer_name = cname
	_rebuild_mesh(index)
	slot_index = slot
	home_pos = counter_for(slot)
	exit_pos = entry_for(slot)
	start_delay = 0.0
	position = home_pos
	current_yaw = 0.0
	target_yaw = 0.0
	rotation.y = 0.0
	walk_phase = 0.0
	idle_time = 0.0
	state = State.WAITING
	if parcel:
		parcel.visible = true
	visible = true
	_apply_pose(0.0)

func leave(succeeded: bool) -> void:
	if state == State.HIDDEN or state == State.LEAVING:
		return
	react_success = succeeded
	react_timer = 0.55
	state = State.REACTING
	if parcel:
		parcel.visible = true

func hide_customer() -> void:
	state = State.HIDDEN
	visible = false

func is_at_counter() -> bool:
	return state == State.WAITING

func is_active() -> bool:
	return state != State.HIDDEN

func _process(delta: float) -> void:
	if state == State.HIDDEN:
		return
	if state == State.ENTERING:
		if start_delay > 0.0:
			start_delay -= delta
			if start_delay > 0.0:
				return
			visible = true
		var to_target := home_pos - position
		var dist := to_target.length()
		var step := WALK_SPEED * delta
		if dist <= step + 0.01:
			position = home_pos
			target_yaw = 0.0
			state = State.WAITING
			walk_phase = 0.0
			arrived_at_counter.emit()
		else:
			position += (to_target / dist) * step
			target_yaw = atan2(to_target.x, to_target.z)
			walk_phase += delta * WALK_SPEED * 5.8
	elif state == State.WAITING:
		target_yaw = 0.0
		idle_time += delta
	elif state == State.REACTING:
		target_yaw = 0.0
		react_timer -= delta
		if react_timer <= 0.0:
			state = State.LEAVING
			target_yaw = atan2(exit_pos.x - position.x, 1.0)
	elif state == State.LEAVING:
		var to_exit := exit_pos - position
		var dist := to_exit.length()
		var step := WALK_SPEED * delta
		if dist <= step + 0.01:
			position = exit_pos
			state = State.HIDDEN
			visible = false
			departed.emit(react_success)
			return
		else:
			position += (to_exit / dist) * step
			target_yaw = atan2(to_exit.x, to_exit.z)
			walk_phase += delta * WALK_SPEED * 5.8
	# Smooth yaw turn toward movement / counter facing direction
	var turn_t := 1.0 - exp(-9.5 * delta)
	current_yaw = lerp_angle(current_yaw, target_yaw, turn_t)
	rotation.y = current_yaw
	_apply_pose(delta)

func _apply_pose(_delta: float) -> void:
	if not torso_pivot:
		return
	var walking := state == State.ENTERING or state == State.LEAVING
	if walking:
		var stride := sin(walk_phase)
		left_hip.rotation.x = stride * 0.42
		right_hip.rotation.x = -stride * 0.42
		left_knee.rotation.x = maxf(0.0, -stride) * 0.48
		right_knee.rotation.x = maxf(0.0, stride) * 0.48
		# Arms cradle parcel smoothly with light stride counter-bob
		left_shoulder.rotation.x = -0.52 - stride * 0.08
		right_shoulder.rotation.x = -0.52 + stride * 0.08
		torso_pivot.position.y = 0.86 + absf(stride) * 0.024
		torso_pivot.rotation.y = stride * 0.05
		head_pivot.rotation.x = 0.04
		head_pivot.rotation.y = 0.0
	elif state == State.REACTING:
		left_hip.rotation.x = 0.0
		right_hip.rotation.x = 0.0
		left_knee.rotation.x = 0.0
		right_knee.rotation.x = 0.0
		left_shoulder.rotation.x = -0.50
		right_shoulder.rotation.x = -0.50 if not react_success else -0.82
		torso_pivot.position.y = 0.86
		torso_pivot.rotation.y = 0.0
		if react_success:
			# Happy nod
			head_pivot.rotation.x = sin(react_timer * 18.0) * 0.22
			head_pivot.rotation.y = 0.0
		else:
			# Disappointed head shake
			head_pivot.rotation.x = 0.14
			head_pivot.rotation.y = sin(react_timer * 20.0) * 0.28
	else:
		# WAITING: relaxed stance facing mechanic across the bench
		mouth.scale.y = 1.0 + maxf(0.0, sin(idle_time * 19.0)) * 1.9 if idle_time < 1.6 else 1.0
		left_hip.rotation.x = 0.0
		right_hip.rotation.x = 0.0
		left_knee.rotation.x = 0.0
		right_knee.rotation.x = 0.0
		left_shoulder.rotation.x = -0.56
		right_shoulder.rotation.x = -0.56
		torso_pivot.position.y = 0.86 + sin(idle_time * 2.1) * 0.006
		torso_pivot.rotation.y = sin(idle_time * 0.7) * 0.03
		head_pivot.rotation.x = 0.08 + sin(idle_time * 1.4) * 0.03
		head_pivot.rotation.y = sin(idle_time * 0.9) * 0.12
		if impatient:
			head_pivot.rotation.y += sin(idle_time * 3.5) * 0.42
			right_hip.rotation.x = absf(sin(idle_time * 6.0)) * 0.09
