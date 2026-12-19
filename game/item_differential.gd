extends "res://game/item_base.gd"

# Item 30: Diferensial (Tingkat 3 - Kendaraan)
# Skala metrik: 36 cm x 24 cm x 22 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Ukur backlash memakai dial gauge hingga jarum hijau, lalu catat ketebalan shim agar gardan tidak berdengung!

var gauge_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan gardan / differential carrier rata di meja y = 0.
	box(self, Vector3(0, 0.010, 0), Vector3(0.32, 0.020, 0.18), DARK_METAL)
	# Rumah gardan (pumpkin) besi cor + tabung poros kanan-kiri.
	disc(self, Vector3(0, 0.128, -0.020), 0.105, 0.095, DARK_METAL)
	disc(self, Vector3(0, 0.128, -0.020), 0.032, 0.34, STEEL, Vector3(0, 0, 90))
	# Rongga dalam gardan.
	disc(self, Vector3(0, 0.128, 0.018), 0.088, 0.022, INK)
	# Lampu status pengukuran backlash.
	var led := disc(self, Vector3(-0.125, 0.022, 0.068), 0.008, 0.005, RED, Vector3.ZERO)
	gauge_led_mat = StandardMaterial3D.new()
	gauge_led_mat.albedo_color = Color("f0a830")
	gauge_led_mat.emission_enabled = true
	gauge_led_mat.emission = Color("f0a830")
	gauge_led_mat.emission_energy_multiplier = 0.85
	led.material_override = gauge_led_mat

	# Komponen langka: Shim Presisi Safir di dalam rumah diferensial.
	make_rare_accent(self, Vector3(0, 0.128, 0.005), 0.013, "ShimPresisiSafir")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Tutup gardan belakang (berbaut keliling)
	var cover := group(self, "TutupGardan", Vector3(0, 0.128, 0.056))
	disc(cover, Vector3.ZERO, 0.094, 0.016, STEEL)
	rim(cover, Vector3(0, 0, 0.006), 0.084, 0.005, DARK_METAL)
	for i in range(6):
		var a := i * TAU / 6.0
		disc(cover, Vector3(cos(a) * 0.082, sin(a) * 0.082, 0.010), 0.005, 0.006, CHROME)
	pieces.append(cover)

	# 1: Dial gauge pengukur backlash (dipasang/dibaca dulu!)
	var dial := group(self, "DialGaugeBacklash", Vector3(-0.088, 0.185, 0.048))
	disc(dial, Vector3(0, 0, 0), 0.026, 0.012, IVORY)
	rim(dial, Vector3(0, 0, 0.005), 0.026, 0.003, CHROME)
	box(dial, Vector3(0.008, 0.004, 0.008), Vector3(0.018, 0.003, 0.002), RED, Vector3(0, 0, 28))
	box(dial, Vector3(0.024, -0.024, -0.010), Vector3(0.006, 0.048, 0.006), STEEL, Vector3(0, 0, 35))
	pieces.append(dial)

	# 2: Tutup bantalan (bearing caps) kiri-kanan
	var caps := group(self, "TutupBantalanGardan", Vector3(0, 0.128, 0.042))
	for sx in [-1, 1]:
		box(caps, Vector3(sx * 0.068, 0, 0), Vector3(0.022, 0.056, 0.022), DARK_METAL)
		disc(caps, Vector3(sx * 0.068, 0.020, 0.012), 0.005, 0.008, CHROME)
		disc(caps, Vector3(sx * 0.068, -0.020, 0.012), 0.005, 0.008, CHROME)
	pieces.append(caps)

	# 3: Shim penyetel celah kiri-kanan (salah susun bikin dengung!)
	var shims := group(self, "ShimPenyetelCelah", Vector3(0, 0.128, 0.032))
	for sx in [-1, 1]:
		rim(shims, Vector3(sx * 0.054, 0, 0), 0.024, 0.0035, GOLD if sx < 0 else COPPER, Vector3(0, 90, 0))
	pieces.append(shims)

	# 4: Ring gear mahkota (crown wheel)
	var ring_gear := group(self, "RingGearMahkota", Vector3(-0.022, 0.128, 0.026))
	disc(ring_gear, Vector3.ZERO, 0.064, 0.016, CHROME, Vector3(0, 90, 0))
	rim(ring_gear, Vector3(0.008, 0, 0), 0.062, 0.006, STEEL, Vector3(0, 90, 0))
	pieces.append(ring_gear)

	# 5: Set gir satelit (spider gear)
	var spider := group(self, "GirSatelitSpider", Vector3(0.012, 0.128, 0.026))
	box(spider, Vector3.ZERO, Vector3(0.042, 0.048, 0.042), STEEL)
	disc(spider, Vector3(0, 0.018, 0), 0.015, 0.012, BRASS, Vector3.ZERO)
	disc(spider, Vector3(0, -0.018, 0), 0.015, 0.012, BRASS, Vector3.ZERO)
	pieces.append(spider)

	add_finish(20.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 2 or bool(flags.get("backlash_ok", false))
	if gauge_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("f0a830")
		gauge_led_mat.albedo_color = col
		gauge_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "differential",
		"index": 29,
		"name": "Diferensial",
		"icon": "differential",
		"tier": 3,
		"base_pay": 540,
		"base_xp": 450,
		"target_time": 72.0,
		"camera_center": Vector3(0.0, 0.128, 0.0),
		"camera_zoom": 1.16,
		"challenge": "Ukur backlash dengan dial gauge sampai jarum hijau dan catat shim kiri-kanan agar tidak berdengung.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Tutup gardan belakang",
				"material": "Baja cor · 10 baut",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci sok 12 mm",
				"rotary": true,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.052),
				"grip_offset": Vector3(0.06, 0, 0),
				"slot": Vector3(0.42, 0.018, 0.09),
				"slot_rot": Vector3(PI / 2, 0, 0),
				"icon": "differential",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka tutup",
				"verb_install": "Pasang tutup",
				"special": "diff_cover"
			},
			{
				"name": "Dial gauge backlash",
				"material": "Target celah 0,13–0,18 mm",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan · Dial gauge",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(-0.024, 0.026, 0.032),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.44, 0.020, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "differential",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Ukur backlash",
				"verb_install": "Verifikasi hijau",
				"special": "measure_backlash",
				"sets_flag": "backlash_ok",
				"msg_remove": "Backlash terukur 0,15 mm (jarum hijau)! Siap buka bantalan.",
				"msg_install": "Verifikasi ulang backlash 0,15 mm — gardan senyap tanpa dengung!"
			},
			{
				"name": "Tutup bantalan gardan",
				"material": "Baja tempa · Torsi tinggi",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci torsi 17 mm",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.03, 0, 0),
				"slot": Vector3(-0.42, 0.018, -0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Lepas bantalan",
				"verb_install": "Torsi bantalan",
				"special": "bearing_caps",
				"needs_flag": "backlash_ok",
				"needs_flag_msg": "Ukur backlash dengan dial gauge dulu sebelum membuka bantalan!"
			},
			{
				"name": "Shim penyetel celah",
				"material": "Tandai kiri & kanan!",
				"tool": 1,
				"alt_tool": 2,
				"tool_label": "Alat shim / Tangan",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.034),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.34, 0.016, -0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "differential",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Catat & ambil",
				"verb_install": "Susun shim",
				"special": "diff_shims",
				"sets_flag": "shims_logged",
				"msg_remove": "Ketebalan shim kiri (emas) & kanan (tembaga) tercatat rapi."
			},
			{
				"name": "Ring gear mahkota",
				"material": "Baja gigi spiral · Berat",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Crane atas",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0, 0.056),
				"grip_offset": Vector3(0.04, 0, 0),
				"slot": Vector3(0.40, 0.024, -0.10),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "differential",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat ring gear",
				"verb_install": "Pasang ring gear",
				"special": "ring_gear",
				"needs_flag": "shims_logged"
			},
			{
				"name": "Set gir satelit",
				"material": "Baja presisi 4-gigi",
				"tool": 2,
				"alt_tool": -1,
				"tool_label": "Tangan bersih",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.044),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.36, 0.024, 0.14),
				"slot_rot": Vector3.ZERO,
				"icon": "differential",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Angkat satelit",
				"verb_install": "Susun satelit",
				"special": "spider_gears"
			}
		]
	}
