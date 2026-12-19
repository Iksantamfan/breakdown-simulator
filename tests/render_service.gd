extends SceneTree

var job

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	run.call_deferred()

func snap(key: String) -> void:
	RenderingServer.render_loop_enabled = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	var err := root.get_texture().get_image().save_png("res://mockup/" + key + ".png")
	print("Render ", key, " err ", err)
	if err != OK:
		quit(1)

func clear_save() -> void:
	if FileAccess.file_exists("user://save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))

func play_step() -> void:
	job.choose(job.REQUIRED[job.part])
	job.begin()
	while job.state != job.State.HOLD:
		await process_frame
	while job.state not in [job.State.READY, job.State.DONE]:
		await process_frame
	job.release()
	await process_frame

func run() -> void:
	clear_save()
	Engine.time_scale = 3.0
	job = load("res://game/bengkel.tscn").instantiate()
	root.add_child(job)
	await process_frame
	await process_frame
	await create_timer(0.8).timeout
	await snap("servis-order")
	job.on_service_action("test", "")
	job.on_service_action("diagnose", str(job.service.order["correct"]))
	await create_timer(0.5).timeout
	await snap("servis-diagnosis")
	for i in range(4):
		await play_step()
	await create_timer(0.6).timeout
	await snap("servis-rusak")
	job.on_service_action("fix", "")
	for i in range(4):
		await play_step()
	await create_timer(0.5).timeout
	await snap("servis-tes-akhir")
	job.on_service_action("final_test", "")
	await create_timer(0.5).timeout
	await snap("servis-dibayar")
	Engine.time_scale = 1.0
	clear_save()
	job.get_node("Sound/Kipas").stop()
	for i in range(20):
		OS.delay_msec(12)
		await process_frame
	quit(0)
