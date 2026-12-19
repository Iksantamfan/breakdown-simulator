extends RefCounted

# v5 menutup 50 barang, Markas Breakdown Lv. 5, tantangan final & leaderboard lokal. Save v4 dan lebih lama tetap terbaca.
const SAVE_VERSION := 5
const DEFAULT_SAVE_PATH := "user://save.json"

const TOOLS := ["Obeng PH1", "Obeng PH0", "Tangan", "Tang"]
const PLAYABLE_COUNT := 50
const TIER_SIZE := 10
const TIER_NAMES := [
	"Tingkat 1 · Rumah",
	"Tingkat 2 · Elektronik",
	"Tingkat 3 · Kendaraan",
	"Tingkat 4 · Industri",
	"Tingkat 5 · Ekstrem"
]
const TIER_TAB_LABELS := [
	"T1 · 1–10",
	"T2 · 11–20",
	"T3 · 21–30",
	"T4 · 31–40",
	"T5 · 41–50"
]
const FINAL_GAUNTLET := [0, 28, 49] # Jam weker -> Mesin mobil 4 silinder -> Teleskop observatorium

const ITEM_IDS := [
	"clock",
	"lighter",
	"flashlight",
	"radio",
	"fan",
	"iron",
	"blender",
	"rice_cooker",
	"padlock",
	"sewing_machine",
	"bike",
	"guitar",
	"drone",
	"camera",
	"console",
	"laptop",
	"phone",
	"speaker",
	"keyboard",
	"printer3d",
	"carburetor",
	"disc_brake",
	"cvt",
	"engine125",
	"fork",
	"chain_drive",
	"radiator",
	"turbo",
	"engine_car",
	"differential",
	"compressor",
	"genset",
	"water_pump",
	"ac_split",
	"forklift_hyd",
	"sewing_ind",
	"cargo_lift",
	"wind_turbine",
	"robot_arm",
	"ind_washer",
	"piston_aero",
	"mini_jet",
	"rc_heli",
	"satellite",
	"rocket",
	"capsule",
	"humanoid",
	"mini_reactor",
	"ship_engine",
	"telescope"
]
const ITEMS := [
	"Jam weker",
	"Korek gas",
	"Senter",
	"Radio",
	"Kipas angin",
	"Setrika",
	"Blender",
	"Rice cooker",
	"Gembok",
	"Mesin jahit",
	"Sepeda",
	"Gitar listrik",
	"Drone",
	"Kamera",
	"Konsol game",
	"Laptop",
	"HP",
	"Speaker bluetooth",
	"Keyboard mekanik",
	"Printer 3D mini",
	"Karburator",
	"Rem cakram",
	"Transmisi CVT",
	"Mesin motor 125 cc",
	"Suspensi depan motor",
	"Rantai & gir motor",
	"Radiator mobil",
	"Turbo",
	"Mesin mobil 4 silinder",
	"Diferensial",
	"Kompresor udara",
	"Genset",
	"Pompa air industri",
	"AC split",
	"Hidrolik forklift",
	"Mesin jahit industri",
	"Lift barang",
	"Turbin angin kecil",
	"Lengan robot industri",
	"Mesin cuci industri",
	"Mesin pesawat piston",
	"Jet mini",
	"Helikopter RC",
	"Satelit latihan",
	"Roket latihan",
	"Kapsul latihan",
	"Robot humanoid",
	"Reaktor mini fiksi",
	"Mesin kapal",
	"Teleskop observatorium"
]
const QUESTS := [
	"Lepas sekrup depan, muka jam, dan periksa poros pegas.",
	"Kosongkan gas dan kunci pengaman sebelum buka pelindung.",
	"Buka tutup, keluarkan baterai karat, bersihkan kontak.",
	"Foto urutan kabel speaker sebelum melepas konektor.",
	"Buka klip plastik rapuh berurutan, lalu angkat jaring.",
	"Matikan termostat dan tunggu indikator suhu jadi hijau.",
	"Pasang sarung pengaman sebelum mengangkat pisau tajam.",
	"Tandai kabel sensor mirip 1·2·3 sebelum dicabut.",
	"Susun pin dan pegas kecil di nampan bernomor 1–4.",
	"Servis sekoci dan sinkronkan timing jarum saat pasang.",
	"Ukur tegangan rantai dulu sebelum melepas pelindung & gir.",
	"Catat urutan kabel pickup, jaga bodi dari goresan alat.",
	"Tandai baling-baling CW & CCW agar tidak tertukar saat pasang.",
	"Bersihkan debu pakai blower, jangan sentuh permukaan sensor.",
	"Petakan baut beda panjang dan bersihkan pasta termal lama.",
	"Buka pengunci kabel fleksibel rapuh pelan pakai alat plastik.",
	"Ikuti jalur aman baterai kembung, jangan tusuk atau paksa.",
	"Amankan area dari sekrup lepas agar tidak tersedot magnet.",
	"Cabut switch hot-swap dan luruskan pin bengkok perlahan.",
	"Tarik filamen macet saat panas, tunggu dingin sebelum nozzle.",
	"Kuras bensin, lalu masukkan semua jet kecil ke nampan bersekat 1–5.",
	"Gantung kaliper, jaga kampas dari minyak rem, lalu lepas cakram.",
	"Susun roller searah dan jangan tukar ring saat membuka CVT.",
	"Lepas empat baut kopling menyilang, angkat pelat, susun kampas.",
	"Ukur oli 120 ml, tekan pegas dengan alat khusus, lepas batang.",
	"Hitung mata rantai dan ukur kekencangan sebelum melepas gir.",
	"Tunggu mesin dingin dan buang tekanan sebelum buka selang.",
	"Jauhkan alat keras dari bilah kompresor turbo yang rapuh.",
	"Kendurkan baut kepala silinder bertahap, atur celah ring piston.",
	"Ukur shim dan backlash sampai jarum hijau, salah susun berdengung.",
	"Buang seluruh tekanan tangki sebelum fitting dibuka.",
	"Putus bensin, lalu aki negatif, positif, dan busi, area bebas percikan.",
	"Basahi seal mekanis sebelum dipasang, jangan sampai kering atau tergores.",
	"Tampung refrigeran ke tabung dulu, jangan lepas ke udara.",
	"Sangga beban secara mekanis dulu, lepas tekanan sebelum silinder.",
	"Setel timing jarum dan looper presisi hingga sinkron hijau.",
	"Periksa kabel baja dan kunci rem pengaman sebelum buka panel.",
	"Kunci rem rotor, lepas baut hub menyilang, seimbangkan bilah.",
	"Kunci rem sumbu sebelum ganti servo, lalu kalibrasi tiap sumbu.",
	"Pasang dua titik sangga mekanis sebelum mengangkat drum berat.",
	"Putus ground magneto, urut busi silinder 1–4, hitung semua baut.",
	"Inspeksi benda asing (FOD) di intake dulu, jangan ada alat tertinggal.",
	"Putus LiPo, setel rata swashplate dan gyro sebelum motor hidup.",
	"Lipat panel surya berurutan dan jaga kabel harness tidak terjepit.",
	"Verifikasi tangki tanpa bahan bakar, buka pengunci panel & segel.",
	"Samakan tekanan kabin, periksa segel ganda palka & katup berlapis.",
	"Susun servo berurutan dari kaki ke kepala dan kalibrasi berdiri.",
	"Matikan medan fiksi aman, lalu lepas 3 perisai berlapis berurutan.",
	"Angkat poros engkol besar dengan crane dan ukur celah bantalan.",
	"Jangan sentuh cermin utama, bersihkan debu hanya pakai blower."
]
const ITEM_ICONS := [
	"alarm-clock",
	"flame",
	"flashlight",
	"radio",
	"fan",
	"iron",
	"blender",
	"rice-cooker",
	"padlock",
	"sewing-machine",
	"bike",
	"guitar",
	"drone",
	"camera",
	"console",
	"laptop",
	"phone",
	"speaker",
	"keyboard",
	"printer3d",
	"carburetor",
	"disc-brake",
	"cvt",
	"engine",
	"fork",
	"chain",
	"radiator",
	"turbo",
	"car-engine",
	"differential",
	"compressor",
	"genset",
	"pump",
	"ac-split",
	"forklift",
	"sewing-ind",
	"cargo-lift",
	"wind-turbine",
	"robot-arm",
	"ind-washer",
	"piston-aero",
	"mini-jet",
	"rc-heli",
	"satellite",
	"rocket",
	"capsule",
	"humanoid",
	"mini-reactor",
	"ship-engine",
	"telescope"
]
const RARE_PARTS := {
	"clock": ["Roda Rubi Antik", 20],
	"lighter": ["Nozel Kuningan Emas", 25],
	"flashlight": ["LED Emas High-CRI", 30],
	"radio": ["Transistor Germanium", 35],
	"fan": ["Kumparan Tembaga Murni", 40],
	"iron": ["Termostat Bimetal Perak", 45],
	"blender": ["Pisau Titanium 6-Bilah", 50],
	"rice_cooker": ["Sensor Keramik Platinum", 55],
	"padlock": ["Silinder Kuningan Master", 60],
	"sewing_machine": ["Sekoci Baja Presisi", 75],
	"bike": ["Roda Gigi Titanium", 80],
	"guitar": ["Pickup Alnico Vintage", 85],
	"drone": ["ESC Karbon Brushless", 90],
	"camera": ["Lensa Prisma Optik", 95],
	"console": ["Chip GPU Emas", 100],
	"laptop": ["SSD NVMe Pro", 110],
	"phone": ["Modul Kamera Periskop", 120],
	"speaker": ["Driver Neodymium Emas", 130],
	"keyboard": ["Switch Emas Taktil", 140],
	"printer3d": ["Nozzle Ruby Presisi", 160],
	"carburetor": ["Jet Utama Emas Terkalibrasi", 170],
	"disc_brake": ["Kampas Keramik Karbon", 180],
	"cvt": ["Roller Tungsten Seimbang", 190],
	"engine125": ["Kampas Kopling Racing Emas", 200],
	"fork": ["Pegas Progresif Titanium", 210],
	"chain_drive": ["Mata Rantai Emas O-Ring", 220],
	"radiator": ["Sirip Tembaga Murni", 230],
	"turbo": ["Roda Kompresor Billet", 250],
	"engine_car": ["Ring Piston Moly Emas", 270],
	"differential": ["Shim Presisi Safir", 290],
	"compressor": ["Katup Reed Baja Pegas", 320],
	"genset": ["Busi Iridium Emas", 350],
	"water_pump": ["Seal Keramik Silikon Karbida", 380],
	"ac_split": ["Katup Ekspansi Perak", 410],
	"forklift_hyd": ["Piston Krom Keras", 450],
	"sewing_ind": ["Looper Baja Tungsten", 480],
	"cargo_lift": ["Kampas Rem Pengaman Keramik", 520],
	"wind_turbine": ["Bantalan Hub Keramik Hibrida", 560],
	"robot_arm": ["Encoder Optik 24-Bit", 600],
	"ind_washer": ["Bantalan Drum Stainless", 650],
	"piston_aero": ["Magneto Ganda Dirgantara", 700],
	"mini_jet": ["Bilah Turbin Inconel", 760],
	"rc_heli": ["Gyro 6-Sumbu Titanium", 820],
	"satellite": ["Sel Surya Multi-Sambungan", 880],
	"rocket": ["Nozel Komposit Karbon", 950],
	"capsule": ["Katup Tekanan Titanium", 1020],
	"humanoid": ["Aktuator Servo Harmonik Emas", 1100],
	"mini_reactor": ["Kristal Resonansi Fiksi", 1200],
	"ship_engine": ["Bantalan Perunggu Marinir", 1300],
	"telescope": ["Cermin Parabolik Berlapis Emas", 1500]
}
# Base side-quest speedrun target time (seconds) per item index.
const ITEM_TARGET_TIMES := [
	44.0, 44.0, 44.0, 46.0, 46.0,
	48.0, 48.0, 48.0, 48.0, 50.0,
	46.0, 46.0, 48.0, 48.0, 48.0,
	48.0, 48.0, 48.0, 48.0, 54.0,
	66.0, 66.0, 68.0, 76.0, 70.0,
	70.0, 68.0, 66.0, 80.0, 72.0,
	84.0, 86.0, 88.0, 90.0, 92.0,
	92.0, 94.0, 94.0, 96.0, 98.0,
	98.0, 98.0, 98.0, 100.0, 100.0,
	100.0, 102.0, 102.0, 104.0, 105.0
]
# Sequential unlock rule per item index: [prev_item_index, required_prev_stars, required_level, required_workshop_level]
# Elemen ke-4 opsional (0 untuk barang lama): tingkat 3 butuh Bengkel Lv. 3, tingkat 4 butuh Bengkel Lv. 4.
const UNLOCK_RULES := [
	[-1, 0, 1],
	[0, 2, 1],
	[1, 2, 2],
	[2, 2, 3],
	[3, 2, 4],
	[4, 2, 5],
	[5, 2, 6],
	[6, 2, 7],
	[7, 2, 8],
	[8, 2, 9],
	[9, 2, 10],
	[10, 2, 12],
	[11, 2, 14],
	[12, 2, 16],
	[13, 2, 18],
	[14, 2, 20],
	[15, 2, 22],
	[16, 2, 24],
	[17, 2, 26],
	[18, 2, 28],
	[19, 2, 32, 3],
	[20, 2, 33, 3],
	[21, 2, 34, 3],
	[22, 2, 35, 3],
	[23, 2, 36, 3],
	[24, 2, 37, 3],
	[25, 2, 38, 3],
	[26, 2, 39, 3],
	[27, 2, 40, 3],
	[28, 2, 41, 3],
	[29, 2, 42, 4],
	[30, 2, 44, 4],
	[31, 2, 46, 4],
	[32, 2, 48, 4],
	[33, 2, 50, 4],
	[34, 2, 52, 4],
	[35, 2, 54, 4],
	[36, 2, 56, 4],
	[37, 2, 58, 4],
	[38, 2, 60, 4],
	[39, 2, 62, 5],
	[40, 2, 64, 5],
	[41, 2, 66, 5],
	[42, 2, 68, 5],
	[43, 2, 70, 5],
	[44, 2, 72, 5],
	[45, 2, 74, 5],
	[46, 2, 76, 5],
	[47, 2, 78, 5],
	[48, 2, 80, 5]
]

# Nama, harga Sekrup, level, prasyarat, efek
const UPGRADES := {
	"ph1": ["Obeng PH1", 35, 1, "", "Pegangan baru mengurangi waktu putar PH1 sebesar 30%."],
	"ph0": ["Obeng PH0", 45, 2, "", "Mata presisi mengurangi waktu putar PH0 sebesar 35%."],
	"pliers": ["Tang", 40, 1, "", "Rahang karet mengangkat pelat & pelindung 40% lebih cepat."],
	"bench": ["Meja kerja", 55, 1, "", "Penjepit mengurangi waktu semua aksi sebesar 15%."],
	"lamp": ["Lampu kerja", 30, 1, "", "Tambah cahaya di meja dan perbesar penanda komponen."],
	"rack": ["Rak sortir", 50, 2, "", "Nampan kedua memberi bonus 10 Sekrup per pesanan."],
	"shop": ["Toko komponen", 60, 2, "", "Potongan 25% untuk semua suku cadang pengganti."],
	"base": ["Mekanik / Dasar", 40, 1, "", "Tambah 20 XP untuk setiap pesanan selesai."],
	"care": ["Cabang / Presisi", 55, 2, "base", "Cegah satu kerusakan akibat salah alat per pesanan."],
	"trade": ["Cabang / Niaga", 70, 3, "base", "Bonus 15 Sekrup per pesanan pelanggan."]
}

# Mechanic Skill Tree (purchased using Level Points: 1 point earned per level above Lv. 1).
# id: [name, cost_points, prereq_id, branch_label, icon, col, row, desc]
const SKILL_ORDER := [
	"steady_hands", "careful_touch", "sharp_eye",
	"rapid_driver", "fragile_guard", "thrift_buyer",
	"time_master", "master_appraiser"
]
const SKILLS := {
	"steady_hands": ["Tangan Mantap", 1, "", "KECEPATAN · TIER 1", "wrench", 0, 0, "Waktu kerja semua alat turun 12% secara permanen."],
	"careful_touch": ["Sentuhan Halus", 1, "", "PRESISI · TIER 1", "shield-check", 1, 0, "Batas aman alat salah +0,45 dtk sebelum rusak."],
	"sharp_eye": ["Mata Jeli", 1, "", "KOLEKSI · TIER 1", "sparkle", 2, 0, "Bonus komponen langka +35% & XP pesanan +15%."],
	"rapid_driver": ["Putar Kilat", 1, "steady_hands", "KECEPATAN · TIER 2", "bolt", 0, 1, "Putar manual 1,45x & waktu obeng PH1/PH0 -15%."],
	"fragile_guard": ["Pelindung Rapuh", 1, "careful_touch", "PRESISI · TIER 2", "cog", 1, 1, "Cegah 1 kerusakan ekstra pada komponen rapuh."],
	"thrift_buyer": ["Negosiator", 1, "sharp_eye", "KOLEKSI · TIER 2", "coins", 2, 1, "Suku cadang -3 Sekrup & bayaran pesanan +15%."],
	"time_master": ["Ritme Bengkel", 2, "rapid_driver", "MASTER · TIER 3", "calendar", 0, 2, "Target waktu & pelanggan +25%, bonus sampingan +20%."],
	"master_appraiser": ["Kurator Langka", 2, "thrift_buyer", "MASTER · TIER 3", "skill-tree", 2, 2, "+25 Sekrup & +1 Reputasi tiap pesanan bersih."]
}

# Side Quests available on every item order:
# id: [title, short_label, desc, first_sekrup, first_stars, repeat_sekrup]
const SIDE_QUEST_ORDER := ["no_wrong_tool", "under_time", "find_rare"]
const SIDE_QUESTS := {
	"no_wrong_tool": ["Tanpa Salah Alat", "Alat", "Selesaikan pesanan tanpa sekali pun memakai alat salah.", 30, 1, 10],
	"under_time": ["Di Bawah Target Waktu", "Waktu", "Tuntaskan seluruh bongkar-pasang di bawah target waktu.", 35, 1, 10],
	"find_rare": ["Temukan Langka", "Langka", "Temukan komponen langka tersembunyi di dalam barang.", 40, 1, 10]
}

const MAX_WORKSHOP_LEVEL := 5
const WORKSHOP_NAMES := ["", "Garasi Kecil", "Bengkel Rapi", "Bengkel Pro", "Bengkel Besar", "Markas Breakdown"]
const WORKSHOP_LV2_PRICE := 120
const WORKSHOP_LV2_LEVEL := 2
const WORKSHOP_LV2_STARS := 2
const WORKSHOP_LV3_PRICE := 260
const WORKSHOP_LV3_LEVEL := 5
const WORKSHOP_LV3_STARS := 10
const WORKSHOP_LV3_REP := 6
const WORKSHOP_LV4_PRICE := 900
const WORKSHOP_LV4_LEVEL := 38
const WORKSHOP_LV4_STARS := 45
const WORKSHOP_LV4_REP := 36
const WORKSHOP_LV5_PRICE := 3200
const WORKSHOP_LV5_LEVEL := 95
const WORKSHOP_LV5_STARS := 210
const WORKSHOP_LV5_REP := 85

# Daily quest pool: [id, title, desc, target, reward_sekrup, reward_xp, reward_rep]
const DAILY_POOL := [
	["clean_order", "Kerja Presisi", "Selesaikan 1 pesanan tanpa merusak bagian.", 1, 40, 25, 1],
	["steps_8", "Tangan Terampil", "Lepas atau pasang 8 komponen hari ini.", 8, 35, 20, 1],
	["two_orders", "Hari Sibuk", "Selesaikan 2 pesanan barang apa saja.", 2, 55, 35, 1],
	["no_wrong_tool", "Mekanik Rapi", "Selesaikan 1 pesanan tanpa salah alat.", 1, 45, 25, 1],
	["perfect_run", "Standar Bengkel", "Raih 3 bintang pada 1 pesanan hari ini.", 1, 50, 30, 2]
]

# Physical customers visiting the counter once Workshop Level 2+ is unlocked.
const CUSTOMERS := [
	["Pak Budi", "Barang pusaka keluarga, tolong servis tepat waktu.", 110, 3, 120.0],
	["Ibu Sari", "Dipakai tiap malam, butuh cepat tapi rapi.", 125, 3, 115.0],
	["Mas Dito", "Jangan sampai komponen asli rusak ya.", 135, 4, 110.0],
	["Pak Hendra", "Pesanan kilat bengkel, ada bonus reputasi.", 145, 4, 105.0],
	["Mbak Rina", "Tolong cek bagian dalam dan pasang lagi rapi.", 155, 4, 115.0],
	["Pak Arman", "Pesanan prioritas Bengkel Pro, saya tunggu di konter.", 170, 5, 110.0]
]

var save_path := DEFAULT_SAVE_PATH
var balance := 90
var xp := 0
var reputation := 0
var owned := {}
var skills := {}
var item_stars := {}
var item_completed := {}
var side_quests := {}
var rare_found := {}
var workshop_level := 1
var current_item := 0
var customer_completed := 0
var customer_failed := 0
var customer_seq := 0
var active_customer_slot := 0
var customer_slots: Array = []
var customer_order := {}
var daily := {}
var item_best_scores := {}
var best_total_score := 0
var final_completed := false
var final_best_score := 0
var final_best_time := 0.0
var service_completed := 0
var service_failed := 0
var service_seq := 0

var level: int:
	get: return 1 + xp / 100

var stars: int:
	get: return int(item_stars.get("clock", 0))
	set(value): item_stars["clock"] = value

func _init() -> void:
	ensure_daily()

func reset_state() -> void:
	balance = 90
	xp = 0
	reputation = 0
	owned = {}
	skills = {}
	item_stars = {}
	item_completed = {}
	side_quests = {}
	rare_found = {}
	workshop_level = 1
	current_item = 0
	customer_completed = 0
	customer_failed = 0
	customer_seq = 0
	active_customer_slot = 0
	customer_slots = []
	customer_order = {}
	daily = {}
	item_best_scores = {}
	best_total_score = 0
	final_completed = false
	final_best_score = 0
	final_best_time = 0.0
	service_completed = 0
	service_failed = 0
	service_seq = 0
	ensure_daily()

# --- Skill Tree Mechanics (Level Points + Real Gameplay Modifiers) ---

func total_skill_points() -> int:
	return maxi(0, level - 1)

func spent_skill_points() -> int:
	var spent := 0
	for sid in skills:
		if bool(skills[sid]) and SKILLS.has(sid):
			spent += int(SKILLS[sid][1])
	return spent

func available_skill_points() -> int:
	return maxi(0, total_skill_points() - spent_skill_points())

func has_skill(sid: String) -> bool:
	return bool(skills.get(sid, false))

func can_buy_skill(sid: String) -> bool:
	if not SKILLS.has(sid) or has_skill(sid):
		return false
	var data: Array = SKILLS[sid]
	var cost := int(data[1])
	var prereq := str(data[2])
	if prereq != "" and not has_skill(prereq):
		return false
	return available_skill_points() >= cost

func skill_lock_label(sid: String) -> String:
	if not SKILLS.has(sid):
		return "Terkunci"
	if has_skill(sid):
		return "Aktif"
	var data: Array = SKILLS[sid]
	var cost := int(data[1])
	var prereq := str(data[2])
	if prereq != "" and not has_skill(prereq):
		return "Butuh " + str(SKILLS[prereq][0])
	return "%d Poin Lv" % cost

func buy_skill(sid: String) -> bool:
	if not can_buy_skill(sid):
		return false
	skills[sid] = true
	return true

func manual_turn_multiplier() -> float:
	return 1.45 if has_skill("rapid_driver") else 1.0

func wrong_tool_limit(fragile: bool) -> float:
	var base := 0.80 if fragile else 1.25
	if has_skill("careful_touch"):
		base += 0.45
	return base

func target_time_for(item_index: int, spec_time := 0.0) -> float:
	var base := spec_time
	if base <= 0.0:
		if item_index >= 0 and item_index < ITEM_TARGET_TIMES.size():
			base = ITEM_TARGET_TIMES[item_index]
		else:
			base = 46.0
	if has_skill("time_master"):
		base *= 1.25
	return base

# --- Stars & Side Quests ---

func item_stars_total() -> int:
	var total := 0
	for key in item_stars:
		total += int(item_stars[key])
	return total

func side_stars_total() -> int:
	var total := 0
	for item_id in side_quests:
		var entry = side_quests[item_id]
		if entry is Dictionary:
			for sq_id in SIDE_QUEST_ORDER:
				if bool(entry.get(sq_id, false)):
					total += int(SIDE_QUESTS[sq_id][4])
	return total

func item_side_stars(index: int) -> int:
	if index < 0 or index >= ITEM_IDS.size():
		return 0
	var item_id: String = ITEM_IDS[index]
	var entry = side_quests.get(item_id, {})
	if not (entry is Dictionary):
		return 0
	var n := 0
	for sq_id in SIDE_QUEST_ORDER:
		if bool(entry.get(sq_id, false)):
			n += int(SIDE_QUESTS[sq_id][4])
	return n

func is_side_quest_done(index: int, sq_id: String) -> bool:
	if index < 0 or index >= ITEM_IDS.size():
		return false
	var entry = side_quests.get(ITEM_IDS[index], {})
	return entry is Dictionary and bool(entry.get(sq_id, false))

func total_stars() -> int:
	return item_stars_total() + side_stars_total()

func item_best_stars(index: int) -> int:
	if index < 0 or index >= ITEM_IDS.size():
		return 0
	return int(item_stars.get(ITEM_IDS[index], 0))

func item_done_count(index: int) -> int:
	if index < 0 or index >= ITEM_IDS.size():
		return 0
	return int(item_completed.get(ITEM_IDS[index], 0))

func record_side_quests(item_index: int, no_wrong_tool: bool, under_time: bool, found_rare: bool) -> Dictionary:
	if item_index < 0 or item_index >= ITEM_IDS.size():
		return {"newly_completed": [], "repeat_completed": [], "bonus_sekrup": 0, "bonus_stars": 0}
	var item_id: String = ITEM_IDS[item_index]
	if not side_quests.has(item_id) or not (side_quests[item_id] is Dictionary):
		side_quests[item_id] = {}
	var entry: Dictionary = side_quests[item_id]
	var results := {
		"no_wrong_tool": no_wrong_tool,
		"under_time": under_time,
		"find_rare": found_rare
	}
	var newly_completed: Array[String] = []
	var repeat_completed: Array[String] = []
	var bonus_sekrup := 0
	var bonus_stars := 0
	var mult := 1.20 if has_skill("time_master") else 1.0
	for sq_id in SIDE_QUEST_ORDER:
		if not bool(results.get(sq_id, false)):
			continue
		var spec: Array = SIDE_QUESTS[sq_id]
		if not bool(entry.get(sq_id, false)):
			entry[sq_id] = true
			newly_completed.append(sq_id)
			bonus_sekrup += int(round(int(spec[3]) * mult))
			bonus_stars += int(spec[4])
		else:
			repeat_completed.append(sq_id)
			bonus_sekrup += int(round(int(spec[5]) * mult))
	balance += bonus_sekrup
	return {
		"newly_completed": newly_completed,
		"repeat_completed": repeat_completed,
		"bonus_sekrup": bonus_sekrup,
		"bonus_stars": bonus_stars
	}

# --- Sequential Item Unlocking (35 Items, Tier 1 to Tier 4) ---

func is_item_unlocked(index: int) -> bool:
	if index < 0 or index >= PLAYABLE_COUNT:
		return false
	if index == 0:
		return true
	var rule: Array = UNLOCK_RULES[index]
	var prev_idx: int = rule[0]
	var req_stars: int = rule[1]
	var req_level: int = rule[2]
	if level < req_level or workshop_level < required_workshop(index):
		return false
	if prev_idx >= 0 and item_best_stars(prev_idx) < req_stars:
		return false
	return true

func required_workshop(index: int) -> int:
	if index < 0 or index >= UNLOCK_RULES.size():
		return 0
	var rule: Array = UNLOCK_RULES[index]
	return int(rule[3]) if rule.size() > 3 else 0

func lock_label(index: int) -> String:
	if index >= PLAYABLE_COUNT:
		return "Segera"
	if is_item_unlocked(index):
		return "Pilih"
	var rule: Array = UNLOCK_RULES[index]
	var prev_idx: int = rule[0]
	var req_stars: int = rule[1]
	var req_level: int = rule[2]
	var needs_stars := prev_idx >= 0 and item_best_stars(prev_idx) < req_stars
	var needs_level := level < req_level
	if workshop_level < required_workshop(index):
		return "Bengkel Lv. %d" % required_workshop(index)
	if needs_stars and needs_level:
		return "%d★ + Lv.%d" % [req_stars, req_level]
	if needs_stars:
		return "%d bintang" % req_stars
	return "Lv. %d" % req_level

func unlocked_items() -> Array[int]:
	var result: Array[int] = []
	for i in range(PLAYABLE_COUNT):
		if is_item_unlocked(i):
			result.append(i)
	return result

func buy(key: String) -> bool:
	if not UPGRADES.has(key) or owned.has(key):
		return false
	var data: Array = UPGRADES[key]
	if level < data[2] or balance < data[1] or (data[3] != "" and not owned.has(data[3])):
		return false
	balance -= data[1]
	owned[key] = true
	return true

func next_workshop_spec() -> Dictionary:
	if workshop_level == 1:
		return {
			"target": 2,
			"name": "Bengkel Rapi (Lv. 2)",
			"eyebrow": "UPGRADE TEMPAT   ·   SYARAT LV. %d & %d BINTANG" % [WORKSHOP_LV2_LEVEL, WORKSHOP_LV2_STARS],
			"desc": "Meja baja, rak dinding penuh, lantai bersih, nampan magnetik besar, efisiensi +10% & buka pelanggan fisik.",
			"price": WORKSHOP_LV2_PRICE,
			"req_level": WORKSHOP_LV2_LEVEL,
			"req_stars": WORKSHOP_LV2_STARS,
			"req_rep": 0
		}
	if workshop_level == 2:
		return {
			"target": 3,
			"name": "Bengkel Pro (Lv. 3)",
			"eyebrow": "UPGRADE TEMPAT   ·   SYARAT LV. %d, %d★ & REP. %d" % [WORKSHOP_LV3_LEVEL, WORKSHOP_LV3_STARS, WORKSHOP_LV3_REP],
			"desc": "Meja anti-statis ESD, etalase toko (diskon komponen), kompresor, lift motor, efisiensi +18%, 2 slot pelanggan & barang tingkat 3.",
			"price": WORKSHOP_LV3_PRICE,
			"req_level": WORKSHOP_LV3_LEVEL,
			"req_stars": WORKSHOP_LV3_STARS,
			"req_rep": WORKSHOP_LV3_REP
		}
	if workshop_level == 3:
		return {
			"target": 4,
			"name": "Bengkel Besar (Lv. 4)",
			"eyebrow": "UPGRADE TEMPAT   ·   SYARAT LV. %d, %d★ & REP. %d" % [WORKSHOP_LV4_LEVEL, WORKSHOP_LV4_STARS, WORKSHOP_LV4_REP],
			"desc": "Ruang mesin, crane atas (komponen berat 30% cepat), rak langka tingkat 3–4, papan reputasi, pesanan VIP +70, efisiensi +24% & barang tingkat 4.",
			"price": WORKSHOP_LV4_PRICE,
			"req_level": WORKSHOP_LV4_LEVEL,
			"req_stars": WORKSHOP_LV4_STARS,
			"req_rep": WORKSHOP_LV4_REP
		}
	if workshop_level == 4:
		return {
			"target": 5,
			"name": "Markas Breakdown (Lv. 5)",
			"eyebrow": "UPGRADE TEMPAT   ·   SYARAT LV. %d, %d★ & REP. %d" % [WORKSHOP_LV5_LEVEL, WORKSHOP_LV5_STARS, WORKSHOP_LV5_REP],
			"desc": "Dua lantai, galeri pamer koleksi T5, ruang uji kalibrasi, antrean 3 pelanggan VIP, efisiensi +32% & buka tingkat 5 ekstrem!",
			"price": WORKSHOP_LV5_PRICE,
			"req_level": WORKSHOP_LV5_LEVEL,
			"req_stars": WORKSHOP_LV5_STARS,
			"req_rep": WORKSHOP_LV5_REP
		}
	return {
		"target": MAX_WORKSHOP_LEVEL,
		"name": "Markas Breakdown (Lv. 5)",
		"eyebrow": "MARKAS BREAKDOWN LV. 5   ·   MAKSIMAL TERPASANG",
		"desc": "Dua lantai, galeri pamer 50 trofi langka, ruang uji, antrean 3 pelanggan VIP & seluruh 50 barang terbuka.",
		"price": 0,
		"req_level": 0,
		"req_stars": 0,
		"req_rep": 0
	}

func can_upgrade_workshop() -> bool:
	if workshop_level >= MAX_WORKSHOP_LEVEL:
		return false
	var spec := next_workshop_spec()
	return (
		level >= int(spec["req_level"])
		and total_stars() >= int(spec["req_stars"])
		and reputation >= int(spec["req_rep"])
		and balance >= int(spec["price"])
	)

func workshop_lock_reason() -> String:
	if workshop_level >= MAX_WORKSHOP_LEVEL:
		return "Terpasang"
	var spec := next_workshop_spec()
	var missing: Array[String] = []
	if level < int(spec["req_level"]):
		missing.append("Lv.%d" % int(spec["req_level"]))
	if total_stars() < int(spec["req_stars"]):
		missing.append("%d★" % int(spec["req_stars"]))
	if reputation < int(spec["req_rep"]):
		missing.append("Rep.%d" % int(spec["req_rep"]))
	if not missing.is_empty():
		return " + ".join(missing)
	return "%d Sekrup" % int(spec["price"])

func buy_workshop_level() -> bool:
	if not can_upgrade_workshop():
		return false
	var spec := next_workshop_spec()
	balance -= int(spec["price"])
	workshop_level = int(spec["target"])
	ensure_customer_order()
	return true

func duration(tool: int, heavy := false) -> float:
	var seconds := 1.1
	if tool == 3 and owned.has("pliers"):
		seconds *= 0.60
	if tool == 0 and owned.has("ph1"):
		seconds *= 0.70
	if tool == 1 and owned.has("ph0"):
		seconds *= 0.65
	if owned.has("bench"):
		seconds *= 0.85
	if workshop_level >= 5:
		seconds *= 0.68
		if heavy:
			seconds *= 0.65 # crane markas + ruang uji mengangkat komponen ekstrem
	elif workshop_level >= 4:
		seconds *= 0.76
		if heavy:
			seconds *= 0.70 # crane atas mengangkat komponen berat
	elif workshop_level >= 3:
		seconds *= 0.82
	elif workshop_level >= 2:
		seconds *= 0.90
	if has_skill("steady_hands"):
		seconds *= 0.88
	if (tool == 0 or tool == 1) and has_skill("rapid_driver"):
		seconds *= 0.85
	return seconds

func price() -> int:
	var base := 16
	if owned.has("shop"):
		base -= 4
	if workshop_level >= 5:
		base -= 8
	elif workshop_level >= 4:
		base -= 6
	elif workshop_level >= 3:
		base -= 4
	if has_skill("thrift_buyer"):
		base -= 3
	return maxi(4, base)

func discover_rare(item_id: String) -> Dictionary:
	if not RARE_PARTS.has(item_id) or rare_found.has(item_id):
		return {}
	rare_found[item_id] = true
	var info: Array = RARE_PARTS[item_id]
	var bonus: int = int(info[1])
	if has_skill("sharp_eye"):
		bonus = int(round(bonus * 1.35))
	balance += bonus
	return {"name": info[0], "bonus": bonus}

func workshop_pay(base_pay: int) -> int:
	var pay := base_pay
	if owned.has("rack"):
		pay += 10
	if owned.has("trade"):
		pay += 15
	if workshop_level >= 5:
		pay += 110
	elif workshop_level >= 4:
		pay += 60
	elif workshop_level >= 3:
		pay += 30
	elif workshop_level >= 2:
		pay += 15
	if has_skill("thrift_buyer"):
		pay = int(round(pay * 1.15))
	return pay

func workshop_xp(base_xp: int) -> int:
	var gained_xp := base_xp + (20 if owned.has("base") else 0)
	if has_skill("sharp_eye"):
		gained_xp = int(round(gained_xp * 1.15))
	return gained_xp

func finish(clean: bool, item_index := 0, base_pay := 65, base_xp := 100) -> int:
	var pay := workshop_pay(base_pay)
	if clean and has_skill("master_appraiser"):
		pay += 25
	balance += pay
	xp += workshop_xp(base_xp)
	reputation += (2 if clean else 1) + (1 if clean and has_skill("master_appraiser") else 0)
	var earned_stars := 3 if clean else 1
	if item_index >= 0 and item_index < ITEM_IDS.size():
		var item_id: String = ITEM_IDS[item_index]
		item_stars[item_id] = maxi(int(item_stars.get(item_id, 0)), earned_stars)
		item_completed[item_id] = int(item_completed.get(item_id, 0)) + 1
	return pay

# --- Bengkel Servis Pelanggan ---

func settle_service(result: Dictionary, item_index: int, clean: bool) -> Dictionary:
	var pay := int(result.get("pay", 0))
	balance += pay
	xp += int(result.get("xp", 0))
	reputation = maxi(0, reputation + int(result.get("rep", 0)))
	service_seq += 1
	if bool(result.get("success", false)):
		service_completed += 1
		if item_index >= 0 and item_index < ITEM_IDS.size():
			var item_id: String = ITEM_IDS[item_index]
			var earned := 3 if clean else 1
			item_stars[item_id] = maxi(int(item_stars.get(item_id, 0)), earned)
			item_completed[item_id] = int(item_completed.get(item_id, 0)) + 1
	else:
		service_failed += 1
	return result

# --- Customer Order System (1 slot at Lv. 2, 2 slots at Lv. 3) ---

func max_customer_slots() -> int:
	if workshop_level >= 5:
		return 3
	if workshop_level >= 3: # Lv. 3 dan Lv. 4 sama-sama 2 slot
		return 2
	if workshop_level >= 2:
		return 1
	return 0

func _sync_active_customer() -> void:
	if customer_slots.is_empty():
		active_customer_slot = 0
		customer_order = {}
		return
	active_customer_slot = clampi(active_customer_slot, 0, customer_slots.size() - 1)
	customer_order = customer_slots[active_customer_slot]

func _make_customer_order(exclude_item := -1) -> Dictionary:
	var pool_idx := customer_seq % CUSTOMERS.size()
	var c: Array = CUSTOMERS[pool_idx]
	var unlocked := unlocked_items()
	var chosen_item := 0
	if not unlocked.is_empty():
		chosen_item = unlocked[customer_seq % unlocked.size()]
		if chosen_item == exclude_item and unlocked.size() > 1:
			chosen_item = unlocked[(customer_seq + 1) % unlocked.size()]
	var pro_bonus := 120 if workshop_level >= 5 else (70 if workshop_level >= 4 else (25 if workshop_level >= 3 else 0))
	var limit_sec := float(c[4]) * (1.25 if has_skill("time_master") else 1.0)
	var order := {
		"customer_name": c[0],
		"palette_index": pool_idx,
		"note": c[1],
		"item_index": chosen_item,
		"reward_sekrup": int(c[2]) + pro_bonus,
		"on_time_rep": int(c[3]) + (3 if workshop_level >= 5 else (2 if workshop_level >= 4 else (1 if workshop_level >= 3 else 0))),
		"time_limit": limit_sec,
		"time_left": limit_sec,
		"accepted": false
	}
	customer_seq += 1
	return order

func ensure_customer_order() -> void:
	var cap := max_customer_slots()
	if cap <= 0:
		customer_slots.clear()
		customer_order = {}
		active_customer_slot = 0
		return
	while customer_slots.size() < cap:
		var prev_item := int(customer_slots[0].get("item_index", -1)) if not customer_slots.is_empty() else -1
		customer_slots.append(_make_customer_order(prev_item))
	_sync_active_customer()

func spawn_customer_order() -> Dictionary:
	ensure_customer_order()
	return customer_order

func switch_customer_slot() -> bool:
	if customer_slots.size() < 2:
		return false
	if bool(customer_order.get("accepted", false)):
		return false
	active_customer_slot = (active_customer_slot + 1) % customer_slots.size()
	_sync_active_customer()
	return true

func accept_customer() -> bool:
	if workshop_level < 2 or customer_order.is_empty():
		return false
	customer_order["accepted"] = true
	return true

func tick_customer(delta: float) -> void:
	if workshop_level < 2 or customer_order.is_empty():
		return
	if not bool(customer_order.get("accepted", false)):
		return
	var left: float = float(customer_order.get("time_left", 0.0))
	customer_order["time_left"] = maxf(0.0, left - delta)

func is_customer_expired() -> bool:
	if workshop_level < 2 or customer_order.is_empty():
		return false
	return bool(customer_order.get("accepted", false)) and float(customer_order.get("time_left", 1.0)) <= 0.0

func fail_customer() -> Dictionary:
	if workshop_level < 2 or customer_order.is_empty():
		return {}
	var cname: String = str(customer_order.get("customer_name", "Pelanggan"))
	customer_failed += 1
	if active_customer_slot >= 0 and active_customer_slot < customer_slots.size():
		customer_slots.remove_at(active_customer_slot)
	ensure_customer_order()
	return {
		"customer_name": cname,
		"failed": true
	}

func complete_customer(item_index: int) -> Dictionary:
	if workshop_level < 2 or customer_order.is_empty():
		return {}
	if not bool(customer_order.get("accepted", false)):
		return {}
	if int(customer_order.get("item_index", -1)) != item_index:
		return {}
	var on_time: bool = float(customer_order.get("time_left", 0.0)) > 0.0
	var cname: String = str(customer_order.get("customer_name", "Pelanggan"))
	var base_reward: int = int(customer_order.get("reward_sekrup", 100))
	var bonus_pay: int = base_reward if on_time else int(round(base_reward * 0.65))
	var bonus_rep: int = int(customer_order.get("on_time_rep", 3)) if on_time else 0
	balance += bonus_pay
	reputation += bonus_rep
	customer_completed += 1
	if active_customer_slot >= 0 and active_customer_slot < customer_slots.size():
		customer_slots.remove_at(active_customer_slot)
	ensure_customer_order()
	return {
		"customer_name": cname,
		"on_time": on_time,
		"pay": bonus_pay,
		"rep": bonus_rep
	}

# --- Daily Quest System ---

static func _today_string(date_override := "") -> String:
	if not date_override.is_empty():
		return date_override
	return Time.get_date_string_from_system()

static func _day_index(date_str: String) -> int:
	var parts := date_str.split("-")
	if parts.size() == 3:
		var y := int(parts[0])
		var m := int(parts[1])
		var d := int(parts[2])
		return y * 366 + m * 31 + d
	var h := 0
	for i in range(date_str.length()):
		h = h * 31 + date_str.unicode_at(i)
	return absi(h)

func ensure_daily(date_override := "") -> Dictionary:
	var today := _today_string(date_override)
	if daily.get("date", "") == today and DAILY_POOL.size() > 0 and daily.has("id"):
		return daily
	var idx := _day_index(today) % DAILY_POOL.size()
	var q: Array = DAILY_POOL[idx]
	daily = {
		"date": today,
		"id": q[0],
		"title": q[1],
		"desc": q[2],
		"target": int(q[3]),
		"progress": 0,
		"reward_sekrup": int(q[4]),
		"reward_xp": int(q[5]),
		"reward_rep": int(q[6]),
		"claimed": false
	}
	return daily

func record_daily_step(date_override := "") -> void:
	ensure_daily(date_override)
	if bool(daily.get("claimed", false)):
		return
	if str(daily.get("id", "")) == "steps_8":
		daily["progress"] = mini(int(daily.get("progress", 0)) + 1, int(daily.get("target", 8)))

func record_daily_order(clean: bool, no_wrong_tool: bool, date_override := "") -> void:
	ensure_daily(date_override)
	if bool(daily.get("claimed", false)):
		return
	var qid: String = str(daily.get("id", ""))
	var target: int = int(daily.get("target", 1))
	var cur: int = int(daily.get("progress", 0))
	if qid == "clean_order" and clean:
		daily["progress"] = mini(cur + 1, target)
	elif qid == "two_orders":
		daily["progress"] = mini(cur + 1, target)
	elif qid == "no_wrong_tool" and no_wrong_tool:
		daily["progress"] = mini(cur + 1, target)
	elif qid == "perfect_run" and clean:
		daily["progress"] = mini(cur + 1, target)

func is_daily_ready(date_override := "") -> bool:
	if not date_override.is_empty() or daily.is_empty():
		ensure_daily(date_override)
	return not bool(daily.get("claimed", false)) and int(daily.get("progress", 0)) >= int(daily.get("target", 1))

func claim_daily(date_override := "") -> Dictionary:
	if not is_daily_ready(date_override):
		return {}
	daily["claimed"] = true
	var sekrup := int(daily.get("reward_sekrup", 40))
	var bonus_xp := int(daily.get("reward_xp", 20))
	var bonus_rep := int(daily.get("reward_rep", 1))
	balance += sekrup
	xp += bonus_xp
	reputation += bonus_rep
	return {"sekrup": sekrup, "xp": bonus_xp, "rep": bonus_rep, "title": str(daily.get("title", ""))}

# --- Local Leaderboard & Final Challenge (Phase 5) ---

func compute_run_score(item_index: int, clean: bool, no_wrong: bool, elapsed_s: float, target_s: float, found_rare: bool) -> int:
	var base := (item_index + 1) * 40 + (600 if clean else 200)
	var tool_bonus := 250 if no_wrong else 0
	var time_ratio := clampf((target_s - elapsed_s) / maxf(1.0, target_s), 0.0, 1.0)
	var speed_bonus := int(round(time_ratio * 350.0))
	var rare_bonus := 200 if found_rare else 0
	var ws_bonus := workshop_level * 40
	return base + tool_bonus + speed_bonus + rare_bonus + ws_bonus

func record_item_score(item_index: int, clean: bool, no_wrong: bool, elapsed_s: float, target_s: float, found_rare: bool) -> Dictionary:
	if item_index < 0 or item_index >= ITEM_IDS.size():
		return {"score": 0, "is_new_best": false, "total": leaderboard_total_score()}
	var item_id: String = ITEM_IDS[item_index]
	var score := compute_run_score(item_index, clean, no_wrong, elapsed_s, target_s, found_rare)
	var prev: Dictionary = item_best_scores.get(item_id, {})
	var prev_score := int(prev.get("score", 0))
	var prev_time := float(prev.get("time", 99999.0))
	var is_new_best := score > prev_score or (score == prev_score and elapsed_s < prev_time)
	if is_new_best or prev.is_empty():
		item_best_scores[item_id] = {
			"score": maxi(score, prev_score),
			"time": minf(elapsed_s, prev_time) if score == prev_score else elapsed_s,
			"stars": 3 if clean else 1,
			"clean": clean
		}
	var total := leaderboard_total_score()
	if total > best_total_score:
		best_total_score = total
	return {"score": score, "is_new_best": is_new_best, "total": total}

func item_best_score(index: int) -> int:
	if index < 0 or index >= ITEM_IDS.size():
		return 0
	var entry = item_best_scores.get(ITEM_IDS[index], {})
	return int(entry.get("score", 0)) if entry is Dictionary else 0

func item_best_time(index: int) -> float:
	if index < 0 or index >= ITEM_IDS.size():
		return 0.0
	var entry = item_best_scores.get(ITEM_IDS[index], {})
	return float(entry.get("time", 0.0)) if entry is Dictionary else 0.0

func leaderboard_total_score() -> int:
	var sum := final_best_score
	for k in item_best_scores:
		var entry = item_best_scores[k]
		if entry is Dictionary:
			sum += int(entry.get("score", 0))
	return maxi(sum, best_total_score)

func leaderboard_top_items(limit := 10) -> Array:
	var rows: Array = []
	for i in range(ITEM_IDS.size()):
		var iid: String = ITEM_IDS[i]
		var entry = item_best_scores.get(iid, {})
		if entry is Dictionary and int(entry.get("score", 0)) > 0:
			rows.append({
				"index": i,
				"id": iid,
				"name": ITEMS[i],
				"score": int(entry.get("score", 0)),
				"time": float(entry.get("time", 0.0)),
				"stars": int(entry.get("stars", item_best_stars(i))),
				"clean": bool(entry.get("clean", false))
			})
	rows.sort_custom(func(a, b):
		if int(a["score"]) != int(b["score"]):
			return int(a["score"]) > int(b["score"])
		return float(a["time"]) < float(b["time"])
	)
	if limit > 0 and rows.size() > limit:
		rows.resize(limit)
	return rows

func completed_items_count() -> int:
	var n := 0
	for iid in item_completed:
		if int(item_completed[iid]) > 0:
			n += 1
	return n

func is_final_unlocked() -> bool:
	return item_best_stars(PLAYABLE_COUNT - 1) >= 2

func complete_final_challenge(clean_all: bool, elapsed_s: float) -> Dictionary:
	var speed_bonus := int(clampf((320.0 - elapsed_s) / 320.0, 0.0, 1.0) * 1500.0)
	var score := (5000 if clean_all else 2800) + speed_bonus + rare_found.size() * 40 + total_stars() * 10
	var first_clear := not final_completed
	final_completed = true
	if score > final_best_score:
		final_best_score = score
	if final_best_time <= 0.0 or elapsed_s < final_best_time:
		final_best_time = elapsed_s
	var reward_sekrup := 2500 if first_clear else 800
	var reward_xp := 1500 if first_clear else 400
	var reward_rep := 25 if first_clear else 8
	balance += reward_sekrup
	xp += reward_xp
	reputation += reward_rep
	var total := leaderboard_total_score()
	if total > best_total_score:
		best_total_score = total
	return {
		"score": score,
		"first_clear": first_clear,
		"clean": clean_all,
		"time": elapsed_s,
		"sekrup": reward_sekrup,
		"xp": reward_xp,
		"rep": reward_rep,
		"total_score": total
	}

# --- Permanent Save / Load (user://) ---

func to_dict() -> Dictionary:
	var slots_copy: Array = []
	for s in customer_slots:
		if s is Dictionary:
			slots_copy.append(s.duplicate())
	var sq_copy := {}
	for k in side_quests:
		if side_quests[k] is Dictionary:
			sq_copy[k] = side_quests[k].duplicate()
	var scores_copy := {}
	for k in item_best_scores:
		if item_best_scores[k] is Dictionary:
			scores_copy[k] = item_best_scores[k].duplicate()
	return {
		"version": SAVE_VERSION,
		"balance": balance,
		"xp": xp,
		"level": level,
		"reputation": reputation,
		"owned": owned.duplicate(),
		"skills": skills.duplicate(),
		"item_stars": item_stars.duplicate(),
		"item_completed": item_completed.duplicate(),
		"side_quests": sq_copy,
		"rare_found": rare_found.duplicate(),
		"workshop_level": workshop_level,
		"current_item": current_item,
		"customer_completed": customer_completed,
		"customer_failed": customer_failed,
		"customer_seq": customer_seq,
		"active_customer_slot": active_customer_slot,
		"customer_slots": slots_copy,
		"customer_order": customer_order.duplicate(),
		"daily": daily.duplicate(),
		"item_best_scores": scores_copy,
		"best_total_score": leaderboard_total_score(),
		"final_completed": final_completed,
		"final_best_score": final_best_score,
		"final_best_time": final_best_time,
		"service_completed": service_completed,
		"service_failed": service_failed,
		"service_seq": service_seq
	}

func from_dict(data: Dictionary, date_override := "") -> void:
	reset_state()
	balance = maxi(0, int(data.get("balance", 90)))
	xp = maxi(0, int(data.get("xp", 0)))
	reputation = maxi(0, int(data.get("reputation", 0)))
	owned = {}
	if data.get("owned") is Dictionary:
		for k in data["owned"]:
			if UPGRADES.has(str(k)) and bool(data["owned"][k]):
				owned[str(k)] = true
	skills = {}
	if data.get("skills") is Dictionary:
		for k in data["skills"]:
			if SKILLS.has(str(k)) and bool(data["skills"][k]):
				skills[str(k)] = true
	item_stars = {}
	if data.get("item_stars") is Dictionary:
		for k in data["item_stars"]:
			if ITEM_IDS.has(str(k)):
				item_stars[str(k)] = clampi(int(data["item_stars"][k]), 0, 3)
	item_completed = {}
	if data.get("item_completed") is Dictionary:
		for k in data["item_completed"]:
			if ITEM_IDS.has(str(k)):
				item_completed[str(k)] = maxi(0, int(data["item_completed"][k]))
	side_quests = {}
	if data.get("side_quests") is Dictionary:
		for k in data["side_quests"]:
			var item_id := str(k)
			if ITEM_IDS.has(item_id) and data["side_quests"][k] is Dictionary:
				var cleaned := {}
				for sq_id in SIDE_QUEST_ORDER:
					if bool(data["side_quests"][k].get(sq_id, false)):
						cleaned[sq_id] = true
				if not cleaned.is_empty():
					side_quests[item_id] = cleaned
	rare_found = {}
	if data.get("rare_found") is Dictionary:
		for k in data["rare_found"]:
			if RARE_PARTS.has(str(k)) and bool(data["rare_found"][k]):
				rare_found[str(k)] = true
	workshop_level = clampi(int(data.get("workshop_level", 1)), 1, MAX_WORKSHOP_LEVEL)
	current_item = clampi(int(data.get("current_item", 0)), 0, PLAYABLE_COUNT - 1)
	if not is_item_unlocked(current_item):
		current_item = 0
	customer_completed = maxi(0, int(data.get("customer_completed", 0)))
	customer_failed = maxi(0, int(data.get("customer_failed", 0)))
	customer_seq = maxi(customer_completed + customer_failed, int(data.get("customer_seq", customer_completed)))
	active_customer_slot = maxi(0, int(data.get("active_customer_slot", 0)))
	customer_slots = []
	if workshop_level >= 2:
		if data.get("customer_slots") is Array and not data["customer_slots"].is_empty():
			for entry in data["customer_slots"]:
				if entry is Dictionary and not entry.is_empty():
					var dup: Dictionary = entry.duplicate()
					var idx := clampi(int(dup.get("item_index", 0)), 0, PLAYABLE_COUNT - 1)
					if not is_item_unlocked(idx):
						idx = 0
					dup["item_index"] = idx
					customer_slots.append(dup)
		elif data.get("customer_order") is Dictionary and not data["customer_order"].is_empty():
			var dup: Dictionary = data["customer_order"].duplicate()
			var idx := clampi(int(dup.get("item_index", 0)), 0, PLAYABLE_COUNT - 1)
			if not is_item_unlocked(idx):
				idx = 0
			dup["item_index"] = idx
			customer_slots.append(dup)
		ensure_customer_order()
	if data.get("daily") is Dictionary and not data["daily"].is_empty():
		daily = data["daily"].duplicate()
	item_best_scores = {}
	if data.get("item_best_scores") is Dictionary:
		for k in data["item_best_scores"]:
			var iid := str(k)
			var entry = data["item_best_scores"][k]
			if ITEM_IDS.has(iid) and entry is Dictionary:
				item_best_scores[iid] = {
					"score": maxi(0, int(entry.get("score", 0))),
					"time": maxf(0.0, float(entry.get("time", 0.0))),
					"stars": clampi(int(entry.get("stars", 0)), 0, 3),
					"clean": bool(entry.get("clean", false))
				}
	final_completed = bool(data.get("final_completed", false))
	final_best_score = maxi(0, int(data.get("final_best_score", 0)))
	final_best_time = maxf(0.0, float(data.get("final_best_time", 0.0)))
	service_completed = maxi(0, int(data.get("service_completed", 0)))
	service_failed = maxi(0, int(data.get("service_failed", 0)))
	service_seq = maxi(service_completed + service_failed, int(data.get("service_seq", 0)))
	best_total_score = maxi(maxi(0, int(data.get("best_total_score", 0))), leaderboard_total_score())
	ensure_daily(date_override)

func save(path := "") -> bool:
	var target := save_path if path.is_empty() else path
	var file := FileAccess.open(target, FileAccess.WRITE)
	if file == null:
		push_warning("Gagal menyimpan progres ke %s" % target)
		return false
	file.store_string(JSON.stringify(to_dict(), "\t"))
	file.close()
	return true

func load_save(path := "", date_override := "") -> bool:
	var target := save_path if path.is_empty() else path
	if not FileAccess.file_exists(target):
		ensure_daily(date_override)
		return false
	var file := FileAccess.open(target, FileAccess.READ)
	if file == null:
		ensure_daily(date_override)
		return false
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("Berkas simpan rusak, memuat nilai awal.")
		reset_state()
		ensure_daily(date_override)
		return false
	from_dict(parsed, date_override)
	return true

func delete_save(path := "") -> void:
	var target := save_path if path.is_empty() else path
	if FileAccess.file_exists(target):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(target))
