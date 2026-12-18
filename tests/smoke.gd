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
	event.position = game.ui.action.get_global_rect().get_center()
	event.pressed = down
	root.push_input(event,true)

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
	mouse_action(true)
	await until(game.State.HOLD)
	check(game.camera.position.distance_to(game.rest.origin)>2,"Camera moved")
	mouse_action(false)
	await until(game.State.READY)
	check(game.step==0 and game.camera.transform.is_equal_approx(game.rest),"Cancellation")
	print("Checked focus, cancellation and return")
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
	ui.action.button_down.emit()
	await until(game.State.READY)
	ui.action.button_up.emit()
	check(ui.broken and game.step==0,"Wrong tool")
	ui.open_menu()
	ui.repair_button.pressed.emit()
	check(not ui.broken and p.balance==39,"Replace broken part")
	print("Checked purchase, level gate, damage and replacement")
	for order in range(2):
		for i in range(8):
			ui.tool_buttons[game.REQUIRED[game.part]].pressed.emit()
			ui.action.button_down.emit()
			game.begin()
			await until(game.State.HOLD)
			await until(game.State.DONE if i==7 else game.State.READY)
			ui.action.button_up.emit()
			check(game.step==i+1,"Step "+str(i))
			check(game.camera.transform.is_equal_approx(game.rest),"Return after step "+str(i))
		for i in range(4):
			check(game.clock.pieces[i].global_transform.is_equal_approx(game.mounting[i]),"Restored part")
		if order==0:
			check(p.stars==1 and p.balance==104,"Damaged order reward")
			ui.action.button_down.emit()
			ui.action.button_up.emit()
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
	ui.action.button_down.emit()
	ui.action.button_up.emit()
	for index in [0,0,3]:
		ui.tool_buttons[index].pressed.emit()
		ui.action.button_down.emit()
		await until(game.State.READY)
		ui.action.button_up.emit()
	check(game.tool == 3 and game.step == 3 and not ui.broken,"Lift clock face with upgraded pliers")
	print("Checked glass, quest bounds, 10 upgrade cards, 10 previews and pliers")
	game.get_node("Sound/Kipas").stop()
	# Fixed FPS advances simulation faster than the audio mixer. Drain voices before shutdown.
	for i in range(100):
		OS.delay_msec(12)
		await process_frame
	print("FAIL" if failed else "PASS: workshop smoke test")
	quit(1 if failed else 0)
