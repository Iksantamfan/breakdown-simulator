extends SceneTree

# Probe satu barang: memuat barang di bengkel Lv. 4, memeriksa spesifikasi dan geometri,
# memainkan seluruh bongkar-pasang (termasuk gerbang waktu) lalu merender tiga PNG.
#
#   xvfb-run -a godot --fixed-fps 30 --resolution 1600x900 --audio-driver Dummy \
#       --script res://tests/probe_item.gd -- <index 20..34> [folder_keluaran]
#
# Keluaran: <folder>/<id>_tertutup.png, _terbuka.png, _kamera_dekat.png dan baris PASS/FAIL.

var job
var failed := false
var out_dir := "/tmp/probe"
var idx := 20

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	run.call_deferred()

func check(ok: bool, text: String) -> void:
	if not ok:
		failed = true
		print("FAIL: ", text)
	else:
		print("ok:   ", text)

func snap(key: String) -> void:
	RenderingServer.render_loop_enabled = true
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	DirAccess.make_dir_recursive_absolute(out_dir)
	var path := "%s/%s_%s.png" % [out_dir, str(job.item_spec.get("id", "item")), key]
	root.get_texture().get_image().save_png(path)
	print("render ", path)

func settle(seconds := 0.8) -> void:
	await create_timer(seconds).timeout

func world_aabb(node: Node3D) -> AABB:
	var result := AABB()
	var started := false
	for child in node.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var local_box := mi.get_aabb()
		for i in range(8):
			var corner: Vector3 = mi.global_transform * local_box.get_endpoint(i)
			if not started:
				result = AABB(corner, Vector3.ZERO)
				started = true
			else:
				result = result.expand(corner)
	return result

func play_step() -> bool:
	var ps: Dictionary = job.item_spec["parts"][job.part]
	var want := int(ps.get("tool", 0))
	job.choose(want)
	var blocked := true
	for attempt in range(60):
		job.begin()
		await process_frame
		if job.state != job.State.READY:
			blocked = false
			break
		await create_timer(0.5).timeout
	if blocked:
		print("  gerbang tidak pernah terbuka pada langkah ", job.step, ": ", job.ui.notice.text)
		return false
	for f in range(400):
		if job.state == job.State.HOLD:
			break
		await process_frame
	for f in range(900):
		if job.state == job.State.READY or job.state == job.State.DONE:
			break
		await process_frame
	job.release()
	await process_frame
	return true

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		idx = int(args[0])
	if args.size() > 1:
		out_dir = args[1]
	job = load("res://game/bengkel.tscn").instantiate()
	job.auto_load_save = false
	job.progress.save_path = "user://probe_save.json"
	root.add_child(job)
	await process_frame
	var p = job.progress
	p.workshop_level = 4
	p.xp = 9000
	p.balance = 5000
	p.reputation = 80
	for i in range(idx):
		p.item_stars[p.ITEM_IDS[i]] = 3
	p.owned["pliers"] = true
	p.ensure_customer_order()
	job.apply_workshop_visuals()
	job.ui.refresh()
	job.select_item(idx)
	await settle()
	var spec: Dictionary = job.item_spec
	var parts: Array = spec.get("parts", [])
	check(str(spec.get("id", "")) == p.ITEM_IDS[idx], "id spesifikasi cocok dengan ITEM_IDS (%s)" % spec.get("id", ""))
	check(int(spec.get("index", -1)) == idx and str(spec.get("name", "")) == p.ITEMS[idx], "index dan nama cocok")
	check(str(spec.get("icon", "")) == p.ITEM_ICONS[idx] and FileAccess.file_exists("res://assets/icons/%s.svg" % spec.get("icon", "")), "ikon ada")
	check(parts.size() >= 5 and parts.size() <= 7, "jumlah komponen 5 sampai 7: %d" % parts.size())
	check(job.clock.pieces.size() == parts.size(), "satu model 3D per komponen: %d" % job.clock.pieces.size())
	check(str(spec.get("challenge", "")).length() > 20, "tantangan unik tertulis")
	check(job.ORDER.size() == parts.size() * 2, "urutan lepas lalu pasang terbalik")
	var seen_tool := {}
	for ps in parts:
		check(str(ps.get("tool_label", "")) != "", "alat sesuai (tool_label) untuk %s" % ps.get("name", "?"))
		seen_tool[int(ps.get("tool", 0))] = true
	check(seen_tool.size() >= 2, "memakai minimal dua jenis alat")
	var box := world_aabb(job.clock)
	print("  AABB ", box.position, " ukuran ", box.size)
	check(box.position.y >= 0.0 - 0.006 and box.position.y <= 0.012, "bawah barang di meja y=0: %.4f" % box.position.y)
	check(box.size.x <= 0.96 and box.size.z <= 0.62 and box.size.y <= 0.75, "muat di meja (<=0.96 x 0.62 x 0.75 m)")
	check(box.size.y >= 0.10, "tinggi realistis >= 0.10 m: %.3f" % box.size.y)
	check(absf(box.get_center().x) < 0.12 and absf(box.get_center().z) < 0.14, "terpusat di meja")
	for i in range(parts.size()):
		var pb := world_aabb(job.clock.pieces[i])
		check(pb.size.length() > 0.004, "komponen %d (%s) punya mesh: %.3f m" % [i, parts[i].get("name", "?"), pb.size.length()])
		var slot: Vector3 = parts[i].get("slot", Vector3.ZERO)
		check(absf(slot.x) <= 0.80 and slot.y >= 0.0 and slot.y <= 0.3 and slot.z > -0.40 and slot.z < 0.32, "slot komponen %d di atas meja: %s" % [i, slot])
	await snap("tertutup")
	# Mainkan setengah jalan untuk memotret kondisi terbuka, lalu selesaikan.
	var half: int = job.ORDER.size() / 2
	var ok := true
	for s in range(half):
		ok = await play_step()
		if not ok:
			break
	check(ok and job.step == half, "semua komponen terlepas (step %d/%d)" % [job.step, half])
	check(bool(p.rare_found.get(str(spec.get("id", "")), false)), "komponen langka ditemukan setelah pembongkaran bersih")
	await settle(0.9)
	await snap("terbuka")
	job.camera.zoom_by(0.5)
	await settle(0.8)
	await snap("kamera_dekat")
	job.camera.reset_zoom()
	for s in range(half):
		ok = await play_step()
		if not ok:
			break
	check(ok and job.state == job.State.DONE and job.step == job.ORDER.size(), "dipasang kembali hingga selesai")
	var restored := true
	for i in range(job.clock.pieces.size()):
		if not job.clock.pieces[i].global_transform.is_equal_approx(job.mounting[i]):
			restored = false
	check(restored, "semua komponen kembali ke posisi semula")
	check(p.item_best_stars(idx) >= 1 and p.item_done_count(idx) == 1, "bintang dan hitungan selesai tercatat")
	var seen_sets := {}
	for ps in parts:
		seen_sets[str(ps.get("special", ""))] = true
	print("RESULT ", "FAIL" if failed else "PASS", " ", spec.get("id", ""))
	job.get_node("Sound/Kipas").stop()
	if FileAccess.file_exists("user://probe_save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://probe_save.json"))
	for i in range(30):
		OS.delay_msec(12)
		await process_frame
	quit(1 if failed else 0)
