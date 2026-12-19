extends "res://game/item_base.gd"

# Item 10: Mesin jahit rumahan (Household cast-metal sewing machine with needle/bobbin timing sync)
# Metric scale: 27.6 cm wide x 20.6 cm tall x 11.4 cm deep, resting flush on mat (y = 0.004).
# Unique challenge: Timing jarum dan sekoci harus sinkron tepat saat dipasang kembali!
var needle_bar: Node3D
var sync_led_mat: StandardMaterial3D

func _ready() -> void:
	position.y = 0.004
	# Rubber pads & heavy cast flatbed base (y = 0.0 .. 0.036).
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			disc(self, Vector3(sx * 0.112, 0.004, sz * 0.042), 0.010, 0.008, INK, Vector3.ZERO)
	box(self, Vector3(0, 0.022, 0), Vector3(0.254, 0.028, 0.106), IVORY)
	box(self, Vector3(0, 0.037, 0), Vector3(0.256, 0.004, 0.108), TEAL)
	# Chrome needle throat plate on left flatbed.
	box(self, Vector3(-0.072, 0.0395, 0.008), Vector3(0.056, 0.003, 0.044), CHROME)
	# Right vertical pillar housing motor & stitch selector dial.
	box(self, Vector3(0.086, 0.112, 0), Vector3(0.072, 0.148, 0.084), TEAL)
	box(self, Vector3(0.086, 0.112, 0.043), Vector3(0.056, 0.122, 0.005), IVORY)
	# Stitch selector dial on pillar front.
	disc(self, Vector3(0.086, 0.108, 0.048), 0.017, 0.010, DARK_METAL)
	rim(self, Vector3(0.086, 0.108, 0.052), 0.016, 0.002, CHROME)
	box(self, Vector3(0.086, 0.114, 0.054), Vector3(0.003, 0.010, 0.002), RED)
	# Handwheel on right flank (+X) & thread spool pin on top.
	disc(self, Vector3(0.129, 0.144, 0), 0.030, 0.018, DARK_METAL, Vector3(0, 0, 90))
	rim(self, Vector3(0.136, 0.144, 0), 0.028, 0.004, CHROME, Vector3(0, 0, 90))
	disc(self, Vector3(0.072, 0.194, -0.012), 0.0035, 0.024, CHROME, Vector3.ZERO)
	disc(self, Vector3(0.072, 0.194, -0.012), 0.011, 0.018, RED, Vector3.ZERO)
	# Overhanging upper arm extending to needle head on left.
	box(self, Vector3(-0.008, 0.162, 0), Vector3(0.172, 0.044, 0.068), TEAL)
	box(self, Vector3(-0.076, 0.132, 0), Vector3(0.046, 0.078, 0.064), IVORY)
	# Thread tension dial on front of needle head.
	disc(self, Vector3(-0.066, 0.132, 0.035), 0.011, 0.010, CHROME)
	rim(self, Vector3(-0.066, 0.132, 0.039), 0.009, 0.002, INK)
	# Moving chrome needle bar + presser foot + visible brass timing mark!
	needle_bar = group(self, "BatangJarum", Vector3(-0.078, 0.080, 0.010))
	disc(needle_bar, Vector3(0, 0.016, 0), 0.0032, 0.044, CHROME, Vector3.ZERO)
	disc(needle_bar, Vector3(0, -0.014, 0), 0.0014, 0.026, STEEL, Vector3.ZERO)
	box(needle_bar, Vector3(0, 0.002, 0.004), Vector3(0.009, 0.003, 0.003), BRASS)
	# Presser foot resting just above needle plate.
	box(self, Vector3(-0.078, 0.046, 0.010), Vector3(0.012, 0.005, 0.026), CHROME)
	# Lower front bobbin shuttle race cavity (exposed when Penutup Sekoci is removed!).
	box(self, Vector3(-0.074, 0.023, 0.044), Vector3(0.066, 0.024, 0.014), INK)
	# Timing synchronization LED next to needle head (Amber = out of sync during service, Green = synced!).
	var sync_led := disc(self, Vector3(-0.048, 0.156, 0.036), 0.0048, 0.003, SAFE_GREEN)
	sync_led_mat = StandardMaterial3D.new()
	sync_led_mat.albedo_color = Color(SAFE_GREEN)
	sync_led_mat.emission_enabled = true
	sync_led_mat.emission = Color(SAFE_GREEN)
	sync_led_mat.emission_energy_multiplier = 0.9
	sync_led.material_override = sync_led_mat
	# Hidden rare Precision Steel Rotary Shuttle Hook gleaming inside the lower race!
	var rare := make_rare_accent(self, Vector3(-0.074, 0.023, 0.0525), 0.010, "SekociBajaPresisi")
	rim(rare, Vector3(0, 0, 0.002), 0.0085, 0.002, CHROME)

	# --- 4 Interactive Components ---
	# Piece 0: Sekrup plat sekoci (PH1 rotary screw securing lower bobbin inspection cover)
	var cover_screw := make_screw(self, Vector3(-0.036, 0.024, 0.061), 0.0058)
	pieces.append(cover_screw)
	# Piece 1: Penutup sekoci (Tangan / Tang large front bobbin door & needle-head side plate)
	var shuttle_cover := group(self, "PenutupSekoci", Vector3(-0.074, 0.024, 0.060))
	box(shuttle_cover, Vector3.ZERO, Vector3(0.072, 0.026, 0.005), CHROME)
	box(shuttle_cover, Vector3(-0.022, 0, 0.003), Vector3(0.016, 0.010, 0.002), TEAL)
	pieces.append(shuttle_cover)
	# Piece 2: Rumah sekoci (Tangan / Tang precision steel bobbin shuttle case)
	var bobbin := group(self, "RumahSekoci", Vector3(-0.074, 0.023, 0.056))
	disc(bobbin, Vector3.ZERO, 0.011, 0.008, DARK_METAL)
	rim(bobbin, Vector3(0, 0, 0.003), 0.0095, 0.002, CHROME)
	disc(bobbin, Vector3(0, 0, 0.004), 0.004, 0.005, RED)
	box(bobbin, Vector3(0.006, 0.007, 0.004), Vector3(0.006, 0.003, 0.002), BRASS)
	pieces.append(bobbin)
	# Piece 3: Poros timing jarum (PH0 precision timing cam set-screw on needle head)
	var timing_screw := make_screw(self, Vector3(-0.088, 0.114, 0.036), 0.0052)
	rim(timing_screw, Vector3(0, 0, -0.001), 0.0074, 0.0014, BRASS)
	pieces.append(timing_screw)
	add_finish(22.0)

func apply_step_visuals(step: int, flags: Dictionary) -> void:
	# Needle bar shifts up during disassembly/service and drops back to exact sync height on reassembly (step >= 5)!
	var out_of_sync := step >= 3 and step < 5
	var synced_now := step >= 5
	if synced_now:
		flags["timing_synced"] = true
	if needle_bar:
		needle_bar.position.y = 0.094 if out_of_sync else 0.080
	if sync_led_mat:
		var col := Color("f0a830") if out_of_sync else Color(SAFE_GREEN)
		sync_led_mat.albedo_color = col
		sync_led_mat.emission = col

func get_spec() -> Dictionary:
	return {
		"id": "sewing_machine",
		"index": 9,
		"name": "Mesin jahit",
		"icon": "sewing-machine",
		"base_pay": 175,
		"base_xp": 200,
		"camera_center": Vector3(-0.01, 0.098, 0),
		"order": [0, 1, 2, 3, 3, 2, 1, 0],
		"parts": [
			{
				"name": "Sekrup sekoci",
				"material": "Baja",
				"tool": 0,
				"alt_tool": -1,
				"rotary": true,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.014),
				"grip_offset": Vector3(0, 0, 0.0014),
				"slot": Vector3(-0.42, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "bolt",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Lepas",
				"verb_install": "Pasang",
				"special": ""
			},
			{
				"name": "Penutup sekoci",
				"material": "Pelat krom",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": true,
				"lift_offset": Vector3(0, 0, 0.036),
				"grip_offset": Vector3(0.036, 0, 0),
				"slot": Vector3(0.35, 0.010, 0.12),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "sewing-machine",
				"fragile": false,
				"left_card": true,
				"verb_remove": "Buka",
				"verb_install": "Tutup",
				"special": ""
			},
			{
				"name": "Rumah sekoci",
				"material": "Sekoci presisi",
				"tool": 2,
				"alt_tool": 3,
				"rotary": false,
				"large": false,
				"lift_offset": Vector3(0, 0, 0.028),
				"grip_offset": Vector3(0.012, 0, 0),
				"slot": Vector3(-0.36, 0.016, 0.08),
				"slot_rot": Vector3(-PI / 2, 0, 0),
				"icon": "sewing-machine",
				"fragile": true,
				"left_card": true,
				"verb_remove": "Keluarkan",
				"verb_install": "Pasang tepat",
				"special": "bobbin_case"
			},
			{
				"name": "Poros timing",
				"reassemble_name": "Timing jarum",
				"material": "Sinkron sekoci",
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
				"verb_remove": "Kendurkan",
				"verb_install": "Sinkronkan",
				"special": "sync_timing"
			}
		]
	}
