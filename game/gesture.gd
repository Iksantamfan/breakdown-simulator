extends Node

# First contact owns the gesture. A drag before dwell orbits, after dwell it turns the screw.
const DWELL := 0.18
var owner_id := -1
var start := Vector2.ZERO
var last := Vector2.ZERO
var age := 0.0
var orbiting := false
var working := false
@onready var job = get_parent()

func _input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		if owner_id >= 0 and event.index != owner_id and event.pressed and job.ui.mode_button.get_global_rect().has_point(event.position):
			job.next_mode()
			get_viewport().set_input_as_handled()
			return
		contact(event.index,event.position,event.pressed and not event.canceled)
	elif event is InputEventScreenDrag:
		motion(event.index,event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		contact(100,event.position,event.pressed)
	elif event is InputEventMouseMotion:
		motion(100,event.position)

func contact(id: int, pos: Vector2, down: bool) -> void:
	if not down:
		if id == owner_id:
			cancel()
		return
	if owner_id != -1 or job.ui.over_ui(pos) or job.state not in [job.State.READY,job.State.DONE]:
		return
	owner_id = id
	start = pos
	last = pos
	age = 0

func cancel() -> void:
	if working:
		job.release()
	working = false
	orbiting = false
	owner_id = -1

func _process(delta: float) -> void:
	if owner_id < 0:
		return
	if not job.ui.hud.visible:
		cancel()
		return
	age += delta
	if not orbiting and not working and age >= DWELL:
		working = true
		job.begin()

func motion(id: int, pos: Vector2) -> void:
	if id != owner_id:
		return
	if not working and pos.distance_to(start) > 12:
		orbiting = true
	if orbiting:
		job.orbit(pos-last)
	elif working and job.state == job.State.HOLD:
		var center: Vector2 = job.camera.unproject_position(job.mounting[job.part].origin)
		var a := last-center
		var b := pos-center
		if minf(a.length(),b.length()) > 24:
			var angle := a.angle_to(b)
			if absf(angle) < 1.3:
				job.turn(angle)
	last = pos
