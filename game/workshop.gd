extends "res://game/parts.gd"

var task := SpotLight3D.new()
var rack: Node3D

func _ready() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	var env := world.environment
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("d1e6ef")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d9e2ed")
	env.ambient_light_energy = 0.46
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	add_child(world)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-48, -55, 0)
	sun.light_color = Color("fff5e7")
	sun.light_energy = 0.96
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 14
	sun.shadow_blur = 2.6
	sun.light_angular_distance = 1.4
	var wall := group(self,"Dinding",Vector3(0,0,-4.65))
	wall.scale = Vector3(1.45,1.5,1)
	# Window frame and deep sill behind the worktop.
	box(wall, Vector3(0, 2, -4), Vector3(18, 10, 0.2), "536467")
	for x in [-5.8, -4.4, -3.0, -1.6]:
		for y in [1.05, 2.48, 3.91]:
			box(wall, Vector3(x, y, -3.85), Vector3(1.33, 1.35, 0.08), "e4f6ff")
	surfaces["e4f6ff"].shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box(wall, Vector3(-3.7, 0.3, -3.6), Vector3(5.9, 0.12, 0.65), INK)
	# Tool wall and drawers.
	box(wall, Vector3(2, 2.45, -3.7), Vector3(4.5, 2.55, 0.2), "253337")
	for i in range(8):
		var x := 0.3 + i * 0.45
		var h := 1.25 - i * 0.085
		box(wall, Vector3(x, 3.0-h/2, -3.52), Vector3(0.082,h,0.06), STEEL)
		rim(wall, Vector3(x,3.1,-3.52),0.11,0.04,STEEL)
		disc(wall, Vector3(x,3.1,-3.52),0.045,0.18,INK)
		rim(wall, Vector3(x,3.0-h,-3.52),0.085,0.036,STEEL)
	box(wall,Vector3(2.85,0,-2.85),Vector3(3.3,2.7,1.25),RED)
	for i in range(5):
		var y := 1.07 - i*0.43
		box(wall,Vector3(2.85,y,-2.19),Vector3(3.1,0.38,0.1),"97291d")
		box(wall,Vector3(2.85,y+0.08,-2.09),Vector3(2.8,0.05,0.11),STEEL)
	var wood := ShaderMaterial.new()
	wood.shader = preload("res://game/wood.gdshader")
	for i in range(10):
		box(self,Vector3(0,-0.12,-2.0+i*0.55),Vector3(10,0.24,0.545),"93532e").material_override = wood
	box(self,Vector3(0,0.01,0),Vector3(3.05,0.02,1.95),"263839")
	for i in range(31):
		box(self,Vector3(-1.42+i*0.094,0.022,0.88),Vector3(0.009,0.003,0.1 if i%5==0 else 0.05),"91a6a0")
	rack = group(self,"Nampan",Vector3(-2.05,0.03,0.15))
	tray(rack)
	# Adjustable bench lamp.
	disc(self, Vector3(2.55,0.08,-0.55),0.4,0.16,INK,Vector3.ZERO)
	box(self,Vector3(2.69,1.02,-0.55),Vector3(0.11,2,0.12),INK,Vector3(0,0,-8))
	box(self,Vector3(2.34,2.16,-0.55),Vector3(0.11,1.16,0.12),INK,Vector3(0,0,68))
	disc(self,Vector3(2.84,1.97,-0.55),0.14,0.2,STEEL)
	var shade := group(self,"Lampu",Vector3(1.85,2.20,-0.55))
	shade.rotation_degrees.z = -34
	dome(shade,Vector3.ZERO,0.48,0.45,INK)
	rim(shade,Vector3.ZERO,0.47,0.025,STEEL,Vector3.ZERO)
	disc(shade,Vector3(0,-0.02,0),0.45,0.03,"ffe7ad",Vector3.ZERO)
	surfaces["ffe7ad"].emission_enabled = true
	surfaces["ffe7ad"].emission = Color("ffda88")
	add_child(task)
	task.position = Vector3(1.65,2.08,-0.36)
	task.look_at(Vector3(0,0.6,0.48))
	task.light_color = Color("ffd09a")
	task.light_energy = 5
	task.spot_range = 5
	task.spot_angle = 49
	task.shadow_enabled = true
	task.shadow_blur = 2.5
	task.light_size = 0.085
	var fill := OmniLight3D.new()
	add_child(fill)
	fill.position = Vector3(-1.85,2.56,1.48)
	fill.light_color = Color("cce4ff")
	fill.light_energy = 1.65
	fill.omni_range = 6
	room()
	add_finish()

func tray(p: Node3D) -> void:
	box(p,Vector3.ZERO,Vector3(0.92,0.04,1.18),STEEL)
	for side in [-1,1]:
		box(p,Vector3(side*0.45,0.05,0),Vector3(0.03,0.12,1.18),STEEL)
		box(p,Vector3(0,0.05,side*0.58),Vector3(0.92,0.12,0.03),STEEL)

func room() -> void:
	box(self,Vector3(0,-1.72,0),Vector3(23,0.1,23),"554f49")
	for i in range(3):
		var bay := group(self,"RakBengkel",Vector3.ZERO)
		bay.rotation.y = (i-1)*PI/2
		box(bay,Vector3(0,1.5,8),Vector3(18,7,0.1),"63747a")
		for row in range(4):
			box(bay,Vector3(0,row*0.88,7.25),Vector3(15,0.09,0.94),INK)
			for j in range(12):
				var x := j*1.18-6.5
				var h := 0.42+0.12*((j+row)%3)
				box(bay,Vector3(x,row*0.88+0.05+h/2,7.28),Vector3(1.09,h,0.72),["496065","754731","883828","404d4d"][(j+row)%4])
				box(bay,Vector3(x,row*0.88+0.3,6.91),Vector3(0.39,0.125,0.02),"c5ba9e")
		for j in range(6):
			box(bay,Vector3(2.93*j-7.325,1.1,6.76),Vector3(0.09,4.2,0.11),INK)
