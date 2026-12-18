extends "res://game/parts.gd"

var pieces: Array[Node3D] = []

func _ready() -> void:
	position.y = 1.11
	movement()
	disc(self,Vector3.ZERO,0.90,0.56,TEAL)
	rim(self,Vector3(0,0,-0.24),0.86,0.055,TEAL)
	rim(self,Vector3(0,0,0.26),0.87,0.048,TEAL)
	disc(self,Vector3(0,0,0.29),0.81,0.05,INK)
	for s in [-1,1]:
		var foot := group(self,"Kaki",Vector3(s*0.46,-0.915,0))
		foot.rotation_degrees.z = s*20
		disc(foot,Vector3.ZERO,0.075,0.35,BRASS,Vector3.ZERO)
		disc(foot,Vector3(0,-0.17,0),0.09,0.035,INK,Vector3.ZERO)
		var bell := group(self,"Bel",Vector3(s*0.56,0.85,0))
		bell.rotation_degrees.z = -s*31
		disc(bell,Vector3(0,0.01,0),0.045,0.66,BRASS,Vector3.ZERO)
		dome(bell,Vector3.ZERO,0.38,0.30,TEAL)
		rim(bell,Vector3.ZERO,0.38,0.024,BRASS,Vector3.ZERO)
		disc(bell,Vector3(0,0.32,0),0.07,0.06,BRASS,Vector3.ZERO)
		pieces.append(screw(Vector3(s*0.61,0.50,0.44),0.066))
	disc(self,Vector3(0,1,0),0.026,0.26,STEEL,Vector3.ZERO)
	disc(self,Vector3(0,1.12,0),0.072,0.24,BRASS,Vector3(0,0,90))
	gear(Vector3(-0.26,0.03,0.33),0.34)
	gear(Vector3(0.31,0.16,0.33),0.23)
	gear(Vector3(0.23,-0.31,0.33),0.21)
	var dial := group(self,"MukaJam",Vector3(0,0,0.406))
	pieces.append(dial)
	pieces.append(screw(Vector3(-0.26,0.03,0.369),0.045))
	disc(dial,Vector3.ZERO,0.84,0.038,BRASS)
	for s in [-1,1]:
		disc(dial,Vector3(s*0.61,0.50,0.02),0.038,0.004,INK)
	disc(dial,Vector3(0,0,0.02),0.725,0.022,IVORY)
	rim(dial,Vector3(0,0,0.03),0.726,0.012,INK)
	for i in range(60):
		var mark := group(dial,"Indeks",Vector3.ZERO)
		mark.rotation.z = -TAU*i/60
		var major := i%5==0
		box(mark,Vector3(0,0.661,0.034),Vector3(0.017 if major else 0.007,0.067 if major else 0.029,0.005),INK)
		if major:
			var num := Label3D.new()
			dial.add_child(num)
			num.text = str(12 if not i else i/5)
			num.font = preload("res://assets/BarlowCondensed-Bold.ttf")
			num.font_size = 72
			num.pixel_size = 0.0028
			num.outline_size = 0
			num.modulate = Color(INK)
			num.position = mark.transform.basis.y*0.53+Vector3(0,0,0.04)
	for hand in [[54,0.35,0.044,INK],[-59,0.445,0.031,INK],[-163,0.455,0.012,RED]]:
		var pivot := group(dial,"Jarum",Vector3(0,0,0.063 if hand[3]==RED else 0.05))
		pivot.rotation_degrees.z = hand[0]
		box(pivot,Vector3(0,hand[1]/2.0-0.055,0),Vector3(hand[2],hand[1]+0.11,0.01),hand[3])
	disc(dial,Vector3(0,0,0.08),0.054,0.034,BRASS)
	add_finish()

func screw(pos: Vector3, radius: float) -> Node3D:
	var node := group(self,"Sekrup",pos)
	disc(node,Vector3(0,0,-0.046),radius*0.48,0.10,STEEL)
	disc(node,Vector3.ZERO,radius,0.026,STEEL)
	rim(node,Vector3(0,0,0.008),radius*0.91,0.005,STEEL)
	for i in range(6):
		rim(node,Vector3(0,0,-0.02-0.013*i),radius*0.49,0.004,STEEL)
	for a in [0,90]:
		box(node,Vector3(0,0,0.014),Vector3(radius*1.4,radius*0.28,0.003),INK,Vector3(0,0,a))
	return node

func gear(pos: Vector3, radius: float) -> void:
	var wheel := group(self,"RodaGigi",pos)
	rim(wheel,Vector3.ZERO,radius*0.88,0.026,BRASS)
	disc(wheel,Vector3.ZERO,0.086,0.042,BRASS)
	for i in range(24):
		var tooth := group(wheel,"Gigi",Vector3.ZERO)
		tooth.rotation.z = TAU*i/24
		box(tooth,Vector3(0,radius,0),Vector3(0.032,0.048,0.032),BRASS)
		if i%4==0:
			box(tooth,Vector3(0,radius*0.42,0),Vector3(0.045,radius*0.84,0.024),BRASS)

func fastener(parent: Node3D, p: Vector3, r: float) -> void:
	disc(parent,p,r,0.014,STEEL)
	box(parent,p+Vector3(0,0,0.008),Vector3(1.6*r,0.008,0.002),INK,Vector3(0,0,37))

func spring(parent: Node3D, p: Vector3, radius: float) -> void:
	# Flat spiral ribbon on a winding arbor.
	var strip := ImmediateMesh.new()
	strip.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(281):
		var u := float(i)/280
		var v := Vector3(cos(u*TAU*7),sin(u*TAU*7),0)
		strip.surface_set_normal(Vector3.BACK)
		strip.surface_add_vertex(v*(0.018+u*radius))
		strip.surface_add_vertex(v*(0.025+u*radius))
	strip.surface_end()
	var coil := part(parent,strip,p,STEEL)
	var metal: StandardMaterial3D = surfaces[STEEL].duplicate()
	metal.cull_mode = BaseMaterial3D.CULL_DISABLED
	coil.material_override = metal

func movement() -> void:
	var plate := group(self,"Kaliber",Vector3(0,0,0.304))
	disc(plate,Vector3.ZERO,0.789,0.008,"62503b")
	disc(plate,Vector3(0,0,0.005),0.706,0.004,"344049")
	for r in [0.694,0.726,0.781]:
		rim(plate,Vector3(0,0,0.006),r,0.007,BRASS)
	for i in range(12):
		var pos := Vector3(cos(i*PI/6),sin(i*PI/6),0)
		disc(plate,pos*0.748+Vector3(0,0,0.008),0.023,0.005,INK)
		fastener(plate,pos*0.748+Vector3(0,0,0.01),0.018)
	for center in [Vector3(-0.26,0.03,0),Vector3(0.31,0.16,0),Vector3(0.23,-0.31,0)]:
		disc(plate,center+Vector3(0,0,0.01),0.125,0.009,"9e643f")
		disc(plate,center+Vector3(0,0,0.033),0.047,0.039,STEEL)
		rim(plate,center+Vector3(0,0,0.045),0.064,0.007,INK)
		disc(plate,center+Vector3(0,0,0.054),0.025,0.005,INK)
		if center.x > 0:
			fastener(plate,center+Vector3(0,0,0.053),0.03)
	for entry in [[0.015,0.475,0.176],[-0.215,-0.455,0.154],[0.57,-0.09,0.074]]:
		var hub := Vector3(entry[0],entry[1],0.019)
		var r: float = entry[2]
		disc(plate,hub,r,0.01,INK)
		rim(plate,hub,r,0.014,BRASS)
		spring(plate,hub+Vector3(0,0,0.007),r-0.03)
		fastener(plate,hub+Vector3(0,0,0.02),0.026)
	for row in [[-0.394,0.432,0.32,31],[0.375,0.448,0.27,-41],[0.514,-0.278,0.212,67],[-0.488,-0.314,0.21,55]]:
		var bridge := group(plate,"Jembatan",Vector3(row[0],row[1],0.026))
		bridge.rotation_degrees.z = row[3]
		box(bridge,Vector3.ZERO,Vector3(row[2],0.068,0.019),BRASS)
		box(bridge,Vector3(0,0,0.01),Vector3(row[2]*0.63,0.012,0.002),INK)
		for s in [-1,1]:
			var end := Vector3(row[2]*s*0.5,0,0)
			disc(bridge,end,0.047,0.021,BRASS)
			fastener(bridge,end+Vector3(0,0,0.013),0.026)
	# Rear cover, winding keys, vents and battery hatch.
	var rear := group(self,"TutupBelakang",Vector3(0,0,-0.28))
	rear.rotation.y = PI
	disc(rear,Vector3.ZERO,0.805,0.048,"194c50")
	rim(rear,Vector3(0,0,0.029),0.776,0.014,STEEL)
	for i in range(8):
		var a := TAU*i/8
		fastener(rear,Vector3(cos(a)*0.716,sin(a)*0.716,0.029),0.032)
	for s in [-1,1]:
		var knob := group(rear,"Pemutar",Vector3(0.326*s,0.107,0.04))
		disc(knob,Vector3.ZERO,0.168,0.043,INK)
		rim(knob,Vector3(0,0,0.027),0.141,0.012,BRASS)
		disc(knob,Vector3(0,0,0.067),0.061,0.113,STEEL)
		box(knob,Vector3(0,0,0.119),Vector3(0.269,0.063,0.049),BRASS,Vector3(0,0,31*s))
	for i in range(7):
		box(rear,Vector3((i-3)*0.06,0.476,0.026),Vector3(0.028,0.19-0.02*abs(i-3),0.01),INK)
	box(rear,Vector3(0,-0.355,0.045),Vector3(0.806,0.314,0.048),INK)
	box(rear,Vector3(0,-0.355,0.069),Vector3(0.764,0.276,0.015),TEAL)
	for i in range(4):
		box(rear,Vector3(0,-0.37+0.022*i,0.08),Vector3(0.17,0.01,0.007),INK)
