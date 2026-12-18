extends SceneTree

var job

func _initialize():
	RenderingServer.render_loop_enabled = false
	run.call_deferred()

func snap(key):
	RenderingServer.render_loop_enabled = true
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	print("Render ",key)
	var err := root.get_texture().get_image().save_png("res://mockup/"+key+".png")
	if err != OK:
		quit(1)

func settle():
	await create_timer(0.78).timeout

func play_step(tool: int, shot := ""):
	job.choose(tool)
	job.begin()
	while job.state != job.State.HOLD:
		await process_frame
	while job.state == job.State.HOLD and job.fraction < 0.29:
		await process_frame
	if shot:
		await snap(shot)
	while job.state != job.State.READY:
		await process_frame
	job.release()

func run():
	job = load("res://game/bengkel.tscn").instantiate()
	root.add_child(job)
	await process_frame
	await snap("fokus")
	job.ui.open_catalog()
	await snap("papan")
	job.ui.close_catalog()
	job.ui.open_menu()
	await snap("upgrade")
	job.ui.close_menu()
	await play_step(0,"fpp")
	job.next_mode()
	await settle()
	await play_step(0,"cinematic")
	job.next_mode()
	await settle()
	await snap("third-person")
	await play_step(2,"tangan")
	job.next_mode()
	await settle()
	await snap("interior")
	await play_step(1,"detail")
	job.orbit(Vector2(root.get_visible_rect().size.x*0.5,0))
	await settle()
	await snap("belakang")
	job.orbit(Vector2(-root.get_visible_rect().size.x*0.5,0))
	await settle()
	job.ui.open_menu()
	job.buy("pliers")
	job.ui.close_menu()
	await play_step(1)
	await play_step(3,"tang")
	job.get_node("Sound/Kipas").stop()
	for i in range(100):
		OS.delay_msec(12)
		await process_frame
	quit()
