extends "res://game/parts.gd"

var pieces: Array[Node3D] = []

func _ready() -> void:
	position.y = 1.11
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
		pieces.append(screw(Vector3(s*0.61,0.50,0.407),0.066))
	disc(self,Vector3(0,1,0),0.026,0.26,STEEL,Vector3.ZERO)
	disc(self,Vector3(0,1.12,0),0.072,0.24,BRASS,Vector3(0,0,90))
	gear(Vector3(-0.26,0.03,0.33),0.34)
	gear(Vector3(0.31,0.16,0.33),0.23)
	gear(Vector3(0.23,-0.31,0.33),0.21)
	var dial := group(self,"MukaJam",Vector3(0,0,0.38))
	pieces.append(dial)
	pieces.append(screw(Vector3(-0.26,0.03,0.36),0.045))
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

func screw(pos: Vector3, radius: float) -> Node3D:
	var node := group(self,"Sekrup",pos)
	disc(node,Vector3(0,0,-0.046),radius*0.48,0.10,STEEL)
	disc(node,Vector3.ZERO,radius,0.026,STEEL)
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
