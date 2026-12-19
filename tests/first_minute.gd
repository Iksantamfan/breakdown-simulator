extends SceneTree
# Run with --fixed-fps 60. Only pointer input drives the order.
var game
var start: int
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, context: String) -> void:
	if not ok:
		push_error(context)
		failed = true

func pause_frames(count: int) -> void:
	for i in count:
		await process_frame

func tap(label: String) -> void:
	for b in game.ui.service_buttons.get_children():
		if b.is_visible_in_tree() and label in b.text:
			for down in [true, false]:
				var event := InputEventMouseButton.new()
				event.position = b.get_global_rect().get_center()
				event.button_index = MOUSE_BUTTON_LEFT
				event.pressed = down
				root.push_input(event, true)
				await process_frame
			print("%0.2fs  %s" % [(Engine.get_process_frames() - start) / 60.0, label])
			return
	check(false, "Missing button " + label)

func hold_to(target: String, steps: int) -> void:
	var pos: Vector2 = game.camera.unproject_position(game.mounting[game.part].origin)
	var begin := Engine.get_process_frames()
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = pos
		event.pressed = down
		root.push_input(event, true)
		if down:
			for i in 600:
				await process_frame
				if game.state == game.State.HOLD:
					check(not game.ui.service_card.visible and not game.ui.quest.visible, "HUD during hold")
				if game.service.phase() == target and game.state in [game.State.READY, game.State.DONE]:
					break
	check(game.service.phase() == target and game.step == steps, "Expected %s, got %s step %s" % [target, game.service.phase(), game.step])
	print("Hold to %s  %0.2fs" % [target, (Engine.get_process_frames() - begin) / 60.0])

func run() -> void:
	game = load("res://game/bengkel.tscn").instantiate()
	game.auto_load_save = false
	game.progress.save_path = "user://first-minute.json"
	root.add_child(game)
	await pause_frames(3)
	start = Engine.get_process_frames()
	var ui = game.ui
	check(ui.service_buttons.get_child_count() == 1 and not ui.quest.visible and not ui.component.visible, "Opening focus")
	await pause_frames(90)
	await tap("Tes alarm")
	check(not game.service.tick(999.0), "Intro cannot time out")
	await pause_frames(120)
	await tap("Per pegas putus")
	await pause_frames(48)
	await hold_to("perbaiki", 4)
	await pause_frames(90)
	await tap("Ganti sekarang")
	await pause_frames(48)
	await hold_to("tes_akhir", 8)
	await pause_frames(60)
	await tap("Tes akhir")
	check(game.service.order.get("result", {}).get("pay", 0) == 105, "First payment")
	await pause_frames(120)
	await tap("Order berikutnya")
	await pause_frames(5)
	check(game.current_item_index == 1 and not game.first_clock, "Next order")
	game.get_node("Sound/Kipas").stop()
	for i in 150:
		OS.delay_msec(12)
		await process_frame
	if FileAccess.file_exists(game.progress.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.progress.save_path))
	print(("FAIL" if failed else "PASS") + ": first order pointer test")
	quit(int(failed))
