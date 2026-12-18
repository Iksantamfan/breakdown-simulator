extends RefCounted

const TOOLS := ["Obeng PH1", "Obeng PH0", "Tangan","Tang"]
const ITEMS := ["Jam weker","Korek api","Radio","Kipas angin","Sepeda","Mesin 125 cc","Mesin mobil","Roket"]
const QUESTS := [
	"Lepas dua sekrup depan dan periksa poros.",
	"Angkat pelindung korek latihan kosong.",
	"Geser penutup dan keluarkan dua baterai.",
	"Buka empat klip pelindung depan.",
	"Lepas pengunci cepat roda depan.",
	"Lepas empat baut kopling 10 mm.",
	"Lepas empat konektor koil.",
	"Buka enam pengunci panel inspeksi."
]
# Nama, harga Sekrup, level, prasyarat, efek
const UPGRADES := {
	"ph1": ["Obeng PH1",35,1,"","Pegangan baru mengurangi waktu putar PH1 sebesar 30%."],
	"ph0": ["Obeng PH0",45,2,"","Mata presisi mengurangi waktu putar PH0 sebesar 35%."],
	"pliers": ["Tang",40,1,"","Rahang karet mengangkat muka jam 40% lebih cepat."],
	"bench": ["Meja kerja",55,1,"","Penjepit mengurangi waktu semua aksi sebesar 15%."],
	"lamp": ["Lampu kerja",30,1,"","Tambah cahaya di meja dan perbesar penanda komponen."],
	"rack": ["Rak sortir",50,2,"","Nampan kedua memberi bonus 10 Sekrup per pesanan."],
	"shop": ["Toko komponen",60,2,"","Potongan 25% untuk semua suku cadang pengganti."],
	"base": ["Mekanik / Dasar",40,1,"","Tambah 20 XP untuk setiap pesanan selesai."],
	"care": ["Cabang / Presisi",55,2,"base","Cegah satu kerusakan akibat salah alat per pesanan."],
	"trade": ["Cabang / Niaga",70,3,"base","Bonus 15 Sekrup per pesanan pelanggan."]
}
var balance := 90
var xp := 0
var reputation := 0
var owned := {}
var stars := 0
var level: int:
	get: return 1 + xp / 100

func buy(key: String) -> bool:
	if not UPGRADES.has(key) or owned.has(key):
		return false
	var data: Array = UPGRADES[key]
	if level < data[2] or balance < data[1] or (data[3] != "" and not owned.has(data[3])):
		return false
	balance -= data[1]
	owned[key] = true
	return true

func duration(tool: int) -> float:
	var seconds := 1.1
	if tool == 3 and owned.has("pliers"):
		seconds *= 0.60
	if tool == 0 and owned.has("ph1"):
		seconds *= 0.70
	if tool == 1 and owned.has("ph0"):
		seconds *= 0.65
	return seconds * (0.85 if owned.has("bench") else 1.0)

func price() -> int:
	return 12 if owned.has("shop") else 16

func finish(clean: bool) -> int:
	var pay := 65 + (10 if owned.has("rack") else 0) + (15 if owned.has("trade") else 0)
	balance += pay
	xp += 100 + (20 if owned.has("base") else 0)
	reputation += 2 if clean else 1
	stars = maxi(stars,3 if clean else 1)
	return pay
