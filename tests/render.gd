extends SceneTree
func _initialize():
	run.call_deferred()
func snap(key):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://mockup/"+key+".png")
func run():
	var g=load("res://game/bengkel.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await snap("fokus")
	g.ui.open_catalog()
	await snap("papan")
	g.ui.close_catalog()
	g.ui.open_menu()
	await snap("upgrade")
	g.ui.close_menu()
	g.begin()
	while g.state == g.State.FOCUS:
		await process_frame
	await snap("detail")
	g.get_node("Sound/Kipas").stop()
	for i in range(8):
		await process_frame
	quit()
