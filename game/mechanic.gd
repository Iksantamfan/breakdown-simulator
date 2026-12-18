extends "res://game/parts.gd"

# Local +Z runs from the seated bit to the back of the driver.
const RUBBER := "17202a"
const FABRIC := "394856"
const TRIM := "ae5636"
const SLEEVE := "223747"
var tools: Array[Node3D] = []
var palm: Node3D
var pinch: Node3D
var index := 0
var edge := false
var approach := 0.0

func _ready() -> void:
	for i in range(4):
		tools.append(group(self,"Alat",Vector3.ZERO))
	for i in range(2):
		driver(tools[i],i == 1)
	pliers(tools[3])
	palm = group(self,"SarungTangan",Vector3.ZERO)
	grip(palm)
	pinch = group(self,"Jepit",Vector3.ZERO)
	bare_grip(pinch)
	hide()

func oval(root: Node3D, p: Vector3, radii: Vector3, tint: String) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 1
	mesh.height = 2
	mesh.radial_segments = 20
	mesh.rings = 10
	var node := part(root,mesh,p,tint)
	node.scale = radii
	return node

func link(root: Node3D, a: Vector3, b: Vector3, radius: float, tint: String) -> void:
	var node := oval(root,(a+b)/2,Vector3(radius,a.distance_to(b)/2+radius*0.73,radius),tint)
	node.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func driver(root: Node3D, small: bool) -> void:
	var width := 0.009 if small else 0.014
	var accent := "247f88" if small else "ae4228"
	for a in [0,90]:
		box(root,Vector3(0,0,0.025),Vector3(width*4,width,0.05),STEEL,Vector3(0,0,a))
	disc(root,Vector3(0,0,0.268),width*1.9,0.46,STEEL)
	disc(root,Vector3(0,0,0.46),0.044,0.12,INK)
	rim(root,Vector3(0,0,0.415),0.043,0.005,STEEL)
	disc(root,Vector3(0,0,0.525),0.087,0.06,accent)
	disc(root,Vector3(0,0,0.752),0.077,0.42,RUBBER)
	for i in range(8):
		var rib := group(root,"Grip",Vector3.ZERO)
		rib.rotation.z = i*TAU/8
		oval(rib,Vector3(0.073,0,0.752),Vector3(0.009,0.018,0.19),accent)
	oval(root,Vector3(0,0,0.96),Vector3(0.077,0.077,0.045),accent)

func pliers(root: Node3D) -> void:
	for side in [-1,1]:
		var arm := group(root,"Rahang",Vector3.ZERO)
		box(arm,Vector3(0,side*0.036,0.058),Vector3(0.07,0.022,0.116),RUBBER)
		link(arm,Vector3(0,side*0.05,0.01),Vector3(0,0,0.24),0.03,STEEL)
		link(arm,Vector3(0,0,0.24),Vector3(0,-side*0.065,0.415),0.033,STEEL)
		link(arm,Vector3(0,-side*0.065,0.37),Vector3(0,-side*0.08,0.85),0.045,TRIM)
	disc(root,Vector3(0,0,0.24),0.065,0.09,STEEL,Vector3(0,0,90))
	disc(root,Vector3(0,0,0.24),0.029,0.095,INK,Vector3(0,0,90))

func sleeve(root: Node3D, wrist: Vector3) -> void:
	var joint := group(root,"Manset",wrist)
	joint.quaternion = Quaternion(Vector3.BACK,Vector3(0.84,-0.47,0.27).normalized())
	disc(joint,Vector3(0,0,0.06),0.134,0.18,RUBBER)
	for i in range(6):
		rim(joint,Vector3(0,0,0.015+i*0.018),0.134,0.006,FABRIC)
	var sleeve_root := group(joint,"Lengan",Vector3.ZERO)
	var fabric := CylinderMesh.new()
	fabric.top_radius = 0.228
	fabric.bottom_radius = 0.158
	fabric.height = 1.35
	part(sleeve_root,fabric,Vector3(0,0,0.8),SLEEVE,FRONT)
	rim(sleeve_root,Vector3(0,0,0.14),0.154,0.012,TRIM)
	rim(sleeve_root,Vector3(0,0,0.19),0.159,0.006,FABRIC)
	for i in range(4):
		var fold := oval(sleeve_root,Vector3(0,0,0.27+i*0.16),Vector3(0.177+i*0.008,0.174+i*0.009,0.061),SLEEVE)
		fold.rotation.y = 0.24 if i%2 else -0.17

func grip(root: Node3D) -> void:
	sleeve(root,Vector3(0.22,-0.075,0.09))
	oval(root,Vector3(0.13,0,0.005),Vector3(0.129,0.149,0.2),FABRIC)
	oval(root,Vector3(0.115,-0.037,0.03),Vector3(0.12,0.125,0.17),RUBBER)
	for i in range(4):
		var z := -0.129+i*0.086
		var r := 0.046-i*0.002
		link(root,Vector3(0.137,0.069,z),Vector3(-0.035,0.116,z),r,FABRIC)
		link(root,Vector3(-0.035,0.116,z),Vector3(-0.111,0.033,z),r,FABRIC)
		link(root,Vector3(-0.111,0.033,z),Vector3(-0.079,-0.056,z),r,RUBBER)
		oval(root,Vector3(-0.06,0.114,z),Vector3(0.046,0.023,r*0.78),RUBBER)
	link(root,Vector3(0.14,-0.08,0.12),Vector3(-0.058,-0.108,-0.074),0.064,FABRIC)
	link(root,Vector3(-0.058,-0.108,-0.074),Vector3(-0.109,-0.04,-0.153),0.053,RUBBER)

func bare_grip(root: Node3D) -> void:
	sleeve(root,Vector3(0.30,-0.055,0.075))
	oval(root,Vector3(0.208,0,0.06),Vector3(0.149,0.19,0.105),FABRIC)
	for i in range(4):
		var y := 0.124-i*0.082
		link(root,Vector3(0.19,y,0.028),Vector3(0.10,y,-0.05),0.044,FABRIC)
		link(root,Vector3(0.10,y,-0.05),Vector3(-0.014,y,-0.065),0.04,RUBBER)
	link(root,Vector3(0.192,-0.09,0.096),Vector3(0.07,-0.04,0.114),0.067,FABRIC)
	link(root,Vector3(0.07,-0.04,0.114),Vector3(-0.05,0.02,0.074),0.052,RUBBER)

func equip(tool: int, dial: bool) -> void:
	index = tool
	edge = dial
	for i in range(tools.size()):
		tools[i].visible = i == index
	pinch.visible = tool == 2
	palm.visible = not pinch.visible
	palm.position.z = 0.634 if tool == 3 else 0.757
	show()

func follow(piece: Transform3D, angle: float) -> void:
	var basis_at_grip := piece.basis if edge else piece.basis*Basis(Vector3.BACK,-angle)
	var anchor := Vector3(0.81,0,0) if edge else Vector3(0,0,0.013)
	global_transform = Transform3D(basis_at_grip,piece*anchor)
	if index == 3 and edge:
		rotate_object_local(Vector3.UP,PI/2)
		rotate_object_local(Vector3.BACK,-PI/2)
		translate_object_local(Vector3(0,0,-0.042))
	translate_object_local(Vector3(0,0,approach))
	tools[index].rotation.z = angle
	# Limit wrist travel as the handle rolls through the fingers.
	palm.rotation.z = 0.29*sin(angle*2)

var body: Node3D
var shoulder: Node3D
var upper: MeshInstance3D
var forearm: MeshInstance3D
var elbow: MeshInstance3D

func make_body(parent: Node3D) -> void:
	body = group(parent,"Mekanik",Vector3(1.02,0,1.85))
	body.rotation.y = 0.48
	oval(body,Vector3(0,0.91,0),Vector3(0.56,0.94,0.365),SLEEVE)
	oval(body,Vector3(0,1.48,-0.03),Vector3(0.69,0.39,0.39),SLEEVE)
	for side in [-1,1]:
		link(body,Vector3(side*0.35,1.66,-0.13),Vector3(side*0.33,1.09,0.32),0.074,RUBBER)
		box(body,Vector3(side*0.34,1.28,0.322),Vector3(0.11,0.086,0.035),STEEL)
		oval(body,Vector3(0.33*side,0.15,0),Vector3(0.245,0.73,0.31),RUBBER)
	disc(body,Vector3(0,1.79,-0.075),0.244,0.19,FABRIC,Vector3.ZERO)
	var head := group(body,"Kepala",Vector3(0,2.105,-0.173))
	head.rotation.x = -0.28
	var skin := "96563a"
	oval(head,Vector3.ZERO,Vector3(0.306,0.391,0.334),skin)
	oval(head,Vector3(0,0.08,0.088),Vector3(0.32,0.338,0.302),"281e1c")
	oval(head,Vector3(0,-0.05,-0.314),Vector3(0.06,0.084,0.065),skin)
	oval(head,Vector3(0,0.168,0),Vector3(0.349,0.264,0.383),SLEEVE)
	oval(head,Vector3(0,0.129,-0.335),Vector3(0.333,0.026,0.259),FABRIC)
	oval(head,Vector3(0,0.032,-0.258),Vector3(0.294,0.083,0.127),RUBBER)
	for s in [-1,1]:
		box(head,Vector3(s*0.282,0.036,-0.125),Vector3(0.033,0.041,0.32),RUBBER)
		for i in range(3):
			disc(head,Vector3(s*(0.306+0.041*i),0.012,0.016),0.166-0.024*i,0.055,[RUBBER,TRIM,INK][i],Vector3(0,0,90))
		rim(head,Vector3(s*0.42,0.012,0.016),0.082,0.008,FABRIC,Vector3(0,0,90))
	disc(head,Vector3(0,0.424,0),0.041,0.032,TRIM,Vector3.ZERO)
	# Left arm braces against the work surface.
	link(body,Vector3(-0.53,1.51,0),Vector3(-0.63,0.76,-0.25),0.19,SLEEVE)
	link(body,Vector3(-0.63,0.76,-0.25),Vector3(-0.84,0.204,-0.77),0.156,FABRIC)
	oval(body,Vector3(-0.84,0.155,-0.86),Vector3(0.15,0.104,0.176),RUBBER)
	for i in range(4):
		link(body,Vector3(-0.94+0.067*i,0.142,-0.88),Vector3(-0.94+0.067*i,0.079,-1.14),0.039,RUBBER)
	shoulder = group(body,"Bahu",Vector3(0.53,1.48,-0.055))
	upper = oval(body,Vector3.ZERO,Vector3.ONE,SLEEVE)
	elbow = oval(body,Vector3.ZERO,Vector3.ONE*0.178,FABRIC)
	forearm = oval(body,Vector3.ZERO,Vector3.ONE,SLEEVE)
	body.hide()

func span(node: Node3D, a: Vector3, b: Vector3, width: float) -> void:
	node.position = (a+b)*0.5
	node.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
	node.scale = Vector3(width,a.distance_to(b)*0.5+0.085,width)

func connect_arm() -> void:
	if not body.visible:
		return
	var wrist: Vector3 = body.to_local((pinch if index == 2 else palm).get_node("Manset").global_position)
	var joint := (shoulder.position+wrist)*0.5+Vector3(0.18,-0.36,0.16)
	elbow.position = joint
	span(upper,shoulder.position,joint,0.201)
	span(forearm,joint,wrist,0.16)
