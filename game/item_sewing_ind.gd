extends "res://game/item_base.gd"

# Item 36: Mesin jahit industri (Tingkat 4 - Industri)
# Skala metrik: 46 cm x 30 cm x 22 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Timing jarum dan looper presisi tinggi harus sinkron hijau saat dirakit kembali.

var sync_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Alas meja bed besi cor berat (rata y = 0).
	box(self, Vector3(0, 0.018, 0), Vector3(0.46, 0.036, 0.21), DARK_METAL)
	box(self, Vector3(-0.08, 0.038, 0), Vector3(0.24, 0.008, 0.16), CHROME)
	# Tiang kanan & lengan atas mesin jahit industri (putih gading enamel industri).
	box(self, Vector3(0.165, 0.14, 0), Vector3(0.095, 0.21, 0.12), IVORY)
	box(self, Vector3(0.0, 0.225, 0), Vector3(0.36, 0.085, 0.105), IVORY)
	box(self, Vector3(-0.155, 0.175, 0), Vector3(0.072, 0.12, 0.095), IVORY)
	# Roda tangan kanan + sabuk penggerak industri.
	disc(self, Vector3(0.225, 0.215, 0), 0.052, 0.022, DARK_METAL, Vector3(0, 0, 90))
	rim(self, Vector3(0.225, 0.215, 0), 0.048, 0.007, CHROME, Vector3(0, 0, 90))
	# Pengatur tegangan benang ganda di depan lengan.
	for tx in [-0.115, -0.065]:
		disc(self, Vector3(tx, 0.205, 0.056), 0.014, 0.014, CHROME)
		disc(self, Vector3(tx, 0.205, 0.066), 0.008, 0.008, RED)
	# Indikator LED sinkronisasi timing jarum & looper (Merah -> Hijau).
	var led := disc(self, Vector3(0.06, 0.225, 0.055), 0.010, 0.006, RED)
	sync_led_mat = StandardMaterial3D.new()
	sync_led_mat.albedo_color = Color("e83a2c")
	sync_led_mat.emission_enabled = true
	sync_led_mat.emission = Color("e83a2c")
	sync_led_mat.emission_energy_multiplier = 1.0
	led.material_override = sync_led_mat

	# Komponen langka: Looper Baja Tungsten tersembunyi di bawah pelat jarum.
	make_rare_accent(self, Vector3(-0.145, 0.036, 0.0), 0.013, "LooperBajaTungsten")

	# --- 6 Komponen Lepas Pasang ---
	# 0: Penutup kepala pelumas
	var head_cov := group(self, "PenutupKepala", Vector3(-0.194, 0.185, 0.0))
	box(head_cov, Vector3.ZERO, Vector3(0.016, 0.125, 0.096), CHROME)
	make_screw(head_cov, Vector3(-0.009, 0.04, 0.0), 0.006, Vector3(0, -90, 0))
	pieces.append(head_cov)

	# 1: Sepatu penekan kain (presser foot)
	var foot := group(self, "SepatuPenekan", Vector3(-0.155, 0.068, 0.012))
	box(foot, Vector3(0, -0.012, 0), Vector3(0.022, 0.008, 0.036), CHROME)
	disc(foot, Vector3(0, 0.012, -0.008), 0.005, 0.042, STEEL, Vector3.ZERO)
	pieces.append(foot)

	# 2: Pelat jarum & gigi feed dog
	var plate := group(self, "PelatJarum", Vector3(-0.148, 0.044, 0.0))
	box(plate, Vector3.ZERO, Vector3(0.072, 0.006, 0.064), STEEL)
	box(plate, Vector3(0, 0.004, 0), Vector3(0.028, 0.003, 0.014), DARK_METAL)
	pieces.append(plate)

	# 3: Batang jarum industri presisi
	var needle := group(self, "BatangJarum", Vector3(-0.155, 0.115, 0.0))
	disc(needle, Vector3(0, 0.015, 0), 0.006, 0.068, CHROME, Vector3.ZERO)
	disc(needle, Vector3(0, -0.032, 0), 0.0024, 0.034, STEEL, Vector3.ZERO)
	pieces.append(needle)

	# 4: Unit looper & kait putar presisi tinggi
	var looper := group(self, "UnitLooperPresisi", Vector3(-0.140, 0.036, 0.022))
	disc(looper, Vector3.ZERO, 0.024, 0.016, DARK_METAL)
	rim(looper, Vector3(0, 0, 0.008), 0.020, 0.004, GOLD)
	box(looper, Vector3(0.012, 0.010, 0.008), Vector3(0.016, 0.006, 0.006), CHROME, Vector3(0, 0, 30))
	pieces.append(looper)

	# 5: Roda timing sinkronisasi (kunci presisi jarum-looper!)
	var timing := group(self, "RodaTimingSinkron", Vector3(0.06, 0.175, 0.056))
	disc(timing, Vector3.ZERO, 0.026, 0.014, BRASS)
	rim(timing, Vector3(0, 0, 0.006), 0.024, 0.004, INK)
	box(timing, Vector3(0, 0.016, 0.009), Vector3(0.005, 0.014, 0.004), SAFE_GREEN)
	pieces.append(timing)

	add_finish(18.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var synced := step >= 6 or bool(flags.get("timing_synced", false))
	if sync_led_mat:
		var col := Color(SAFE_GREEN) if synced else Color("e83a2c")
		sync_led_mat.albedo_color = col
		sync_led_mat.emission = col

func build_rare_trophy(t: Node3D) -> void:
	rim(t, Vector3(0, 0.056, 0), 0.028, 0.007, CHROME)
	disc(t, Vector3(0, 0.056, 0), 0.018, 0.014, GOLD)
	box(t, Vector3(0.016, 0.072, 0.004), Vector3(0.020, 0.008, 0.008), COPPER, Vector3(0, 0, 32))

func get_spec() -> Dictionary:
	return {
		"id": "sewing_ind",
		"index": 35,
		"name": "Mesin jahit industri",
		"icon": "sewing-ind",
		"tier": 4,
		"base_pay": 780,
		"base_xp": 600,
		"target_time": 92.0,
		"camera_center": Vector3(0.0, 0.13, 0.0),
		"camera_zoom": 1.24,
		"challenge": "Lepas pelat & batang jarum berurutan, lalu setel timing jarum dan looper presisi hingga indikator hijau.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Penutup kepala pelumas",
				"material": "Baja krom · Sekrup PH1",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(-0.036, 0, 0),
				"grip_offset": Vector3(0.018, 0, 0),
				"slot": Vector3(-0.44, 0.020, 0.08),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Pasang"
			},
			{
				"name": "Sepatu penekan kain",
				"material": "Baja poles · Pengait PH0",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.032),
				"grip_offset": Vector3(0.016, 0, 0),
				"slot": Vector3(-0.42, 0.016, -0.02),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "sewing-ind",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang"
			},
			{
				"name": "Pelat jarum & feed dog",
				"material": "Baja presisi · 2 sekrup",
				"tool": 0,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.034, 0),
				"grip_offset": Vector3(0.024, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.06),
				"slot_rot": Vector3.ZERO,
				"icon": "sewing-ind",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat",
				"verb_install": "Pasang"
			},
			{
				"name": "Batang jarum presisi",
				"material": "Baja keras · Jangan bengkok",
				"tool": 1,
				"alt_tool": 3,
				"tool_label": "Obeng PH0 / Tang",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.042, 0.022),
				"grip_offset": Vector3(0.014, 0, 0),
				"slot": Vector3(-0.36, 0.016, -0.08),
				"slot_rot": Vector3(0, 0, PI / 2),
				"icon": "sewing-ind",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Tarik",
				"verb_install": "Sejajarkan"
			},
			{
				"name": "Unit looper putar",
				"material": "Celah 0,05 mm · Sangat presisi",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Tang presisi",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.042),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.44, 0.018, -0.10),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "sewing-ind",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Keluarkan",
				"verb_install": "Pasang"
			},
			{
				"name": "Roda timing sinkron",
				"material": "Kunci sinkron jarum-looper",
				"tool": 1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.030),
				"grip_offset": Vector3(0.022, 0, 0),
				"slot": Vector3(-0.34, 0.018, 0.13),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": true,
				"left_card": false,
				"verb_remove": "Tandai timing",
				"verb_install": "Sinkronkan",
				"special": "sync_timing",
				"sets_flag": "timing_synced",
				"msg_remove": "Tanda timing jarum-looper dikunci di posisi nol (hijau).",
				"msg_install": "Timing jarum dan looper industri sinkron 0,05 mm!"
			}
		]
	}
