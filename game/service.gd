extends RefCounted

# Loop bengkel servis pelanggan untuk seluruh katalog.
# Alur: keluhan, tes fungsi, diagnosis, bongkar, perbaiki atau ganti,
# pasang lagi, tes akhir, bayaran. Bongkar adalah alat, bukan tujuan.

const Progress = preload("res://game/progress.gd")
const Catalog = preload("res://game/service_catalog.gd")
const CUSTOMER_NAMES := ["Pak Budi", "Ibu Sari", "Mas Dito", "Pak Hendra", "Mbak Rina", "Bu Tini"]

# Kandidat: id, label, aksi, harga Sekrup, indeks komponen yang terkait.
# Aksi "ganti" membeli komponen pengganti, aksi "perbaiki" lebih murah.
const FAULTS := {
	0: [
		{
			"id": "clock_bunyi_mati", "evidence": "Ujung lilitan terlepas dari poros.",
			"complaint": "Jam weker saya bunyinya mati total, padahal jarum masih jalan.",
			"test_label": "Tes bunyi alarm",
			"test_result": "Jarum jalan. Pemutar alarm tak memberi tahanan.",

			"correct": "per_pegas",
			"damage_kind": "putus",
			"damage_part": 3,
			"reveal_step": 3,
			"pay": 95, "xp": 110, "rep": 3, "patience": 210.0,
			"success": "Alarm berdering nyaring lagi. Pelanggan senyum lebar.",
			"fail": "Alarm tetap diam. Pelanggan menggeleng kecewa.",
			"candidates": [
				{"id": "per_pegas", "label": "Per pegas putus", "action": "ganti", "price": 28, "part": 3},
				{"id": "palu_longgar", "label": "Palu lonceng longgar", "action": "perbaiki", "price": 8, "part": 2},
				{"id": "jarum_karat", "label": "Jarum macet karena karat", "action": "perbaiki", "price": 10, "part": 2},
			],
		},
		{
			"id": "clock_jarum_macet", "evidence": "Kerak kemerahan di poros jarum.",
			"complaint": "Jarum jam saya macet di angka tujuh, tidak mau bergerak.",
			"test_label": "Tes gerak jarum",
			"test_result": "Alarm bunyi. Ada kerak di sumbu jarum.",

			"correct": "poros_karat",
			"damage_kind": "karat",
			"damage_part": 3,
			"reveal_step": 3,
			"pay": 90, "xp": 105, "rep": 3, "patience": 210.0,
			"success": "Jarum berputar mulus lagi melewati angka tujuh.",
			"fail": "Jarum tetap tersangkut. Pelanggan kecewa.",
			"candidates": [
				{"id": "per_lemah", "label": "Per pegas lemah", "action": "ganti", "price": 28, "part": 3},
				{"id": "roda_aus", "label": "Roda gigi aus", "action": "ganti", "price": 34, "part": 2},
				{"id": "poros_karat", "label": "Poros jarum berkarat", "action": "perbaiki", "price": 12, "part": 3},
			],
		},
		{
			"id": "clock_bunyi_lemah", "evidence": "Garis belah di kepala pemukul.",
			"complaint": "Bunyi alarm jam saya lemah sekali, hampir tidak terdengar.",
			"test_label": "Tes bunyi alarm",
			"test_result": "Tenaga penuh, ketukan palu terdengar pecah.",

			"correct": "palu_retak",
			"damage_kind": "retak",
			"damage_part": 2,
			"reveal_step": 2,
			"pay": 92, "xp": 108, "rep": 3, "patience": 210.0,
			"success": "Alarm kembali nyaring dan jernih.",
			"fail": "Bunyi alarm tetap lemah. Pelanggan kecewa.",
			"candidates": [
				{"id": "palu_retak", "label": "Palu lonceng retak", "action": "ganti", "price": 22, "part": 2},
				{"id": "per_pegas2", "label": "Per pegas putus", "action": "ganti", "price": 28, "part": 3},
				{"id": "muka_longgar", "label": "Muka jam longgar", "action": "perbaiki", "price": 6, "part": 2},
			],
		},
	],
	1: [
		{
			"id": "lighter_mati", "evidence": "Sisa batu tinggal serpihan hitam.",
			"complaint": "Korek gas saya tidak mau menyala sama sekali.",
			"test_label": "Tes percikan api",
			"test_result": "Gas keluar, roda licin tanpa percikan.",

			"correct": "batu_api",
			"damage_kind": "gosong",
			"damage_part": 3,
			"reveal_step": 3,
			"pay": 88, "xp": 105, "rep": 3, "patience": 200.0,
			"success": "Sekali putar, api menyala stabil.",
			"fail": "Tetap tidak ada api. Pelanggan kecewa.",
			"candidates": [
				{"id": "katup_sumbat", "label": "Katup gas tersumbat", "action": "perbaiki", "price": 10, "part": 0},
				{"id": "batu_api", "label": "Batu api habis", "action": "ganti", "price": 16, "part": 3},
				{"id": "pelindung_penyok", "label": "Pelindung angin penyok", "action": "perbaiki", "price": 8, "part": 2},
			],
		},
		{
			"id": "lighter_api_kecil", "evidence": "Endapan di lubang katup.",
			"complaint": "Api korek saya kecil sekali, cepat mati kena angin.",
			"test_label": "Tes nyala api",
			"test_result": "Percikan kuat, tapi api kecil dan goyang. Aliran gas terasa terhambat.",

			"correct": "katup_kotor",
			"damage_kind": "karat",
			"damage_part": 0,
			"reveal_step": 1,
			"pay": 86, "xp": 102, "rep": 3, "patience": 200.0,
			"success": "Api besar dan stabil, tidak gampang mati.",
			"fail": "Api tetap kecil. Pelanggan kecewa.",
			"candidates": [
				{"id": "batu_api2", "label": "Batu api habis", "action": "ganti", "price": 16, "part": 3},
				{"id": "katup_kotor", "label": "Katup gas kotor", "action": "perbaiki", "price": 10, "part": 0},
				{"id": "pengaman_macat", "label": "Kunci pengaman macet", "action": "perbaiki", "price": 8, "part": 1},
			],
		},
		{
			"id": "lighter_tombol_macet", "evidence": "Lilitan bawah terbelah dua.",
			"complaint": "Tombol korek saya macet, ditekan tidak mau balik.",
			"test_label": "Tes tombol gas",
			"test_result": "Gas dan percikan normal. Tombol tak kembali.",

			"correct": "pegas_patah",
			"damage_kind": "putus",
			"damage_part": 3,
			"reveal_step": 3,
			"pay": 90, "xp": 106, "rep": 3, "patience": 200.0,
			"success": "Tombol memantul balik dan api menyala normal.",
			"fail": "Tombol tetap macet. Pelanggan kecewa.",
			"candidates": [
				{"id": "pegas_patah", "label": "Pegas pemantik patah", "action": "ganti", "price": 20, "part": 3},
				{"id": "katup_kotor2", "label": "Katup gas kotor", "action": "perbaiki", "price": 10, "part": 0},
				{"id": "pelindung_penyok2", "label": "Pelindung angin penyok", "action": "perbaiki", "price": 8, "part": 2},
			],
		},
	],
	2: [
		{
			"id": "senter_mati", "evidence": "Cairan merembes dari sel.",
			"complaint": "Senter saya mati total, padahal kemarin masih menyala.",
			"test_label": "Tes nyala senter",
			"test_result": "Saklar normal. Cairan merembes dari sel baterai.",

			"correct": "baterai_karat",
			"damage_kind": "karat",
			"damage_part": 1,
			"reveal_step": 1,
			"pay": 98, "xp": 115, "rep": 3, "patience": 220.0,
			"success": "Senter menyala terang lagi.",
			"fail": "Senter tetap mati. Pelanggan kecewa.",
			"candidates": [
				{"id": "kontak_kotor", "label": "Kontak baterai kotor", "action": "perbaiki", "price": 8, "part": 2},
				{"id": "baterai_karat", "label": "Baterai berkarat dan bocor", "action": "ganti", "price": 24, "part": 1},
				{"id": "saklar_putus", "label": "Kabel saklar putus", "action": "ganti", "price": 18, "part": 3},
			],
		},
		{
			"id": "senter_redup", "evidence": "Kerak menutup pelat kontak.",
			"complaint": "Cahaya senter saya redup, seperti baterai mau habis terus.",
			"test_label": "Tes terang cahaya",
			"test_result": "Cahaya redup kekuningan. Kalau bodi diketuk, terang sesaat lalu redup lagi.",

			"correct": "kontak_kerak",
			"damage_kind": "karat",
			"damage_part": 2,
			"reveal_step": 2,
			"pay": 92, "xp": 108, "rep": 3, "patience": 220.0,
			"success": "Cahaya kembali terang dan stabil.",
			"fail": "Cahaya tetap redup. Pelanggan kecewa.",
			"candidates": [
				{"id": "baterai_lemah", "label": "Baterai lemah", "action": "ganti", "price": 24, "part": 1},
				{"id": "kontak_kerak", "label": "Kontak berkerak karat", "action": "perbaiki", "price": 8, "part": 2},
				{"id": "reflektor_retak", "label": "Reflektor retak", "action": "ganti", "price": 20, "part": 3},
			],
		},
		{
			"id": "senter_kedip", "evidence": "Serat kabel terurai di saklar.",
			"complaint": "Senter saya kedip kedip sendiri, kadang mati mendadak.",
			"test_label": "Tes nyala senter",
			"test_result": "Sinar putus saat kabel saklar digoyang.",

			"correct": "kabel_putus",
			"damage_kind": "putus",
			"damage_part": 3,
			"reveal_step": 3,
			"pay": 96, "xp": 112, "rep": 3, "patience": 220.0,
			"success": "Cahaya stabil, digoyang pun tidak kedip.",
			"fail": "Senter tetap kedip. Pelanggan kecewa.",
			"candidates": [
				{"id": "kabel_putus", "label": "Kabel saklar hampir putus", "action": "ganti", "price": 18, "part": 3},
				{"id": "baterai_lemah2", "label": "Baterai lemah", "action": "ganti", "price": 24, "part": 1},
				{"id": "kontak_kotor2", "label": "Kontak baterai kotor", "action": "perbaiki", "price": 8, "part": 2},
			],
		},
	],
}

var order: Dictionary = {}

static func is_service_item(item_index: int) -> bool:
	return item_index >= 0 and item_index < Progress.PLAYABLE_COUNT

func _catalog_fault(index: int, seq: int, spec: Dictionary) -> Dictionary:
	var key: String = Progress.ITEM_IDS[index]
	if spec.is_empty():
		var model = load("res://game/item_%s.gd" % key).new()
		spec = model.get_spec()
		model.free()
	var test := Catalog.lookup(key)
	var cases: Array = test.cases
	var chosen := (key.hash() + seq) % cases.size()
	var fault: Dictionary = cases[chosen]
	var pay := int(spec.base_pay)
	var candidates := []
	for i in range(3):
		var option: Dictionary = cases[i] if i < cases.size() else test.alternative
		var rate := 0.24 if option.action == "ganti" else 0.12
		candidates.append({"id": key + str(i), "label": option.label, "action": option.action,
			"price": roundi(pay * rate), "part": option.part})
	var correct: String = candidates[chosen].id
	candidates.shuffle()
	return {"id": correct, "correct": correct, "candidates": candidates,
		"complaint": fault.complaint, "test_label": test.label, "test_result": fault.observation,
		"evidence": fault.evidence, "damage_kind": fault.kind,
		"damage_part": fault.part, "reveal_step": spec.order.find(fault.part) + 1,
		"pay": pay, "xp": spec.base_xp, "rep": 3 + int(index / 20.0),
		"patience": Progress.ITEM_TARGET_TIMES[index] * 2.8,
		"success": test.success, "fail": fault.observation}

func start(item_index: int, seq: int, spec := {}) -> Dictionary:
	order = {}
	if not is_service_item(item_index):
		return order
	var faults: Array = FAULTS.get(item_index, [])
	var fault: Dictionary
	if faults.is_empty():
		fault = _catalog_fault(item_index, seq, spec)
	else:
		fault = faults[seq % faults.size()].duplicate(true)
		fault.candidates.shuffle()
	order = {
		"seq": seq,
		"item_index": item_index,
		"customer_name": CUSTOMER_NAMES[seq % CUSTOMER_NAMES.size()],
		"fault_id": fault["id"],
		"complaint": fault["complaint"],
		"test_label": fault["test_label"],
		"test_result": fault["test_result"],
		"evidence": fault.get("evidence", ""),
		"correct": fault["correct"],
		"candidates": fault["candidates"],
		"damage_kind": fault["damage_kind"],
		"damage_part": int(fault["damage_part"]),
		"reveal_step": int(fault["reveal_step"]),
		"pay": int(fault["pay"]),
		"xp": int(fault["xp"]),
		"rep": int(fault["rep"]),
		"success_text": fault["success"],
		"fail_text": fault["fail"],
		"patience_limit": float(fault["patience"]),
		"patience_left": float(fault["patience"]),
		"phase": "tes",
		"tested": false,
		"comparison_seconds": ceili(float(fault.patience) * 0.25),
		"ruled_out": "",
		"diagnosis": "",
		"first_diagnosis": "",
		"fixed_id": "",
		"fix_cost": 0,
		"fix_correct": false,
		"result": {},
	}
	return order

func active() -> bool:
	return not order.is_empty() and str(order.get("phase", "")) not in ["selesai", "gagal"]

func phase() -> String:
	return str(order.get("phase", ""))

func set_phase(value: String) -> void:
	if not order.is_empty():
		order["phase"] = value

func run_test() -> String:
	if phase() != "tes" or order.tested:
		return ""
	order["tested"] = true
	if phase() == "tes":
		order["phase"] = "bongkar"
	return order.test_result

func candidate(cid: String) -> Dictionary:
	for c in order.get("candidates", []):
		if str(c.get("id", "")) == cid:
			return c
	return {}

func set_deadline(limit: float, remaining: float) -> void:
	order.patience_limit = limit
	order.patience_left = remaining
	order.comparison_seconds = ceili(limit * 0.25)

func compare() -> bool:
	if phase() != "bongkar" or order.diagnosis != "" or order.ruled_out != "":
		return false
	var seconds: int = order.comparison_seconds
	if order.patience_left <= seconds:
		return false
	for option in order.candidates:
		if option.id != order.correct:
			order.ruled_out = option.id
			order.patience_left -= seconds
			return true
	return false

func diagnose(cid: String) -> bool:
	if phase() not in ["bongkar", "perbaiki"] or candidate(cid).is_empty() or cid == order.ruled_out:
		return false
	if phase() == "bongkar" and order.diagnosis != "":
		return false
	if str(order.get("first_diagnosis", "")) == "":
		order["first_diagnosis"] = cid
	order["diagnosis"] = cid
	return true

func diagnosis_label() -> String:
	var c := candidate(str(order.get("diagnosis", "")))
	return str(c.get("label", ""))

func apply_fix(balance: int) -> Dictionary:
	if phase() != "perbaiki":
		return {"ok": false, "reason": "Bongkar dulu sampai komponen terbuka."}
	var c := candidate(str(order.get("diagnosis", "")))
	if c.is_empty():
		return {"ok": false, "reason": "Pilih dugaan penyebab dulu."}
	var price := int(c.get("price", 0))
	if balance < price:
		return {"ok": false, "reason": "Sekrup kurang. Butuh %d Sekrup." % price, "price": price}
	order["fixed_id"] = str(c.get("id", ""))
	order["fix_cost"] = price
	order["fix_correct"] = str(c.get("id", "")) == str(order.get("correct", ""))
	order["phase"] = "pasang"
	return {
		"ok": true,
		"cost": price,
		"correct": bool(order["fix_correct"]),
		"label": str(c.get("label", "")),
		"action": str(c.get("action", "perbaiki")),
	}

func tick(delta: float) -> bool:
	if not active() or order.get("intro", false) or (phase() == "tes" and not order.get("counter", false)):
		return false
	order["patience_left"] = maxf(0.0, float(order.get("patience_left", 0.0)) - delta)
	return float(order["patience_left"]) <= 0.0

func patience_ratio() -> float:
	var limit := maxf(1.0, float(order.get("patience_limit", 1.0)))
	return clampf(float(order.get("patience_left", 0.0)) / limit, 0.0, 1.0)

func settle(clean: bool) -> Dictionary:
	if phase() != "tes_akhir":
		return {}
	var success := bool(order.get("fix_correct", false))
	var pay := 0
	var xp_gain := 10
	var rep_gain := -1
	var notes: Array[String] = []
	if success:
		pay = int(order.get("pay", 0)) + (int(order.get("expert_bonus", 0)) if clean else 0)
		xp_gain = int(order.get("xp", 0))
		rep_gain = int(order.get("rep", 0)) if clean else 1
		if str(order.get("first_diagnosis", "")) != "" and str(order.get("first_diagnosis", "")) != str(order.get("correct", "")):
			rep_gain = maxi(1, rep_gain - 1)
			pay = int(round(pay * 0.90))
			notes.append("Dugaan -10%")
		if not clean:
			pay = int(round(pay * 0.60))
			notes.append("Rusak -40%")
		var ratio := patience_ratio()
		if ratio >= 0.60:
			pay = int(round(pay * 1.10))
			notes.append("Cepat +10%")
		elif ratio < 0.25:
			pay = int(round(pay * 0.85))
			notes.append("Lama -15%")
	else:
		notes.append("Komponen sehat. Biaya hangus.")
	order["phase"] = "selesai" if success else "gagal"
	var result := {
		"success": success,
		"pay": pay,
		"xp": xp_gain,
		"rep": rep_gain,
		"fix_cost": int(order.get("fix_cost", 0)),
		"customer_name": str(order.get("customer_name", "Pelanggan")),
		"text": str(order.get("success_text" if success else "fail_text", "")),
		"notes": notes,
	}
	order["result"] = result
	return result

func expire() -> Dictionary:
	if not active():
		return {}
	order["phase"] = "gagal"
	var result := {
		"success": false,
		"pay": 0,
		"xp": 0,
		"rep": -1,
		"fix_cost": int(order.get("fix_cost", 0)),
		"customer_name": str(order.get("customer_name", "Pelanggan")),
		"text": "Kesabaran habis. Pelanggan pergi membawa barangnya.",
		"notes": ["Order gagal karena terlalu lama."],
	}
	order["result"] = result
	return result

func status_text() -> String:
	match phase():
		"tes":
			return "Tes dulu. Dugaan awal meleset memotong 10% upah."
		"bongkar":
			if str(order.get("diagnosis", "")) == "":
				return "Pilih dugaan. Kalau meleset, upah turun 10%."
			return "Dugaan terkunci sampai inspeksi. Mulai bongkar."
		"perbaiki":
			if str(order.get("diagnosis", "")) == "":
				return "Komponen terbuka. Periksa kerusakan, lalu pilih dugaan."
			var c := candidate(str(order.get("diagnosis", "")))
			return "%s: %s (%d Sekrup)." % [
				"Ganti" if str(c.get("action", "")) == "ganti" else "Perbaiki",
				str(c.get("label", "")), int(c.get("price", 0))]
		"pasang":
			return "Pasang lagi semua komponen, lalu tes akhir."
		"tes_akhir":
			return "Barang terpasang. Jalankan tes akhir di depan pelanggan."
		"selesai":
			return "Order selesai. Pelanggan puas."
		"gagal":
			return "Order gagal. Pelanggan kecewa."
	return ""
