extends SceneTree

var job

func _initialize():
	RenderingServer.render_loop_enabled = false
	run.call_deferred()

func snap(key: String):
	RenderingServer.render_loop_enabled = true
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	print("Render ", key)
	var err := root.get_texture().get_image().save_png("res://mockup/" + key + ".png")
	if err != OK:
		quit(1)

func settle(seconds := 0.85):
	await create_timer(seconds).timeout

func play_step(tool: int):
	job.choose(tool)
	job.begin()
	while job.state != job.State.HOLD:
		await process_frame
	while job.state != job.State.READY and job.state != job.State.DONE:
		await process_frame
	job.release()

func clear_save():
	if FileAccess.file_exists("user://render-workshop.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://render-workshop.json"))

func run():
	clear_save()
	job = load("res://game/bengkel.tscn").instantiate()
	job.auto_load_save = false
	job.progress.save_path = "user://render-workshop.json"
	root.add_child(job)
	await process_frame

	# Configure rich Phase 5 final state (Lv. 120, Markas Breakdown Lv. 5, 50/50 items, Final cleared, Leaderboard populated).
	var p = job.progress
	p.xp = 11900
	p.balance = 14850
	p.reputation = 145
	p.customer_completed = 18
	for i in range(p.ITEM_IDS.size()):
		var iid: String = p.ITEM_IDS[i]
		p.item_stars[iid] = 3
		p.item_completed[iid] = 1
		p.rare_found[iid] = true
		p.side_quests[iid] = {"no_wrong_tool": true, "under_time": true, "find_rare": true}
		p.record_item_score(i, true, true, 24.0 + (i % 7) * 3.5, p.target_time_for(i), true)
	for k in p.UPGRADES:
		p.owned[k] = true
	for sid in p.SKILL_ORDER:
		p.skills[sid] = true
	p.workshop_level = 5
	p.ensure_customer_order()
	var final_res: Dictionary = p.complete_final_challenge(true, 92.4)
	job.apply_workshop_visuals()
	# Snap all 3 physical 3D customers at Markas Breakdown Lv. 5 counter!
	if p.customer_slots.size() >= 1:
		var s0: Dictionary = p.customer_slots[0]
		job.customer.snap_to_counter(str(s0["customer_name"]), int(s0.get("palette_index", 0)), 0)
	if p.customer_slots.size() >= 2:
		var s1: Dictionary = p.customer_slots[1]
		job.customer2.snap_to_counter(str(s1["customer_name"]), int(s1.get("palette_index", 1)), 1)
	if p.customer_slots.size() >= 3:
		var s2: Dictionary = p.customer_slots[2]
		job.customer3.snap_to_counter(str(s2["customer_name"]), int(s2.get("palette_index", 2)), 2)
	job.select_item(49)
	job.ui.refresh()

	# 1. Quest Board (Papan Quest) Tier 4 & Tier 5 tabs with all 5 tabs & unique icons!
	job.ui.open_catalog()
	job.ui.set_catalog_tier(3)
	await snap("papan-phase5-t4")
	job.ui.set_catalog_tier(4)
	await snap("papan-phase5-t5")
	job.ui.close_catalog()

	# 2. Upgrade Menu showing Markas Breakdown Lv. 5 installed
	job.ui.open_menu()
	await snap("upgrade-phase5-lv5")
	job.ui.close_menu()

	# 3. Local Leaderboard & Ending Screen (Layar Tamat)
	job.ui.open_leaderboard()
	await snap("leaderboard-phase5")
	job.ui.close_leaderboard()
	job.ui.open_ending(final_res)
	await snap("tamat-phase5")
	job.ui.close_ending()

	# 4. Markas Breakdown Lv. 5 FPP & Third Person (2nd floor, Ruang Uji, 3 customers at counter!)
	job.select_item(49)
	await settle(0.9)
	await snap("bengkel-lv5-fpp")
	while job.camera.mode != 0:
		job.next_mode()
		await settle(0.75)
	await snap("bengkel-lv5-tp")
	while job.camera.mode != 1:
		job.next_mode()
		await settle(0.75)

	# 5. Selected Tier 4b & Tier 5 items (closed & open states)
	Engine.time_scale = 6.0
	for pair in [
		[38, "item-robot-arm"],
		[41, "item-jet-mini"],
		[44, "item-roket"],
		[46, "item-humanoid"],
		[49, "item-teleskop"]
	]:
		var idx: int = pair[0]
		var slug: String = pair[1]
		job.select_item(idx)
		await settle(0.5)
		await snap(slug)
		job.on_service_action("test", "")
		job.on_service_action("diagnose", job.service.order.correct)
		for step_i in range(job.ORDER.size() / 2):
			while job._gate_block(job._current_part_spec()) != "":
				await process_frame
			await play_step(job.REQUIRED[job.part])
		await settle(0.5)
		await snap(slug + "-buka")
	Engine.time_scale = 1.0

	# 6. Dedicated frame of the populated 15-slot Tier 4b-5 Rare Showcase Cabinet!
	var rack_cam := Camera3D.new()
	job.add_child(rack_cam)
	rack_cam.fov = 48.0
	rack_cam.position = Vector3(-1.18, 0.36, -0.10)
	rack_cam.look_at(Vector3(-2.58, 0.28, -0.68), Vector3.UP)
	rack_cam.make_current()
	job.ui.hud.hide()
	job.ui.mode_button.get_parent().hide()
	await process_frame
	await snap("rak-langka-t5")

	clear_save()
	job.get_node("Sound/Kipas").stop()
	for i in range(40):
		OS.delay_msec(12)
		await process_frame
	quit()
