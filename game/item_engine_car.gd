extends "res://game/item_base.gd"

# Item 29: Mesin mobil 4 silinder (Tingkat 3 - Kendaraan)
# Skala metrik: 48 cm x 30 cm x 24 cm, duduk rata di alas kerja y = 0.004.
# Tantangan unik: Kendurkan baut kepala silinder bertahap (Tahap 1 luar -> Tahap 2 dalam) agar blok tidak melengkung, lalu atur celah ring piston!

var stage_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Dudukan rangka blok mesin mobil 4-silinder (rata y = 0).
	box(self, Vector3(0, 0.010, 0), Vector3(0.46, 0.020, 0.22), DARK_METAL)
	# Bak oli (oil pan) & blok mesin 4 silinder.
	box(self, Vector3(0, 0.042, 0), Vector3(0.38, 0.048, 0.17), INK)
	box(self, Vector3(0, 0.115, 0), Vector3(0.40, 0.105, 0.18), STEEL)
	# 4 lubang silinder di puncak blok (terlihat saat kepala silinder diangkat!).
	for i in range(4):
		var sx := -0.135 + i * 0.090
		disc(self, Vector3(sx, 0.169, 0), 0.034, 0.006, INK, Vector3.ZERO)
		rim(self, Vector3(sx, 0.170, 0), 0.035, 0.003, CHROME, Vector3.ZERO)
	# Puli depan & manifold samping.
	disc(self, Vector3(-0.215, 0.105, 0), 0.044, 0.022, DARK_METAL, Vector3(0, 0, 90))
	for i in range(4):
		disc(self, Vector3(-0.135 + i * 0.090, 0.195, -0.105), 0.016, 0.042, RUST)
	# LED indikator torsi bertahap.
	var led := disc(self, Vector3(0.185, 0.022, 0.090), 0.008, 0.005, RED, Vector3.ZERO)
	stage_led_mat = StandardMaterial3D.new()
	stage_led_mat.albedo_color = Color("f0a830")
	stage_led_mat.emission_enabled = true
	stage_led_mat.emission = Color("f0a830")
	stage_led_mat.emission_energy_multiplier = 0.85
	led.material_override = stage_led_mat

	# Komponen langka: Ring Piston Moly Emas di silinder #2.
	make_rare_accent(self, Vector3(-0.045, 0.170, 0), 0.014, "RingPistonMolyEmas")

	# --- 6 Komponen Lepas Pasang ---
	# 0: 4 koil busi & konektor
	var coils := group(self, "KoilBusi4Sil", Vector3(0, 0.278, 0))
	for i in range(4):
		var sx := -0.135 + i * 0.090
		box(coils, Vector3(sx, 0, 0), Vector3(0.032, 0.022, 0.034), RED)
		disc(coils, Vector3(sx, -0.018, 0), 0.010, 0.024, INK, Vector3.ZERO)
	box(coils, Vector3(0, 0.008, -0.024), Vector3(0.32, 0.008, 0.010), DARK_METAL)
	pieces.append(coils)

	# 1: Tutup klep (valve cover)
	var vcover := group(self, "TutupKlep4Sil", Vector3(0, 0.246, 0))
	box(vcover, Vector3(0, 0, 0), Vector3(0.38, 0.038, 0.145), DARK_METAL)
	box(vcover, Vector3(0, 0.020, 0.042), Vector3(0.34, 0.006, 0.018), CHROME)
	disc(vcover, Vector3(-0.145, 0.022, 0.042), 0.018, 0.010, BRASS, Vector3.ZERO)
	pieces.append(vcover)

	# 2: Baut kepala silinder Tahap 1 (sisi luar)
	var bolts_outer := group(self, "BautKepalaTahap1", Vector3(-0.165, 0.228, 0.056))
	for sx in [0.0, 0.33]:
		disc(bolts_outer, Vector3(sx, 0, 0), 0.010, 0.016, STEEL, Vector3.ZERO)
		disc(bolts_outer, Vector3(sx, 0, -0.112), 0.010, 0.016, STEEL, Vector3.ZERO)
	pieces.append(bolts_outer)

	# 3: Baut kepala silinder Tahap 2 (tengah dalam)
	var bolts_inner := group(self, "BautKepalaTahap2", Vector3(-0.045, 0.228, 0.056))
	for sx in [0.0, 0.09]:
		disc(bolts_inner, Vector3(sx, 0, 0), 0.010, 0.016, GOLD, Vector3.ZERO)
		disc(bolts_inner, Vector3(sx, 0, -0.112), 0.010, 0.016, GOLD, Vector3.ZERO)
	pieces.append(bolts_inner)

	# 4: Kepala silinder aluminium 4-silinder (berat -> crane Lv. 4 membantu!)
	var cyl_head := group(self, "KepalaSilinder", Vector3(0, 0.198, 0))
	box(cyl_head, Vector3(0, 0, 0), Vector3(0.40, 0.052, 0.172), CHROME)
	for i in range(4):
		var sx := -0.135 + i * 0.090
		disc(cyl_head, Vector3(sx, 0.027, 0), 0.020, 0.006, STEEL, Vector3.ZERO)
	pieces.append(cyl_head)

	# 5: Piston & set ring celah
	var piston := group(self, "PistonDanRing", Vector3(0.045, 0.170, 0))
	disc(piston, Vector3(0, 0, 0), 0.031, 0.036, CHROME, Vector3.ZERO)
	for r in range(3):
		rim(piston, Vector3(0, 0.012 - r * 0.006, 0), 0.032, 0.0022, GOLD if r == 0 else INK, Vector3.ZERO)
	pieces.append(piston)

	add_finish(20.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	var ok := step >= 4 or bool(flags.get("head_stage_2", false))
	if stage_led_mat:
		var col := Color(SAFE_GREEN) if ok else Color("f0a830")
		stage_led_mat.albedo_color = col
		stage_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "engine_car",
		"index": 28,
		"name": "Mesin mobil 4 silinder",
		"icon": "car-engine",
		"tier": 3,
		"base_pay": 510,
		"base_xp": 430,
		"target_time": 80.0,
		"camera_center": Vector3(0.0, 0.155, 0.0),
		"camera_zoom": 1.24,
		"challenge": "Kendurkan baut kepala silinder bertahap (luar lalu dalam) agar rata, lalu atur celah ring piston.",
		"order": [0, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 0],
		"parts": [
			{
				"name": "4 konektor & koil busi",
				"material": "Sistem pengapian 4-sil",
				"tool": 2,
				"alt_tool": 1,
				"tool_label": "Tangan · Klip koil",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.040, 0),
				"grip_offset": Vector3(0.04, 0, 0),
				"slot": Vector3(-0.46, 0.022, 0.08),
				"slot_rot": Vector3.ZERO,
				"icon": "car-engine",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Cabut 4 koil",
				"verb_install": "Pasang 4 koil",
				"special": "ignition_coils"
			},
			{
				"name": "Tutup klep (valve cover)",
				"material": "Aluminium · Gasket karet",
				"tool": 0,
				"alt_tool": 3,
				"tool_label": "Kunci sok 10 mm",
				"rotary": true,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0.052, 0),
				"grip_offset": Vector3(0.08, 0, 0),
				"slot": Vector3(0.46, 0.024, -0.10),
				"slot_rot": Vector3.ZERO,
				"icon": "car-engine",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Angkat tutup",
				"verb_install": "Pasang tutup",
				"special": "valve_cover"
			},
			{
				"name": "Baut kepala tahap 1 (luar)",
				"material": "Torsi bertahap 1/2",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci torsi · Tahap 1",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.028, 0),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.46, 0.016, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Kendur tahap 1",
				"verb_install": "Torsi tahap 2",
				"special": "head_bolts_1",
				"sets_flag": "head_stage_1",
				"msg_remove": "Baut luar kendur merata (Tahap 1). Lanjut ke baut dalam."
			},
			{
				"name": "Baut kepala tahap 2 (dalam)",
				"material": "Torsi bertahap 2/2",
				"tool": 3,
				"alt_tool": 0,
				"tool_label": "Kunci torsi · Tahap 2",
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0.028, 0),
				"grip_offset": Vector3(0, 0, 0.002),
				"slot": Vector3(-0.38, 0.016, -0.09),
				"slot_rot": Vector3.ZERO,
				"icon": "bolt",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Kendur tahap 2",
				"verb_install": "Torsi tahap 1",
				"special": "head_bolts_2",
				"needs_flag": "head_stage_1",
				"sets_flag": "head_stage_2",
				"msg_remove": "Seluruh baut kepala dilepas bertahap! Kepala silinder aman diangkat."
			},
			{
				"name": "Kepala silinder 4-sil",
				"material": "Berat · Crane Lv. 4 bantu",
				"tool": 2,
				"alt_tool": 3,
				"tool_label": "Tangan / Crane atas",
				"rotary": false,
				"large": true,
				"heavy": true,
				"lift_offset": Vector3(0, 0.068, 0),
				"grip_offset": Vector3(0.10, 0, 0),
				"slot": Vector3(0.46, 0.030, 0.10),
				"slot_rot": Vector3.ZERO,
				"icon": "car-engine",
				"fragile": false,
				"left_card": false,
				"verb_remove": "Angkat kepala",
				"verb_install": "Turunkan kepala",
				"special": "cylinder_head",
				"needs_flag": "head_stage_2"
			},
			{
				"name": "Piston & ring celah",
				"material": "Urutan ring 1-2-oli · Presisi",
				"tool": 1,
				"alt_tool": 2,
				"tool_label": "Alat ring / Tangan",
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0.050, 0),
				"grip_offset": Vector3(0.028, 0, 0),
				"slot": Vector3(-0.36, 0.024, 0.12),
				"slot_rot": Vector3.ZERO,
				"icon": "car-engine",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Periksa ring",
				"verb_install": "Atur celah ring",
				"special": "piston_rings",
				"sets_flag": "rings_gapped",
				"wrong_msg": "Ring piston mudah patah! Gunakan alat presisi PH0 atau Tangan.",
				"msg_install": "Urutan & celah ring piston tersusun 120° bebas kebocoran!"
			}
		]
	}
