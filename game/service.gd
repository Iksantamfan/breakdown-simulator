extends RefCounted

# Loop bengkel servis pelanggan untuk 3 barang pertama.
# Alur: keluhan, tes fungsi, diagnosis, bongkar, perbaiki atau ganti,
# pasang lagi, tes akhir, bayaran. Bongkar adalah alat, bukan tujuan.

const SERVICE_ITEMS := [0, 1, 2]
const CUSTOMER_NAMES := ["Pak Budi", "Ibu Sari", "Mas Dito", "Mbak Rina", "Pak Hendra", "Bu Tini"]

# Kandidat: id, label, aksi, harga Sekrup, indeks komponen yang terkait.
# Aksi "ganti" membeli komponen pengganti, aksi "perbaiki" lebih murah.
const FAULTS := {
	0: [
		{
			"id": "clock_bunyi_mati",
			"complaint": "Jam weker saya bunyinya mati total, padahal jarum masih jalan.",
			"test_label": "Tes bunyi alarm",
			"test_result": "Jarum berputar normal, tapi alarm diam. Tenaga pegas terasa kosong saat diputar.",
			"clue": "Petunjuk: jarum sehat, tenaga pegas yang hilang.",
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
			"id": "clock_jarum_macet",
			"complaint": "Jarum jam saya macet di angka tujuh, tidak mau bergerak.",
			"test_label": "Tes gerak jarum",
			"test_result": "Jarum tersangkut dan terasa seret. Alarm masih mau bunyi kalau digoyang.",
			"clue": "Petunjuk: gerakan seret, bukan tenaga yang hilang.",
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
			"id": "clock_bunyi_lemah",
			"complaint": "Bunyi alarm jam saya lemah sekali, hampir tidak terdengar.",
			"test_label": "Tes bunyi alarm",
			"test_result": "Alarm bunyi tapi pelan dan sumbang, seperti ada yang retak di loncengnya.",
			"clue": "Petunjuk: bunyi sumbang, masalahnya di pemukul atau lonceng.",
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
			"id": "lighter_mati",
			"complaint": "Korek gas saya tidak mau menyala sama sekali.",
			"test_label": "Tes percikan api",
			"test_result": "Roda pemantik berputar licin, tidak ada percikan sama sekali. Gas masih terasa keluar.",
			"clue": "Petunjuk: gas ada, percikan yang hilang.",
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
			"id": "lighter_api_kecil",
			"complaint": "Api korek saya kecil sekali, cepat mati kena angin.",
			"test_label": "Tes nyala api",
			"test_result": "Percikan kuat, tapi api kecil dan goyang. Aliran gas terasa terhambat.",
			"clue": "Petunjuk: percikan sehat, aliran gas yang lemah.",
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
			"id": "lighter_tombol_macet",
			"complaint": "Tombol korek saya macet, ditekan tidak mau balik.",
			"test_label": "Tes tombol gas",
			"test_result": "Tombol tenggelam dan tidak memantul balik. Percikan dan gas sebenarnya normal.",
			"clue": "Petunjuk: tombol tidak memantul, pegasnya yang bermasalah.",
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
			"id": "senter_mati",
			"complaint": "Senter saya mati total, padahal kemarin masih menyala.",
			"test_label": "Tes nyala senter",
			"test_result": "Saklar terasa normal, tapi tidak ada cahaya sama sekali. Bodi terasa lembap.",
			"clue": "Petunjuk: bodi lembap, curigai sumber daya di dalam.",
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
			"id": "senter_redup",
			"complaint": "Cahaya senter saya redup, seperti baterai mau habis terus.",
			"test_label": "Tes terang cahaya",
			"test_result": "Cahaya redup kekuningan. Kalau bodi diketuk, terang sesaat lalu redup lagi.",
			"clue": "Petunjuk: diketuk terang sesaat, kontaknya yang kotor.",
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
			"id": "senter_kedip",
			"complaint": "Senter saya kedip kedip sendiri, kadang mati mendadak.",
			"test_label": "Tes nyala senter",
			"test_result": "Cahaya terang tapi putus nyambung. Goyangan kecil langsung membuatnya mati.",
			"clue": "Petunjuk: terang tapi putus nyambung, ada kabel yang hampir putus.",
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
	return item_index in SERVICE_ITEMS

func start(item_index: int, seq: int) -> Dictionary:
	var faults: Array = FAULTS.get(item_index, [])
	if faults.is_empty():
		order = {}
		return order
	var fault: Dictionary = faults[seq % faults.size()]
	order = {
		"seq": seq,
		"item_index": item_index,
		"customer_name": CUSTOMER_NAMES[seq % CUSTOMER_NAMES.size()],
		"fault_id": fault["id"],
		"complaint": fault["complaint"],
		"test_label": fault["test_label"],
		"test_result": fault["test_result"],
		"clue": fault["clue"],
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
	if order.is_empty() or bool(order.get("tested", false)):
		return ""
	order["tested"] = true
	if phase() == "tes":
		order["phase"] = "bongkar"
	return str(order.get("test_result", "")) + " " + str(order.get("clue", ""))

func candidate(cid: String) -> Dictionary:
	for c in order.get("candidates", []):
		if str(c.get("id", "")) == cid:
			return c
	return {}

func diagnose(cid: String) -> bool:
	if not active() or candidate(cid).is_empty():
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
	if not active():
		return false
	order["patience_left"] = maxf(0.0, float(order.get("patience_left", 0.0)) - delta)
	return float(order["patience_left"]) <= 0.0

func patience_ratio() -> float:
	var limit := maxf(1.0, float(order.get("patience_limit", 1.0)))
	return clampf(float(order.get("patience_left", 0.0)) / limit, 0.0, 1.0)

func settle(clean: bool) -> Dictionary:
	if order.is_empty():
		return {}
	var success := bool(order.get("fix_correct", false))
	var pay := 0
	var xp_gain := 10
	var rep_gain := -1
	var notes: Array[String] = []
	if success:
		pay = int(order.get("pay", 0))
		xp_gain = int(order.get("xp", 0))
		rep_gain = int(order.get("rep", 0)) if clean else 1
		if str(order.get("first_diagnosis", "")) != "" and str(order.get("first_diagnosis", "")) != str(order.get("correct", "")):
			pay = int(round(pay * 0.90))
			notes.append("Diagnosis awal meleset, bayaran turun 10 persen.")
		if not clean:
			pay = int(round(pay * 0.60))
			notes.append("Ada komponen rusak saat kerja, bayaran turun 40 persen.")
		var ratio := patience_ratio()
		if ratio >= 0.60:
			pay = int(round(pay * 1.10))
			notes.append("Selesai cepat, bonus 10 persen.")
		elif ratio < 0.25:
			pay = int(round(pay * 0.85))
			notes.append("Pelanggan menunggu lama, bayaran turun 15 persen.")
	else:
		notes.append("Komponen yang diganti ternyata sehat. Biaya komponen hangus.")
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
	if order.is_empty():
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
			return "Tes fungsi dulu sebelum bongkar."
		"bongkar":
			if str(order.get("diagnosis", "")) == "":
				return "Pilih dugaan penyebab, lalu bongkar untuk membuktikan."
			return "Dugaan: %s. Bongkar untuk membuktikan." % diagnosis_label()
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
