extends "res://game/item_base.gd"

# Item 20: Printer 3D mini (Desktop mini 3D printer gantry with hot-pull filament & cool-nozzle sequence!)
# Metric scale: 25 cm wide x 25.5 cm tall x 19 cm deep, seated flush on mat (y = 0.004).
# Unique challenge: Filamen macet ditarik SAAT PANAS (step 0), lalu tunggu nozzle MENDINGIN (LED hijau) sebelum membuka hotend & nozzle!
var heat_level := 1.0 # 1.0 = hot (red) for filament hot-pull -> cools down to 0.0 (green) after step 0!
var cooling_active := false
var temp_led_mat: StandardMaterial3D
var heater_block_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Heavy aluminum base plinth & front control LCD screen resting flush on mat (y = 0.0 .. 0.038).
	box(self, Vector3(0, 0.018, 0), Vector3(0.228, 0.036, 0.178), DARK_METAL)
	box(self, Vector3(0, 0.020, 0.091), Vector3(0.088, 0.022, 0.004), INK)
	box(self, Vector3(-0.014, 0.020, 0.094), Vector3(0.044, 0.014, 0.002), "38c8d8")
	disc(self, Vector3(0.028, 0.020, 0.095), 0.007, 0.006, CHROME)
	# Heated print bed plate & spring posts seated above base.
	box(self, Vector3(0, 0.046, 0), Vector3(0.148, 0.008, 0.148), INK)
	box(self, Vector3(0, 0.051, 0), Vector3(0.136, 0.002, 0.136), "2e444e")
	# Vertical dual aluminum extrusion gantry towers & top crossbar (top y ~ 0.252 m).
	for sx in [-1, 1]:
		box(self, Vector3(sx * 0.098, 0.142, -0.012), Vector3(0.020, 0.214, 0.022), DARK_METAL)
		disc(self, Vector3(sx * 0.082, 0.142, -0.012), 0.0038, 0.205, CHROME, Vector3.ZERO)
	box(self, Vector3(0, 0.244, -0.012), Vector3(0.218, 0.018, 0.024), DARK_METAL)
	# Side-mounted teal PLA filament spool on right flank (+X).
	disc(self, Vector3(0.118, 0.184, -0.012), 0.038, 0.020, INK, Vector3(0, 0, 90))
	disc(self, Vector3(0.118, 0.184, -0.012), 0.032, 0.016, TEAL, Vector3(0, 0, 90))
	# Horizontal X-axis gantry rail & printhead carriage at y = 0.148.
	box(self, Vector3(0, 0.148, -0.006), Vector3(0.184, 0.016, 0.016), STEEL)
	box(self, Vector3(0, 0.144, 0.012), Vector3(0.056, 0.054, 0.032), DARK_METAL)
	# Internal aluminum heatsink fins & glowing heater block (exposed when shroud is lifted!).
	for i in range(4):
		box(self, Vector3(0, 0.144 + i * 0.007, 0.028), Vector3(0.028, 0.003, 0.018), CHROME)
	var hblock := box(self, Vector3(0, 0.122, 0.028), Vector3(0.024, 0.012, 0.018), RED)
	heater_block_mat = StandardMaterial3D.new()
	heater_block_mat.albedo_color = Color("d95428")
	heater_block_mat.metallic = 0.55
	heater_block_mat.roughness = 0.30
	heater_block_mat.emission_enabled = true
	heater_block_mat.emission = Color("e84a1e")
	heater_block_mat.emission_energy_multiplier = 0.9
	hblock.material_override = heater_block_mat
	# Prominent Nozzle Temperature LED on top of carriage (Red = Hot 210°C -> Amber -> Green = Cool 35°C!).
	var led := disc(self, Vector3(-0.022, 0.168, 0.030), 0.0065, 0.004, RED)
	temp_led_mat = StandardMaterial3D.new()
	temp_led_mat.albedo_color = Color("e83a2c")
	temp_led_mat.emission_enabled = true
	temp_led_mat.emission = Color("e83a2c")
	temp_led_mat.emission_energy_multiplier = 1.1
	led.material_override = temp_led_mat
	# Hidden rare Ruby Precision Nozzle Core inside hotend bay!
	var rare := make_rare_accent(self, Vector3(0.018, 0.132, 0.028), 0.009, "NozzleRubyPresisi")
	disc(rare, Vector3(0, 0, 0.003), 0.005, 0.004, RED)

	# --- 4 Interactive Components ---
	# Piece 0: Filamen macet (Tangan / Tang — pulled while hot at step 0, then initiates cooling!)
	var filament := group(self, "FilamenMacet", Vector3(0, 0.184, 0.026))
	disc(filament, Vector3(0, 0.012, 0), 0.0045, 0.044, TEAL, Vector3.ZERO)
	box(filament, Vector3(0.022, 0.028, 0), Vector3(0.048, 0.006, 0.006), TEAL, Vector3(0, 0, -24))
	disc(filament, Vector3(0, -0.006, 0), 0.007, 0.008, BRASS, Vector3.ZERO)
	pieces.append(filament)
	# Piece 1: Sekrup kipas hotend (PH1 rotary screw — requires cooled green LED!)
	var fan_screw := make_screw(self, Vector3(0.024, 0.154, 0.048), 0.0052)
	pieces.append(fan_screw)
	# Piece 2: Selubung hotend (Tangan / Tang cooling fan shroud — requires cooled green LED!)
	var shroud := group(self, "SelubungHotend", Vector3(0, 0.144, 0.042))
	box(shroud, Vector3.ZERO, Vector3(0.056, 0.048, 0.014), TEAL)
	disc(shroud, Vector3(0, 0, 0.008), 0.018, 0.004, INK)
	rim(shroud, Vector3(0, 0, 0.009), 0.018, 0.0025, IVORY)
	pieces.append(shroud)
	# Piece 3: Nozzle kuningan (PH0 / Tang brass precision nozzle tip — requires cooled green LED!)
	var nozzle := group(self, "NozzleKuningan", Vector3(0, 0.111, 0.028))
	disc(nozzle, Vector3(0, 0.004, 0), 0.007, 0.010, BRASS, Vector3.ZERO)
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0065
	cone.bottom_radius = 0.0018
	cone.height = 0.010
	part(nozzle, cone, Vector3(0, -0.005, 0), GOLD)
	pieces.append(nozzle)
	add_finish(22.0)
	_refresh_thermal_visuals()

func _process(delta: float) -> void:
	if cooling_active and heat_level > 0.0:
		heat_level = maxf(0.0, heat_level - delta / 1.35)
		_refresh_thermal_visuals()

func is_cooled() -> bool:
	return heat_level <= 0.05

func _refresh_thermal_visuals() -> void:
	if temp_led_mat:
		var col: Color
		if heat_level > 0.55:
			col = Color("e83a2c")
		elif heat_level > 0.05:
			col = Color("f0a830")
		else:
			col = Color(SAFE_GREEN)
		temp_led_mat.albedo_color = col
		temp_led_mat.emission = col
	if heater_block_mat:
		heater_block_mat.albedo_color = Color("9aa6ad").lerp(Color("d95428"), heat_level)
		heater_block_mat.emission_energy_multiplier = 0.9 * heat_level

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	if step == 0:
		heat_level = 1.0
		cooling_active = false
		flags["filament_hot_pulled"] = false
		flags["printer_cooled"] = false
	elif step >= 1:
		flags["filament_hot_pulled"] = true
		cooling_active = true
		flags["printer_cooled"] = is_cooled()
	_refresh_thermal_visuals()

func get_spec() -> Dictionary:
	return {
		"id": "printer3d",
		"index": 19,
		"name": "Printer 3D mini",
		"icon": "printer3d",
		"tier": 2,
		"base_pay": 340,
		"base_xp": 320,
		"target_time": 54.0,
		"camera_center": Vector3(0.0, 0.132, 0.01),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Filamen macet",
				"reassemble_name": "Umpan filamen",
				"material": "PLA · Tarik saat panas!",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.036, 0.012),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(0, 0, 0),
				"icon": "printer3d",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Tarik panas",
				"verb_install": "Masukkan",
				"special": "hot_pull_filament"
			},
			{
				"name": "Sekrup kipas cetak",
				"material": "Tunggu nozzle dingin",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.014),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": "thermal_safe"
			},
			{
				"name": "Selubung hotend",
				"material": "Kipas pendingin",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.042),
				"grip_offset": Vector3(0.030, 0, 0),
				"slot": Vector3(0.35, 0.016, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "printer3d",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Tutup",
				"special": "thermal_safe"
			},
			{
				"name": "Nozzle kuningan",
				"material": "0.4 mm · Tunggu dingin",
				"tool": 1,
				"alt_tool": 3,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, -0.012, 0.014),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.39, 0.016, 0.01),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "printer3d",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas dingin",
				"verb_install": "Pasang rapat",
				"special": "thermal_safe"
			}
		]
	}
