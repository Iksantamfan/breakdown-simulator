extends SceneTree

var game
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, description: String) -> void:
	if not ok:
		failed = true
		push_error(description)

func until(state: int) -> void:
	var start_ms := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start_ms < 8000:
		if game.state == state:
			return
		await process_frame
	check(false, "Timeout waiting for state " + str(state))
	quit(1)

func until_customer_state(target_state: int, max_frames := 320, actor = null) -> bool:
	var target = game.customer if actor == null else actor
	var start_ms := Time.get_ticks_msec()
	var max_ms := maxi(6000, max_frames * 20)
	while Time.get_ticks_msec() - start_ms < max_ms:
		if target.state == target_state:
			return true
		await process_frame
	return false

func mouse_action(down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = root.get_visible_rect().size * 0.5
	event.pressed = down
	root.push_input(event, true)

func mouse_wheel(up: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
	event.position = root.get_visible_rect().size * 0.5
	event.pressed = true
	root.push_input(event, true)

func touch(pos: Vector2, down: bool, finger := 0) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = pos
	event.pressed = down
	root.push_input(event, true)

func drag(pos: Vector2, finger := 0) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = pos
	root.push_input(event, true)

func pinch(center: Vector2, start_half: float, end_half: float, steps := 6) -> void:
	touch(center - Vector2(start_half, 0), true, 0)
	touch(center + Vector2(start_half, 0), true, 1)
	await process_frame
	for i in range(1, steps + 1):
		var h := lerpf(start_half, end_half, float(i) / steps)
		drag(center - Vector2(h, 0), 0)
		drag(center + Vector2(h, 0), 1)
		await process_frame
	touch(center - Vector2(end_half, 0), false, 0)
	touch(center + Vector2(end_half, 0), false, 1)
	await process_frame

func circle(signum: float, count: int) -> void:
	var center: Vector2 = game.camera.unproject_position(game.mounting[game.part].origin)
	for i in range(count + 1):
		drag(center + Vector2.RIGHT.rotated(signum * TAU * i / 32.0) * 128)

func world_aabb(node: Node3D) -> AABB:
	var result := AABB()
	var started := false
	for child in node.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var local_box := mi.get_aabb()
		var xf := mi.global_transform
		for i in range(8):
			var corner := xf * local_box.get_endpoint(i)
			if not started:
				result = AABB(corner, Vector3.ZERO)
				started = true
			else:
				result = result.expand(corner)
	return result

func clear_default_save() -> void:
	var path := ProjectSettings.globalize_path("user://smoke-workshop.json")
	if FileAccess.file_exists("user://smoke-workshop.json"):
		DirAccess.remove_absolute(path)

func complete_current_item(check_manual := false, test_thermal_guard := false, auto_next_round := false) -> void:
	var ui = game.ui
	var steps: int = game.ORDER.size()
	var iid: String = str(game.item_spec.get("id", ""))
	var servicing: bool = not game.final_active
	if servicing:
		check(game.service.active(), "Active service for " + iid)
	if game.service.active():
		if game.service.phase() == "tes":
			game.on_service_action("test", "")
		if str(game.service.order.get("diagnosis", "")) == "":
			game.on_service_action("diagnose", str(game.service.order.get("correct", "")))
	for i in range(steps):
		if game.service.active() and game.service.phase() == "perbaiki":
			game.on_service_action("fix", "")
		var req_tool: int = game.REQUIRED[game.part]
		ui.tool_buttons[req_tool].pressed.emit()
		if test_thermal_guard and ((iid == "iron" and i == 2) or (iid == "printer3d" and i == 1)):
			game.clock.heat_level = 0.85
			game.begin()
			check(game.state == game.State.READY, "%s hot element blocks opening before green indicator" % iid)
			var cool_ms := Time.get_ticks_msec()
			while Time.get_ticks_msec() - cool_ms < 6000:
				if game.clock.is_cooled():
					break
				await process_frame
			check(game.clock.is_cooled(), "%s element cools smoothly to safe green indicator" % iid)
		elif game.clock.has_method("gate_open") and not bool(game.clock.call("gate_open", i, game.part)):
			game.begin()
			check(game.state == game.State.READY, "%s real-time gate blocks before safe indicator" % iid)
			var gate_ms := Time.get_ticks_msec()
			while Time.get_ticks_msec() - gate_ms < 6000:
				if bool(game.clock.call("gate_open", i, game.part)):
					break
				await process_frame
			check(bool(game.clock.call("gate_open", i, game.part)), "%s real-time gate opens cleanly" % iid)
		game.begin()
		game.begin()
		await until(game.State.HOLD)
		if check_manual and i == 4:
			game.turn(-0.6)
			check(game.fraction < 0.05, "Counterclockwise does not tighten")
			for j in range(16):
				game.turn(0.42)
			check(game.fraction == 1, "Clockwise tightens")
		var end_state: int = game.State.READY if (auto_next_round and i == steps - 1) else (game.State.DONE if i == steps - 1 else game.State.READY)
		await until(end_state)
		game.release()
		if not (auto_next_round and i == steps - 1):
			check(game.step == i + 1, "Step %d on %s" % [i, iid])
	if game.service.active() and game.service.phase() == "tes_akhir":
		game.on_service_action("final_test", "")
	if servicing:
		check(game.service.phase() == "selesai" and game.service.order.result.pay > 0, "Paid service on " + iid)
	if not auto_next_round:
		for i in range(game.clock.pieces.size()):
			check(game.clock.pieces[i].global_transform.is_equal_approx(game.mounting[i]), "Restored part %d on %s" % [i, iid])

func check_world_scale() -> void:
	var workshop = game.get_node("Workshop")
	var clock_box := world_aabb(game.clock)
	var clock_h := clock_box.size.y
	var prev_vis: bool = game.hand.body.visible
	game.hand.body.show()
	var body_box := world_aabb(game.hand.body)
	var body_h := body_box.size.y
	var body_pos: Vector3 = game.hand.body.global_position
	game.hand.body.visible = prev_vis
	check(clock_h > 0.19 and clock_h < 0.27, "Realistic clock height: %.3f m" % clock_h)
	check(clock_box.position.y >= workshop.MAT_TOP_Y - 0.005 and clock_box.position.y <= workshop.MAT_TOP_Y + 0.008, "Clock rests on mat: %.4f" % clock_box.position.y)
	check(body_h > 1.60 and body_h < 1.85, "Realistic mechanic height: %.3f m" % body_h)
	check(body_h / clock_h > 6.5, "Human-to-clock ratio: %.2f" % (body_h / clock_h))
	check(absf(body_box.position.y - workshop.FLOOR_Y) < 0.01, "Mechanic stands flush on floor: %.4f vs %.4f" % [body_box.position.y, workshop.FLOOR_Y])
	check(body_pos.z - 0.14 > workshop.BENCH_FRONT_Z, "Mechanic torso clears workbench front edge: %.3f > %.3f" % [body_pos.z - 0.14, workshop.BENCH_FRONT_Z])
	var shoulder_w: Vector3 = game.hand.shoulder.global_position
	var screw_w: Vector3 = game.mounting[0].origin + Vector3(0, 0, 0.14)
	check(shoulder_w.distance_to(screw_w) < 0.65, "Mechanic arm reaches clock naturally: %.3f m" % shoulder_w.distance_to(screw_w))
	print("Checked metric scale: clock %.2f m, mechanic %.2f m (ratio %.1fx), floor & bench clearance OK" % [clock_h, body_h, body_h / clock_h])

func check_pinch_zoom_all_modes() -> void:
	var center := root.get_visible_rect().size * 0.5
	for expected_mode in [1, 2, 0]:
		while game.camera.mode != expected_mode:
			game.next_mode()
			await create_timer(0.75).timeout
		game.camera.reset_zoom()
		await create_timer(0.55).timeout
		var d_home: float = game.camera.position.distance_to(game.camera.CENTER)
		await pinch(center, 70.0, 220.0, 6)
		var d_mid: float = game.camera.position.distance_to(game.camera.CENTER)
		await create_timer(0.65).timeout
		var d_in: float = game.camera.position.distance_to(game.camera.CENTER)
		check(d_in < d_home - 0.08, "Pinch zoom-in in mode %d (%.3f -> %.3f)" % [expected_mode, d_home, d_in])
		check(d_mid > d_in - 0.005, "Damped zoom progresses smoothly in mode %d" % expected_mode)
		for k in range(4):
			await pinch(center, 50.0, 260.0, 4)
		await create_timer(0.55).timeout
		var d_min: float = game.camera.position.distance_to(game.camera.CENTER)
		var mode_min: float = game.camera.MIN_RANGES[expected_mode]
		check(d_min >= mode_min - 0.12, "Min zoom bound respected in mode %d (%.3f >= %.3f)" % [expected_mode, d_min, mode_min])
		for k in range(5):
			await pinch(center, 250.0, 55.0, 4)
		await create_timer(0.65).timeout
		var d_max: float = game.camera.position.distance_to(game.camera.CENTER)
		check(d_max > d_home + 0.10, "Pinch zoom-out in mode %d (%.3f -> %.3f)" % [expected_mode, d_home, d_max])
		var mode_max: float = game.camera.MAX_RANGES[expected_mode]
		check(d_max <= mode_max + 0.15, "Max zoom bound respected in mode %d (%.3f <= %.3f)" % [expected_mode, d_max, mode_max])
		check(game.state == game.State.READY and game.step == 0, "Pinch does not trigger work in mode %d" % expected_mode)
	while game.camera.mode != 1:
		game.next_mode()
		await create_timer(0.75).timeout
	game.camera.reset_zoom()
	await create_timer(0.65).timeout
	var d_before: float = game.camera.position.distance_to(game.camera.CENTER)
	mouse_wheel(true)
	mouse_wheel(true)
	await create_timer(0.45).timeout
	var d_wheel: float = game.camera.position.distance_to(game.camera.CENTER)
	check(d_wheel < d_before - 0.05, "Mouse wheel zoom-in works (%.3f -> %.3f)" % [d_before, d_wheel])
	game.camera.zoom_scale = 1.0
	game.camera.zoom_goal = 0.5
	for i in range(15):
		game.camera.update_view(1.0 / 60.0)
	var z60: float = game.camera.zoom_scale
	game.camera.zoom_scale = 1.0
	game.camera.zoom_goal = 0.5
	for i in range(30):
		game.camera.update_view(1.0 / 120.0)
	var z120: float = game.camera.zoom_scale
	check(absf(z60 - z120) < 0.005, "Frame-rate-independent zoom damping (60fps %.4f vs 120fps %.4f)" % [z60, z120])
	game.camera.zoom_scale = 2.0
	game.camera.zoom_goal = 2.0
	for k in range(12):
		game.camera.yaw = TAU * k / 12.0
		game.camera.yaw_goal = game.camera.yaw
		game.camera.update_view(0.0)
		var cp: Vector3 = game.camera.position
		check(absf(cp.x) <= 2.45 and cp.z >= -1.05 and cp.z <= 2.45 and cp.y >= -0.75, "Camera stays inside room at orbit %d: %s" % [k, cp])
	game.camera.yaw = 0.0
	game.camera.yaw_goal = 0.0
	game.camera.reset_zoom()
	game.camera.zoom_scale = 1.0
	game.camera.zoom_goal = 1.0
	game.camera.update_view(0)
	print("Checked pinch zoom, damping, min/max bounds across all 3 camera modes and mouse wheel")

func check_daily_quest_rotation() -> void:
	var test_prog := preload("res://game/progress.gd").new()
	var d1: Dictionary = test_prog.ensure_daily("2026-12-19")
	var id1: String = str(d1["id"])
	var d2: Dictionary = test_prog.ensure_daily("2026-12-20")
	var id2: String = str(d2["id"])
	var d3: Dictionary = test_prog.ensure_daily("2026-12-21")
	var id3: String = str(d3["id"])
	check(id1 != id2 and id2 != id3, "Daily quests rotate across consecutive dates: %s -> %s -> %s" % [id1, id2, id3])
	var start_bal := test_prog.balance
	var start_xp := test_prog.xp
	for s in range(8):
		test_prog.record_daily_step("2026-12-21")
	test_prog.record_daily_order(true, true, "2026-12-21")
	test_prog.record_daily_order(true, true, "2026-12-21")
	check(test_prog.is_daily_ready(), "Daily quest becomes claimable after progress")
	var reward: Dictionary = test_prog.claim_daily()
	check(not reward.is_empty() and test_prog.balance > start_bal and test_prog.xp > start_xp, "Claiming daily quest grants Sekrup and XP")
	check(test_prog.claim_daily().is_empty(), "Daily quest cannot be claimed twice on same day")
	var d4: Dictionary = test_prog.ensure_daily("2026-12-22")
	check(not bool(d4["claimed"]) and int(d4["progress"]) == 0, "Next day resets daily quest state")
	print("Checked daily quest rotation, progress tracking, reward claim and next-day reset")

func check_skill_tree_unit_rules() -> void:
	var tp := preload("res://game/progress.gd").new()
	check(tp.SKILL_ORDER.size() >= 6, "At least 6 skills in skill tree (%d)" % tp.SKILL_ORDER.size())
	check(tp.available_skill_points() == 0, "Level 1 starts with 0 skill points")
	check(not tp.buy_skill("steady_hands"), "Cannot buy skill with 0 points")
	tp.xp = 1200 # Lv 13 -> 12 skill points
	check(tp.available_skill_points() == 12, "Level 13 grants 12 skill points")
	check(not tp.buy_skill("rapid_driver"), "Tier 2 skill blocked before Tier 1 prereq")
	var base_dur := tp.duration(0)
	var base_wrong := tp.wrong_tool_limit(true)
	var base_price := tp.price()
	var base_time := tp.target_time_for(10)
	check(tp.buy_skill("steady_hands"), "Bought Tier 1 steady_hands")
	check(tp.duration(0) < base_dur * 0.90, "steady_hands reduces tool duration")
	check(tp.buy_skill("rapid_driver"), "Bought Tier 2 rapid_driver after prereq")
	check(tp.manual_turn_multiplier() > 1.4, "rapid_driver increases manual turn speed")
	check(tp.buy_skill("careful_touch"), "Bought Tier 1 careful_touch")
	check(tp.wrong_tool_limit(true) > base_wrong + 0.40, "careful_touch extends wrong-tool safety window")
	check(tp.buy_skill("fragile_guard"), "Bought Tier 2 fragile_guard")
	check(tp.buy_skill("sharp_eye"), "Bought Tier 1 sharp_eye")
	check(tp.buy_skill("thrift_buyer"), "Bought Tier 2 thrift_buyer")
	check(tp.price() < base_price, "thrift_buyer lowers replacement price")
	check(tp.buy_skill("time_master"), "Bought Tier 3 time_master (2 pts)")
	check(tp.target_time_for(10) > base_time * 1.20, "time_master extends side-quest target time")
	check(tp.buy_skill("master_appraiser"), "Bought Tier 3 master_appraiser (2 pts)")
	check(tp.spent_skill_points() == 10 and tp.available_skill_points() == 2, "Skill point accounting exact (10 spent / 2 left)")
	# Verify Side Quest logic: first completion grants full Sekrup + 1★ each, failed criteria grant nothing
	var bal0 := tp.balance
	var r1 := tp.record_side_quests(0, false, true, false)
	check(int(r1["bonus_stars"]) == 1 and int(r1["bonus_sekrup"]) > 0 and tp.balance > bal0, "Partial side quest grants 1★ + Sekrup")
	var r2 := tp.record_side_quests(0, true, true, true)
	check(int(r2["bonus_stars"]) == 2 and tp.item_side_stars(0) == 3, "Remaining 2 side quests complete 3/3 +3★")
	print("Checked skill tree prerequisites, point accounting, 8 gameplay modifiers & side quest rules")

func run() -> void:
	Engine.time_scale = 1.0
	clear_default_save()
	check_daily_quest_rotation()
	check_skill_tree_unit_rules()
	game = load("res://game/bengkel.tscn").instantiate()
	game.progress.save_path = "user://smoke-workshop.json"
	root.add_child(game)
	await process_frame
	check_world_scale()
	var ui = game.ui
	var p = game.progress
	var ws = game.get_node("Workshop")

	# Verify 50-item Tier 1 to Tier 5 roster and sequential locks.
	check(p.PLAYABLE_COUNT == 50 and p.ITEMS.size() == 50 and p.QUESTS.size() == 50, "50 Tier 1-5 items in roster")
	check(p.is_item_unlocked(0), "Item 1 unlocked initially")
	for idx in range(1, 50):
		check(not p.is_item_unlocked(idx), "Item %d locked initially" % (idx + 1))
	check(ws.current_level == 1 and ws.wood_top.visible and not ws.lv2_group.visible and not ws.lv3_group.visible and not ws.lv4_group.visible and not ws.lv5_group.visible, "Workshop starts at Level 1")
	check(ws.visible_rare_count() == 0 and ws.rare_displays.size() == 20, "Rare display rack T1-2 starts empty (0/20)")
	check(ws.visible_rare_count_t34() == 0 and ws.rare_displays_t34.size() == 15, "Rare display rack T3-4 starts empty (0/15)")
	check(ws.visible_rare_count_t45() == 0 and ws.rare_displays_t45.size() == 15, "Rare display rack T4-5 starts empty (0/15)")
	check(not ui.customer_card.visible and not game.customer.visible and not game.customer2.visible and not game.customer3.visible, "Customer HUD & 3D actors hidden before Workshop Lv. 2")

	# Verify Quest Board shows all 50 items across 5 Tier Tabs!
	ui.board.pressed.emit()
	check(ui.catalog.visible and ui.entries.size() == 50 and ui.tier_tabs.size() == 5, "Quest board holds 50 items across 5 tier tabs")
	check(ui.entries[0].visible and not ui.entries[10].visible and not ui.entries[20].visible and not ui.entries[30].visible and not ui.entries[40].visible, "Tier 1 tab shows items 1-10")
	ui.tier_tabs[1].pressed.emit()
	check(not ui.entries[0].visible and ui.entries[10].visible and ui.entries[19].visible and not ui.entries[20].visible, "Tier 2 tab shows items 11-20")
	ui.tier_tabs[2].pressed.emit()
	check(not ui.entries[19].visible and ui.entries[20].visible and ui.entries[29].visible and not ui.entries[30].visible, "Tier 3 tab shows items 21-30")
	ui.tier_tabs[3].pressed.emit()
	check(not ui.entries[29].visible and ui.entries[30].visible and ui.entries[39].visible and not ui.entries[40].visible, "Tier 4 tab shows items 31-40")
	ui.tier_tabs[4].pressed.emit()
	check(not ui.entries[39].visible and ui.entries[40].visible and ui.entries[49].visible, "Tier 5 tab shows items 41-50")
	ui.tier_tabs[0].pressed.emit()
	for entry in ui.entries:
		check(entry.subtitle.position.x + entry.subtitle.size.x <= entry.size.x, "Quest text fits tile width")
		check(entry.icon.texture != null, "Quest board icon loaded")
	check(ui.entries[1].command.disabled and ui.entries[10].command.disabled and ui.entries[20].command.disabled and ui.entries[30].command.disabled and ui.entries[40].command.disabled, "Locked items disabled across all 5 tabs")
	ui.close_catalog()

	# Verify Skill Tree glass panel opens & closes cleanly
	ui.skill_button.pressed.emit()
	check(ui.skill_panel.visible and ui.skill_rows.size() == 8, "Skill Tree glass panel displays 8 skills")
	for sid in ui.skill_rows:
		check(ui.skill_rows[sid].disabled, "All skills disabled at Lv. 1 (0 skill points): " + sid)
	ui.skill_close.pressed.emit()
	check(not ui.skill_panel.visible and ui.hud.visible, "Skill Tree closes back to HUD")

	check(ui.tool_buttons[3].disabled, "Pliers locked before purchase")
	check(ui.component.material.get_shader_parameter("black") and not ui.quest.material.get_shader_parameter("black"), "Glass variants preserved")
	check(game.camera.current and game.clock.pieces.size() == 4, "Active camera and clock parts")
	check(AudioServer.get_bus_index("SFX") >= 0, "SFX bus")
	var safe := Rect2(55, 19, 1165, 672)
	ui.fit_safe_area(safe)
	check(safe.encloses(ui.store.get_global_rect()) and safe.encloses(ui.board.get_global_rect()) and safe.encloses(ui.skill_button.get_global_rect()), "Safe margins")
	ui.layout()
	await check_pinch_zoom_all_modes()

	var center := root.get_visible_rect().size * 0.5
	touch(center, true)
	drag(center + Vector2(root.get_visible_rect().size.x * 0.5, 0))
	touch(center, false)
	await create_timer(0.65).timeout
	check(game.camera.position.z < -0.35 and game.step == 0, "Rear orbit")
	game.orbit(Vector2(-root.get_visible_rect().size.x * 0.5, 0))
	await create_timer(1.4).timeout
	# Loop servis: tes fungsi dan diagnosis dulu sebelum bongkar.
	game.on_service_action("test", "")
	game.on_service_action("diagnose", str(game.service.order.get("correct", "")))
	mouse_action(true)
	await until(game.State.HOLD)
	check(game.camera.position.distance_to(game.rest.origin) > 0.18, "Camera moved")
	mouse_action(false)
	await until(game.State.READY)
	check(game.step == 0 and game.camera.transform.is_equal_approx(game.rest), "Cancellation")
	print("Checked focus, cancellation and return")

	touch(center, true)
	await until(game.State.HOLD)
	await process_frame
	circle(1, 12)
	await process_frame
	check(game.manual and game.fraction < 0.05, "Clockwise does not loosen")
	circle(-1, 10)
	await process_frame
	check(game.fraction > 0.25 and game.fraction < 0.5, "Counterclockwise manual turn")
	var piece = game.clock.pieces[0]
	check(game.hand.visible and game.hand.global_position.distance_to(piece.global_position) < 0.004, "Bit seated")
	var previous = game.camera.position
	var button_center: Vector2 = ui.mode_button.get_global_rect().get_center()
	touch(button_center, true, 1)
	touch(button_center, false, 1)
	await process_frame
	check(game.camera.position.distance_to(previous) < 0.08, "No cut on mode switch")
	await create_timer(0.75).timeout
	check(game.camera.mode == 2 and game.ui.minimal, "Cinematic mode")
	touch(center, false)
	await until(game.State.READY)
	check(piece.global_transform.is_equal_approx(game.mounting[0]), "Cancel restores screw")
	game.next_mode()
	await create_timer(0.75).timeout
	check(game.hand.body.visible, "Third person mechanic")
	game.next_mode()
	await create_timer(0.75).timeout
	check(game.camera.mode == 1 and not game.hand.body.visible, "FPP")
	print("Checked safe area, rear orbit, screw contact, manual turn and three camera modes")

	ui.store.pressed.emit()
	for key in ui.rows:
		var card = ui.rows[key].get_parent()
		check(card.icon.texture != null and card.subtitle.size.x <= card.size.x, "Card layout " + key)
	check(ui.previews.size() == 10 and ui.previews["ph1"][0].visible, "Equipment previews")
	check(ui.workshop_button.disabled and not p.can_upgrade_workshop(), "Workshop Lv. 2 locked at start")
	ui.rows["ph1"].pressed.emit()
	check(not ui.previews["ph1"][0].visible and ui.rows["ph1"].disabled, "Max level view")
	check(p.balance == 55 and p.duration(0) < 1, "Upgrade PH1")
	check(not p.buy("ph1") and not p.buy("ph0"), "Duplicate and locked purchase")
	ui.close.pressed.emit()
	# Wrong tool test -> breaks part & marks no_wrong_tool = false (fails no_wrong_tool side quest!)
	game.on_service_action("test", "")
	game.on_service_action("diagnose", str(game.service.order.get("correct", "")))
	ui.tool_buttons[2].pressed.emit()
	game.begin()
	await until(game.State.READY)
	game.release()
	check(ui.broken and game.step == 0 and not game.no_wrong_tool, "Wrong tool damages part & invalidates no_wrong_tool side quest")
	ui.open_menu()
	ui.repair_button.pressed.emit()
	check(not ui.broken and p.balance == 39, "Replace broken part")
	print("Checked purchase, level gate, damage and replacement")

	# Item 1 (Jam weker): damaged 1★ keeps item 2 locked, and no_wrong_tool side quest stays incomplete!
	await complete_current_item(true)
	check(p.stars == 1 and not p.is_item_unlocked(1) and not p.is_side_quest_done(0, "no_wrong_tool"), "Damaged order 1★ keeps Korek gas locked & no_wrong_tool unmet")
	# Clean replay of Item 1 -> unlocks Item 2, discovers rare, completes all 3 Side Quests (+3 bonus★ + Sekrup!)
	var bal_pre_clean: int = p.balance
	game.on_service_action("next", "")
	await complete_current_item(false)
	check(p.reputation == 4 and p.level == 3 and p.stars == 3 and p.rare_found.has("clock"), "Clean Jam weker grants 3★, XP, rare discovery")
	check(p.item_side_stars(0) == 3 and p.side_stars_total() == 3 and p.balance > bal_pre_clean + 120, "Clean Jam weker completes all 3 side quests (+3 bonus★ & bonus Sekrup)")
	check(ws.rare_displays["clock"].visible and ws.visible_rare_count() == 1, "Rare trophy #1 visibly displayed on rack")
	check(p.is_item_unlocked(1) and not p.is_item_unlocked(2), "Korek gas unlocked, Senter still locked")

	# Buy first 2 skills in Skill Tree UI right now (Lv. 3 = 2 skill points!) to prove live gameplay effects!
	var dur_pre_skill: float = p.duration(0)
	ui.skill_button.pressed.emit()
	check(ui.skill_panel.visible and not ui.skill_rows["steady_hands"].disabled and ui.skill_rows["rapid_driver"].disabled, "Tier 1 skills buyable, Tier 2 locked until prereq")
	ui.skill_rows["steady_hands"].pressed.emit()
	check(p.has_skill("steady_hands") and p.duration(0) < dur_pre_skill and not ui.skill_rows["rapid_driver"].disabled, "Purchasing steady_hands speeds up tools & unlocks rapid_driver")
	ui.skill_rows["rapid_driver"].pressed.emit()
	check(p.has_skill("rapid_driver") and p.available_skill_points() == 0, "Purchased rapid_driver with 2nd level point")
	ui.skill_close.pressed.emit()
	print("Checked live Skill Tree UI purchase & gameplay speed boost")
	Engine.time_scale = 8.0

	# --- Test Items 2 to 20 (full 20-item Tier 1 + Tier 2 roster, sequential unlocks, unique challenges, 20/20 rare rack!) ---
	var item_expectations := [
		[1, "lighter", 0.08, 0.22],
		[2, "flashlight", 0.05, 0.16],
		[3, "radio", 0.12, 0.28],
		[4, "fan", 0.20, 0.30],
		[5, "iron", 0.10, 0.20],
		[6, "blender", 0.18, 0.30],
		[7, "rice_cooker", 0.15, 0.26],
		[8, "padlock", 0.12, 0.22],
		[9, "sewing_machine", 0.16, 0.28],
		[10, "bike", 0.18, 0.28],
		[11, "guitar", 0.13, 0.22],
		[12, "drone", 0.08, 0.18],
		[13, "camera", 0.11, 0.20],
		[14, "console", 0.06, 0.14],
		[15, "laptop", 0.06, 0.14],
		[16, "phone", 0.12, 0.22],
		[17, "speaker", 0.09, 0.18],
		[18, "keyboard", 0.04, 0.12],
		[19, "printer3d", 0.20, 0.30]
	]
	for entry in item_expectations:
		var idx: int = entry[0]
		var iid: String = entry[1]
		var min_h: float = entry[2]
		var max_h: float = entry[3]
		if idx + 1 < 20:
			check(not p.is_item_unlocked(idx + 1), "Item %d still locked before completing %s" % [idx + 2, iid])
		ui.open_catalog()
		var target_tier: int = idx / p.TIER_SIZE
		if ui.active_tier != target_tier:
			ui.tier_tabs[target_tier].pressed.emit()
		check(ui.entries[idx].visible and not ui.entries[idx].command.disabled, "Item %s visible & unlocked on tier %d tab" % [iid, target_tier + 1])
		ui.entries[idx].command.pressed.emit()
		await process_frame
		check(game.current_item_index == idx and game.item_spec["id"] == iid, "Loaded item %s" % iid)
		check(game.clock.pieces.size() == 4, "Item %s has 4 removable 3D parts" % iid)
		var box := world_aabb(game.clock)
		check(box.size.y >= min_h and box.size.y <= max_h, "Item %s metric height %.3f m" % [iid, box.size.y])
		check(box.position.y >= ws.MAT_TOP_Y - 0.006 and box.position.y <= ws.MAT_TOP_Y + 0.010, "Item %s rests on cutting mat: %.4f" % [iid, box.position.y])
		await complete_current_item(false, iid == "iron" or iid == "printer3d")
		match iid:
			"radio":
				check(bool(game.item_flags.get("wires_photographed", false)), "Radio wire photo challenge triggered")
			"iron":
				check(game.clock.is_cooled(), "Iron cooling indicator reached safe green")
			"blender":
				check(bool(game.item_flags.get("blade_guard_fitted", false)), "Blender blade guard challenge triggered")
			"rice_cooker":
				check(bool(game.item_flags.get("wires_tagged", false)), "Rice cooker look-alike wire tagging triggered")
			"padlock":
				check(bool(game.item_flags.get("pins_sorted_1", false)) and bool(game.item_flags.get("pins_sorted_2", false)), "Padlock numbered pin tray sorting triggered")
			"sewing_machine":
				check(bool(game.item_flags.get("timing_synced", false)), "Sewing machine needle-bobbin timing sync triggered")
			"bike":
				check(bool(game.item_flags.get("chain_measured", false)), "Bike chain tension measurement triggered")
			"guitar":
				check(bool(game.item_flags.get("pickup_logged", false)), "Guitar pickup wire logging triggered")
			"drone":
				check(bool(game.item_flags.get("props_matched", false)), "Drone CW/CCW propeller matching triggered")
			"camera":
				check(bool(game.item_flags.get("sensor_blown", false)), "Camera blower dust cleaning triggered")
			"console":
				check(bool(game.item_flags.get("screws_mapped", false)) and bool(game.item_flags.get("paste_renewed", false)), "Console screw mapping & thermal paste renewal triggered")
			"laptop":
				check(bool(game.item_flags.get("flex_unlocked", false)), "Laptop fragile ZIF flex latch challenge triggered")
			"phone":
				check(bool(game.item_flags.get("battery_safe_path", false)), "Phone swollen battery safe path triggered")
			"speaker":
				check(bool(game.item_flags.get("magnet_zone_clear", false)), "Speaker magnetic safety zone cleared")
			"keyboard":
				check(bool(game.item_flags.get("pins_straightened", false)), "Keyboard bent switch pins straightened")
			"printer3d":
				check(bool(game.item_flags.get("filament_hot_pulled", false)) and game.clock.is_cooled(), "Printer 3D hot-pull + cool-nozzle sequence completed")
		check(p.item_best_stars(idx) == 3 and p.rare_found.has(iid), "Completed %s cleanly with 3★ & rare part" % iid)
		check(p.item_side_stars(idx) == 3, "Completed all 3 side quests on %s (+3★)" % iid)
		check(ws.rare_displays[iid].visible and ws.visible_rare_count() == idx + 1, "Rare rack now shows %d/20 trophies (%s)" % [idx + 1, iid])
		if idx + 1 < 20:
			check(p.is_item_unlocked(idx + 1), "Item %d unlocked sequentially after %s" % [idx + 2, iid])
	print("Checked all 20 items (Tier 1 & Tier 2): grounding, 4 parts each, unique challenges, side quests & 20/20 rare rack")

	# Buy remaining 6 skills in Skill Tree UI (total 8/8 skills!) and test fragile_guard shield live!
	ui.skill_button.pressed.emit()
	for sid in ["careful_touch", "fragile_guard", "sharp_eye", "thrift_buyer", "time_master", "master_appraiser"]:
		ui.skill_rows[sid].pressed.emit()
		check(p.has_skill(sid), "Purchased skill via UI: " + sid)
	check(p.skills.size() == 8 and p.spent_skill_points() == 10, "All 8 mechanic skills active")
	ui.skill_close.pressed.emit()

	# --- Test Workshop Level 2 + Physical 3D Customer Walking, Waiting & Leaving ---
	var bal_before_ws: int = p.balance
	var dur_before_ws: float = p.duration(0)
	ui.open_menu()
	check(p.can_upgrade_workshop() and not ui.workshop_button.disabled, "Workshop Lv. 2 purchasable in upgrade menu")
	ui.workshop_button.pressed.emit()
	check(p.workshop_level == 2 and p.balance == bal_before_ws - p.WORKSHOP_LV2_PRICE, "Workshop Lv. 2 purchased")
	check(not ws.wood_top.visible and not ws.floor_lv1.visible and not ws.tray_lv1.visible and ws.lv2_group.visible and not ws.lv3_group.visible, "Workshop Lv. 2 visibly transformed")
	check(p.duration(0) < dur_before_ws, "Workshop Lv. 2 improves bench efficiency")
	ui.close_menu()
	check(ui.customer_card.visible, "Customer HUD card visible in Bengkel Lv. 2")
	check(game.customer.visible and game.customer.state == game.customer.State.ENTERING, "3D customer starts walking into counter")
	var start_x: float = game.customer.position.x
	var max_leg_swing := 0.0
	for f in range(18):
		await process_frame
		# Ayunan kaki sinusoidal melewati nol tiap langkah, jadi ukur puncak
		# selama jendela jalan, bukan satu frame yang bisa pas di titik nol.
		max_leg_swing = maxf(max_leg_swing, absf(game.customer.left_hip.rotation.x))
		max_leg_swing = maxf(max_leg_swing, absf(game.customer.right_hip.rotation.x))
	check(game.customer.position.x > start_x + 0.15, "3D customer moves smoothly toward counter")
	check(max_leg_swing > 0.02, "Procedural walking animates legs")
	var arrived := await until_customer_state(game.customer.State.WAITING, 260)
	check(arrived, "3D customer arrived and waits at counter")
	var cust_box := world_aabb(game.customer)
	var cust_h := cust_box.size.y
	check(cust_h >= 1.62 and cust_h <= 1.78, "3D customer human metric height ~1.70 m: %.3f m" % cust_h)
	check(absf(cust_box.position.y - ws.FLOOR_Y) < 0.015, "3D customer grounded flush on floor: %.4f" % cust_box.position.y)
	check(cust_box.end.z < ws.BENCH_BACK_Z - 0.08, "3D customer does NOT clip workbench: max_z %.3f < %.3f" % [cust_box.end.z, ws.BENCH_BACK_Z])
	print("Checked physical 3D customer: %.2f m tall, grounded, procedural walk & clear of bench (z=%.2f)" % [cust_h, cust_box.end.z])

	# Complete customer order -> customer reacts & walks out, next customer walks in!
	var cust_item_idx: int = int(p.customer_order["item_index"])
	var rep_before_cust: int = p.reputation
	var bal_before_cust: int = p.balance
	ui.customer_button.pressed.emit()
	await process_frame
	check(bool(p.customer_order["accepted"]) and game.current_item_index == cust_item_idx, "Accepted customer order")
	await complete_current_item(false)
	check(p.customer_completed == 1 and p.reputation >= rep_before_cust + 5 and p.balance > bal_before_cust + 150, "On-time customer pays Sekrup + Rep")
	check(game.customer.state in [game.customer.State.REACTING, game.customer.State.LEAVING], "3D customer departs after order completion")
	var next_arrived := await until_customer_state(game.customer.State.WAITING, 460)
	check(next_arrived, "Next 3D customer walked in after previous left")

	# Test customer order FAILURE (timeout)
	var failed_before: int = p.customer_failed
	ui.customer_button.pressed.emit()
	await process_frame
	if game.service.active():
		game.service.order["patience_left"] = 0.02
	else:
		p.customer_order["time_left"] = 0.02
	for f in range(8):
		await process_frame
	check(p.customer_failed == failed_before + 1, "Expired customer order records failure")
	check(game.customer.state in [game.customer.State.REACTING, game.customer.State.LEAVING], "3D customer walks away after order fails")
	var post_fail_arrived := await until_customer_state(game.customer.State.WAITING, 460)
	check(post_fail_arrived, "Replacement 3D customer arrives after failed customer leaves")
	print("Checked customer walk-in, wait, completion departure & timeout-failure departure")

	# --- Test Workshop Level 3 ("Bengkel Pro") Upgrade, Dual 3D Customer Queue & Tier 3 Unlock ---
	check(not p.is_item_unlocked(20), "Item 21 (Karburator) locked before Workshop Lv. 3")
	var price_before_lv3: int = p.price()
	var dur_before_lv3: float = p.duration(0)
	ui.open_menu()
	check(p.can_upgrade_workshop() and not ui.workshop_button.disabled, "Workshop Lv. 3 purchasable above Lv. 2")
	var bal_before_lv3: int = p.balance
	ui.workshop_button.pressed.emit()
	check(p.workshop_level == 3 and p.balance == bal_before_lv3 - p.WORKSHOP_LV3_PRICE, "Workshop Lv. 3 purchased")
	check(ws.current_level == 3 and ws.lv3_group.visible and not ws.lv2_plaque_group.visible and not ws.cutting_mat_lv1.visible, "Workshop Lv. 3 visibly transformed in 3D world")
	check(p.price() < price_before_lv3, "Workshop Lv. 3 etalase lowers replacement part price (%d -> %d)" % [price_before_lv3, p.price()])
	check(p.duration(0) < dur_before_lv3, "Workshop Lv. 3 ESD bench improves efficiency")
	check(p.customer_slots.size() == 2, "Workshop Lv. 3 unlocks 2 customer slots")
	ui.close_menu()
	ui.refresh_customer()
	check(ui.customer_switch_button.visible, "Lv. 3 customer slot switch button visible")
	# Verify BOTH 3D customers walk in and stand together side-by-side at counter!
	var c1_wait := await until_customer_state(game.customer.State.WAITING, 320, game.customer)
	var c2_wait := await until_customer_state(game.customer.State.WAITING, 320, game.customer2)
	check(c1_wait and c2_wait and game.customer.visible and game.customer2.visible, "Both 3D customers stand together at counter simultaneously")
	check(game.customer.position.distance_to(game.customer2.position) >= 0.45, "Two customers stand side-by-side without overlapping (dist %.2f m)" % game.customer.position.distance_to(game.customer2.position))
	var slot0_name: String = str(p.customer_order["customer_name"])
	ui.customer_switch_button.pressed.emit()
	await process_frame
	check(p.active_customer_slot == 1 and str(p.customer_order["customer_name"]) != slot0_name, "Switched to 2nd customer slot")
	print("Checked Workshop Level 3 (Bengkel Pro): 3D visuals, cheaper parts, faster bench & dual 3D customer queue")

	# --- Test Upgrades + Pliers + Daily Claim ---
	p.balance = 2400
	ui.open_menu()
	check(not p.buy("trade"), "Branch requires basic training")
	for key in p.UPGRADES:
		game.buy(key)
	check(p.owned.size() == 10 and p.price() == 5 and p.duration(1) < 0.50, "All 10 upgrades + Lv. 3 + thrift_buyer skill cumulative discount (5 Sekrup)")
	check(ws.task.light_energy == 9, "Upgraded lamp energy")
	ui.close_menu()
	check(not ui.tool_buttons[3].disabled and is_equal_approx(p.duration(3), p.duration(2) * 0.6), "Rubber jaws")
	p.ensure_daily()
	p.daily["progress"] = int(p.daily["target"])
	p.daily["claimed"] = false
	ui.refresh()
	var bal_pre_daily: int = p.balance
	ui.daily_strip_button.pressed.emit()
	check(bool(p.daily["claimed"]) and p.balance > bal_pre_daily, "Daily quest claimed via HUD")

	# --- Test Items 21 to 30 (Tier 3 Vehicles) ---
	var t3_items := [
		[20, "carburetor", "fuel_drained"],
		[21, "disc_brake", "caliper_hung"],
		[22, "cvt", "rollers_aligned"],
		[23, "engine125", "clutch_ordered"],
		[24, "fork", "oil_measured"],
		[25, "chain_drive", "chain_counted"],
		[26, "radiator", "pressure_bled"],
		[27, "turbo", "blades_safe"],
		[28, "engine_car", "rings_gapped"],
		[29, "differential", "backlash_ok"]
	]
	for entry in t3_items:
		var idx: int = entry[0]
		var iid: String = entry[1]
		var flag_key: String = entry[2]
		check(p.is_item_unlocked(idx), "Tier 3 item %d (%s) unlocked sequentially" % [idx + 1, iid])
		ui.open_catalog()
		if ui.active_tier != 2:
			ui.tier_tabs[2].pressed.emit()
		check(ui.entries[idx].visible and not ui.entries[idx].command.disabled, "Item %s visible & unlocked on Tier 3 tab" % iid)
		ui.entries[idx].command.pressed.emit()
		await process_frame
		check(game.current_item_index == idx and game.item_spec["id"] == iid, "Loaded Tier 3 item %s" % iid)
		check(game.clock.pieces.size() >= 5 and game.clock.pieces.size() <= 7, "Item %s has 5-7 removable 3D parts (%d)" % [iid, game.clock.pieces.size()])
		check(str(game.item_spec.get("challenge", "")).length() > 20, "Item %s defines unique challenge text" % iid)
		var box := world_aabb(game.clock)
		check(box.position.y >= ws.MAT_TOP_Y - 0.008 and box.position.y <= ws.MAT_TOP_Y + 0.012, "Item %s rests on mat: %.4f" % [iid, box.position.y])
		check(box.size.x <= 0.96 and box.size.z <= 0.62 and box.size.y >= 0.10 and box.size.y <= 0.75, "Item %s fits bench scale: %s" % [iid, box.size])
		await complete_current_item(false)
		check(bool(game.item_flags.get(flag_key, false)), "Item %s unique challenge flag '%s' triggered" % [iid, flag_key])
		check(p.item_best_stars(idx) == 3 and p.rare_found.has(iid), "Completed %s cleanly with 3★ & rare part" % iid)
		check(ws.rare_displays_t34[iid].visible and ws.visible_rare_count_t34() == idx - 19, "T3-4 rare rack shows %d/15 (%s)" % [idx - 19, iid])
	print("Checked all 10 Tier 3 vehicle items (21-30): grounding, 5-7 parts, unique challenges & 10/15 T3-4 rare rack")

	# --- Test Workshop Level 4 ("Bengkel Besar") Upgrade, Crane Boost, VIP & Tier 4 Unlock ---
	check(not p.is_item_unlocked(30), "Item 31 (Kompresor udara) locked before Workshop Lv. 4")
	var dur_lv3_heavy: float = p.duration(2, true)
	var price_before_lv4: int = p.price()
	ui.open_menu()
	check(p.can_upgrade_workshop() and not ui.workshop_button.disabled, "Workshop Lv. 4 purchasable once requirements met")
	var bal_before_lv4: int = p.balance
	ui.workshop_button.pressed.emit()
	check(p.workshop_level == 4 and p.balance == bal_before_lv4 - p.WORKSHOP_LV4_PRICE, "Workshop Lv. 4 purchased")
	check(ws.current_level == 4 and ws.lv4_group.visible and not ws.lv3_plaque_group.visible, "Workshop Lv. 4 visibly transformed (crane, engine bay, rare rack T3-4, rep board)")
	check(p.duration(2, true) < dur_lv3_heavy * 0.70, "Workshop Lv. 4 overhead crane speeds up heavy components")
	check(p.price() <= price_before_lv4, "Workshop Lv. 4 keeps/improves part discount (%d -> %d)" % [price_before_lv4, p.price()])
	check(p.workshop_level == 4 and not p.can_upgrade_workshop(), "Workshop Lv. 5 locked until requirements met")
	ui.close_menu()
	check("BARANG" in ws.rep_board_label.text, "Live reputation board shows progress text: " + ws.rep_board_label.text)
	print("Checked Workshop Level 4 (Bengkel Besar): crane, engine bay, rep board & Tier 4 unlock")

	# --- Verify Unique SVG Icons for Items 21-50 (none identical to cog.svg) ---
	var cog_svg := FileAccess.get_file_as_string("res://assets/icons/cog.svg")
	for icon_idx in range(20, 50):
		var icon_name: String = p.ITEM_ICONS[icon_idx]
		var icon_path := "res://assets/icons/%s.svg" % icon_name
		check(FileAccess.file_exists(icon_path), "Unique icon file exists: " + icon_path)
		var svg_txt := FileAccess.get_file_as_string(icon_path)
		check(svg_txt != cog_svg and svg_txt.length() > 120, "Icon %s is unique (not cog.svg)" % icon_name)
	print("Checked all 30 unique SVG icons for items 21-50 (replaced uniform gear silhouettes)")

	# --- Test Items 31 to 40 (Full Tier 4 Industrial) ---
	var t4_items := [
		[30, "compressor", "tank_depressurized"],
		[31, "genset", "spark_safe"],
		[32, "water_pump", "seal_wetted"],
		[33, "ac_split", "refrigerant_recovered"],
		[34, "forklift_hyd", "hyd_bled"],
		[35, "sewing_ind", "timing_synced"],
		[36, "cargo_lift", "brake_checked"],
		[37, "wind_turbine", "blades_balanced"],
		[38, "robot_arm", "axes_calibrated"],
		[39, "ind_washer", "dual_props_set"]
	]
	for entry in t4_items:
		var idx: int = entry[0]
		var iid: String = entry[1]
		var flag_key: String = entry[2]
		check(p.is_item_unlocked(idx), "Tier 4 item %d (%s) unlocked sequentially" % [idx + 1, iid])
		ui.open_catalog()
		if ui.active_tier != 3:
			ui.tier_tabs[3].pressed.emit()
		check(ui.entries[idx].visible and not ui.entries[idx].command.disabled, "Item %s visible & unlocked on Tier 4 tab" % iid)
		ui.entries[idx].command.pressed.emit()
		await process_frame
		check(game.current_item_index == idx and game.item_spec["id"] == iid, "Loaded Tier 4 item %s" % iid)
		check(game.clock.pieces.size() >= 5 and game.clock.pieces.size() <= 7, "Item %s has 5-7 removable 3D parts (%d)" % [iid, game.clock.pieces.size()])
		var box := world_aabb(game.clock)
		check(box.position.y >= ws.MAT_TOP_Y - 0.008 and box.position.y <= ws.MAT_TOP_Y + 0.012, "Item %s rests on mat: %.4f" % [iid, box.position.y])
		check(box.size.x <= 0.96 and box.size.z <= 0.62 and box.size.y >= 0.10 and box.size.y <= 0.75, "Item %s fits bench scale: %s" % [iid, box.size])
		await complete_current_item(false)
		check(bool(game.item_flags.get(flag_key, false)), "Item %s unique challenge flag '%s' triggered" % [iid, flag_key])
		check(p.item_best_stars(idx) == 3 and p.rare_found.has(iid), "Completed %s cleanly with 3★ & rare part" % iid)
		check(p.item_best_score(idx) > 0, "Leaderboard recorded best score for %s" % iid)
	check(ws.visible_rare_count_t34() == 15, "T3-4 rare rack shows 15/15 trophies")
	print("Checked all 10 Tier 4 industrial items (31-40): gates, heavy crane & 15/15 T3-4 rare rack")

	# --- Test Workshop Level 5 ("Markas Breakdown") Upgrade & Tier 5 Unlock ---
	check(not p.is_item_unlocked(40), "Item 41 (Mesin pesawat piston) locked before Workshop Lv. 5")
	var dur_lv4_heavy: float = p.duration(2, true)
	ui.open_menu()
	check(p.can_upgrade_workshop() and not ui.workshop_button.disabled, "Workshop Lv. 5 (Markas Breakdown) purchasable once requirements met")
	var bal_before_lv5: int = p.balance
	ui.workshop_button.pressed.emit()
	check(p.workshop_level == 5 and p.balance == bal_before_lv5 - p.WORKSHOP_LV5_PRICE, "Workshop Lv. 5 purchased")
	check(ws.current_level == 5 and ws.lv5_group.visible and not ws.lv4_plaque_group.visible, "Workshop Lv. 5 visibly transformed (2nd floor, test bay, T5 rare rack, VIP queue)")
	check(p.duration(2, true) < dur_lv4_heavy, "Workshop Lv. 5 improves heavy efficiency further")
	check(p.max_customer_slots() == 3 and p.customer_slots.size() == 3, "Workshop Lv. 5 unlocks 3 customer queue slots")
	check(ui.workshop_button.disabled and not p.can_upgrade_workshop(), "Workshop Lv. 5 shows max installed state")
	ui.close_menu()
	print("Checked Workshop Level 5 (Markas Breakdown): 2nd floor, Ruang Uji, 3 customer slots & Tier 5 unlock")

	# --- Test Items 41 to 50 (Tier 5 Extreme) ---
	var t5_items := [
		[40, "piston_aero", "bolts_counted"],
		[41, "mini_jet", "fod_cleared"],
		[42, "rc_heli", "swash_leveled"],
		[43, "satellite", "harness_clear"],
		[44, "rocket", "pressure_sealed"],
		[45, "capsule", "hatch_sealed"],
		[46, "humanoid", "stance_calibrated"],
		[47, "mini_reactor", "shields_ordered"],
		[48, "ship_engine", "bearing_measured"],
		[49, "telescope", "mirror_untouched"]
	]
	for entry in t5_items:
		var idx: int = entry[0]
		var iid: String = entry[1]
		var flag_key: String = entry[2]
		check(p.is_item_unlocked(idx), "Tier 5 item %d (%s) unlocked sequentially" % [idx + 1, iid])
		ui.open_catalog()
		if ui.active_tier != 4:
			ui.tier_tabs[4].pressed.emit()
		check(ui.entries[idx].visible and not ui.entries[idx].command.disabled, "Item %s visible & unlocked on Tier 5 tab" % iid)
		ui.entries[idx].command.pressed.emit()
		await process_frame
		check(game.current_item_index == idx and game.item_spec["id"] == iid, "Loaded Tier 5 item %s" % iid)
		check(game.clock.pieces.size() == 6, "Item %s has 6 removable 3D parts (%d)" % [iid, game.clock.pieces.size()])
		var box := world_aabb(game.clock)
		check(box.position.y >= ws.MAT_TOP_Y - 0.008 and box.position.y <= ws.MAT_TOP_Y + 0.012, "Item %s rests on mat: %.4f" % [iid, box.position.y])
		check(box.size.x <= 0.96 and box.size.z <= 0.62 and box.size.y >= 0.10 and box.size.y <= 0.75, "Item %s fits bench scale: %s" % [iid, box.size])
		await complete_current_item(false)
		check(bool(game.item_flags.get(flag_key, false)), "Item %s unique challenge flag '%s' triggered" % [iid, flag_key])
		check(p.item_best_stars(idx) == 3 and p.rare_found.has(iid), "Completed %s cleanly with 3★ & rare part" % iid)
		check(p.item_best_score(idx) > 0, "Leaderboard recorded best score for %s" % iid)
	check(ws.visible_rare_count_t45() == 15 and p.rare_found.size() == 50, "All 50/50 rare trophies found & displayed (20+15+15)")
	print("Checked all 10 Tier 5 extreme items (41-50): grounding, 6 parts, unique challenges & 50/50 rare trophies")

	# --- Test Final Challenge (3-Round Gauntlet) & Ending Screen (Layar Tamat) ---
	check(p.is_final_unlocked() and not p.final_completed, "Final Challenge unlocked after item #50")
	ui.open_catalog()
	check(not ui.final_button.disabled, "Final Challenge button enabled on Quest Board")
	ui.final_button.pressed.emit()
	await process_frame
	check(game.final_active and game.final_stage == 0 and game.current_item_index == 0, "Final Challenge started at Round 1/3 (Jam weker)")
	for round_i in range(3):
		await complete_current_item(false, false, round_i < 2)
		await process_frame
	check(not game.final_active and p.final_completed and p.final_best_score > 0, "Final Challenge completed with score %d" % p.final_best_score)
	check(ui.ending_panel.visible and "50 / 50" in ui.ending_cards[1].title.text, "Ending screen visible with 50/50 rare summary")
	check("Bintang" in ui.ending_cards[0].title.text and "Reputasi" in ui.ending_cards[2].title.text, "Ending screen shows stars and reputation summary")
	ui.ending_lb_button.pressed.emit()
	await process_frame
	check(not ui.ending_panel.visible and ui.leaderboard_panel.visible, "Navigated from Ending Screen to Local Leaderboard")
	check(p.leaderboard_total_score() > 50000 and p.leaderboard_top_items(10).size() == 10, "Local Leaderboard total score (%d) & Top 10 populated" % p.leaderboard_total_score())
	ui.lb_tabs[5].pressed.emit()
	check(ui.lb_mode == 5 and ui.lb_tiles[9].title.text == "Teleskop observatorium", "Leaderboard Tier 5 tab shows item #50 score")
	ui.lb_close.pressed.emit()
	print("Checked Final Challenge (3 rounds), Ending Screen & Local Leaderboard (50 items + total score)")
	p.save()

	# --- Test Backward Compatibility with Save v3 & Save v4 ---
	var v3_test := preload("res://game/progress.gd").new()
	v3_test.from_dict({"version": 3, "balance": 500, "xp": 3200, "reputation": 25, "workshop_level": 3, "item_stars": {"clock": 3, "printer3d": 3}, "current_item": 19})
	check(v3_test.workshop_level == 3 and v3_test.balance == 500 and v3_test.item_best_stars(19) == 3 and v3_test.customer_slots.size() == 2, "Save v3 backward compatibility preserved")
	var v4_test := preload("res://game/progress.gd").new()
	v4_test.from_dict({"version": 4, "balance": 1200, "xp": 5400, "reputation": 40, "workshop_level": 4, "item_stars": {"clock": 3, "forklift_hyd": 3}, "current_item": 34})
	check(v4_test.workshop_level == 4 and v4_test.balance == 1200 and v4_test.item_best_stars(34) == 3 and v4_test.leaderboard_total_score() == 0, "Save v4 backward compatibility preserved")

	# --- Test Permanent Save v5 & Auto-Load across fresh scene restart ---
	var expected_balance: int = p.balance
	var expected_xp: int = p.xp
	var expected_rep: int = p.reputation
	var expected_ws: int = p.workshop_level
	var expected_owned_count: int = p.owned.size()
	var expected_skills_count: int = p.skills.size()
	var expected_side_stars: int = p.side_stars_total()
	var expected_rare_count: int = p.rare_found.size()
	var expected_stars_total: int = p.total_stars()
	var expected_item: int = p.current_item
	var expected_lb_total: int = p.leaderboard_total_score()
	var expected_final_score: int = p.final_best_score
	check(FileAccess.file_exists("user://smoke-workshop.json"), "Save file exists in user://smoke-workshop.json")
	game.get_node("Sound/Kipas").stop()
	root.remove_child(game)
	game.queue_free()
	await process_frame
	await process_frame
	game = load("res://game/bengkel.tscn").instantiate()
	game.progress.save_path = "user://smoke-workshop.json"
	root.add_child(game)
	await process_frame
	var p2 = game.progress
	var ws2 = game.get_node("Workshop")
	check(p2.balance == expected_balance and p2.xp == expected_xp and p2.reputation == expected_rep, "Auto-loaded Sekrup, XP and reputation")
	check(p2.workshop_level == expected_ws and ws2.lv5_group.visible and not ws2.lv4_plaque_group.visible and not ws2.wood_top.visible, "Auto-loaded Workshop Lv. 5 (Markas Breakdown) and restored 3D visuals")
	check(p2.owned.size() == expected_owned_count and ws2.task.light_energy == 9 and p2.price() == 4, "Auto-loaded upgrades & Lv. 5 cumulative discount (4 Sekrup)")
	check(p2.skills.size() == expected_skills_count and p2.has_skill("master_appraiser"), "Auto-loaded all 8 mechanic skills")
	check(p2.side_stars_total() == expected_side_stars and p2.side_stars_total() == 150, "Auto-loaded all 150 side-quest bonus stars")
	check(p2.rare_found.size() == expected_rare_count and ws2.visible_rare_count() == 20 and ws2.visible_rare_count_t34() == 15 and ws2.visible_rare_count_t45() == 15 and p2.total_stars() == expected_stars_total, "Auto-loaded 50 items, 300 total stars and 20+15+15 rare trophies")
	check(p2.final_completed and p2.final_best_score == expected_final_score, "Auto-loaded Final Challenge completion & score")
	check(p2.leaderboard_total_score() == expected_lb_total and p2.item_best_scores.size() == 50, "Auto-loaded permanent Local Leaderboard (50 item scores + total)")
	check(game.current_item_index == expected_item and p2.is_item_unlocked(49) and p2.customer_slots.size() == 3, "Auto-loaded item 50 unlock & 3 customer slots")
	check(game.customer.is_active() and game.customer2.is_active() and game.customer3.is_active(), "Auto-loaded all 3 physical 3D customer actors")
	print("Checked permanent user:// Save v5 and automatic reload (50 items, Markas Lv. 5, Final, Leaderboard, 50/50 rare trophies)")

	Engine.time_scale = 1.0
	clear_default_save()
	game.get_node("Sound/Kipas").stop()
	for i in range(60):
		OS.delay_msec(12)
		await process_frame
	print("FAIL" if failed else "PASS: workshop phase 5 final smoke test")
	quit(1 if failed else 0)
