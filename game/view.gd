extends Camera3D

enum Mode { THIRD, FIRST, CINEMA }
const NAMES := ["Third person","FPP","Cinematic"]
const CENTER := Vector3(0,1.16,0)
var mode := Mode.FIRST
var yaw := 0.0
var pitch := 0.0
var yaw_goal := 0.0
var pitch_goal := 0.0
var focus := 0.0
var shot_offset := 0.0
var blend := Vector3(0,1,0)
var transition: Tween
var focus_point := CENTER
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
	transition.tween_property(self,"blend",weights,0.62)

func drag(delta: Vector2) -> void:
	yaw_goal -= delta.x*TAU/get_viewport().get_visible_rect().size.x
	pitch_goal = clampf(pitch_goal+delta.y*0.005,-0.13,0.52)

func stop_drag() -> void:
	yaw_goal = yaw
	pitch_goal = pitch

func zoom(value: float, seconds: float) -> Signal:
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self,"focus",value,seconds)
	return tween.finished

func update_view(delta: float) -> void:
	var amount := 1-exp(-14*delta)
	yaw = lerpf(yaw,yaw_goal,amount)
	pitch = lerpf(pitch,pitch_goal,amount)
	# Blend polar coordinates, never interpolate a chord through the clock.
	var home_angle := yaw+blend.dot(Vector3(-0.43,0.035,-0.52))
	var home_pitch := pitch+blend.dot(Vector3(0.32,0.24,0.185))
	var home_range := blend.dot(Vector3(5.9,3.58,4.35))
	var home_fov := blend.dot(Vector3(35,55,43))
	var shot_angle := blend.dot(Vector3(-0.86,-0.49,-1.0+0.31*turn_phase))
	if large:
		shot_angle *= 0.44
	var near_range := (3.65 if large else 2.05)+blend.x*0.35
	var near_fov := 38.0 if large else 37.0
	if reduced:
		near_range = lerpf(home_range,near_range,0.25)
		near_fov = home_fov
	# Keep the same side of the orbit when switching modes mid-zoom.
	if focus == 0:
		shot_offset = roundf((home_angle-shot_angle)/TAU)*TAU
	var angle := lerpf(home_angle,shot_angle+shot_offset,focus)
	var elevation := lerpf(home_pitch,0.24+blend.z*0.105,focus)
	var distance := lerpf(home_range,near_range,focus)
	var center := CENTER.lerp(focus_point,focus)
	center += Vector3.RIGHT*(0.17*blend.x*(1-focus)+0.10*focus)
	center = center.lerp(track_point,tracking*blend.z*focus*0.62)
	fov = lerpf(home_fov,near_fov,focus)
	# Pass over the lamp on the right as the camera orbits.
	elevation = maxf(elevation,0.69*smoothstep(0.72,0.96,cos(angle-1.82)))
	position = center+Vector3(sin(angle)*cos(elevation),sin(elevation),cos(angle)*cos(elevation))*distance
	look_at(center,Vector3.UP)
