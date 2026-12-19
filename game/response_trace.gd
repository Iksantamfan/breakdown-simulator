extends Control

# Skema respons relatif untuk uji bengkel, bukan data sensor fisik.
const Glass = preload("res://game/glass.gd")
var kind := ""
var passed := false
var sweep := 0.0

func show_test(order: Dictionary, reduced: bool) -> void:
	kind = order.damage_kind
	passed = order.phase == "selesai"
	if order.fault_id in ["clock_bunyi_mati", "senter_mati", "lighter_mati"]:
		kind = "diam"
	sweep = 1.0 if reduced else 0.0
	set_process(not reduced)
	queue_redraw()

func _process(delta: float) -> void:
	sweep = minf(1.0, sweep + delta * 1.1)
	queue_redraw()
	if sweep >= 1.0:
		set_process(false)

func _response(t: float) -> float:
	if passed:
		return 1.0
	match kind:
		"diam", "gosong":
			return 0.0
		"putus":
			return 0.95 if sin(t * 23) > 0.35 else 0.0
		"bocor":
			return 1.0 - t
		"retak":
			return 0.8 if fmod(t, 0.33) > 0.1 else 0.12
		"kotor":
			return 0.34 + 0.13 * sin(64 * t)
		"karat":
			return 0.4 if sin(t * 18) > -0.4 else 0.05
	return 0.64 + 0.18 * sin(t * 35)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("091e1e"))
	for x in range(0, int(size.x), 20):
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color(Glass.MINT, 0.10))
	for y in range(0, int(size.y), 16):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(Glass.MINT, 0.10))
	var trace := PackedVector2Array()
	for i in range(int(119 * sweep) + 1):
		var t := i / 119.0
		trace.append(Vector2(3 + t * (size.x - 6), size.y - 10 - _response(t) * (size.y - 26)))
	draw_dashed_line(Vector2(0, 16), Vector2(size.x, 16), Color(Glass.MINT, 0.5), 1.5, 5)
	var ink := Glass.MINT if passed else Glass.BRASS
	if trace.size() > 1:
		draw_polyline(trace, ink, 2.5, true)
	draw_circle(trace[-1], 3.0, ink)
