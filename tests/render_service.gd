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
	if FileAccess.file_exists("user://render-service.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://render-service.json"))

func play_step() -> void:
	job.choose(job.REQUIRED[job.part])
	job.begin()
	while job.state != job.State.HOLD:
		await process_frame
	if job.current_item_index == 0 and job.step == 0:
		while job.state == job.State.HOLD and job.fraction < 0.3:
			await process_frame
		await snap("servis-obeng")
	if job.current_item_index == 0 and job.step == 3:
		await snap("servis-poros")
	while job.state not in [job.State.READY, job.State.DONE]:
		await process_frame
	job.release()
	await process_frame

func run() -> void:
	clear_save()
	Engine.time_scale = 3.0
	job = load("res://game/bengkel.tscn").instantiate()
	job.auto_load_save = false
	job.progress.save_path = "user://render-service.json"
	root.add_child(job)
	await process_frame
	await process_frame
	await create_timer(0.8).timeout
	await snap("servis-order")
	job.on_service_action("test", "")
	await create_timer(1.1).timeout
	await snap("servis-uji")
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
	await create_timer(0.6).timeout
	await snap("servis-dibayar")
	# Fixture untuk menguji barang lanjut dan antrean tanpa mengubah save pemain.
	var p = job.progress
	p.workshop_level = 5
	p.xp = 11900
	p.reputation = 145
	p.balance = 2400
	for id in p.ITEM_IDS:
		p.item_stars[id] = 3
		p.item_completed[id] = 1
	p.ensure_customer_order()
	job.apply_workshop_visuals()
	job.sync_customer_actor()
	job.load_item(49)
	job.camera.switch(0)
	job.show_mode()
	await create_timer(6.0).timeout
	job.ui.toggle_drawer()
	await snap("servis-konter")
	job.ui.toggle_drawer()
	job.camera.switch(1)
	job.show_mode()
	job.on_service_action("test", "")
	await create_timer(1.5).timeout
	await snap("servis-teleskop")
	job.load_item(3)
	job.on_service_action("test", "")
	job.on_service_action("compare", "")
	await create_timer(1.2).timeout
	await snap("servis-radio")
	var wrong := ""
	for option in job.service.order.candidates:
		if option.id != job.service.order.correct and option.id != job.service.order.ruled_out:
			wrong = option.id
	job.on_service_action("diagnose", wrong)
	for i in range(4):
		await play_step()
	await snap("servis-radio-inspeksi")
	job.on_service_action("fix", "")
	for i in range(4):
		await play_step()
	job.on_service_action("final_test", "")
	await create_timer(1.1).timeout
	await snap("servis-gagal")
	Engine.time_scale = 1.0
	clear_save()
	job.get_node("Sound/Kipas").stop()
	for i in range(20):
		OS.delay_msec(12)
		await process_frame
	quit(0)
