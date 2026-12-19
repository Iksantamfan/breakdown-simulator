extends TextureRect

# Satu foto ortografis dari komponen di baki. Kamera pemain tidak berpindah.
var view := SubViewport.new()
var lens := Camera3D.new()
var subject: Node3D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.size = Vector2i(486, 274)
	view.own_world_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(view)
	view.add_child(lens)
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.near = 0.001
	lens.far = 5.0
	for yaw in [-32, 65]:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = Vector3(-32, yaw, 0)
		lamp.light_energy = 1.6 if yaw < 0 else 0.75
		view.add_child(lamp)
	texture = view.get_texture()
	expand_mode = EXPAND_IGNORE_SIZE
	position = Vector2(18, 30)
	size = Vector2(243, 137)

func clear() -> void:
	if subject:
		subject.queue_free()
		subject = null

func inspect(piece: Node3D, damage: Node3D) -> void:
	clear()
	subject = Node3D.new()
	view.add_child(subject)
	var local := piece.global_transform.affine_inverse()
	for mesh in piece.find_children("*", "MeshInstance3D", true, false):
		var copy := MeshInstance3D.new()
		copy.mesh = mesh.mesh
		copy.material_override = mesh.material_override
		copy.transform = local * mesh.global_transform
		subject.add_child(copy)
	var focus := damage.position
	lens.size = maxf(0.005, damage.scale.x * 0.12)
	lens.position = focus + Vector3(0.16, 0.22, 1.0)
	lens.look_at(focus)
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
