extends "res://game/parts.gd"

const FLOOR_Y := -0.88
const BENCH_WIDTH := 1.64
const BENCH_BACK_Z := -0.42
const BENCH_FRONT_Z := 0.34
const BENCH_THICKNESS := 0.06
const MAT_TOP_Y := 0.004

const RARE_ORDER := [
	"clock", "lighter", "flashlight", "radio", "fan",
	"iron", "blender", "rice_cooker", "padlock", "sewing_machine",
	"bike", "guitar", "drone", "camera", "console",
	"laptop", "phone", "speaker", "keyboard", "printer3d"
]
# Barang 21-35 (tingkat 3 dan 4): trofi langka dipajang di rak Bengkel Lv. 4.
const RARE_ORDER_T34 := [
	"carburetor", "disc_brake", "cvt", "engine125", "fork",
	"chain_drive", "radiator", "turbo", "engine_car", "differential",
	"compressor", "genset", "water_pump", "ac_split", "forklift_hyd"
]
# Barang 36-50 (tingkat 4 akhir & tingkat 5 ekstrem): trofi langka dipajang di area pamer Markas Breakdown Lv. 5.
const RARE_ORDER_T45 := [
	"sewing_ind", "cargo_lift", "wind_turbine", "robot_arm", "ind_washer",
	"piston_aero", "mini_jet", "rc_heli", "satellite", "rocket",
	"capsule", "humanoid", "mini_reactor", "ship_engine", "telescope"
]
const T34_SCRIPTS := [
	preload("res://game/item_carburetor.gd"),
	preload("res://game/item_disc_brake.gd"),
	preload("res://game/item_cvt.gd"),
	preload("res://game/item_engine125.gd"),
	preload("res://game/item_fork.gd"),
	preload("res://game/item_chain_drive.gd"),
	preload("res://game/item_radiator.gd"),
	preload("res://game/item_turbo.gd"),
	preload("res://game/item_engine_car.gd"),
	preload("res://game/item_differential.gd"),
	preload("res://game/item_compressor.gd"),
	preload("res://game/item_genset.gd"),
	preload("res://game/item_water_pump.gd"),
	preload("res://game/item_ac_split.gd"),
	preload("res://game/item_forklift_hyd.gd")
]
const T45_SCRIPTS := [
	preload("res://game/item_sewing_ind.gd"),
	preload("res://game/item_cargo_lift.gd"),
	preload("res://game/item_wind_turbine.gd"),
	preload("res://game/item_robot_arm.gd"),
	preload("res://game/item_ind_washer.gd"),
	preload("res://game/item_piston_aero.gd"),
	preload("res://game/item_mini_jet.gd"),
	preload("res://game/item_rc_heli.gd"),
	preload("res://game/item_satellite.gd"),
	preload("res://game/item_rocket.gd"),
	preload("res://game/item_capsule.gd"),
	preload("res://game/item_humanoid.gd"),
	preload("res://game/item_mini_reactor.gd"),
	preload("res://game/item_ship_engine.gd"),
	preload("res://game/item_telescope.gd")
]
const GOLD := "f0be4a"
const COPPER := "c86c36"
const CHROME := "d7dfe3"
const ESD_BLUE := "1f4d68"
const HAZARD_Y := "e8b938"

var task := SpotLight3D.new()
var rack: Node3D
var wood_top: Node3D
var cutting_mat_lv1: Node3D
var tray_lv1: Node3D
var floor_lv1: MeshInstance3D
var lv2_group: Node3D
var lv2_plaque_group: Node3D
var lv3_group: Node3D
var lv3_plaque_group: Node3D
var lv4_group: Node3D
var lv4_plaque_group: Node3D
var lv4_light: OmniLight3D
var lv4_rare_rack: Node3D
var rare_displays_t34 := {}
var lv5_group: Node3D
var lv5_light: OmniLight3D
var lv5_rare_rack: Node3D
var rare_displays_t45 := {}
var crane_bridge: Node3D
var crane_trolley: Node3D
var crane_hook: Node3D
var crane_active := false
var crane_tween: Tween
var rep_board_label: Label3D
var rep_board_bars: Array = []
var customer_stand: Node3D
var extra_rack: Node3D
var lv2_light: OmniLight3D
var lv3_light: OmniLight3D
var rare_rack: Node3D
var rare_displays := {}
var rare_light: OmniLight3D
var current_level := 1

func _ready() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	var env := world.environment
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("d1e6ef")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d9e2ed")
	env.ambient_light_energy = 0.44
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	add_child(world)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-48, -55, 0)
	sun.light_color = Color("fff5e7")
	sun.light_energy = 0.82
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 5.5
	sun.shadow_blur = 2.0
	sun.light_angular_distance = 1.2
	back_wall()
	workbench()
	bench_lamp()
	var fill := OmniLight3D.new()
	add_child(fill)
	fill.position = Vector3(-0.85, 0.95, 0.55)
	fill.light_color = Color("cce4ff")
	fill.light_energy = 0.42
	fill.omni_range = 3.6
	fill.omni_attenuation = 1.4
	room()
	build_rare_display_rack()
	build_level2_workshop()
	build_level3_workshop()
	build_level4_workshop()
	build_level5_workshop()
	add_finish(4.5)
	apply_workshop_level(1)
	apply_rare_display({})

func back_wall() -> void:
	var wall := group(self, "Dinding", Vector3.ZERO)
	# Workshop rear wall with daylight window, pegboard and red drawer cabinet.
	box(wall, Vector3(0, 0.72, -1.70), Vector3(6.6, 3.2, 0.10), "536467")
	for col in range(4):
		var x := -2.18 + col * 0.48
		for row in range(3):
			var y := 0.44 + row * 0.48
			box(wall, Vector3(x, y, -1.64), Vector3(0.44, 0.44, 0.03), "e4f6ff")
	surfaces["e4f6ff"].shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box(wall, Vector3(-1.46, 0.17, -1.56), Vector3(2.02, 0.05, 0.22), INK)
	# Tool pegboard with wrenches.
	box(wall, Vector3(0.82, 0.78, -1.62), Vector3(1.48, 0.88, 0.05), "253337")
	for i in range(8):
		var x := 0.24 + i * 0.155
		var h := 0.42 - i * 0.028
		box(wall, Vector3(x, 0.98 - h * 0.5, -1.57), Vector3(0.028, h, 0.02), STEEL)
		rim(wall, Vector3(x, 1.01, -1.57), 0.036, 0.013, STEEL)
		disc(wall, Vector3(x, 1.01, -1.57), 0.016, 0.045, INK)
		rim(wall, Vector3(x, 0.98 - h, -1.57), 0.028, 0.011, STEEL)
	# Red rolling drawer chest resting flush on floor (y = -0.88).
	box(wall, Vector3(0.86, FLOOR_Y + 0.49, -1.36), Vector3(1.12, 0.98, 0.48), RED)
	for i in range(5):
		var y := FLOOR_Y + 0.86 - i * 0.168
		box(wall, Vector3(0.86, y, -1.11), Vector3(1.04, 0.145, 0.03), "97291d")
		box(wall, Vector3(0.86, y + 0.03, -1.08), Vector3(0.92, 0.02, 0.035), STEEL)

func workbench() -> void:
	var wood := ShaderMaterial.new()
	wood.shader = preload("res://game/wood.gdshader")
	wood_top = group(self, "MejaKayu", Vector3.ZERO)
	var planks := 6
	var depth := BENCH_FRONT_Z - BENCH_BACK_Z
	var step := depth / planks
	for i in range(planks):
		var z := BENCH_BACK_Z + step * (i + 0.5)
		box(wood_top, Vector3(0, -BENCH_THICKNESS * 0.5, z), Vector3(BENCH_WIDTH, BENCH_THICKNESS, step - 0.002), "93532e").material_override = wood
	# Steel under-frame and 4 grounded legs resting cleanly on FLOOR_Y.
	var leg_h := -BENCH_THICKNESS - FLOOR_Y
	var leg_y := FLOOR_Y + leg_h * 0.5
	for sx in [-1, 1]:
		var lx: float = sx * (BENCH_WIDTH * 0.5 - 0.07)
		for z in [BENCH_BACK_Z + 0.06, BENCH_FRONT_Z - 0.06]:
			box(self, Vector3(lx, leg_y, z), Vector3(0.055, leg_h, 0.055), INK)
			box(self, Vector3(lx, FLOOR_Y + 0.01, z), Vector3(0.068, 0.02, 0.068), "253337")
		box(self, Vector3(lx, -0.095, (BENCH_BACK_Z + BENCH_FRONT_Z) * 0.5), Vector3(0.04, 0.07, depth - 0.12), INK)
		box(self, Vector3(lx, FLOOR_Y + 0.16, (BENCH_BACK_Z + BENCH_FRONT_Z) * 0.5), Vector3(0.035, 0.04, depth - 0.12), INK)
	for z in [BENCH_BACK_Z + 0.06, BENCH_FRONT_Z - 0.06]:
		box(self, Vector3(0, -0.095, z), Vector3(BENCH_WIDTH - 0.14, 0.07, 0.04), INK)
	box(self, Vector3(0, FLOOR_Y + 0.16, BENCH_BACK_Z + 0.06), Vector3(BENCH_WIDTH - 0.14, 0.04, 0.035), INK)
	# Standard cutting mat and graduated ticks (swapped for ESD anti-static mat at Lv. 3).
	cutting_mat_lv1 = group(self, "AlasPotong", Vector3.ZERO)
	box(cutting_mat_lv1, Vector3(0, MAT_TOP_Y * 0.5, 0.01), Vector3(0.54, MAT_TOP_Y, 0.36), "263839")
	for i in range(31):
		box(cutting_mat_lv1, Vector3(-0.24 + i * 0.016, MAT_TOP_Y + 0.0005, 0.172), Vector3(0.0018, 0.0008, 0.018 if i % 5 == 0 else 0.009), "91a6a0")
	rack = group(self, "Nampan", Vector3(-0.39, 0.003, 0.04))
	tray_lv1 = group(rack, "NampanLv1", Vector3.ZERO)
	tray(tray_lv1)

func bench_lamp() -> void:
	disc(self, Vector3(0.56, 0.012, -0.18), 0.082, 0.024, INK, Vector3.ZERO)
	box(self, Vector3(0.59, 0.24, -0.18), Vector3(0.022, 0.45, 0.024), INK, Vector3(0, 0, -8))
	box(self, Vector3(0.515, 0.495, -0.18), Vector3(0.022, 0.24, 0.024), INK, Vector3(0, 0, 68))
	disc(self, Vector3(0.62, 0.455, -0.18), 0.028, 0.036, STEEL)
	var shade := group(self, "Lampu", Vector3(0.41, 0.51, -0.18))
	shade.rotation_degrees.z = -34
	dome(shade, Vector3.ZERO, 0.095, 0.088, INK)
	rim(shade, Vector3.ZERO, 0.093, 0.005, STEEL, Vector3.ZERO)
	disc(shade, Vector3(0, -0.004, 0), 0.089, 0.006, "ffe7ad", Vector3.ZERO)
	surfaces["ffe7ad"].emission_enabled = true
	surfaces["ffe7ad"].emission = Color("ffda88")
	add_child(task)
	task.position = Vector3(0.37, 0.48, -0.14)
	task.look_at(Vector3(0, 0.11, 0.04))
	# Keep light_energy = 5 (9 upgraded) while compensating metric 1/d^2 falloff so tabletop never clips white.
	task.light_color = Color(0.085, 0.066, 0.046)
	task.light_energy = 5
	task.spot_range = 1.65
	task.spot_attenuation = 1.65
	task.spot_angle = 50
	task.shadow_enabled = true
	task.shadow_blur = 2.0
	task.light_size = 0.03

func tray(p: Node3D) -> void:
	box(p, Vector3.ZERO, Vector3(0.14, 0.006, 0.19), STEEL)
	for side in [-1, 1]:
		box(p, Vector3(side * 0.068, 0.008, 0), Vector3(0.005, 0.016, 0.19), STEEL)
		box(p, Vector3(0, 0.008, side * 0.093), Vector3(0.14, 0.016, 0.005), STEEL)

func room() -> void:
	# Concrete workshop floor top surface at FLOOR_Y (-0.88 m).
	floor_lv1 = box(self, Vector3(0, FLOOR_Y - 0.05, 0.72), Vector3(7.4, 0.10, 7.4), "554f49")
	for i in range(3):
		var bay := group(self, "RakBengkel", Vector3.ZERO)
		bay.rotation.y = (i - 1) * PI / 2
		box(bay, Vector3(0, 0.72, 3.10), Vector3(7.2, 3.2, 0.10), "63747a")
		for row in range(4):
			var sy := FLOOR_Y + 0.14 + row * 0.50
			box(bay, Vector3(0, sy, 2.81), Vector3(5.6, 0.035, 0.42), INK)
			for j in range(11):
				var x := j * 0.48 - 2.40
				var h := 0.22 + 0.06 * ((j + row) % 3)
				box(bay, Vector3(x, sy + 0.018 + h * 0.5, 2.82), Vector3(0.42, h, 0.34), ["496065", "754731", "883828", "404d4d"][(j + row) % 4])
				box(bay, Vector3(x, sy + 0.13, 2.645), Vector3(0.16, 0.055, 0.008), "c5ba9e")
		for j in range(6):
			box(bay, Vector3(j * 1.08 - 2.70, FLOOR_Y + 1.08, 2.60), Vector3(0.04, 2.16, 0.045), INK)

func build_rare_display_rack() -> void:
	# Illuminated 20-slot Rare Component Showcase Cabinet (4 shelves x 5: Tier 1 lower, Tier 2 upper)
	# standing flush on FLOOR_Y on left-rear wall. Clear of window sill and customer walk aisle.
	rare_rack = group(self, "RakKomponenLangka", Vector3(-1.14, FLOOR_Y, -1.32))
	rare_rack.rotation_degrees.y = 18.0
	# Dark walnut-steel lower credenza cabinet (local y = 0.0 .. 0.62).
	box(rare_rack, Vector3(0, 0.31, 0), Vector3(0.88, 0.62, 0.22), "2b2928")
	box(rare_rack, Vector3(0, 0.63, 0), Vector3(0.92, 0.024, 0.25), INK)
	# Subtle cabinet doors & brass handles on lower section.
	for sx in [-1, 1]:
		box(rare_rack, Vector3(sx * 0.21, 0.31, 0.112), Vector3(0.38, 0.50, 0.012), "383533")
		box(rare_rack, Vector3(sx * 0.06, 0.36, 0.124), Vector3(0.016, 0.08, 0.014), BRASS)
	# Tall 4-shelf showcase hutch with dark velvet backing (local y = 0.64 .. 1.62 -> world y = -0.24 .. +0.74).
	box(rare_rack, Vector3(0, 1.13, -0.095), Vector3(0.86, 0.98, 0.024), "192126")
	for sx in [-1, 1]:
		box(rare_rack, Vector3(sx * 0.43, 1.13, 0), Vector3(0.028, 0.98, 0.22), INK)
	# Top crown cornice + brass trim + header label.
	box(rare_rack, Vector3(0, 1.63, 0.005), Vector3(0.92, 0.048, 0.25), INK)
	box(rare_rack, Vector3(0, 1.604, 0.122), Vector3(0.88, 0.010, 0.012), BRASS)
	var header := Label3D.new()
	rare_rack.add_child(header)
	header.text = "KOLEKSI LANGKA  ·  20 SLOT"
	header.font = preload("res://assets/Barlow-Bold.ttf")
	header.font_size = 34
	header.pixel_size = 0.0010
	header.outline_size = 0
	header.modulate = Color(IVORY)
	header.position = Vector3(0, 1.634, 0.132)
	# Four display shelves (y = 0.645, 0.885, 1.125, 1.365) with warm shelf strip lights.
	for shelf_y in [0.88, 1.12, 1.36]:
		box(rare_rack, Vector3(0, shelf_y, 0), Vector3(0.84, 0.016, 0.20), INK)
		box(rare_rack, Vector3(0, shelf_y - 0.012, 0.05), Vector3(0.78, 0.008, 0.016), "ffe7ad")
	box(rare_rack, Vector3(0, 1.595, 0.05), Vector3(0.78, 0.008, 0.016), "ffe7ad")
	rare_light = OmniLight3D.new()
	rare_rack.add_child(rare_light)
	rare_light.position = Vector3(0, 1.18, 0.26)
	rare_light.light_color = Color("ffdca0")
	rare_light.light_energy = 0.24
	rare_light.omni_range = 1.65
	rare_light.omni_attenuation = 1.55

	# Build all 20 numbered pedestals & bespoke miniature 3D trophies (initially hidden until found!).
	var shelf_ys := [0.642, 0.888, 1.128, 1.368]
	for i in range(RARE_ORDER.size()):
		var item_id: String = RARE_ORDER[i]
		var row := i / 5 # 0..1 = Tier 1, 2..3 = Tier 2
		var col := i % 5
		var px := -0.31 + col * 0.155
		var py: float = shelf_ys[row]
		var ped := group(rare_rack, "Dudukan_" + item_id, Vector3(px, py, 0.01))
		box(ped, Vector3(0, 0.010, 0), Vector3(0.115, 0.020, 0.125), "263238")
		box(ped, Vector3(0, 0.021, 0), Vector3(0.098, 0.004, 0.108), TEAL if row < 2 else ESD_BLUE)
		box(ped, Vector3(0, 0.010, 0.064), Vector3(0.044, 0.009, 0.004), BRASS if row < 2 else GOLD)
		rim(ped, Vector3(0, 0.024, 0), 0.030, 0.0020, "44565e", Vector3.ZERO)
		var trophy := _build_rare_trophy(ped, item_id)
		trophy.position = Vector3(0, 0.028, 0)
		trophy.visible = false
		rare_displays[item_id] = trophy

	# Enhance gold/metallic sheen on rare display trophies.
	if surfaces.has(GOLD):
		var gmat: StandardMaterial3D = surfaces[GOLD]
		gmat.metallic = 0.90
		gmat.roughness = 0.18
		gmat.emission_enabled = true
		gmat.emission = Color("a67b1f")
		gmat.emission_energy_multiplier = 0.42

func _build_rare_trophy(parent: Node3D, item_id: String) -> Node3D:
	var t := group(parent, "Trofi_" + item_id, Vector3.ZERO)
	# Short brass trophy plinth pin
	disc(t, Vector3(0, 0.008, 0), 0.020, 0.016, INK, Vector3.ZERO)
	rim(t, Vector3(0, 0.016, 0), 0.019, 0.0025, GOLD, Vector3.ZERO)
	match item_id:
		"clock": # Roda Rubi Antik
			disc(t, Vector3(0, 0.062, 0), 0.034, 0.010, GOLD)
			rim(t, Vector3(0, 0.062, 0.004), 0.028, 0.004, COPPER)
			disc(t, Vector3(0, 0.062, 0.007), 0.013, 0.008, RED)
			for i in range(8):
				var tooth := group(t, "Gigi", Vector3(0, 0.062, 0))
				tooth.rotation.z = TAU * i / 8.0
				box(tooth, Vector3(0, 0.037, 0), Vector3(0.008, 0.008, 0.009), GOLD)
		"lighter": # Nozel Kuningan Emas
			disc(t, Vector3(0, 0.046, 0), 0.014, 0.052, GOLD, Vector3.ZERO)
			rim(t, Vector3(0, 0.068, 0), 0.020, 0.004, COPPER, Vector3.ZERO)
			disc(t, Vector3(0, 0.082, 0), 0.022, 0.016, GOLD, Vector3.ZERO)
			disc(t, Vector3(0, 0.092, 0), 0.010, 0.008, INK, Vector3.ZERO)
		"flashlight": # LED Emas High-CRI
			disc(t, Vector3(0, 0.058, 0), 0.034, 0.010, GOLD)
			rim(t, Vector3(0, 0.058, 0.006), 0.024, 0.003, CHROME)
			dome(t, Vector3(0, 0.058, 0.008), 0.016, 0.014, IVORY)
		"radio": # Transistor Germanium
			disc(t, Vector3(0, 0.072, 0), 0.022, 0.032, GOLD, Vector3.ZERO)
			rim(t, Vector3(0, 0.055, 0), 0.026, 0.003, CHROME, Vector3.ZERO)
			for lx in [-0.012, 0.0, 0.012]:
				disc(t, Vector3(lx, 0.034, 0), 0.0028, 0.036, COPPER, Vector3.ZERO)
		"fan": # Kumparan Tembaga Murni
			rim(t, Vector3(0, 0.062, 0), 0.030, 0.009, COPPER)
			disc(t, Vector3(0, 0.062, 0), 0.014, 0.018, GOLD)
			for i in range(6):
				var c := group(t, "Lilit", Vector3(0, 0.062, 0))
				c.rotation.z = TAU * i / 6.0
				box(c, Vector3(0, 0.030, 0), Vector3(0.012, 0.014, 0.016), GOLD)
		"iron": # Termostat Bimetal Perak
			box(t, Vector3(0, 0.048, 0), Vector3(0.064, 0.010, 0.016), CHROME, Vector3(0, 0, 14))
			box(t, Vector3(0, 0.058, 0.002), Vector3(0.064, 0.009, 0.014), GOLD, Vector3(0, 0, 14))
			disc(t, Vector3(-0.022, 0.044, 0.008), 0.009, 0.008, COPPER)
			disc(t, Vector3(0.022, 0.064, 0.008), 0.009, 0.008, GOLD)
		"blender": # Pisau Titanium 6-Bilah
			disc(t, Vector3(0, 0.054, 0), 0.014, 0.028, GOLD, Vector3.ZERO)
			for i in range(6):
				var b := group(t, "Bilah", Vector3(0, 0.062, 0))
				b.rotation_degrees.y = i * 60.0
				box(b, Vector3(0.024, 0.004 if i % 2 == 0 else -0.004, 0), Vector3(0.034, 0.004, 0.010), CHROME, Vector3(18, 0, 0))
		"rice_cooker": # Sensor Keramik Platinum
			disc(t, Vector3(0, 0.058, 0), 0.032, 0.014, IVORY)
			rim(t, Vector3(0, 0.058, 0.007), 0.030, 0.004, GOLD)
			disc(t, Vector3(0, 0.058, 0.010), 0.014, 0.008, CHROME)
		"padlock": # Silinder Kuningan Master
			disc(t, Vector3(0, 0.056, 0), 0.024, 0.046, GOLD, Vector3(0, 0, 90))
			box(t, Vector3(0, 0.080, 0), Vector3(0.040, 0.016, 0.014), COPPER)
			for i in range(4):
				disc(t, Vector3(-0.015 + i * 0.010, 0.092, 0), 0.0032, 0.012, CHROME, Vector3.ZERO)
		"sewing_machine": # Sekoci Baja Presisi
			rim(t, Vector3(0, 0.060, 0), 0.028, 0.007, CHROME)
			disc(t, Vector3(0, 0.060, 0), 0.018, 0.014, GOLD)
			box(t, Vector3(0.018, 0.076, 0.004), Vector3(0.016, 0.008, 0.008), GOLD, Vector3(0, 0, 32))
		"bike": # Roda Gigi Titanium
			disc(t, Vector3(0, 0.056, 0), 0.032, 0.008, GOLD)
			rim(t, Vector3(0, 0.056, 0.004), 0.024, 0.004, CHROME)
			disc(t, Vector3(0, 0.056, 0.005), 0.010, 0.006, INK)
		"guitar": # Pickup Alnico Vintage
			box(t, Vector3(0, 0.058, 0), Vector3(0.030, 0.054, 0.014), GOLD)
			for i in range(4):
				disc(t, Vector3(0, 0.042 + i * 0.011, 0.008), 0.0038, 0.004, CHROME)
		"drone": # ESC Karbon Brushless
			box(t, Vector3(0, 0.054, 0), Vector3(0.044, 0.044, 0.010), INK)
			box(t, Vector3(0, 0.054, 0.006), Vector3(0.026, 0.026, 0.005), GOLD)
			rim(t, Vector3(0, 0.054, 0.008), 0.018, 0.0025, COPPER)
		"camera": # Lensa Prisma Optik
			disc(t, Vector3(0, 0.056, 0), 0.030, 0.014, GOLD)
			disc(t, Vector3(0, 0.056, 0.008), 0.022, 0.006, ESD_BLUE)
			rim(t, Vector3(0, 0.056, 0.010), 0.026, 0.003, CHROME)
		"console": # Chip GPU Emas
			box(t, Vector3(0, 0.056, 0), Vector3(0.048, 0.048, 0.008), GOLD)
			box(t, Vector3(0, 0.056, 0.005), Vector3(0.026, 0.026, 0.005), CHROME)
		"laptop": # SSD NVMe Pro
			box(t, Vector3(0, 0.056, 0), Vector3(0.056, 0.022, 0.008), INK)
			box(t, Vector3(-0.008, 0.056, 0.005), Vector3(0.030, 0.016, 0.004), GOLD)
			box(t, Vector3(0.020, 0.056, 0.005), Vector3(0.010, 0.016, 0.004), COPPER)
		"phone": # Modul Kamera Periskop
			box(t, Vector3(0, 0.058, 0), Vector3(0.034, 0.046, 0.012), GOLD)
			disc(t, Vector3(0, 0.068, 0.007), 0.011, 0.005, ESD_BLUE)
			disc(t, Vector3(0, 0.046, 0.007), 0.009, 0.005, INK)
		"speaker": # Driver Neodymium Emas
			disc(t, Vector3(0, 0.056, 0), 0.032, 0.012, GOLD)
			rim(t, Vector3(0, 0.056, 0.006), 0.028, 0.004, CHROME)
			dome(t, Vector3(0, 0.056, 0.006), 0.014, 0.010, COPPER)
		"keyboard": # Switch Emas Taktil
			box(t, Vector3(0, 0.050, 0), Vector3(0.034, 0.028, 0.034), GOLD)
			box(t, Vector3(0, 0.072, 0), Vector3(0.014, 0.018, 0.014), RED)
		"printer3d": # Nozzle Ruby Presisi
			disc(t, Vector3(0, 0.052, 0), 0.018, 0.026, GOLD, Vector3.ZERO)
			disc(t, Vector3(0, 0.072, 0), 0.012, 0.016, COPPER, Vector3.ZERO)
			dome(t, Vector3(0, 0.082, 0), 0.009, 0.009, RED)
	return t

func apply_rare_display(rare_found: Dictionary) -> void:
	for item_id in rare_displays:
		var node: Node3D = rare_displays[item_id]
		if node:
			node.visible = bool(rare_found.get(item_id, false))
	for item_id in rare_displays_t34:
		var node34: Node3D = rare_displays_t34[item_id]
		if node34:
			node34.visible = bool(rare_found.get(item_id, false))
	for item_id in rare_displays_t45:
		var node45: Node3D = rare_displays_t45[item_id]
		if node45:
			node45.visible = bool(rare_found.get(item_id, false))

func visible_rare_count() -> int:
	var n := 0
	for item_id in rare_displays:
		if rare_displays[item_id].visible:
			n += 1
	return n

func build_level2_workshop() -> void:
	# Visible Workshop Level 2 ("Bengkel Rapi"):
	# Steel workbench top, clean epoxy tiled floor, expanded wall tool rack & LED bar,
	# larger magnetized sorting tray, upgraded lamp collar, customer counter bell & clipboard stand.
	lv2_group = group(self, "BengkelLv2", Vector3.ZERO)
	# 1. Brushed stainless-steel workbench top (flush at y = 0.0, replaces wood planks visually).
	var depth := BENCH_FRONT_Z - BENCH_BACK_Z
	var z_mid := (BENCH_FRONT_Z + BENCH_BACK_Z) * 0.5
	box(lv2_group, Vector3(0, -BENCH_THICKNESS * 0.5, z_mid), Vector3(BENCH_WIDTH, BENCH_THICKNESS, depth), "566670")
	if surfaces.has("566670"):
		surfaces["566670"].metallic = 0.52
		surfaces["566670"].roughness = 0.34
	for sx in [-0.46, 0.46]:
		box(lv2_group, Vector3(sx, -0.0004, z_mid), Vector3(0.004, 0.001, depth - 0.03), "37434a")
	box(lv2_group, Vector3(0, -0.005, BENCH_FRONT_Z + 0.004), Vector3(BENCH_WIDTH + 0.012, 0.022, 0.012), INK)
	box(lv2_group, Vector3(0, -0.005, BENCH_BACK_Z - 0.004), Vector3(BENCH_WIDTH + 0.012, 0.022, 0.012), INK)
	for sx in [-1, 1]:
		box(lv2_group, Vector3(sx * (BENCH_WIDTH * 0.5 + 0.004), -0.005, z_mid), Vector3(0.012, 0.022, depth + 0.012), INK)
	# Raised steel rear tool backsplash & magnetic strip along back edge of bench.
	box(lv2_group, Vector3(0, 0.032, BENCH_BACK_Z + 0.014), Vector3(BENCH_WIDTH - 0.02, 0.064, 0.018), "26353a")
	box(lv2_group, Vector3(0, 0.046, BENCH_BACK_Z + 0.025), Vector3(1.18, 0.016, 0.006), TEAL)
	for i in range(6):
		box(lv2_group, Vector3(-0.56 + i * 0.085, 0.018, BENCH_BACK_Z + 0.055), Vector3(0.068, 0.032, 0.056), TEAL if i % 2 == 0 else RED)
	# Service counter bell on rear-left bench edge facing the arriving customer!
	var bell := group(lv2_group, "BelKonter", Vector3(-0.46, 0.004, BENCH_BACK_Z + 0.075))
	disc(bell, Vector3(0, 0.006, 0), 0.032, 0.012, INK, Vector3.ZERO)
	dome(bell, Vector3(0, 0.012, 0), 0.026, 0.022, BRASS)
	disc(bell, Vector3(0, 0.036, 0), 0.007, 0.006, CHROME, Vector3.ZERO)
	# 2. Larger compartmentalized magnetized steel tray on the left of the cutting mat.
	var big_tray := group(lv2_group, "NampanBesarLv2", Vector3(-0.40, 0.004, 0.04))
	box(big_tray, Vector3.ZERO, Vector3(0.20, 0.007, 0.25), "6b7880")
	for side in [-1, 1]:
		box(big_tray, Vector3(side * 0.098, 0.010, 0), Vector3(0.007, 0.020, 0.25), INK)
		box(big_tray, Vector3(0, 0.010, side * 0.123), Vector3(0.20, 0.020, 0.007), INK)
	box(big_tray, Vector3(0, 0.008, -0.038), Vector3(0.188, 0.012, 0.005), BRASS)
	box(big_tray, Vector3(0, 0.008, 0.044), Vector3(0.188, 0.012, 0.005), BRASS)
	# 3. Clean slate-epoxy tiled floor replacing dusty concrete (top flush at FLOOR_Y).
	box(lv2_group, Vector3(0, FLOOR_Y - 0.05, 0.72), Vector3(7.4, 0.10, 7.4), "4b5a63")
	for gx in range(-3, 4):
		box(lv2_group, Vector3(gx * 0.92, FLOOR_Y + 0.001, 0.72), Vector3(0.012, 0.002, 7.2), "3b474f")
	for gz in range(-2, 4):
		box(lv2_group, Vector3(0, FLOOR_Y + 0.001, gz * 0.92), Vector3(7.2, 0.002, 0.012), "3b474f")
	box(lv2_group, Vector3(0, FLOOR_Y + 0.002, 0.72), Vector3(2.45, 0.003, 0.045), TEAL)
	box(lv2_group, Vector3(0, FLOOR_Y + 0.002, -0.78), Vector3(2.45, 0.003, 0.045), TEAL)
	for sx in [-1, 1]:
		box(lv2_group, Vector3(sx * 1.22, FLOOR_Y + 0.002, -0.03), Vector3(0.045, 0.003, 1.54), TEAL)
	# Customer floor welcome mat at left entrance & counter waiting mat at x = -0.46, z = -0.94.
	box(lv2_group, Vector3(-2.12, FLOOR_Y + 0.003, -0.94), Vector3(0.42, 0.006, 0.62), "2b3940")
	box(lv2_group, Vector3(-0.46, FLOOR_Y + 0.003, -0.94), Vector3(0.54, 0.006, 0.42), "2b3940")
	box(lv2_group, Vector3(-0.46, FLOOR_Y + 0.004, -0.74), Vector3(0.54, 0.004, 0.024), BRASS)
	# 4. Expanded rear wall tool board, overhead parts shelf, and neutral LED light bar.
	box(lv2_group, Vector3(-0.18, 0.78, -1.62), Vector3(0.46, 0.88, 0.05), "253337")
	for i in range(4):
		var tx := -0.32 + i * 0.095
		box(lv2_group, Vector3(tx, 0.96, -1.57), Vector3(0.026, 0.11, 0.024), RED if i % 2 == 0 else TEAL)
		box(lv2_group, Vector3(tx, 0.78, -1.57), Vector3(0.009, 0.26, 0.012), STEEL)
	box(lv2_group, Vector3(0.54, 1.32, -1.50), Vector3(2.04, 0.035, 0.28), INK)
	for i in range(6):
		var bx := -0.30 + i * 0.33
		box(lv2_group, Vector3(bx, 1.43, -1.48), Vector3(0.26, 0.18, 0.22), TEAL if i % 2 == 0 else "394e56")
		box(lv2_group, Vector3(bx, 1.44, -1.365), Vector3(0.11, 0.048, 0.008), IVORY)
	box(lv2_group, Vector3(0.54, 1.29, -1.42), Vector3(1.88, 0.022, 0.032), "eef8ff")
	surfaces["eef8ff"].shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lv2_light = OmniLight3D.new()
	lv2_group.add_child(lv2_light)
	lv2_light.position = Vector3(0.25, 1.15, -0.55)
	lv2_light.light_color = Color("e4f2ff")
	lv2_light.light_energy = 0.22
	lv2_light.omni_range = 3.8
	lv2_light.omni_attenuation = 1.4
	# 5. Upgraded bench lamp chrome collar & heatsink fins.
	var lamp_trim := group(lv2_group, "TrimLampuLv2", Vector3(0.41, 0.51, -0.18))
	lamp_trim.rotation_degrees.z = -34
	rim(lamp_trim, Vector3(0, 0.025, 0), 0.097, 0.007, BRASS, Vector3.ZERO)
	disc(lamp_trim, Vector3(0, 0.092, 0), 0.042, 0.026, STEEL, Vector3.ZERO)
	# 6. Wall plaque "BENGKEL RAPI · LV. 2" (swapped out when Lv. 3 activates).
	lv2_plaque_group = group(lv2_group, "PlakatLv2", Vector3.ZERO)
	box(lv2_plaque_group, Vector3(-0.18, 0.24, -1.61), Vector3(0.84, 0.16, 0.025), INK)
	box(lv2_plaque_group, Vector3(-0.18, 0.24, -1.595), Vector3(0.80, 0.12, 0.006), TEAL)
	var plaque := Label3D.new()
	lv2_plaque_group.add_child(plaque)
	plaque.text = "BENGKEL RAPI  ·  LV. 2"
	plaque.font = preload("res://assets/Barlow-Bold.ttf")
	plaque.font_size = 48
	plaque.pixel_size = 0.0014
	plaque.outline_size = 0
	plaque.modulate = Color(IVORY)
	plaque.position = Vector3(-0.18, 0.24, -1.588)
	# 7. Customer Order Clipboard Stand on right-front edge of steel bench.
	customer_stand = group(lv2_group, "PapanPelanggan", Vector3(0.62, 0.006, 0.14))
	customer_stand.rotation_degrees.y = -24
	box(customer_stand, Vector3(0, 0.006, 0), Vector3(0.15, 0.012, 0.18), INK)
	box(customer_stand, Vector3(0, 0.014, 0), Vector3(0.125, 0.004, 0.155), IVORY)
	box(customer_stand, Vector3(0, 0.018, -0.068), Vector3(0.058, 0.009, 0.018), BRASS)
	for i in range(4):
		box(customer_stand, Vector3(0, 0.017, -0.032 + i * 0.024), Vector3(0.092, 0.002, 0.007), "455860")
	lv2_group.hide()

func build_level3_workshop() -> void:
	# Visible Workshop Level 3 ("Bengkel Pro"):
	# ESD anti-static electronics mat & diagnostic station, Parts Shop Showcase Cabinet (Etalase),
	# Workshop Air Compressor (Kompresor), Hydraulic Scissor Lift (Lift Motor), Lv. 3 Brass Plaque & Pro Light.
	lv3_group = group(self, "BengkelLv3", Vector3.ZERO)

	# 1. ESD Anti-Static Electronics Work Mat (flush at MAT_TOP_Y = 0.004, replaces cutting_mat_lv1 cleanly!).
	var esd_mat := group(lv3_group, "AlasAntiStatisESD", Vector3.ZERO)
	box(esd_mat, Vector3(0, MAT_TOP_Y * 0.5, 0.01), Vector3(0.58, MAT_TOP_Y, 0.38), ESD_BLUE)
	# Crisp ESD yellow-gold perimeter stripe & graduated metric ticks.
	box(esd_mat, Vector3(0, MAT_TOP_Y + 0.0004, 0.194), Vector3(0.58, 0.0008, 0.010), HAZARD_Y)
	box(esd_mat, Vector3(0, MAT_TOP_Y + 0.0004, -0.174), Vector3(0.58, 0.0008, 0.010), HAZARD_Y)
	for i in range(31):
		box(esd_mat, Vector3(-0.24 + i * 0.016, MAT_TOP_Y + 0.0005, 0.176), Vector3(0.0018, 0.0008, 0.018 if i % 5 == 0 else 0.009), "9fd6e8")
	# ESD Grounding Snap & Bench-top Digital Diagnostics / Soldering Unit on rear-right corner.
	var esd_unit := group(lv3_group, "StasiunAntiStatis", Vector3(0.58, 0.004, -0.30))
	esd_unit.rotation_degrees.y = -22
	box(esd_unit, Vector3(0, 0.044, 0), Vector3(0.18, 0.088, 0.11), INK)
	box(esd_unit, Vector3(0, 0.046, 0.056), Vector3(0.16, 0.072, 0.004), "283842")
	# Glowing green-cyan digital multimeter readout screen.
	box(esd_unit, Vector3(-0.025, 0.060, 0.059), Vector3(0.086, 0.032, 0.003), "5ef2c8")
	if surfaces.has("5ef2c8"):
		surfaces["5ef2c8"].shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	disc(esd_unit, Vector3(0.048, 0.056, 0.061), 0.014, 0.010, BRASS)
	disc(esd_unit, Vector3(-0.052, 0.024, 0.060), 0.006, 0.006, RED)
	disc(esd_unit, Vector3(-0.028, 0.024, 0.060), 0.006, 0.006, HAZARD_Y)
	disc(esd_unit, Vector3(-0.004, 0.024, 0.060), 0.006, 0.006, TEAL)

	# 2. Upgraded Wall Plaque "BENGKEL PRO · LV. 3" with brass bezel.
	lv3_plaque_group = group(lv3_group, "PlakatLv3", Vector3.ZERO)
	box(lv3_plaque_group, Vector3(-0.18, 0.24, -1.61), Vector3(0.90, 0.18, 0.028), BRASS)
	box(lv3_plaque_group, Vector3(-0.18, 0.24, -1.594), Vector3(0.84, 0.135, 0.008), INK)
	var plaque3 := Label3D.new()
	lv3_plaque_group.add_child(plaque3)
	plaque3.text = "BENGKEL PRO  ·  LV. 3"
	plaque3.font = preload("res://assets/Barlow-Bold.ttf")
	plaque3.font_size = 50
	plaque3.pixel_size = 0.0014
	plaque3.outline_size = 0
	plaque3.modulate = Color(GOLD)
	plaque3.position = Vector3(-0.18, 0.24, -1.586)

	# 3. Etalase Toko Komponen (Illuminated Parts Shop Showcase Cabinet) on rear-right wall!
	var shop_case := group(lv3_group, "EtalaseTokoKomponen", Vector3(1.88, FLOOR_Y, -1.24))
	shop_case.rotation_degrees.y = -20.0
	box(shop_case, Vector3(0, 0.78, 0), Vector3(0.84, 1.56, 0.34), INK)
	box(shop_case, Vector3(0, 0.78, -0.15), Vector3(0.78, 1.48, 0.03), "243339")
	# 4 illuminated glass-showcase shelves stocked with spare-parts cartons & golden gears.
	for row in range(4):
		var sy := 0.26 + row * 0.32
		box(shop_case, Vector3(0, sy, 0.0), Vector3(0.78, 0.022, 0.28), STEEL)
		for col in range(3):
			var bx := -0.23 + col * 0.23
			var col_box: String = [TEAL, RED, ESD_BLUE, BRASS][(row + col) % 4]
			box(shop_case, Vector3(bx, sy + 0.095, -0.02), Vector3(0.18, 0.16, 0.18), col_box)
			box(shop_case, Vector3(bx, sy + 0.11, 0.072), Vector3(0.09, 0.045, 0.006), IVORY)
	# Subtle semi-transparent showcase glass front & top header.
	var glass_pane := box(shop_case, Vector3(0, 0.80, 0.168), Vector3(0.78, 1.38, 0.008), "d4eef7")
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.82, 0.94, 0.98, 0.18)
	gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gmat.roughness = 0.08
	gmat.metallic = 0.15
	glass_pane.material_override = gmat
	box(shop_case, Vector3(0, 1.54, 0.172), Vector3(0.84, 0.08, 0.022), TEAL)
	var shop_lbl := Label3D.new()
	shop_case.add_child(shop_lbl)
	shop_lbl.text = "TOKO KOMPONEN"
	shop_lbl.font = preload("res://assets/Barlow-Bold.ttf")
	shop_lbl.font_size = 38
	shop_lbl.pixel_size = 0.0011
	shop_lbl.outline_size = 0
	shop_lbl.modulate = Color(IVORY)
	shop_lbl.position = Vector3(0, 1.54, 0.186)

	# 4. Kompresor Udara Bengkel (Workshop Air Compressor) on right floor bay!
	var comp := group(lv3_group, "KompresorUdara", Vector3(1.86, FLOOR_Y, -0.24))
	comp.rotation_degrees.y = -32.0
	# Two rubber transport wheels + front foot resting flush on FLOOR_Y.
	for sz in [-1, 1]:
		disc(comp, Vector3(-0.24, 0.11, sz * 0.19), 0.11, 0.045, INK)
		disc(comp, Vector3(-0.24, 0.11, sz * 0.215), 0.055, 0.012, STEEL)
	box(comp, Vector3(0.24, 0.07, 0), Vector3(0.05, 0.14, 0.28), INK)
	# Red pressurized horizontal air cylinder tank + rounded end caps.
	disc(comp, Vector3(0, 0.27, 0), 0.16, 0.62, RED, Vector3(0, 0, 90))
	for sx in [-1, 1]:
		var end_cap := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.158
		sp.height = 0.316
		end_cap.mesh = sp
		end_cap.position = Vector3(sx * 0.31, 0.27, 0)
		end_cap.scale = Vector3(0.55, 1.0, 1.0)
		end_cap.material_override = surfaces[RED]
		comp.add_child(end_cap)
	# Twin-cylinder black cast-iron compressor pump + motor housing + brass pressure gauge.
	box(comp, Vector3(0, 0.44, 0), Vector3(0.42, 0.04, 0.20), INK)
	box(comp, Vector3(-0.08, 0.56, 0), Vector3(0.18, 0.20, 0.18), "263238")
	disc(comp, Vector3(0.12, 0.56, 0), 0.085, 0.20, INK, Vector3(0, 0, 90))
	disc(comp, Vector3(0.02, 0.52, 0.14), 0.038, 0.018, BRASS)
	disc(comp, Vector3(0.02, 0.52, 0.152), 0.030, 0.006, IVORY)
	# Coiled teal pneumatic air hose hanging on front of compressor.
	for i in range(4):
		rim(comp, Vector3(0.20, 0.32, 0.16 + i * 0.018), 0.075, 0.010, TEAL)

	# 5. Lift Motor Hidrolik (Compact Hydraulic Scissor Lift Table) on right-front floor bay!
	var lift := group(lv3_group, "LiftMotorHidrolik", Vector3(1.62, FLOOR_Y, 0.88))
	lift.rotation_degrees.y = -24.0
	# Heavy floor base frame (y = 0.0 .. 0.06).
	box(lift, Vector3(0, 0.03, 0), Vector3(1.12, 0.06, 0.58), INK)
	# Hydraulic scissor arms + central hydraulic ram cylinder.
	for sz in [-1, 1]:
		box(lift, Vector3(0, 0.20, sz * 0.22), Vector3(0.76, 0.055, 0.036), HAZARD_Y, Vector3(0, 0, 26))
		box(lift, Vector3(0, 0.20, sz * 0.22), Vector3(0.76, 0.055, 0.036), HAZARD_Y, Vector3(0, 0, -26))
	disc(lift, Vector3(0, 0.19, 0), 0.034, 0.44, CHROME, Vector3(0, 0, 62))
	disc(lift, Vector3(-0.08, 0.15, 0), 0.048, 0.26, RED, Vector3(0, 0, 62))
	# Elevated steel motorcycle lift deck (local y = 0.38) with yellow safety edge & wheel chock!
	box(lift, Vector3(0, 0.38, 0), Vector3(1.22, 0.055, 0.62), "4d5c66")
	box(lift, Vector3(0, 0.38, 0.312), Vector3(1.22, 0.042, 0.012), HAZARD_Y)
	box(lift, Vector3(0, 0.38, -0.312), Vector3(1.22, 0.042, 0.012), HAZARD_Y)
	# Front wheel chock clamp on deck.
	box(lift, Vector3(-0.48, 0.49, 0), Vector3(0.06, 0.18, 0.22), RED)
	for sz in [-1, 1]:
		box(lift, Vector3(-0.42, 0.47, sz * 0.095), Vector3(0.16, 0.14, 0.025), INK)

	# 6. Extra Pro Floor ESD Trim & Cool-Neutral Pro Lighting!
	for sx in [-1, 1]:
		box(lv3_group, Vector3(sx * 1.22, FLOOR_Y + 0.003, 0.72), Vector3(0.18, 0.004, 0.18), HAZARD_Y)
		box(lv3_group, Vector3(sx * 1.22, FLOOR_Y + 0.003, -0.78), Vector3(0.18, 0.004, 0.18), HAZARD_Y)
	lv3_light = OmniLight3D.new()
	lv3_group.add_child(lv3_light)
	lv3_light.position = Vector3(1.35, 1.08, -0.35)
	lv3_light.light_color = Color("eef7ff")
	lv3_light.light_energy = 0.26
	lv3_light.omni_range = 4.2
	lv3_light.omni_attenuation = 1.35
	lv3_group.hide()

func _build_rare_trophy_t34(parent: Node3D, item_id: String) -> Node3D:
	var t := group(parent, "Trofi_" + item_id, Vector3.ZERO)
	disc(t, Vector3(0, 0.008, 0), 0.020, 0.016, INK, Vector3.ZERO)
	rim(t, Vector3(0, 0.016, 0), 0.019, 0.0025, GOLD, Vector3.ZERO)
	var idx := RARE_ORDER_T34.find(item_id)
	if idx >= 0:
		var builder = T34_SCRIPTS[idx].new()
		if builder.has_method("build_rare_trophy"):
			builder.call("build_rare_trophy", t)
		else:
			disc(t, Vector3(0, 0.05, 0), 0.02, 0.02, GOLD)
		builder.free()
	return t

func build_level4_workshop() -> void:
	# Visible Workshop Level 4 ("Bengkel Besar"):
	# overhead bridge crane with travelling hoist, engine bay (ruang mesin) with engine on stand,
	# 15-slot rare component cabinet for tiers 3 & 4, live reputation board, high-bay lamps, orange steel trim.
	lv4_group = group(self, "BengkelLv4", Vector3.ZERO)

	# 1. Wall plaque "BENGKEL BESAR · LV. 4" (swaps out the Lv. 3 plaque, hidden when Lv. 5 active).
	lv4_plaque_group = group(lv4_group, "PlakatLv4", Vector3.ZERO)
	box(lv4_plaque_group, Vector3(-0.18, 0.24, -1.61), Vector3(1.00, 0.19, 0.030), HAZARD_Y)
	box(lv4_plaque_group, Vector3(-0.18, 0.24, -1.593), Vector3(0.94, 0.145, 0.008), INK)
	var plaque4 := Label3D.new()
	lv4_plaque_group.add_child(plaque4)
	plaque4.text = "BENGKEL BESAR  ·  LV. 4"
	plaque4.font = preload("res://assets/Barlow-Bold.ttf")
	plaque4.font_size = 50
	plaque4.pixel_size = 0.0014
	plaque4.outline_size = 0
	plaque4.modulate = Color(HAZARD_Y)
	plaque4.position = Vector3(-0.18, 0.24, -1.585)

	# 2. Bench upgrade: safety-orange steel trim along the front and back edges + LED strip.
	box(lv4_group, Vector3(0, -0.008, BENCH_FRONT_Z + 0.012), Vector3(BENCH_WIDTH + 0.02, 0.018, 0.014), "d9732a")
	box(lv4_group, Vector3(0, 0.002, BENCH_FRONT_Z + 0.020), Vector3(BENCH_WIDTH + 0.02, 0.003, 0.004), HAZARD_Y)
	box(lv4_group, Vector3(0, 0.074, BENCH_BACK_Z + 0.012), Vector3(1.40, 0.008, 0.008), "eef8ff")

	# 3. Overhead bridge crane: two runway beams along X, bridge beam along Z, trolley, chain and hook.
	var crane := group(lv4_group, "CraneAtas", Vector3.ZERO)
	for rz in [-1.18, 1.42]:
		box(crane, Vector3(0, 1.88, rz), Vector3(5.0, 0.12, 0.09), HAZARD_Y)
		box(crane, Vector3(0, 1.88, rz), Vector3(5.0, 0.05, 0.12), "d9732a")
		for hx in [-2.45, 2.45]:
			box(crane, Vector3(hx, 1.40, rz), Vector3(0.10, 0.92, 0.10), INK)
			box(crane, Vector3(hx, FLOOR_Y + 0.01, rz), Vector3(0.28, 0.02, 0.28), "253337")
	crane_bridge = group(crane, "JembatanCrane", Vector3(-1.75, 0, 0))
	box(crane_bridge, Vector3(0, 1.80, 0.12), Vector3(0.14, 0.16, 2.76), HAZARD_Y)
	box(crane_bridge, Vector3(0, 1.72, 0.12), Vector3(0.20, 0.04, 2.76), INK)
	for ez in [-1.18, 1.42]:
		box(crane_bridge, Vector3(0, 1.79, ez), Vector3(0.28, 0.10, 0.20), INK)
		for wz in [-0.07, 0.07]:
			disc(crane_bridge, Vector3(0, 1.84, ez + wz), 0.034, 0.03, STEEL, Vector3(0, 0, 90))
	crane_trolley = group(crane_bridge, "TrolliHoist", Vector3(0, 1.64, 0.45))
	box(crane_trolley, Vector3.ZERO, Vector3(0.26, 0.16, 0.22), RED)
	box(crane_trolley, Vector3(0, 0.09, 0), Vector3(0.30, 0.03, 0.26), INK)
	disc(crane_trolley, Vector3(0, -0.02, 0.116), 0.040, 0.012, STEEL)
	crane_hook = group(crane_trolley, "KaitHoist", Vector3(0, -0.30, 0))
	var chain_len := 0.60
	for i in range(14):
		var link := box(crane_trolley, Vector3(0, -0.10 - i * (chain_len / 14.0), 0), Vector3(0.012, 0.030, 0.007), STEEL, Vector3(0, 90 if i % 2 == 0 else 0, 0))
		link.name = "MataRantaiCrane"
	crane_hook.position = Vector3(0, -0.10 - chain_len, 0)
	box(crane_hook, Vector3(0, 0.02, 0), Vector3(0.05, 0.09, 0.05), RED)
	rim(crane_hook, Vector3(0, -0.07, 0), 0.034, 0.008, STEEL, Vector3(90, 0, 0))
	box(crane_hook, Vector3(0.03, -0.045, 0), Vector3(0.012, 0.03, 0.014), STEEL)

	# 4. High-bay LED lamps hanging from the runway (warm-neutral).
	for lx in [-1.0, 1.1]:
		box(lv4_group, Vector3(lx, 1.62, -0.10), Vector3(0.90, 0.045, 0.16), INK)
		box(lv4_group, Vector3(lx, 1.595, -0.10), Vector3(0.84, 0.008, 0.12), "eef8ff")
		box(lv4_group, Vector3(lx, 1.80, -0.10), Vector3(0.012, 0.18, 0.012), STEEL)
	lv4_light = OmniLight3D.new()
	lv4_group.add_child(lv4_light)
	lv4_light.position = Vector3(0.05, 1.40, 0.20)
	lv4_light.light_color = Color("fff1dc")
	lv4_light.light_energy = 0.30
	lv4_light.omni_range = 4.6
	lv4_light.omni_attenuation = 1.3

	# 5. Engine bay (ruang mesin) on the left floor: dark rubber floor, hazard border, engine on stand, drums, trolley.
	var bay := group(lv4_group, "RuangMesin", Vector3(-1.78, FLOOR_Y, 0.42))
	box(bay, Vector3(0, 0.004, 0), Vector3(1.28, 0.008, 1.22), "1d262b")
	for sx in [-1, 1]:
		box(bay, Vector3(sx * 0.62, 0.010, 0), Vector3(0.045, 0.004, 1.22), HAZARD_Y)
	for sz in [-1, 1]:
		box(bay, Vector3(0, 0.010, sz * 0.59), Vector3(1.28, 0.004, 0.045), HAZARD_Y)
	var bay_label := Label3D.new()
	bay.add_child(bay_label)
	bay_label.text = "RUANG MESIN"
	bay_label.font = preload("res://assets/Barlow-Bold.ttf")
	bay_label.font_size = 64
	bay_label.pixel_size = 0.0034
	bay_label.outline_size = 0
	bay_label.modulate = Color(HAZARD_Y)
	bay_label.rotation_degrees = Vector3(-90, 0, 0)
	bay_label.position = Vector3(0, 0.016, 0.44)
	# Engine stand + inline engine block.
	var stand := group(bay, "DudukanMesin", Vector3(0, 0, -0.08))
	box(stand, Vector3(0, 0.07, 0), Vector3(0.84, 0.05, 0.10), INK)
	box(stand, Vector3(0, 0.07, 0), Vector3(0.10, 0.05, 0.84), INK)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			disc(stand, Vector3(sx * 0.40, 0.032, sz * 0.40), 0.032, 0.03, STEEL, Vector3(0, 0, 90))
	box(stand, Vector3(0, 0.30, 0), Vector3(0.10, 0.48, 0.10), "d9732a")
	var eng := group(stand, "MesinContoh", Vector3(0, 0.62, 0))
	box(eng, Vector3(0, 0, 0), Vector3(0.62, 0.20, 0.28), "5f6a70")
	box(eng, Vector3(0, 0.125, 0), Vector3(0.58, 0.06, 0.26), "7a858b")
	box(eng, Vector3(0, 0.19, 0), Vector3(0.52, 0.07, 0.22), INK)
	for i in range(4):
		var ex := -0.21 + i * 0.14
		disc(eng, Vector3(ex, 0.14, 0.15), 0.024, 0.10, CHROME, Vector3(90, 0, 0))
		disc(eng, Vector3(ex, 0.235, 0), 0.014, 0.05, STEEL, Vector3.ZERO)
	box(eng, Vector3(0, -0.14, 0), Vector3(0.50, 0.08, 0.24), INK)
	disc(eng, Vector3(0.33, 0, 0), 0.10, 0.04, STEEL, Vector3(0, 0, 90))
	disc(eng, Vector3(0.36, 0, 0), 0.07, 0.03, "d9732a", Vector3(0, 0, 90))
	# Oil drums and a roll-around tool trolley.
	for k in range(2):
		var drum := group(bay, "DrumOli", Vector3(-0.50 + k * 0.30, 0, 0.44))
		disc(drum, Vector3(0, 0.29, 0), 0.115, 0.58, ESD_BLUE if k == 0 else RED, Vector3.ZERO)
		rim(drum, Vector3(0, 0.58, 0), 0.113, 0.007, STEEL, Vector3.ZERO)
		rim(drum, Vector3(0, 0.29, 0), 0.115, 0.006, INK, Vector3.ZERO)
	var trolley := group(bay, "TrolliPeralatan", Vector3(0.48, 0, 0.42))
	box(trolley, Vector3(0, 0.40, 0), Vector3(0.46, 0.62, 0.30), "d9732a")
	box(trolley, Vector3(0, 0.725, 0), Vector3(0.50, 0.03, 0.34), INK)
	for r in range(3):
		box(trolley, Vector3(0, 0.55 - r * 0.15, 0.155), Vector3(0.40, 0.11, 0.012), "b85f20")
		box(trolley, Vector3(0, 0.57 - r * 0.15, 0.165), Vector3(0.20, 0.016, 0.014), STEEL)
	for sx in [-1, 1]:
		disc(trolley, Vector3(sx * 0.19, 0.045, 0.10), 0.045, 0.03, INK, Vector3(0, 0, 90))
		disc(trolley, Vector3(sx * 0.19, 0.045, -0.10), 0.045, 0.03, INK, Vector3(0, 0, 90))

	# 6. Rare component cabinet for tiers 3 & 4 (15 slots, 3 shelves) next to T1-2 rare rack, clear of right storage shelves.
	lv4_rare_rack = group(lv4_group, "RakLangkaTingkat34", Vector3(-2.10, FLOOR_Y, -1.32))
	lv4_rare_rack.rotation_degrees.y = 18.0
	box(lv4_rare_rack, Vector3(0, 0.31, 0), Vector3(0.88, 0.62, 0.22), "2b2928")
	box(lv4_rare_rack, Vector3(0, 0.63, 0), Vector3(0.92, 0.024, 0.25), INK)
	for sx in [-1, 1]:
		box(lv4_rare_rack, Vector3(sx * 0.21, 0.31, 0.112), Vector3(0.38, 0.50, 0.012), "383533")
		box(lv4_rare_rack, Vector3(sx * 0.06, 0.36, 0.124), Vector3(0.016, 0.08, 0.014), BRASS)
	box(lv4_rare_rack, Vector3(0, 1.13, -0.095), Vector3(0.86, 0.98, 0.024), "192126")
	for sx in [-1, 1]:
		box(lv4_rare_rack, Vector3(sx * 0.43, 1.13, 0), Vector3(0.028, 0.98, 0.22), INK)
	box(lv4_rare_rack, Vector3(0, 1.63, 0.005), Vector3(0.92, 0.048, 0.25), INK)
	box(lv4_rare_rack, Vector3(0, 1.604, 0.122), Vector3(0.88, 0.010, 0.012), HAZARD_Y)
	var hdr := Label3D.new()
	lv4_rare_rack.add_child(hdr)
	hdr.text = "KOLEKSI LANGKA  ·  TINGKAT 3 & 4"
	hdr.font = preload("res://assets/Barlow-Bold.ttf")
	hdr.font_size = 32
	hdr.pixel_size = 0.0010
	hdr.outline_size = 0
	hdr.modulate = Color(IVORY)
	hdr.position = Vector3(0, 1.634, 0.132)
	var t34_shelf_ys := [0.892, 1.132, 1.372]
	for shelf_y in [0.88, 1.12, 1.36]:
		box(lv4_rare_rack, Vector3(0, shelf_y, 0), Vector3(0.84, 0.016, 0.20), INK)
		box(lv4_rare_rack, Vector3(0, shelf_y - 0.012, 0.05), Vector3(0.78, 0.008, 0.016), "ffe7ad")
	var lamp4 := OmniLight3D.new()
	lv4_rare_rack.add_child(lamp4)
	lamp4.position = Vector3(0, 1.18, 0.26)
	lamp4.light_color = Color("ffdca0")
	lamp4.light_energy = 0.22
	lamp4.omni_range = 1.5
	for i in range(RARE_ORDER_T34.size()):
		var item_id: String = RARE_ORDER_T34[i]
		var row := i / 5
		var col := i % 5
		var ped := group(lv4_rare_rack, "Dudukan_" + item_id, Vector3(-0.31 + col * 0.155, t34_shelf_ys[row], 0.01))
		box(ped, Vector3(0, 0.010, 0), Vector3(0.115, 0.020, 0.125), "263238")
		box(ped, Vector3(0, 0.021, 0), Vector3(0.098, 0.004, 0.108), "d9732a" if row == 2 else ESD_BLUE)
		box(ped, Vector3(0, 0.010, 0.064), Vector3(0.044, 0.009, 0.004), GOLD)
		var trophy := _build_rare_trophy_t34(ped, item_id)
		trophy.position = Vector3(0, 0.028, 0)
		trophy.visible = false
		rare_displays_t34[item_id] = trophy

	# 7. Live reputation board (papan reputasi) on the rear wall, left of the window.
	var board := group(lv4_group, "PapanReputasi", Vector3(-2.88, 0.80, -1.62))
	box(board, Vector3.ZERO, Vector3(0.96, 0.62, 0.04), INK)
	box(board, Vector3(0, 0, 0.022), Vector3(0.90, 0.56, 0.006), "10181c")
	box(board, Vector3(0, 0.30, 0.018), Vector3(0.98, 0.02, 0.05), HAZARD_Y)
	var board_title := Label3D.new()
	board.add_child(board_title)
	board_title.text = "PAPAN REPUTASI"
	board_title.font = preload("res://assets/Barlow-Bold.ttf")
	board_title.font_size = 40
	board_title.pixel_size = 0.0014
	board_title.outline_size = 0
	board_title.modulate = Color(HAZARD_Y)
	board_title.position = Vector3(0, 0.20, 0.03)
	rep_board_label = Label3D.new()
	board.add_child(rep_board_label)
	rep_board_label.font = preload("res://assets/Barlow-Bold.ttf")
	rep_board_label.font_size = 44
	rep_board_label.pixel_size = 0.0013
	rep_board_label.outline_size = 0
	rep_board_label.modulate = Color(IVORY)
	rep_board_label.position = Vector3(0, 0.03, 0.03)
	rep_board_label.text = "REP. 0  ·  ★ 0"
	rep_board_bars.clear()
	for i in range(10):
		var bar := box(board, Vector3(-0.36 + i * 0.08, -0.17, 0.028), Vector3(0.060, 0.06, 0.006), "2e3b41")
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color("2e3b41")
		bmat.emission_enabled = true
		bmat.emission = Color("000000")
		bar.material_override = bmat
		rep_board_bars.append(bmat)
	lv4_group.hide()

# Papan reputasi di dinding: angka dan 10 segmen LED mengikuti reputasi, bintang dan barang tuntas.
func update_reputation_board(reputation: int, stars: int, finished_items: int) -> void:
	if rep_board_label == null:
		return
	rep_board_label.text = "REP. %d  ·  ★ %d\nBARANG %d/50" % [reputation, stars, finished_items]
	var lit := clampi(reputation / 10, 0, 10)
	for i in range(rep_board_bars.size()):
		var m: StandardMaterial3D = rep_board_bars[i]
		var on := i < lit
		m.albedo_color = Color("5ef2c8") if on else Color("2e3b41")
		m.emission = Color("5ef2c8") if on else Color("000000")
		m.emission_energy_multiplier = 1.2 if on else 0.0

# Crane atas membantu komponen berat: jembatan bergeser ke atas meja dan kait turun.
func crane_assist(active: bool) -> void:
	if crane_bridge == null or current_level < 4:
		return
	if crane_active == active:
		return
	crane_active = active
	if crane_tween:
		crane_tween.kill()
	crane_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(true)
	crane_tween.tween_property(crane_bridge, "position:x", 0.10 if active else -1.75, 0.8)
	crane_tween.tween_property(crane_trolley, "position:z", -0.02 if active else 0.45, 0.8)
	crane_tween.tween_property(crane_trolley, "position:y", 1.46 if active else 1.64, 0.8)

func _build_rare_trophy_t45(parent: Node3D, item_id: String) -> Node3D:
	var t := group(parent, "Trofi_" + item_id, Vector3.ZERO)
	disc(t, Vector3(0, 0.008, 0), 0.020, 0.016, INK, Vector3.ZERO)
	rim(t, Vector3(0, 0.016, 0), 0.019, 0.0025, GOLD, Vector3.ZERO)
	var idx := RARE_ORDER_T45.find(item_id)
	if idx >= 0:
		var builder = T45_SCRIPTS[idx].new()
		if builder.has_method("build_rare_trophy"):
			builder.call("build_rare_trophy", t)
		else:
			disc(t, Vector3(0, 0.05, 0), 0.02, 0.02, GOLD)
		builder.free()
	return t

func build_level5_workshop() -> void:
	# Visible Workshop Level 5 ("Markas Breakdown"):
	# Two-story mezzanine gallery & stairs, 15-slot rare showcase (items 36-50),
	# dedicated testing & calibration bay (ruang uji), VIP customer queue stanchions & Lv. 5 gold plaque.
	lv5_group = group(self, "BengkelLv5", Vector3.ZERO)

	# 1. Wall plaque "MARKAS BREAKDOWN · LV. 5" (gold & cyan HQ crest).
	box(lv5_group, Vector3(-0.18, 0.24, -1.61), Vector3(1.16, 0.21, 0.034), GOLD)
	box(lv5_group, Vector3(-0.18, 0.24, -1.591), Vector3(1.10, 0.16, 0.010), "0e171c")
	var plaque5 := Label3D.new()
	lv5_group.add_child(plaque5)
	plaque5.text = "MARKAS BREAKDOWN  ·  LV. 5"
	plaque5.font = preload("res://assets/Barlow-Bold.ttf")
	plaque5.font_size = 50
	plaque5.pixel_size = 0.0014
	plaque5.outline_size = 0
	plaque5.modulate = Color("5ef2c8")
	plaque5.position = Vector3(-0.18, 0.24, -1.582)

	# 2. Dua Lantai: Mezzanine second-floor steel deck, glass railing & industrial stairs.
	var mezz := group(lv5_group, "LantaiDuaMezzanine", Vector3.ZERO)
	# Elevated steel deck slab along rear wall (y = 1.48 m, well above counter & crane clearance).
	box(mezz, Vector3(0.10, 1.48, -1.24), Vector3(5.40, 0.09, 0.88), "26333b")
	box(mezz, Vector3(0.10, 1.44, -0.81), Vector3(5.42, 0.04, 0.04), GOLD)
	# Structural steel H-columns supporting the second floor (far left & far right, clear of workspace).
	for sx in [-2.50, 2.70]:
		box(mezz, Vector3(sx, 0.30, -0.86), Vector3(0.11, 2.36, 0.11), INK)
		box(mezz, Vector3(sx, FLOOR_Y + 0.015, -0.86), Vector3(0.24, 0.03, 0.24), GOLD)
	# Glass balustrade + chrome handrail on 2nd floor gallery.
	box(mezz, Vector3(0.10, 2.16, -0.82), Vector3(5.40, 0.03, 0.03), CHROME)
	for px in range(-5, 6):
		box(mezz, Vector3(px * 0.50, 1.84, -0.82), Vector3(0.025, 0.64, 0.025), INK)
	var rail_glass := box(mezz, Vector3(0.10, 1.84, -0.82), Vector3(5.32, 0.56, 0.012), "b8e6f5")
	var rgmat := StandardMaterial3D.new()
	rgmat.albedo_color = Color(0.72, 0.92, 0.98, 0.22)
	rgmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rgmat.roughness = 0.08
	rail_glass.material_override = rgmat
	# Upper floor display banner & illuminated glass showcase panels on mezzanine.
	var mezz_lbl := Label3D.new()
	mezz.add_child(mezz_lbl)
	mezz_lbl.text = "LANTAI 2  ·  GALERI MARKAS & RUANG UJI"
	mezz_lbl.font = preload("res://assets/Barlow-Bold.ttf")
	mezz_lbl.font_size = 42
	mezz_lbl.pixel_size = 0.0014
	mezz_lbl.outline_size = 0
	mezz_lbl.modulate = Color(GOLD)
	mezz_lbl.position = Vector3(0.10, 1.48, -0.785)
	# Industrial steel staircase ascending on the right side (x = 2.65).
	var stairs := group(mezz, "TanggaLantaiDua", Vector3(2.65, FLOOR_Y, 0.30))
	for s in range(9):
		var sy := 0.24 + s * 0.24
		var sz := 0.85 - s * 0.22
		box(stairs, Vector3(0, sy, sz), Vector3(0.68, 0.032, 0.22), "3b4952")
		box(stairs, Vector3(0, sy + 0.018, sz + 0.095), Vector3(0.66, 0.006, 0.018), GOLD)
	box(stairs, Vector3(-0.34, 1.24, -0.05), Vector3(0.035, 0.05, 2.30), CHROME, Vector3(44, 0, 0))

	# 3. Area Pamer Koleksi (15-slot Rare Showcase Cabinet for items 36-50, Tier 4b & Tier 5).
	lv5_rare_rack = group(lv5_group, "RakLangkaTingkat5", Vector3(-2.58, FLOOR_Y, -0.68))
	lv5_rare_rack.rotation_degrees.y = 65.0
	box(lv5_rare_rack, Vector3(0, 0.31, 0), Vector3(0.88, 0.62, 0.22), "1b2226")
	box(lv5_rare_rack, Vector3(0, 0.63, 0), Vector3(0.92, 0.024, 0.25), GOLD)
	for sx in [-1, 1]:
		box(lv5_rare_rack, Vector3(sx * 0.21, 0.31, 0.112), Vector3(0.38, 0.50, 0.012), "273138")
		box(lv5_rare_rack, Vector3(sx * 0.06, 0.36, 0.124), Vector3(0.016, 0.08, 0.014), GOLD)
	box(lv5_rare_rack, Vector3(0, 1.13, -0.095), Vector3(0.86, 0.98, 0.024), "11191e")
	for sx in [-1, 1]:
		box(lv5_rare_rack, Vector3(sx * 0.43, 1.13, 0), Vector3(0.028, 0.98, 0.22), INK)
	box(lv5_rare_rack, Vector3(0, 1.63, 0.005), Vector3(0.92, 0.048, 0.25), INK)
	box(lv5_rare_rack, Vector3(0, 1.604, 0.122), Vector3(0.88, 0.010, 0.012), "5ef2c8")
	var hdr5 := Label3D.new()
	lv5_rare_rack.add_child(hdr5)
	hdr5.text = "KOLEKSI LANGKA  ·  TINGKAT 5 EKSTREM"
	hdr5.font = preload("res://assets/Barlow-Bold.ttf")
	hdr5.font_size = 30
	hdr5.pixel_size = 0.0010
	hdr5.outline_size = 0
	hdr5.modulate = Color("5ef2c8")
	hdr5.position = Vector3(0, 1.634, 0.132)
	var t45_shelf_ys := [0.892, 1.132, 1.372]
	for shelf_y in [0.88, 1.12, 1.36]:
		box(lv5_rare_rack, Vector3(0, shelf_y, 0), Vector3(0.84, 0.016, 0.20), INK)
		box(lv5_rare_rack, Vector3(0, shelf_y - 0.012, 0.05), Vector3(0.78, 0.008, 0.016), "a8f5ff")
	for i in range(RARE_ORDER_T45.size()):
		var item_id: String = RARE_ORDER_T45[i]
		var row := i / 5
		var col := i % 5
		var ped := group(lv5_rare_rack, "Dudukan_" + item_id, Vector3(-0.31 + col * 0.155, t45_shelf_ys[row], 0.01))
		box(ped, Vector3(0, 0.010, 0), Vector3(0.115, 0.020, 0.125), "1d2930")
		box(ped, Vector3(0, 0.021, 0), Vector3(0.098, 0.004, 0.108), GOLD if row > 0 else "d9732a")
		box(ped, Vector3(0, 0.010, 0.064), Vector3(0.044, 0.009, 0.004), "5ef2c8")
		var trophy := _build_rare_trophy_t45(ped, item_id)
		trophy.position = Vector3(0, 0.028, 0)
		trophy.visible = false
		rare_displays_t45[item_id] = trophy

	# 4. Ruang Uji & Kalibrasi (Bench-top telemetry oscilloscope + floor calibration bay on right).
	var test_unit := group(lv5_group, "RuangUjiKonsol", Vector3(-0.62, 0.004, -0.28))
	test_unit.rotation_degrees.y = 24.0
	box(test_unit, Vector3(0, 0.056, 0), Vector3(0.20, 0.112, 0.12), INK)
	box(test_unit, Vector3(0, 0.062, 0.062), Vector3(0.17, 0.076, 0.004), "15242b")
	box(test_unit, Vector3(-0.015, 0.068, 0.065), Vector3(0.11, 0.048, 0.003), "5ef2c8")
	if surfaces.has("5ef2c8"):
		surfaces["5ef2c8"].shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for b_i in range(3):
		disc(test_unit, Vector3(0.058, 0.082 - b_i * 0.020, 0.065), 0.008, 0.006, GOLD)
	# Dedicated Ruang Uji floor pad & diagnostic arch on right bay.
	var test_bay := group(lv5_group, "RuangUjiLantai", Vector3(1.52, FLOOR_Y, 0.18))
	box(test_bay, Vector3(0, 0.005, 0), Vector3(0.95, 0.010, 0.95), "17252b")
	for sx in [-1, 1]:
		box(test_bay, Vector3(sx * 0.45, 0.012, 0), Vector3(0.032, 0.004, 0.95), "5ef2c8")
	var tb_lbl := Label3D.new()
	test_bay.add_child(tb_lbl)
	tb_lbl.text = "RUANG UJI"
	tb_lbl.font = preload("res://assets/Barlow-Bold.ttf")
	tb_lbl.font_size = 56
	tb_lbl.pixel_size = 0.0030
	tb_lbl.outline_size = 0
	tb_lbl.modulate = Color("5ef2c8")
	tb_lbl.rotation_degrees = Vector3(-90, 0, 0)
	tb_lbl.position = Vector3(0, 0.016, 0.34)

	# 5. VIP Customer Queue Stanchions (antrean pelanggan 3 slot di konter).
	var queue_lane := group(lv5_group, "AntreanPelangganLv5", Vector3.ZERO)
	box(queue_lane, Vector3(-0.22, FLOOR_Y + 0.004, -0.96), Vector3(1.55, 0.006, 0.48), "26353d")
	box(queue_lane, Vector3(-0.22, FLOOR_Y + 0.006, -0.73), Vector3(1.55, 0.004, 0.026), GOLD)
	for sx in [-0.98, 0.54]:
		disc(queue_lane, Vector3(sx, FLOOR_Y + 0.015, -0.72), 0.065, 0.030, INK, Vector3.ZERO)
		disc(queue_lane, Vector3(sx, FLOOR_Y + 0.42, -0.72), 0.016, 0.80, GOLD, Vector3.ZERO)
		dome(queue_lane, Vector3(sx, FLOOR_Y + 0.83, -0.72), 0.024, 0.026, GOLD)

	# 6. HQ Warm-Cyan Ambient Fill Light for 2nd floor & showcase.
	lv5_light = OmniLight3D.new()
	lv5_group.add_child(lv5_light)
	lv5_light.position = Vector3(-0.15, 1.95, -0.40)
	lv5_light.light_color = Color("e2fbff")
	lv5_light.light_energy = 0.34
	lv5_light.omni_range = 5.4
	lv5_light.omni_attenuation = 1.25
	lv5_group.hide()

func visible_rare_count_t34() -> int:
	var n := 0
	for item_id in rare_displays_t34:
		if rare_displays_t34[item_id].visible:
			n += 1
	return n

func visible_rare_count_t45() -> int:
	var n := 0
	for item_id in rare_displays_t45:
		if rare_displays_t45[item_id].visible:
			n += 1
	return n

func apply_workshop_level(level: int) -> void:
	current_level = clampi(level, 1, 5)
	var is_lv2 := current_level >= 2
	var is_lv3 := current_level >= 3
	var is_lv4 := current_level >= 4
	var is_lv5 := current_level >= 5
	if lv3_plaque_group:
		lv3_plaque_group.visible = is_lv3 and not is_lv4
	if lv4_plaque_group:
		lv4_plaque_group.visible = is_lv4 and not is_lv5
	if lv4_group:
		lv4_group.visible = is_lv4
	if lv5_group:
		lv5_group.visible = is_lv5
	if not is_lv4:
		crane_active = false
	if wood_top:
		wood_top.visible = not is_lv2
	if floor_lv1:
		floor_lv1.visible = not is_lv2
	if tray_lv1:
		tray_lv1.visible = not is_lv2
	if lv2_group:
		lv2_group.visible = is_lv2
	if lv2_plaque_group:
		lv2_plaque_group.visible = is_lv2 and not is_lv3
	if cutting_mat_lv1:
		cutting_mat_lv1.visible = not is_lv3
	if lv3_group:
		lv3_group.visible = is_lv3

func apply_lamp_upgrade(owned: bool) -> void:
	task.light_energy = 9 if owned else 5

func apply_rack_upgrade(owned: bool) -> void:
	if owned and extra_rack == null:
		extra_rack = group(self, "RakTambahan", rack.position + Vector3(0, 0, -0.22))
		tray(extra_rack)
		add_finish(4.5)
	if extra_rack:
		extra_rack.visible = owned
