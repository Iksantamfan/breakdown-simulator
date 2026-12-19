extends Node

# First contact owns the gesture. A drag before dwell orbits, after dwell it turns the screw.
# Two simultaneous contacts pinch-zoom smoothly in any camera mode.
const DWELL := 0.13
var owner_id := -1
var start := Vector2.ZERO
var last := Vector2.ZERO
var age := 0.0
var orbiting := false
var working := false
var touches := {}
var pinching := false
var pinch_span := 0.0
var pinch_cooldown := false
@onready var job = get_parent()

func _input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		var down: bool = event.pressed and not event.canceled
		if down:
			if owner_id >= 0 and event.index != owner_id and job.ui.mode_button.is_visible_in_tree() and job.ui.mode_button.get_global_rect().has_point(event.position):
				job.next_mode()
				get_viewport().set_input_as_handled()
				return
			if job.ui.over_ui(event.position):
				return
			touches[event.index] = event.position
			if touches.size() >= 2 and not working:
				begin_pinch()
				return
			if touches.size() == 1 and not pinching and not pinch_cooldown:
				contact(event.index, event.position, true)
		else:
			touches.erase(event.index)
			if pinching:
				if touches.size() < 2:
					pinching = false
					pinch_span = 0.0
				if touches.is_empty():
					pinch_cooldown = false
				return
			if touches.is_empty():
				pinch_cooldown = false
			contact(event.index, event.position, false)
	elif event is InputEventScreenDrag:
		if touches.has(event.index):
			touches[event.index] = event.position
		if pinching and touches.size() >= 2:
			var span := current_span()
			if pinch_span > 10.0 and span > 10.0:
				var factor := clampf(pinch_span / span, 0.75, 1.35)
				job.pinch_zoom(factor)
			pinch_span = span
			return
		if pinch_cooldown:
			return
		motion(event.index, event.position)
	elif event is InputEventMagnifyGesture:
		if event.factor > 0.0 and job.ui.hud.visible:
			job.pinch_zoom(clampf(1.0 / event.factor, 0.75, 1.35))
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			contact(100, event.position, event.pressed)
		elif event.pressed and job.ui.hud.visible and not job.ui.over_ui(event.position):
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				job.pinch_zoom(0.88)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				job.pinch_zoom(1.136)
	elif event is InputEventMouseMotion:
		motion(100, event.position)

func current_span() -> float:
	var ids := touches.keys()
	if ids.size() < 2:
		return 0.0
	var a: Vector2 = touches[ids[0]]
	var b: Vector2 = touches[ids[1]]
	return a.distance_to(b)

func begin_pinch() -> void:
	pinching = true
	pinch_cooldown = true
	if orbiting:
		job.camera.stop_drag()
	orbiting = false
	owner_id = -1
	age = 0.0
	pinch_span = current_span()

func contact(id: int, pos: Vector2, down: bool) -> void:
	if not down:
		if id == owner_id:
			cancel()
		return
	if owner_id != -1 or job.ui.over_ui(pos) or job.state not in [job.State.READY, job.State.DONE]:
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
	touches.clear()
	pinching = false
	pinch_span = 0.0
	pinch_cooldown = false

func _process(delta: float) -> void:
	if owner_id < 0 or pinching:
		return
	if not job.ui.hud.visible:
		cancel()
		return
	age += delta
	if not orbiting and not working and age >= DWELL:
		working = true
		job.begin()

func motion(id: int, pos: Vector2) -> void:
	if id != owner_id or pinching:
		return
	if not working and pos.distance_to(start) > 12:
		orbiting = true
	if orbiting:
		job.orbit(pos - last)
	elif working and job.state == job.State.HOLD:
		var center: Vector2 = job.camera.unproject_position(job.mounting[job.part].origin)
		var a := last - center
		var b := pos - center
		if minf(a.length(), b.length()) > 24:
			var angle := a.angle_to(b)
			if absf(angle) < 1.3:
				job.turn(angle)
	last = pos
