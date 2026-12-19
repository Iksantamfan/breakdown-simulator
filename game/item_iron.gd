extends "res://game/item_base.gd"

# Item 6: Setrika (Household dry/steam electric iron with thermal cooling indicator)
# Metric scale: 23.5 cm long x 11.4 cm wide x 13.6 cm tall, seated flush on mat (y = 0.004).
# Unique challenge: Elemen pemanas mulai panas (LED merah) — putar dial termostat ke 0 & tunggu
# indikator suhu mendingin jadi hijau sebelum menyentuh sekrup elemen!
var heat_level := 1.0 # 1.0 = hot (red), 0.5 = cooling (amber), 0.0 = safe cool (green)
var cooling_active := false
var temp_led_mat: StandardMaterial3D
var heater_glow_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Polished stainless-steel soleplate base resting flush on mat (y = 0.0 .. 0.016).
	box(self, Vector3(0.015, 0.008, 0), Vector3(0.175, 0.016, 0.106), CHROME)
	# Tapered pointed front nose of soleplate toward -X.
	box(self, Vector3(-0.086, 0.008, 0.018), Vector3(0.068, 0.016, 0.056), CHROME, Vector3(0, 26, 0))
	box(self, Vector3(-0.086, 0.008, -0.018), Vector3(0.068, 0.016, 0.056), CHROME, Vector3(0, -26, 0))
	box(self, Vector3(-0.112, 0.008, 0), Vector3(0.022, 0.016, 0.022), CHROME, Vector3(0, 45, 0))
	# Subtle heated thermal rim along soleplate top (dims from glowing orange to steel as it cools).
	var glow_strip := box(self, Vector3(0.008, 0.018, 0), Vector3(0.168, 0.005, 0.102), RED)
	heater_glow_mat = StandardMaterial3D.new()
	heater_glow_mat.albedo_color = Color("d95428")
	heater_glow_mat.metallic = 0.45
	heater_glow_mat.roughness = 0.35
	heater_glow_mat.emission_enabled = true
	heater_glow_mat.emission = Color("e04a1e")
	heater_glow_mat.emission_energy_multiplier = 0.85
	glow_strip.material_override = heater_glow_mat
	# Rear heel rest & cord strain-relief boot on +X.
	box(self, Vector3(0.098, 0.052, 0), Vector3(0.026, 0.082, 0.088), DARK_METAL, Vector3(0, 0, -10))
	disc(self, Vector3(0.116, 0.062, 0), 0.010, 0.032, INK, Vector3(0, 0, 90))
	# Internal thermal chamber (exposed when upper shroud / front panel is lifted!).
	box(self, Vector3(0.004, 0.044, -0.010), Vector3(0.142, 0.046, 0.064), DARK_METAL)
	# U-shaped tubular copper heating element on soleplate deck.
	for sz in [-1, 1]:
		disc(self, Vector3(-0.010, 0.028, sz * 0.024), 0.0065, 0.120, COPPER, Vector3(0, 0, 90))
	rim(self, Vector3(-0.068, 0.028, 0), 0.024, 0.0065, COPPER, Vector3.ZERO)
	# Ceramic insulator blocks & brass thermal contact bar.
	for bx in [-0.032, 0.036]:
		box(self, Vector3(bx, 0.040, 0.012), Vector3(0.020, 0.016, 0.018), PLASTIC)
	box(self, Vector3(0.004, 0.054, 0.016), Vector3(0.072, 0.006, 0.016), BRASS)
	# Hidden rare silver-gold Bimetallic Thermostat Strip inside heating bay.
	var rare := make_rare_accent(self, Vector3(-0.034, 0.054, 0.024), 0.011, "TermostatBimetalPerak")
	box(rare, Vector3(0.010, 0, 0.002), Vector3(0.024, 0.006, 0.003), CHROME)
	# Ergonomic top handle arching cleanly above the upper body (top y ~ 0.134 m).
	box(self, Vector3(-0.040, 0.092, 0), Vector3(0.026, 0.046, 0.042), DARK_METAL, Vector3(0, 0, -18))
	box(self, Vector3(0.080, 0.094, 0), Vector3(0.024, 0.044, 0.044), DARK_METAL, Vector3(0, 0, 10))
	box(self, Vector3(0.020, 0.120, 0), Vector3(0.150, 0.024, 0.044), TEAL)
	box(self, Vector3(0.020, 0.131, 0), Vector3(0.128, 0.008, 0.032), INK)
	# Prominent Temperature Safety Indicator Lamp on upper front flank (Red = Hot -> Amber -> Green = Cool).
	box(self, Vector3(-0.046, 0.076, 0.045), Vector3(0.026, 0.020, 0.008), INK)
	var led := disc(self, Vector3(-0.046, 0.076, 0.050), 0.0072, 0.004, RED)
	temp_led_mat = StandardMaterial3D.new()
	temp_led_mat.albedo_color = Color("e83a2c")
	temp_led_mat.emission_enabled = true
	temp_led_mat.emission = Color("e83a2c")
	temp_led_mat.emission_energy_multiplier = 1.1
	led.material_override = temp_led_mat

	# --- 4 Interactive Components (all accessible along +Z) ---
	# Piece 0: Dial termostat (Tangan, rotary — switches off element & starts cooling!)
	var dial := group(self, "DialTermostat", Vector3(0.010, 0.078, 0.051))
	disc(dial, Vector3.ZERO, 0.020, 0.010, DARK_METAL)
	rim(dial, Vector3(0, 0, 0.004), 0.018, 0.0022, CHROME)
	box(dial, Vector3(0, 0.007, 0.006), Vector3(0.0038, 0.012, 0.003), IVORY)
	box(dial, Vector3(0, -0.005, 0.006), Vector3(0.0038, 0.007, 0.003), RED)
	pieces.append(dial)
	# Piece 1: Sekrup bodi (PH1 rotary housing screw on right-front flank)
	var body_screw := make_screw(self, Vector3(0.076, 0.056, 0.052), 0.0064)
	pieces.append(body_screw)
	# Piece 2: Penutup bodi (Tangan / Tang large enameled side-top cowling)
	var shroud := group(self, "PenutupBodi", Vector3(0.004, 0.048, 0.044))
	box(shroud, Vector3.ZERO, Vector3(0.146, 0.044, 0.010), IVORY)
	box(shroud, Vector3(-0.068, -0.006, -0.008), Vector3(0.042, 0.032, 0.012), TEAL, Vector3(0, 26, 0))
	box(shroud, Vector3(0.004, 0.018, 0.004), Vector3(0.132, 0.008, 0.006), TEAL)
	for i in range(4):
		box(shroud, Vector3(-0.038 + i * 0.024, -0.008, 0.006), Vector3(0.016, 0.004, 0.002), DARK_METAL)
	pieces.append(shroud)
	# Piece 3: Sekrup elemen (PH0 precision thermostat terminal screw inside chamber)
	var elem_screw := make_screw(self, Vector3(0.024, 0.046, 0.032), 0.0052)
	pieces.append(elem_screw)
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
	if heater_glow_mat:
		heater_glow_mat.albedo_color = Color("8f9ea6").lerp(Color("d95428"), heat_level)
		heater_glow_mat.emission_energy_multiplier = 0.9 * heat_level

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	if step == 0:
		heat_level = 1.0
		cooling_active = false
		flags["iron_cooled"] = false
	elif step >= 1:
		cooling_active = true
		flags["iron_cooled"] = is_cooled()
	_refresh_thermal_visuals()

func get_spec() -> Dictionary:
	return {
		"id": "iron",
		"index": 5,
		"name": "Setrika",
		"icon": "iron",
		"base_pay": 120,
		"base_xp": 150,
		"camera_center": Vector3(0.0, 0.072, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Dial termostat",
				"reassemble_name": "Dial suhu",
				"material": "Kontrol suhu",
				"tool": 2,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.016),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "iron",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Matikan & lepas",
				"verb_install": "Pasang",
				"special": "cool_down"
			},
			{
				"name": "Sekrup bodi",
				"material": "Baja",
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
				"special": ""
			},
			{
				"name": "Penutup bodi",
				"material": "Enamel tahan panas",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0.016, 0.040),
				"grip_offset": Vector3(0.064, 0, 0),
				"slot": Vector3(0.35, 0.016, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "iron",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang",
				"special": "thermal_safe"
			},
			{
				"name": "Sekrup elemen",
				"material": "Kuningan termal",
				"tool": 1,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.014),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.39, 0.016, 0.01),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": "thermal_safe"
			}
		]
	}
