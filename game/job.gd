extends Node3D

enum State { READY, FOCUS, HOLD, MOVE, RETURN, DONE }
const ORDER := [0,1,2,3,3,2,1,0]
const REQUIRED := [0,0,2,1]
const PARTS := ["Sekrup kiri","Sekrup kanan","Muka jam","Sekrup poros"]
const SLOTS := [Vector3(-2.25,0.11,0.37),Vector3(-1.91,0.11,0.37),Vector3(1.84,0.13,0.58),Vector3(-2.08,0.11,-0.06)]
@onready var clock = $Clock
@onready var camera = $Camera
@onready var ui = $Interface/HUD
@onready var sfx = $Sound
var progress := preload("res://game/progress.gd").new()
var state := State.READY
var hand := preload("res://game/mechanic.gd").new()
var gesture := preload("res://game/gesture.gd").new()
var fraction := 0.0
var angle := 0.0
var manual := false
var last_tick := 0
var original: Transform3D
var rest: Transform3D
var mounting: Array[Transform3D] = []
var step := 0
var tool := 0
var elapsed := 0.0
var held := false
var reduced := false
var clean := true
var protected_once := false
var part: int:
	get: return ORDER[mini(step,ORDER.size()-1)]

func _ready() -> void:
	if OS.get_name() == "Android":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		ui.layout.call_deferred()
	add_child(hand)
	hand.make_body(self)
	camera.update_view(0)
	rest = camera.transform
	for piece in clock.pieces:
		mounting.append(piece.global_transform)
	ui.setup(progress)
	ui.mode_button.pressed.connect(next_mode)
	add_child(gesture)
	ui.tool_chosen.connect(choose)
	ui.purchase.connect(buy)
	ui.repair.connect(repair)
	ui.motion_changed.connect(func(value): reduced = value)
	ui.select(tool)
	update_job()

func update_job() -> void:
	ui.refresh()
	ui.store.disabled = false
	ui.board.disabled = false
	ui.left = part in [0,2,3]
	ui.guide = step < ORDER.size()
	ui.describe(step,PARTS[part],REQUIRED[part])
	point_at_part()
	if step == ORDER.size():
		state = State.DONE
		ui.hint.text = "Tahan untuk pesanan baru"
		show_mode()
		return
	state = State.READY
	ui.hint.text = "Geser untuk orbit  ·  Tahan untuk aksi"
	show_mode()

func choose(index: int) -> void:
	if state != State.READY or ui.overlay.visible or ui.catalog.visible or ui.broken:
		return
	if index == 3 and not progress.owned.has("pliers"):
		return
	tool = index
	ui.select(tool)
	hand.equip(tool,part == 2)
	ui.message("")
	sfx.play("tool")

func buy(key: String) -> void:
	if not ui.overlay.visible or not progress.buy(key):
		return
	if key == "lamp":
		$Workshop.task.light_energy = 9
	if key == "rack":
		var rack = $Workshop.rack
		$Workshop.tray($Workshop.group($Workshop,"RakTambahan",rack.position+Vector3(0,0,-1.28)))
	sfx.play("coin")
	ui.refresh()

func repair() -> void:
	if not ui.overlay.visible or not ui.broken:
		return
	if progress.balance < progress.price():
		progress.balance += 16
	else:
		progress.balance -= progress.price()
		ui.broken = false
		ui.message("Pengganti siap. Pilih "+progress.TOOLS[REQUIRED[part]]+".")
		ui.close_menu()
	ui.refresh()
	sfx.play("coin")

func next_mode() -> void:
	camera.switch((camera.mode+1)%3)
	show_mode()

func show_mode() -> void:
	ui.set_mode(camera.mode,camera.NAMES[camera.mode],state not in [State.READY,State.DONE])
	if state in [State.READY,State.DONE]:
		hand.equip(tool,part == 2)

func orbit(delta: Vector2) -> void:
	if state in [State.READY,State.DONE]:
		camera.drag(delta)

func begin() -> void:
	if ui.overlay.visible or ui.catalog.visible:
		return
	if state == State.DONE:
		step = 0
		clean = true
		protected_once = false
		ui.message("")
		update_job()
		return
	if state != State.READY:
		return
	if ui.broken:
		ui.open_menu()
		return
	held = true
	elapsed = 0
	fraction = 0
	angle = 0
	last_tick = 0
	manual = false
	state = State.FOCUS
	show_mode()
	ui.store.disabled = true
	ui.board.disabled = true
	ui.message("")
	camera.stop_drag()
	camera.focus_point = mounting[part].origin
	camera.large = part == 2
	camera.reduced = reduced
	camera.turn_phase = 0.0
	original = clock.pieces[part].global_transform
	hand.equip(tool,part == 2)
	ui.hint.text = "Tetap tahan" if part == 2 else ("Tahan atau putar ke kiri" if step < 4 else "Tahan atau putar ke kanan")
	var duration := 0.52+0.24*absf(wrapf(camera.yaw,-PI,PI))
	await camera.zoom(1,duration)
	if not held:
		rollback()
		return
	state = State.HOLD
	if not valid_tool():
		sfx.play("slip")
		ui.message("Alat salah. Lepaskan sekarang agar komponen tidak rusak.")
	elif part == 2:
		sfx.play("lift")

func release() -> void:
	held = false
	if state == State.HOLD:
		ui.message("")
		rollback()

func turn(screen_angle: float) -> void:
	if state != State.HOLD or part == 2 or not valid_tool():
		return
	var advance := screen_angle*(-1 if step < 4 else 1)
	if not manual and absf(advance) < 0.012:
		return
	manual = true
	fraction = clampf(fraction+advance/TAU,0.0,1.0)

func raised() -> Transform3D:
	return mounting[part].translated(Vector3(0,0,0.31 if part == 2 else 0.105))

func _process(delta: float) -> void:
	if state == State.HOLD:
		work(delta)
	camera.update_view(delta)
	pose()
	point_at_part()

func pose() -> void:
	var piece: Node3D = clock.pieces[part]
	var outside: bool = camera.blend.x > 0.45 and camera.focus < 0.46
	hand.body.visible = outside
	for glove in [hand.pinch,hand.palm]:
		glove.get_node("Manset/Lengan").visible = not outside
	var parked := Transform3D(Basis(Vector3.UP,-0.41),Vector3(0.6,0.88,1.04))
	if state in [State.READY,State.DONE]:
		hand.visible = outside
		if outside:
			hand.approach = 0
			hand.follow(parked,0)
			hand.connect_arm()
		return
	if state == State.FOCUS:
		if step >= 4 and valid_tool():
			piece.global_transform = transfer(original,raised(),camera.focus)
		hand.approach = (1.0-camera.focus)*0.42
		hand.follow(parked.interpolate_with(piece.global_transform,camera.focus),0)
	elif state == State.RETURN:
		hand.approach = (1.0-camera.focus)*0.49
		hand.follow(parked.interpolate_with(original,camera.focus),0)
	else:
		hand.approach = 0
		hand.follow(piece.global_transform,angle)
	hand.connect_arm()

func work(delta: float) -> void:
	elapsed += delta
	var valid := valid_tool()
	if not manual:
		fraction = minf(elapsed/(progress.duration(tool) if valid else 1.25),1)
	ui.fraction = fraction
	if valid:
		var piece: Node3D = clock.pieces[part]
		var t := fraction if step < 4 else 1-fraction
		piece.global_transform = mounting[part].interpolate_with(raised(),smoothstep(0,1,t) if part == 2 else t)
		if part != 2:
			angle = TAU*fraction*(1 if step < 4 else -1)
			piece.rotate_object_local(Vector3.BACK,angle)
			if int(fraction*5) > last_tick:
				last_tick = int(fraction*5)
				sfx.play("turn")
		camera.turn_phase = fraction
	if fraction < 1:
		return
	if valid:
		move_piece()
		return
	if progress.owned.has("care") and not protected_once:
		protected_once = true
		ui.message("Presisi mencegah kerusakan. Ganti alat.")
	else:
		clean = false
		ui.broken = true
		ui.message("Komponen rusak. Buka toko untuk membeli pengganti.")
	sfx.play("slip")
	rollback()

func transfer(a: Transform3D, b: Transform3D, t: float) -> Transform3D:
	var path := a.interpolate_with(b,t)
	path.origin += Vector3(0,0.25,0.55)*sin(PI*t)
	return path

func move_piece() -> void:
	state = State.MOVE
	ui.guide = false
	var piece: Node3D = clock.pieces[part]
	var remove := step < 4
	if remove:
		var slot := Transform3D(Basis(Vector3.RIGHT,-PI/2),SLOTS[part])
		var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_method(func(t: float):
			piece.global_transform = transfer(raised(),slot,t)
			camera.track_point = piece.global_position
			camera.tracking = t
		,0.0,1.0,0.64)
		await tween.finished
		piece.global_transform = slot
	else:
		piece.global_transform = mounting[part]
	original = piece.global_transform
	sfx.play("tray" if remove and part != 2 else "lock")
	step += 1
	if step == ORDER.size():
		var previous := progress.stars
		var pay := progress.finish(clean)
		var bonus := "Korek api terbuka di katalog" if previous < 2 and progress.stars >= 2 else "Reputasi +%d" % (2 if clean else 1)
		ui.message("Selesai   /   +%d Sekrup   /   %d bintang   /   %s" % [pay,3 if clean else 1,bonus])
		sfx.play("done")
	return_home()

func rollback() -> void:
	state = State.MOVE
	var piece: Node3D = clock.pieces[part]
	var current := piece.global_transform
	var previous := angle
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(func(t: float):
		angle = previous*(1-t)
		piece.global_transform = current.interpolate_with(original,t)
	,0.0,1.0,0.21)
	await tween.finished
	piece.global_transform = original
	return_home()

func return_home() -> void:
	state = State.RETURN
	ui.guide = false
	ui.fraction = 0
	await camera.zoom(0,0.62+0.2*absf(wrapf(camera.yaw,-PI,PI)))
	camera.tracking = 0.0
	camera.update_view(0)
	update_job()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		gesture.cancel()
		release()

func point_at_part() -> void:
	var pos := mounting[part].origin
	var distance: float = camera.global_position.distance_to(pos)
	var scale_factor := clampf(3.3/distance,1.0,2.5)
	ui.front_visible = camera.position.z > pos.z
	ui.point(camera.unproject_position(pos),scale_factor)

func valid_tool() -> bool:
	return tool == REQUIRED[part] or (part == 2 and tool == 3 and progress.owned.has("pliers"))
