extends "res://game/item_base.gd"

# Item 24: Mesin motor 125 cc (Tingkat 3 - Kendaraan)
# Skala metrik: 38 cm x 24 cm x 22 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Penutup bak sudah terbuka — lepas 4 baut kopling MENYILANG (1-3-2-4), angkat pelat penekan, susun kampas sesuai urutan!

var cross_leds: Array[StandardMaterial3D] = []

func _ready() -> void:
	position.y = 0.004
	# Dudukan blok mesin 125 cc duduk rata di y = 0.
	box(self, Vector3(0, 0.010, 0), Vector3(0.32, 0.020, 0.18), DARK_METAL)
	# Crankcase aluminium cor + silinder bersirip di sisi kiri.
	box(self, Vector3(0.03, 0.115, -0.024), Vector3(0.20, 0.19, 0.13), STEEL)
	disc(self, Vector3(0.05, 0.118, -0.010), 0.088, 0.090, DARK_METAL)
	# Blok silinder bersirip pendingin udara (mengarah ke kiri -X).
	box(self, Vector3(-0.115, 0.135, -0.024), Vector3(0.11, 0.115, 0.105), DARK_METAL)
	for i in range(5):
		box(self, Vector3(-0.155 + i * 0.020, 0.135, -0.024), Vector3(0.005, 0.132, 0.122), CHROME)
	# Busi & kepala silinder di ujung kiri.
	disc(self, Vector3(-0.175, 0.155, -0.012), 0.010, 0.034, IVORY, Vector3(0, 0, 75))
	# Rumah kopling terbuka (clutch basket) di kanan depan.
	rim(self, Vector3(0.05, 0.118, 0.042), 0.072, 0.010, CHROME)
	disc(self, Vector3(0.05, 0.118, 0.034), 0.068, 0.010, "49545c")

	# 4 indikator LED pola silang di dudukan bawah (1-3-2-4).
	cross_leds.clear()
	for i in range(4):
		var led := disc(self, Vector3(-0.045 + i * 0.030, 0.022, 0.074), 0.006, 0.004, RED, Vector3.ZERO)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("5a666c")
		mat.emission_enabled = true
		mat.emission = Color("000000")
		led.material_override = mat
		cross_leds.append(mat)

	# Komponen langka: Kampas Kopling Racing Emas di balik susunan kampas.
	make_rare_accent(self, Vector3(0.05, 0.118, 0.040), 0.014, "KampasKoplingRacing")

	# --- 6 Komponen Lepas Pasang (4 baut silang + pelat penekan + susunan kampas) ---
	var cx := 0.05
	var cy := 0.118
	var cz := 0.072
	# 0: Baut #1 (kiri atas)
	pieces.append(make_screw(self, Vector3(cx - 0.032, cy + 0.032, cz), 0.0085))
	# 1: Baut #3 (kanan bawah — menyilang!)
	pieces.append(make_screw(self, Vector3(cx + 0.032, cy - 0.032, cz), 0.0085))
	# 2: Baut #2 (kanan atas)
	pieces.append(make_screw(self, Vector3(cx + 0.032, cy + 0.032, cz), 0.0085))
	# 3: Baut #4 (kiri bawah — menyilang!)
	pieces.append(make_screw(self, Vector3(cx - 0.032, cy - 0.032, cz), 0.0085))

	# 4: Pelat penekan kopling (pressure plate)
	var plate := group(self, "PelatPenekanKopling", Vector3(cx, cy, 0.062))
	disc(plate, Vector3.ZERO, 0.058, 0.012, CHROME)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			disc(plate, Vector3(sx * 0.032, sy * 0.032, 0.005), 0.010, 0.010, BRASS)
	disc(plate, Vector3(0, 0, 0.008), 0.016, 0.008, DARK_METAL)
	pieces.append(plate)

	# 5: Susunan kampas kopling (4 lapis kampas & pelat baja berurutan)
	var stack := group(self, "KampasKopling125", Vector3(cx, cy, 0.048))
	for k in range(4):
		disc(stack, Vector3(0, 0, k * 0.004 - 0.006), 0.056, 0.003, COPPER if k % 2 == 0 else STEEL)
	pieces.append(stack)

	add_finish(20.0)

func apply_step_visuals(step: int, _flags: Dictionary) -> void:
	for i in range(cross_leds.size()):
		var lit := step > i
		cross_leds[i].albedo_color = Color(SAFE_GREEN) if lit else Color("5a666c")
		cross_leds[i].emission = Color(SAFE_GREEN) if lit else Color("000000")
		cross_leds[i].emission_energy_multiplier = 0.9 if lit else 0.0

func get_spec() -> Dictionary:
	return {
		"id": "engine125",
		"index": 23,
		"name": "Mesin motor 125 cc",
		"icon": "engine",
		"tier": 3,
		"base_pay": 445,
		"base_xp": 385,
		"target_time": 76.0,
		"camera_center": Vector3(0.0, 0.12, 0.0),
		"camera_zoom": 1.15,
		"challenge": "Lepas 4 baut kopling menyilang (1–3–2–4) dengan kunci sok 10 mm, lalu susun kampas berurutan.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Baut kopling #1 (kiri atas)",
				"material": "Kunci sok 10 mm · Silang 1/4",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci sok 10 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.46, 0.016, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas 1/4",
				"verb_install": "Pasang 4/4",
				"special": "cross_bolt_1",
				"sets_flag": "cross_1",
				"msg_remove": "Baut kopling 1/4 masuk nampan. Lanjut menyilang ke kanan bawah."
			},
			{
				"name": "Baut kopling #3 (kanan bawah)",
				"material": "Kunci sok 10 mm · Silang 2/4",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci sok 10 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.42, 0.016, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas 2/4",
				"verb_install": "Pasang 3/4",
				"special": "cross_bolt_2",
				"needs_flag": "cross_1",
				"sets_flag": "cross_2",
				"msg_remove": "Baut kopling 2/4 menyilang rapi. Tekanan pelat tetap rata."
			},
			{
				"name": "Baut kopling #2 (kanan atas)",
				"material": "Kunci sok 10 mm · Silang 3/4",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci sok 10 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.38, 0.016, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas 3/4",
				"verb_install": "Pasang 2/4",
				"special": "cross_bolt_3",
				"needs_flag": "cross_2",
				"sets_flag": "cross_3"
			},
			{
				"name": "Baut kopling #4 (kiri bawah)",
				"material": "Kunci sok 10 mm · Silang 4/4",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci sok 10 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.018),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.34, 0.016, -0.09),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas 4/4",
				"verb_install": "Pasang 1/4",
				"special": "cross_bolt_4",
				"needs_flag": "cross_3",
				"sets_flag": "cross_done",
				"msg_remove": "4/4 baut kopling dilepas menyilang! Pelat penekan bebas melengkung."
			},
			{
				"name": "Pelat penekan kopling",
				"material": "Baja cor · 4 dudukan pegas",
				"tool": 3,
				"alt_tool": 2,
				"tool_label": "Tang / Tangan",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.044),
				"grip_offset": Vector3(0.040, 0, 0),
				"slot": Vector3(0.38, 0.018, 0.08),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "engine",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat pelat",
				"verb_install": "Pasang pelat",
				"special": "clutch_plate",
				"needs_flag": "cross_done"
			},
			{
				"name": "Susunan kampas kopling",
				"material": "4 lapis kampas & pelat baja",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan · Urutan lapis",
				"rotary": false,
				"large": true,
				"heavy": false,
				"lift_offset": Vector3(0, 0, 0.042),
				"grip_offset": Vector3(0.040, 0, 0),
				"slot": Vector3(0.38, 0.022, -0.08),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "engine",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Susun kampas",
				"verb_install": "Rakit berurutan",
				"special": "clutch_stack",
				"sets_flag": "clutch_ordered",
				"msg_remove": "Kampas & pelat baja tersusun rapi sesuai urutan asli.",
				"msg_install": "Kampas kopling 125 cc terpasang rata dan presisi."
			}
		]
	}
