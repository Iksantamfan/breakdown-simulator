extends SceneTree

var game
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, description: String) -> void:
	if ok:
		print("OK: ", description)
	else:
		failed = true
		push_error("FAIL: " + description)
		print("FAIL: ", description)

func clear_save() -> void:
	if FileAccess.file_exists("user://save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))

func press_service(text_part: String) -> bool:
	await process_frame
	await process_frame
	for child in game.ui.service_buttons.get_children():
		if child is Button and not child.disabled and text_part in child.text:
			child.pressed.emit()
			await process_frame
			await process_frame
			return true
	return false

func play_step() -> void:
	var req: int = game.REQUIRED[game.part]
	game.choose(req)
	game.begin()
	var start := Time.get_ticks_msec()
	while game.state != game.State.HOLD and Time.get_ticks_msec() - start < 8000:
		await process_frame
	start = Time.get_ticks_msec()
	while game.state not in [game.State.READY, game.State.DONE] and Time.get_ticks_msec() - start < 8000:
		await process_frame
	game.release()
	await process_frame

func play_steps(count: int) -> void:
	for i in range(count):
		await play_step()

func correct_label() -> String:
	return str(game.service.candidate(str(game.service.order["correct"]))["label"])

func wrong_label() -> String:
	for c in game.service.order["candidates"]:
		if str(c["id"]) != str(game.service.order["correct"]):
			return str(c["label"])
	return ""

func run() -> void:
	clear_save()
	Engine.time_scale = 4.0
	game = load("res://game/bengkel.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var p = game.progress

	# Order 1: jam weker, diagnosis benar, harus dibayar.
	check(game.current_item_index == 0, "order 1 barang jam weker")
	check(game.service.phase() == "tes", "order 1 mulai dari fase tes")
	check(str(game.service.order["complaint"]) != "", "order 1 ada keluhan spesifik: " + str(game.service.order["complaint"]))
	check(game.ui.service_card.visible, "kartu order servis terlihat")
	game.begin()
	await process_frame
	check(game.step == 0 and game.state == game.State.READY, "bongkar terkunci sebelum tes fungsi")
	check(await press_service("Tes"), "tombol tes fungsi bisa ditekan")
	check(game.service.phase() == "bongkar" and bool(game.service.order["tested"]), "tes memberi petunjuk lalu fase bongkar")
	var label1 := correct_label()
	check(await press_service(label1), "diagnosis benar dipilih: " + label1)
	await play_steps(4)
	check(game.step == 4 and game.service.phase() == "perbaiki", "setelah bongkar masuk fase perbaiki")
	check(game.service_damage != null and game.service_damage.visible, "komponen rusak terlihat beda saat terbuka")
	var balance_before_fix: int = p.balance
	check(await press_service("sekarang"), "tombol perbaiki atau ganti bisa ditekan")
	check(p.balance < balance_before_fix, "biaya komponen terpotong Sekrup: %d ke %d" % [balance_before_fix, p.balance])
	check(game.service.phase() == "pasang", "setelah perbaiki masuk fase pasang")
	await play_steps(4)
	check(game.step == 8 and game.service.phase() == "tes_akhir", "setelah pasang masuk tes akhir, belum dibayar")
	var balance_before_pay: int = p.balance
	var rep_before: int = p.reputation
	check(await press_service("Tes akhir"), "tombol tes akhir bisa ditekan")
	var result1: Dictionary = game.service.order["result"]
	check(bool(result1["success"]) and int(result1["pay"]) > 0, "order 1 sukses dibayar %d Sekrup" % int(result1["pay"]))
	check(p.balance >= balance_before_pay + int(result1["pay"]), "bayaran masuk saldo (plus bonus sampingan)")
	check(p.reputation > rep_before, "reputasi naik setelah sukses")
	check(p.service_completed == 1, "statistik servis sukses tercatat")

	# Order 2: korek gas, diagnosis salah, bayaran nol.
	check(await press_service("Order berikutnya"), "order berikutnya bisa dimulai")
	check(game.current_item_index == 1, "order 2 barang korek gas terbuka setelah jam selesai")
	check(await press_service("Tes"), "order 2 tes fungsi")
	var wrong := wrong_label()
	check(await press_service(wrong), "diagnosis salah dipilih: " + wrong)
	await play_steps(4)
	check(game.service.phase() == "perbaiki", "order 2 fase perbaiki")
	var balance2: int = p.balance
	check(await press_service("sekarang"), "order 2 komponen sehat diganti")
	check(p.balance < balance2, "order 2 biaya komponen sehat hangus")
	await play_steps(4)
	check(game.service.phase() == "tes_akhir", "order 2 tes akhir")
	var balance_before_fail: int = p.balance
	check(await press_service("Tes akhir"), "order 2 tes akhir ditekan")
	var result2: Dictionary = game.service.order["result"]
	check(not bool(result2["success"]) and int(result2["pay"]) == 0, "order 2 salah diagnosis bayaran nol")
	check(p.balance == balance_before_fail, "order 2 tidak ada bayaran masuk")
	check(p.service_failed == 1, "statistik servis gagal tercatat")

	# Order 3: senter, bukti barang ketiga juga bisa dimainkan tuntas.
	p.item_stars["lighter"] = 3
	p.xp = maxi(p.xp, 200)
	game.load_item(2)
	await process_frame
	check(game.current_item_index == 2 and game.service.phase() == "tes", "order 3 barang senter mulai dari keluhan")
	check(await press_service("Tes"), "order 3 tes fungsi")
	var label3 := correct_label()
	check(await press_service(label3), "order 3 diagnosis benar: " + label3)
	await play_steps(4)
	check(game.service_damage != null and game.service_damage.visible, "order 3 kerusakan terlihat")
	check(await press_service("sekarang"), "order 3 perbaiki atau ganti")
	await play_steps(4)
	check(await press_service("Tes akhir"), "order 3 tes akhir")
	var result3: Dictionary = game.service.order["result"]
	check(bool(result3["success"]) and int(result3["pay"]) > 0, "order 3 sukses dibayar %d Sekrup" % int(result3["pay"]))

	Engine.time_scale = 1.0
	clear_save()
	if failed:
		print("FAIL: service smoke test")
		quit(1)
	else:
		print("PASS: service smoke test (3 barang, 2 sukses dibayar, 1 salah diagnosis bayaran nol)")
		quit(0)
