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
	for i in range(240):
		if game.state == state:
			return
		await process_frame
	check(false,"Timeout waiting for state "+str(state))
	quit(1)

func mouse_action(down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = root.get_visible_rect().size*0.5
	event.pressed = down
	root.push_input(event,true)

func touch(pos: Vector2, down: bool, finger := 0) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = pos
	event.pressed = down
	root.push_input(event,true)

func drag(pos: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.position = pos
	root.push_input(event,true)

func circle(signum: float, count: int) -> void:
	var center: Vector2 = game.camera.unproject_position(game.mounting[game.part].origin)
	for i in range(count+1):
		drag(center + Vector2.RIGHT.rotated(signum*TAU*i/32.0)*128)

func run() -> void:
	game = load("res://game/bengkel.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var ui = game.ui
	var p = game.progress
	ui.board.pressed.emit()
	check(ui.catalog.visible and p.QUESTS.size()==8,"Quest board")
	for entry in ui.entries:
		check(entry.subtitle.position.x+entry.subtitle.size.x <= entry.size.x,"Quest text width")
	ui.close_catalog()
	check(ui.tool_buttons[3].disabled, "Pliers locked before purchase")
	check(ui.component.material.get_shader_parameter("black") and not ui.quest.material.get_shader_parameter("black"),"Glass variants")
	check(game.camera.current and game.clock.pieces.size()==4,"Active camera and clock parts")
	check(AudioServer.get_bus_index("SFX") >= 0,"SFX bus")
	var safe := Rect2(55,19,1165,672)
	ui.fit_safe_area(safe)
	check(safe.encloses(ui.store.get_global_rect()) and safe.encloses(ui.board.get_global_rect()),"Safe margins")
	ui.layout()
	var center := root.get_visible_rect().size*0.5
	touch(center,true)
	drag(center+Vector2(root.get_visible_rect().size.x*0.5,0))
	touch(center,false)
	await create_timer(0.65).timeout
	check(game.camera.position.z < -3 and game.step==0,"Rear orbit")
	game.orbit(Vector2(-root.get_visible_rect().size.x*0.5,0))
	await create_timer(1.4).timeout
	mouse_action(true)
	await until(game.State.HOLD)
	check(game.camera.position.distance_to(game.rest.origin)>0.9,"Camera moved")
	mouse_action(false)
	await until(game.State.READY)
	check(game.step==0 and game.camera.transform.is_equal_approx(game.rest),"Cancellation")
	print("Checked focus, cancellation and return")
	touch(center,true)
	await until(game.State.HOLD)
	await process_frame
	circle(1,12)
	await process_frame
	check(game.manual and game.fraction < 0.05,"Clockwise does not loosen")
	circle(-1,10)
	await process_frame
	check(game.fraction>0.25 and game.fraction<0.5,"Counterclockwise manual turn")
	var piece = game.clock.pieces[0]
	check(game.hand.visible and game.hand.global_position.distance_to(piece.global_position)<0.016,"Bit seated")
	var previous = game.camera.position
	var button_center: Vector2 = ui.mode_button.get_global_rect().get_center()
	touch(button_center,true,1)
	touch(button_center,false,1)
	await process_frame
	check(game.camera.position.distance_to(previous)<0.15,"No cut on mode switch")
	await create_timer(0.75).timeout
	check(game.camera.mode==2 and game.ui.minimal,"Cinematic mode")
	touch(center,false)
	await until(game.State.READY)
	check(piece.global_transform.is_equal_approx(game.mounting[0]),"Cancel restores screw")
	game.next_mode()
	await create_timer(0.75).timeout
	check(game.hand.body.visible,"Third person mechanic")
	game.next_mode()
	await create_timer(0.75).timeout
	check(game.camera.mode==1 and not game.hand.body.visible,"FPP")
	print("Checked safe area, rear orbit, screw contact, manual turn and three camera modes")
	ui.store.pressed.emit()
	for key in ui.rows:
		var card = ui.rows[key].get_parent()
		check(card.icon.texture != null and card.subtitle.size.x <= card.size.x, "Card layout "+key)
	check(ui.previews.size()==10 and ui.previews["ph1"][0].visible, "Equipment previews")
	ui.rows["ph1"].pressed.emit()
	check(not ui.previews["ph1"][0].visible and ui.rows["ph1"].disabled,"Max level view")
	check(p.balance==55 and p.duration(0)<1,"Upgrade PH1")
	check(not p.buy("ph1") and not p.buy("ph0"),"Duplicate and locked purchase")
	ui.close.pressed.emit()
	ui.tool_buttons[2].pressed.emit()
	game.begin()
	await until(game.State.READY)
	game.release()
	check(ui.broken and game.step==0,"Wrong tool")
	ui.open_menu()
	ui.repair_button.pressed.emit()
	check(not ui.broken and p.balance==39,"Replace broken part")
	print("Checked purchase, level gate, damage and replacement")
	for order in range(2):
		for i in range(8):
			ui.tool_buttons[game.REQUIRED[game.part]].pressed.emit()
			game.begin()
			game.begin()
			await until(game.State.HOLD)
			if i == 4 and order == 0:
				game.turn(-0.6)
				check(game.fraction<0.05,"Counterclockwise does not tighten")
				for j in range(16):
					game.turn(0.42)
				check(game.fraction==1,"Clockwise tightens")
			await until(game.State.DONE if i==7 else game.State.READY)
			game.release()
			check(game.step==i+1,"Step "+str(i))
			check(game.camera.transform.is_equal_approx(game.rest),"Return after step "+str(i))
		for i in range(4):
			check(game.clock.pieces[i].global_transform.is_equal_approx(game.mounting[i]),"Restored part")
		if order==0:
			check(p.stars==1 and p.balance==104,"Damaged order reward")
			game.begin()
			game.release()
	check(p.reputation==3 and p.level==3 and p.stars==3 and p.balance==169,"Clean order, XP, stars, payout")
	print("Checked 16 actions, transforms, stars, XP, reputation and rewards")
	p.balance = 1000
	ui.open_menu()
	check(not p.buy("trade"),"Branch requires basic training")
	for key in p.UPGRADES:
		game.buy(key)
	check(p.owned.size()==10 and p.price()==12 and p.duration(1)<0.65,"Upgrade effects")
	check(game.get_node("Workshop").task.light_energy==9 and p.finish(true)==90 and p.xp==320,"Lighting, XP and bonus rewards")
	ui.close_menu()
	check(not ui.tool_buttons[3].disabled and is_equal_approx(p.duration(3),p.duration(2)*0.6),"Rubber jaws")
	game.begin()
	game.release()
	for index in [0,0,3]:
		ui.tool_buttons[index].pressed.emit()
		game.begin()
		await until(game.State.READY)
		game.release()
	check(game.tool == 3 and game.step == 3 and not ui.broken,"Lift clock face with upgraded pliers")
	print("Checked glass, quest bounds, 10 upgrade cards, 10 previews and pliers")
	game.get_node("Sound/Kipas").stop()
	# Fixed FPS advances simulation faster than the audio mixer. Drain voices before shutdown.
	for i in range(100):
		OS.delay_msec(12)
		await process_frame
	print("FAIL" if failed else "PASS: workshop smoke test")
	quit(1 if failed else 0)
