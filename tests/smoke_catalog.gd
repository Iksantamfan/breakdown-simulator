extends SceneTree

const Job = preload("res://game/job.gd")
const Service = preload("res://game/service.gd")
const Progress = preload("res://game/progress.gd")
var ui := preload("res://game/hud.gd").new()
var layouts := 0
var failed := false
var ids := {}
var complaints := {}
var observations := {}

func check(ok: bool, context: String) -> void:
	if not ok:
		failed = true
		push_error(context)

func _initialize() -> void:
	run.call_deferred()

func check_layout(s: Service) -> void:
	ui.refresh_service(s.order, 9999)
	await process_frame
	var context := "%s %s" % [s.order.fault_id, s.phase()]
	var card := Rect2(Vector2.ZERO, ui.service_card.size)
	check(Rect2(0, 0, 1280, 720).encloses(ui.service_card.get_rect()), context + " card")
	var occupied: Array[Rect2] = []
	for node in ui.service_card.get_children():
		if not node.visible or node in [ui.service_buttons, ui.service_patience_fill]:
			continue
		var rect: Rect2 = node.get_rect()
		check(card.encloses(rect), context + " overflow " + str(node.name) + str(rect) + str(node.get("text")))
		for other in occupied:
			check(not other.intersects(rect), context + " overlap " + str(rect) + str(other))
		occupied.append(rect)
	for button in ui.service_buttons.get_children():
		var rect := Rect2(ui.service_buttons.position + button.position, button.size)
		check(card.encloses(rect) and button.size.y >= 52, context + " button " + button.text)
		for other in occupied:
			check(not other.intersects(rect), context + " overlap " + button.text)
		occupied.append(rect)
	layouts += 1

func run() -> void:
	root.add_child(ui)
	ui.setup(Progress.new())
	var s := Service.new()
	for index in range(Progress.PLAYABLE_COUNT):
		var item = Job.ITEM_SCRIPTS[index].new()
		root.add_child(item)
		var spec: Dictionary = item.get_spec()
		check(spec.id == Progress.ITEM_IDS[index], "Roster %d" % index)
		for variant in range(3 if index < 3 else 2):
			for path in ["correct", "corrected", "wrong", "timeout"]:
				var order := s.start(index, variant, spec)
				var id: String = order.fault_id
				var correct: String = order.correct
				var wrong := ""
				for c in order.candidates:
					if c.id != correct:
						wrong = c.id
				if path == "correct":
					check(not ids.has(id) and not complaints.has(order.complaint) and not observations.has(order.test_result), id + " duplicate")
					ids[id] = true
					complaints[order.complaint] = true
					observations[order.test_result] = true
					check(order.candidates.size() == 3 and wrong != "", id + " candidates")
					check(not order.evidence.is_empty() and not order.test_label.is_empty(), id + " test")
					check(order.damage_part == s.candidate(correct).part and order.damage_part in range(item.pieces.size()), id + " part")
					check(order.reveal_step > 0 and order.reveal_step <= spec.order.size() / 2, id + " reveal")
				check(not s.diagnose(correct) and not s.apply_fix(9999).ok and s.settle(true).is_empty(), id + " gate")
				if path == "correct":
					await check_layout(s)
				check(not s.run_test().is_empty() and s.run_test().is_empty(), id + " test once")
				if path == "timeout":
					check(s.tick(order.patience_limit + 1) and s.expire().pay == 0 and s.expire().is_empty(), id + " expiry")
					continue
				if path == "correct":
					await check_layout(s)
				check(s.diagnose(correct if path == "correct" else wrong), id + " diagnosis")
				s.set_phase("perbaiki")
				if path == "corrected":
					check(s.diagnose(correct), id + " correction")
				if path == "correct":
					await check_layout(s)
				check(not s.apply_fix(0).ok and s.phase() == "perbaiki", id + " funds")
				var fix := s.apply_fix(9999)
				check(fix.ok and fix.cost > 0 and not s.apply_fix(9999).ok, id + " one charge")
				check(not s.diagnose(correct) and s.settle(true).is_empty(), id + " locked")
				if path == "correct":
					await check_layout(s)
				s.set_phase("tes_akhir")
				if path == "correct":
					await check_layout(s)
				order.patience_left = order.patience_limit * 0.50
				var result := s.settle(true)
				if path == "correct":
					await check_layout(s)
				if path == "wrong":
					check(not result.success and result.pay == 0 and result.rep < 0, id + " failed")
				else:
					var expected := roundi(order.pay * 0.9) if path == "corrected" else int(order.pay)
					check(result.success and result.pay == expected and result.pay > fix.cost, id + " pay")
					check(result.rep == order.rep - int(path == "corrected"), id + " reputation")
				check(s.settle(true).is_empty(), id + " duplicate settlement")
		item.free()
	check(layouts == 618, "Layout count")
	print("Checked ", layouts, " service layouts")
	check(ids.size() == 103, "Case count")
	print("FAIL" if failed else "PASS: 50 items, 103 faults, 412 paths (correct, corrected, wrong, timeout)")
	quit(1 if failed else 0)
