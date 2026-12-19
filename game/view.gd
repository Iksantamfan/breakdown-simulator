extends Camera3D

enum Mode { THIRD, FIRST, CINEMA }
const NAMES := ["Third person", "FPP", "Cinematic"]
const CENTER := Vector3(0, 0.125, 0)
const HOME_RANGES := Vector3(2.42, 0.54, 0.68)
const MIN_RANGES := Vector3(0.38, 0.22, 0.24)
const MAX_RANGES := Vector3(3.05, 1.15, 1.55)
const ZOOM_DAMP := 10.0

var mode := Mode.FIRST
var yaw := 0.0
var pitch := 0.0
var yaw_goal := 0.0
var pitch_goal := 0.0
var zoom_scale := 1.0
var zoom_goal := 1.0
var home_zoom := 1.0 # barang besar membuka dengan pandangan lebih jauh
var focus := 0.0
var shot_offset := 0.0
var blend := Vector3(0, 1, 0)
var transition: Tween
var focus_point := CENTER
var center_home := CENTER
var large := false
var reduced := false
var turn_phase := 0.0
var tracking := 0.0
var track_point := CENTER

func switch(value: int) -> void:
	mode = value
	var weights := Vector3.ZERO
	weights[mode] = 1
	if transition:
		transition.kill()
	transition = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	transition.tween_property(self, "blend", weights, 0.62)

func drag(delta: Vector2) -> void:
	yaw_goal -= delta.x * TAU / get_viewport().get_visible_rect().size.x
	pitch_goal = clampf(pitch_goal + delta.y * 0.005, -0.13, 0.52)

func stop_drag() -> void:
	yaw_goal = yaw
	pitch_goal = pitch

func zoom_bounds() -> Vector2:
	var home := maxf(blend.dot(HOME_RANGES), 0.1)
	return Vector2(blend.dot(MIN_RANGES) / home, blend.dot(MAX_RANGES) / home)

func zoom_by(factor: float) -> void:
	if factor <= 0.0:
		return
	var bounds := zoom_bounds()
	zoom_goal = clampf(zoom_goal * factor, bounds.x, bounds.y)

func set_zoom(value: float) -> void:
	var bounds := zoom_bounds()
	zoom_goal = clampf(value, bounds.x, bounds.y)

func reset_zoom() -> void:
	zoom_goal = home_zoom

func zoom(value: float, seconds: float) -> Signal:
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "focus", value, seconds)
	return tween.finished

func update_view(delta: float) -> void:
	# Frame-rate-independent exponential damping for orbit and zoom.
	var orbit_t := 1.0 - exp(-14.0 * delta)
	yaw = lerpf(yaw, yaw_goal, orbit_t)
	pitch = lerpf(pitch, pitch_goal, orbit_t)
	var bounds := zoom_bounds()
	zoom_goal = clampf(zoom_goal, bounds.x, bounds.y)
	var zoom_t := 1.0 - exp(-ZOOM_DAMP * delta)
	zoom_scale = lerpf(zoom_scale, zoom_goal, zoom_t)
	# Blend polar coordinates, never interpolate a chord through the clock.
	var home_angle := yaw + blend.dot(Vector3(-0.68, 0.035, -0.52))
	var home_pitch := pitch + blend.dot(Vector3(0.175, 0.24, 0.19))
	var home_range := blend.dot(HOME_RANGES)
	var min_range := blend.dot(MIN_RANGES)
	var max_range := blend.dot(MAX_RANGES)
	var user_range := clampf(home_range * zoom_scale, min_range, max_range)
	var home_fov := blend.dot(Vector3(46.0, 48.0, 40.0))
	var shot_angle := blend.dot(Vector3(-0.86, -0.49, -1.0 + 0.31 * turn_phase))
	if large:
		shot_angle *= 0.44
	var near_base := (0.45 if large else 0.275) + blend.x * 0.055
	var near_range := near_base * clampf(zoom_scale, 0.72, 1.45)
	var near_fov := 39.0 if large else 37.0
	if reduced:
		near_range = lerpf(user_range, near_range, 0.25)
		near_fov = home_fov
	# Keep the same side of the orbit when switching modes mid-zoom.
	if focus == 0.0:
		shot_offset = roundf((home_angle - shot_angle) / TAU) * TAU
	var angle := lerpf(home_angle, shot_angle + shot_offset, focus)
	var elevation := lerpf(home_pitch, 0.24 + blend.z * 0.105, focus)
	var distance := lerpf(user_range, near_range, focus)
	var wide_mix := clampf((user_range - 0.55) / (HOME_RANGES.x - 0.55), 0.0, 1.0)
	var center := center_home.lerp(focus_point, focus)
	center += Vector3(0.05, -0.10, 0.12) * blend.x * wide_mix * (1.0 - focus)
	center += Vector3.RIGHT * (0.012 * focus)
	center = center.lerp(track_point, tracking * blend.z * focus * 0.62)
	fov = lerpf(home_fov, near_fov, focus)
	# Pass smoothly over the bench lamp on the right during close orbits.
	var lamp_lift := 0.58 * smoothstep(0.76, 0.96, cos(angle - 1.86)) * smoothstep(1.25, 0.45, distance)
	elevation = maxf(elevation, lamp_lift)
	var dir := Vector3(sin(angle) * cos(elevation), sin(elevation), cos(angle) * cos(elevation))
	# Keep camera cleanly inside the workshop shelves, floor, ceiling and clear of the rear cabinet.
	var max_d := distance
	if dir.x > 0.001:
		max_d = minf(max_d, (2.42 - center.x) / dir.x)
	elif dir.x < -0.001:
		max_d = minf(max_d, (-2.42 - center.x) / dir.x)
	if dir.y > 0.001:
		max_d = minf(max_d, (2.05 - center.y) / dir.y)
	elif dir.y < -0.001:
		max_d = minf(max_d, (-0.72 - center.y) / dir.y)
	if dir.z > 0.001:
		max_d = minf(max_d, (2.42 - center.z) / dir.z)
	elif dir.z < -0.001:
		max_d = minf(max_d, (-1.00 - center.z) / dir.z)
	distance = maxf(0.16, max_d)
	var cam_pos := center + dir * distance
	# Keep camera above tabletop when orbiting over the workbench footprint.
	if absf(cam_pos.x) < 0.86 and cam_pos.z > -0.46 and cam_pos.z < 0.38 and cam_pos.y < 0.045:
		cam_pos.y = 0.045
	position = cam_pos
	look_at(center, Vector3.UP)
