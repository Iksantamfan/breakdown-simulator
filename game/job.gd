extends Node3D

enum State { READY, FOCUS, HOLD, MOVE, RETURN, DONE }
const ORDER := [0,1,2,3,3,2,1,0]
const REQUIRED := [0,0,2,1]
const PARTS := ["Sekrup kiri","Sekrup kanan","Muka jam","Sekrup poros"]
const SLOTS := [Vector3(-2.25,0.11,0.37),Vector3(-1.91,0.11,0.37),Vector3(1.84,0.13,0.58),Vector3(-2.08,0.11,-0.06)]
@onready var clock = $Clock
@onready var camera: Camera3D = $Camera
@onready var ui = $Interface/HUD
@onready var sfx = $Sound
var progress := preload("res://game/progress.gd").new()
var state := State.READY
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
	rest = camera.transform
	for piece in clock.pieces:
		mounting.append(piece.global_transform)
	ui.setup(progress)
	ui.action_down.connect(begin)
	ui.action_up.connect(release)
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
	ui.left = part in [0,3]
	ui.guide = step < ORDER.size()
	ui.describe(step,PARTS[part],REQUIRED[part])
	point_at_part()
	if step == ORDER.size():
		state = State.DONE
		ui.action.text = "Pesanan baru"
		return
	state = State.READY
	var verb := "Lepas" if step < 4 else "Pasang"
	ui.action.text = "Tahan "+verb.to_lower()

func choose(index: int) -> void:
	if state != State.READY or ui.overlay.visible or ui.catalog.visible or ui.broken:
		return
	if index == 3 and not progress.owned.has("pliers"):
		return
	tool = index
	ui.select(tool)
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
	state = State.FOCUS
	ui.store.disabled = true
	ui.board.disabled = true
	ui.message("")
	var focus := mounting[part].origin
	var distance := 3.78 if part == 2 else 1.62
	var shot := Transform3D(Basis.IDENTITY,focus+Vector3(0,0,distance))
	if reduced:
		shot = rest.interpolate_with(shot,0.18)
	await travel(shot,0.48)
	if not held:
		return_home()
		return
	state = State.HOLD
	if valid_tool():
		sfx.play("lift" if part == 2 else "turn")
	else:
		sfx.play("slip")
		ui.message("Alat salah. Lepaskan sekarang agar komponen tidak rusak.")

func release() -> void:
	held = false
	if state == State.HOLD:
		ui.message("")
		return_home()

func travel(to: Transform3D, duration: float) -> Signal:
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera,"transform",to,duration)
	return tween.finished

func _process(delta: float) -> void:
	if state in [State.FOCUS,State.RETURN,State.HOLD,State.MOVE]:
		point_at_part()
	if state != State.HOLD:
		return
	elapsed += delta
	var valid: bool = valid_tool()
	var ratio := minf(elapsed/(progress.duration(tool) if valid else 1.25),1)
	ui.meter.size.x = 186*ratio
	if ratio < 1:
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
	return_home()

func move_piece() -> void:
	state = State.MOVE
	ui.guide = false
	var piece: Node3D = clock.pieces[part]
	var remove := step < 4
	var socket := mounting[part]
	var raised := socket.translated(Vector3(0,0,0.32 if part == 2 else 0.13))
	var slot := Transform3D(Basis(Vector3.RIGHT,-PI/2),SLOTS[part])
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not remove:
		tween.tween_property(piece,"global_transform",raised,0.48)
	if part != 2:
		tween.tween_property(piece,"rotation:z",TAU if remove else -TAU,0.32)
		tween.parallel().tween_property(piece,"global_position",raised.origin if remove else socket.origin,0.32)
	else:
		tween.tween_property(piece,"global_transform",raised if remove else socket,0.44)
	if remove:
		tween.tween_property(piece,"global_transform",slot,0.48)
	await tween.finished
	piece.global_transform = slot if remove else socket
	sfx.play("tray" if remove and part != 2 else "lock")
	step += 1
	if step == ORDER.size():
		var previous := progress.stars
		var pay := progress.finish(clean)
		var bonus := "Korek api terbuka di katalog" if previous < 2 and progress.stars >= 2 else "Reputasi +%d" % (2 if clean else 1)
		ui.message("Selesai   /   +%d Sekrup   /   %d bintang   /   %s" % [pay,3 if clean else 1,bonus])
		sfx.play("done")
	return_home()

func return_home() -> void:
	state = State.RETURN
	ui.meter.size.x = 0
	await travel(rest,0.55)
	update_job()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		release()

func point_at_part() -> void:
	var pos := mounting[part].origin
	var scale_factor := clampf(3.3/camera.global_position.distance_to(pos),1.0,2.5)
	ui.point(camera.unproject_position(pos),scale_factor)

func valid_tool() -> bool:
	return tool == REQUIRED[part] or (part == 2 and tool == 3 and progress.owned.has("pliers"))
