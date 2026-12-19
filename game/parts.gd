extends Node3D

const STEEL = "bcc6cb"
const BRASS = "e9ae56"
const INK = "18252b"
const TEAL = "147370"
const RED = "b73624"
const IVORY = "fff1cb"
const FRONT = Vector3(90, 0, 0)
var surfaces := {}

func group(parent: Node3D, title: String, pos: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = title
	parent.add_child(node)
	node.position = pos
	return node

func part(parent: Node3D, mesh: Mesh, pos: Vector3, color: String, rot := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	parent.add_child(node)
	node.mesh = mesh
	node.position = pos
	node.rotation_degrees = rot
	if not surfaces.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.metallic = 0.72 if color in [STEEL, BRASS] else 0.12
		mat.roughness = 0.27 if color in [STEEL, BRASS, TEAL, RED] else 0.65
		surfaces[color] = mat
	node.material_override = surfaces[color]
	return node

func box(p: Node3D, pos: Vector3, size: Vector3, color: String, rot := Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(p, mesh, pos, color, rot)

func disc(p: Node3D, pos: Vector3, radius: float, depth: float, color: String, rot := FRONT) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = depth
	mesh.radial_segments = 80 if radius > 0.045 else 32
	mesh.rings = 1
	return part(p, mesh, pos, color, rot)

func rim(p: Node3D, pos: Vector3, radius: float, width: float, color: String, rot := FRONT) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - width
	mesh.outer_radius = radius + width
	mesh.rings = 96 if radius > 0.045 else 32
	mesh.ring_segments = 12
	part(p, mesh, pos, color, rot)

func dome(p: Node3D, pos: Vector3, radius: float, height: float, color: String) -> void:
	var mesh := SphereMesh.new()
	mesh.is_hemisphere = true
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 48
	mesh.rings = 12
	part(p, mesh, pos, color)

# A tileable height map shared by all coated surfaces in this model.
func add_finish(tiling := 18.0) -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.32
	noise.fractal_octaves = 3
	var image := noise.get_seamless_image(128,128)
	image.bump_map_to_normal_map(0.55)
	var grain := ImageTexture.create_from_image(image)
	for key in surfaces:
		var mat: StandardMaterial3D = surfaces[key]
		if mat.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED:
			mat.normal_enabled = true
			mat.normal_texture = grain
			mat.normal_scale = 0.18 if key in [STEEL,BRASS,TEAL] else 0.29
			mat.uv1_triplanar = true
			mat.uv1_scale = Vector3.ONE*tiling
