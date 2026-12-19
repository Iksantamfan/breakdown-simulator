extends RefCounted

# Dua gejala berbeda memakai alat uji yang sama. Posisi komponen mengacu
# pada pieces, bukan nomor langkah. Opsi ketiga adalah dugaan pembanding.
static func lookup(item_id: String) -> Dictionary:
	match item_id:
		"radio":
			return _test("Tes sapu FM", "Suara penyiar jernih di semua kanal.", "perbaiki", "Antena bengkok",
				_fault(2, "putus", "perbaiki", "Kabel speaker putus",
					"Radionya bisu sejak jatuh dari rak.", "Meter FM penuh. Speaker bunyi saat kabel digoyang.", "Serabut tembaga terpisah."),
				_fault(3, "karat", "perbaiki", "Terminal berkerak",
					"Kalau udara lembap, siaran kresek terus.", "Sinyal kuat. Tegangan turun di terminal.", "Lapisan hijau di penjepit."))
		"fan":
			return _test("Tes tiga kecepatan", "Anginnya kencang, tak ada bunyi gesek.", "ganti", "Motor lemah",
				_fault(2, "retak", "perbaiki", "Jaring penyok",
					"Tiap diputar ada suara gesekan.", "Bilah menyentuh sisi bawah pelindung.", "Bekas gesek di kawat yang melengkung."),
				_fault(3, "aus", "perbaiki", "Mur baling kendur",
					"Kipas saya goyang di setelan tiga.", "Jaring diam. Pusat baling bergeser maju mundur.", "Ulir mengilap dan ada celah."))
		"iron":
			return _test("Tes siklus panas", "Lampu padam tepat di suhu katun.", "ganti", "Kabel suplai putus",
				_fault(0, "aus", "ganti", "Dial selip",
					"Saya pilih sutra, kok malah panas sekali?", "Kenop berputar bebas tanpa bunyi klik.", "Gigi dalam kenop membulat."),
				_fault(3, "gosong", "ganti", "Elemen terbakar",
					"Seragam anak belum licin, tapaknya dingin.", "Lampu menyala. Arus pemanas tetap nol.", "Noda hitam di kaki pemanas."))
		"blender":
			return _test("Tes putaran rendah", "Es hancur halus, gelas tetap kering.", "ganti", "Tombol aus",
				_fault(2, "bocor", "ganti", "Seal pisau bocor",
					"Jus merembes ke bawah gelas.", "Air menetes di poros walau mesin diam.", "Ada jejak cairan di bibir karet."),
				_fault(3, "aus", "ganti", "Kopling aus",
					"Mesin meraung, buah masih utuh.", "Poros motor berputar, pisau berhenti saat dibebani.", "Gerigi penggerak rata."))
		"rice_cooker":
			return _test("Tes mode masak", "Nasi matang lalu pindah ke mode hangat.", "ganti", "Sakelar patah",
				_fault(2, "putus", "ganti", "Kabel sensor putus",
					"Lampu masak mati kalau pancinya bergeser.", "Pembacaan suhu hilang saat kabel ditekuk.", "Isolasi pecah dekat soket."),
				_fault(3, "gosong", "perbaiki", "Sensor meleset",
					"Baru dua menit sudah pindah ke hangat.", "Panci dingin, indikator sudah membaca 105 °C.", "Ujung sensor menghitam."))
		"padlock":
			return _test("Tes putaran kunci", "Sekali putar, belenggu langsung lepas.", "ganti", "Belenggu bengkok",
				_fault(2, "karat", "perbaiki", "Pin depan berkarat",
					"Kunci seret dari awal masuk.", "Ujung kunci tertahan di dua pin terdepan.", "Kerak cokelat pada pin kedua."),
				_fault(3, "putus", "ganti", "Pegas belakang patah",
					"Harus saya balik dulu baru bisa dibuka.", "Kunci masuk penuh. Pin terakhir tak kembali.", "Lilitan terakhir terpisah."))
		"sewing_machine":
			return _test("Tes jahit lurus", "Jahitan rapat di kedua sisi kain.", "ganti", "Jarum tumpul",
				_fault(2, "retak", "ganti", "Sekoci retak",
					"Benang bawah kusut di bagian belakang kain.", "Benang tersangkut di bibir sekoci setiap putaran.", "Ada celah tajam di rumah benang."),
				_fault(3, "aus", "perbaiki", "Poros timing geser",
					"Tiap tiga tusukan ada yang loncat.", "Kait datang setelah jarum sudah naik.", "Garis penanda poros bergeser."))
		"bike":
			return _test("Tes kayuh berbeban", "Pedal ringan dan rantai tetap di jalur.", "perbaiki", "Pedal longgar",
				_fault(3, "aus", "ganti", "Rantai melar",
					"Pas nanjak, pedal suka kosong.", "Pengukur masuk penuh di tiga ruas berbeda.", "Lubang mata rantai lonjong."),
				_fault(2, "retak", "ganti", "Pelindung pecah",
					"Celana saya nyangkut tiap gowes.", "Rantai lurus, tepi penutup bergetar ke luar.", "Pecahan plastik dekat baut."))
		"guitar":
			return _test("Tes petik tiap senar", "Semua senar masuk ampli dengan rata.", "perbaiki", "Jack longgar",
				_fault(2, "putus", "perbaiki", "Kabel pickup putus",
					"Suara hilang kalau badan gitar saya tekan.", "Jack stabil. Sinyal putus saat pickguard ditekan.", "Solder kabel sinyal terlepas."),
				_fault(3, "aus", "perbaiki", "Dudukan pickup turun",
					"Senar bas saya kalah keras dari yang lain.", "Sisi bas jauh dari magnet, kabel tersambung.", "Ulir setelan sisi bas kendur."))
		"drone":
			return _test("Tes dorong di rig", "Empat sudut terangkat seimbang.", "ganti", "Baterai lemah",
				_fault(0, "retak", "ganti", "Bilah CW retak",
					"Begitu terangkat langsung miring ke kiri.", "RPM sama, daya angkat rotor searah jam turun.", "Retak rambut di pangkal bilah CW."),
				_fault(1, "aus", "ganti", "Hub CCW selip",
					"Saat belok kanan drone bergetar.", "Motor kiri stabil. Rotor lawan jam tertinggal.", "Lubang hub CCW melebar."))
		"camera":
			return _test("Tes foto bidang putih", "Bidang putih bersih sampai ke sudut.", "ganti", "Baterai habis",
				_fault(2, "kotor", "perbaiki", "Sensor berdebu",
					"Bintik di langit selalu di tempat yang sama.", "Bintik makin tajam pada f/16 meski lensa diganti.", "Butiran gelap pada kaca sensor."),
				_fault(0, "aus", "perbaiki", "Bayonet longgar",
					"Foto saya miring tajam sebelah.", "Bidang fokus bergeser saat lensa ditopang.", "Bekas geser pada cincin pengunci."))
		"console":
			return _test("Tes beban grafis", "Satu ronde penuh tanpa panas berlebih.", "ganti", "Port HDMI putus",
				_fault(3, "kotor", "perbaiki", "Pasta mengering",
					"Baru masuk arena, konsol langsung mati.", "Cip 98 °C, sirip pendingin masih dingin.", "Pasta keras dan terkelupas."),
				_fault(2, "retak", "ganti", "Sirip pendingin patah",
					"Kipas berisik meski baru di menu.", "Panas sampai ke sirip, aliran udara terhalang.", "Sirip patah menutup celah udara."))
		"laptop":
			return _test("Tes boot dingin", "Desktop langsung muncul tanpa kedipan.", "perbaiki", "RAM longgar",
				_fault(2, "aus", "perbaiki", "Kunci fleksibel lepas",
					"Layarnya padam kalau dibuka lebar.", "Monitor luar normal. Gambar ikut gerakan engsel.", "Pengait ZIF terangkat."),
				_fault(3, "gosong", "ganti", "SSD rusak",
					"Selalu balik ke menu BIOS.", "Layar normal, penyimpanan tak terdeteksi.", "Pengendali SSD menghitam."))
		"phone":
			return _test("Tes inspeksi pasif", "Layar rapat, sel dan bingkai rata.", "perbaiki", "Port kotor",
				_fault(3, "bocor", "ganti", "Baterai kembung",
					"Layar terangkat dari tengah tadi malam.", "Tanpa daya, bagian tengah menonjol dari dalam.", "Sel membusung di bawah perekat."),
				_fault(1, "retak", "ganti", "Kaca layar retak",
					"Ada garis setelah jatuh di trotoar.", "Di bawah cahaya miring, garis tetap ada saat mati.", "Retak menjalar dari sudut kaca."))
		"speaker":
			return _test("Tes sapu nada bas", "Nada rendah bulat tanpa getaran liar.", "perbaiki", "Bluetooth putus",
				_fault(3, "retak", "ganti", "Membran sobek",
					"Kalau bas masuk suaranya pecah.", "Nada 70 Hz pecah meski kisi ditahan.", "Sobekan pada tepi konus."),
				_fault(2, "aus", "perbaiki", "Baut driver longgar",
					"Kotaknya berderak di volume sedang.", "Derak hilang saat bingkai driver ditekan.", "Cincin baut bebas bergerak."))
		"keyboard":
			return _test("Tes ketuk berulang", "Sepuluh ketukan terbaca tepat sepuluh.", "ganti", "Keycap retak",
				_fault(2, "kotor", "perbaiki", "Switch kotor",
					"Sekali pencet hurufnya keluar dua.", "Sepuluh ketukan terbaca enam belas kali.", "Debu hitam di daun kontak."),
				_fault(3, "aus", "perbaiki", "Pin bengkok",
					"Tombol baru saya malah tidak kebaca.", "Switch sehat di soket lain. Satu kaki tak masuk.", "Kaki tembaga terlipat."))
		"printer3d":
			return _test("Tes ekstrusi garis", "Garis cetak utuh dan lebarnya rata.", "ganti", "Kipas mati",
				_fault(0, "putus", "ganti", "Filamen patah",
					"Cetakan berhenti di tengah lapisan.", "Roda menarik bahan, ujungnya tak sampai hotend.", "Potongan filamen tertinggal di jalur."),
				_fault(3, "kotor", "perbaiki", "Nozzle tersumbat",
					"Garis lapisan pertama tipis dan keriting.", "Suhu stabil, bahan masuk tapi keluar menyamping.", "Sisa plastik keras di lubang kuningan."))
		"carburetor":
			return _test("Tes langsam", "Putaran langsam rata, mangkuk kering.", "perbaiki", "Skep seret",
				_fault(3, "bocor", "ganti", "Jarum pelampung aus",
					"Bensin menetes saat motor diparkir.", "Mangkuk terus terisi saat pelampung naik.", "Alur dalam di ujung jarum."),
				_fault(4, "kotor", "perbaiki", "Pilot jet mampet",
					"Motor mati tiap gas saya lepas.", "Putaran atas lancar, aliran langsam nol.", "Endapan di lubang jet kecil."))
		"disc_brake":
			return _test("Tes rol rem", "Pengereman rata, roda bebas saat dilepas.", "ganti", "Selang bocor",
				_fault(3, "aus", "ganti", "Kampas tipis",
					"Ada bunyi besi setiap saya rem.", "Indikator aus menyentuh cakram di kedua sisi.", "Lapisan gesek tinggal garis tipis."),
				_fault(4, "retak", "ganti", "Cakram retak",
					"Tuas rem berdenyut tiap roda berputar.", "Gaya rem turun sekali tiap putaran piringan.", "Garis radial dari lubang ventilasi."))
		"cvt":
			return _test("Tes rasio puli", "Tarikan mulus sampai rasio tertinggi.", "ganti", "Kipas pecah",
				_fault(4, "retak", "ganti", "Sabuk pecah",
					"Motor meraung tapi susah menanjak.", "Puli depan naik putaran, sabuk selip saat ditarik.", "Retakan melintang di karet."),
				_fault(3, "aus", "ganti", "Spacer aus",
					"Tarikan awal tersentak ke samping.", "Sabuk utuh. Ada gerak aksial di puli depan.", "Ring menipis sebelah."))
		"engine125":
			return _test("Tes lepas kopling", "Kopling bebas dan menggigit rata.", "ganti", "Kabel putus",
				_fault(4, "aus", "perbaiki", "Pelat miring",
					"Persneling keras meski kopling ditarik.", "Sisi kanan pelat masih menekan saat tuas penuh.", "Bekas gesek hanya di separuh pelat."),
				_fault(1, "retak", "ganti", "Baut kopling retak",
					"Ada ketukan dari bak kanan.", "Tekanan hilang di pojok kanan bawah pelat.", "Retak di leher baut nomor tiga."))
		"fork":
			return _test("Tes redaman balik", "Garpu kembali sekali tanpa rembesan.", "perbaiki", "Tutup kendur",
				_fault(4, "bocor", "ganti", "Seal garpu bocor",
					"Ada cincin oli setiap lewat polisi tidur.", "Lap kering kembali basah di batang krom.", "Bibir seal robek."),
				_fault(2, "putus", "ganti", "Pegas patah",
					"Motor saya amblas sebelah saat dinaiki.", "Tinggi kiri turun meski oli tidak bocor.", "Lilitan bawah terputus."))
		"chain_drive":
			return _test("Tes kendur rantai", "Kendur merata sepanjang satu putaran.", "perbaiki", "Klip terbalik",
				_fault(2, "karat", "perbaiki", "Ruas rantai macet",
					"Ada sentakan berulang saat jalan pelan.", "Titik kaku ikut mata rantai berpindah.", "Karat di rol sambungan."),
				_fault(4, "aus", "ganti", "Gir belakang aus",
					"Rantai baru tetap meloncat.", "Lompatan selalu di gigi belakang yang sama.", "Ujung gigi 42T berbentuk kait."))
		"radiator":
			return _test("Tes tekanan dingin", "Tekanan tertahan tanpa tetesan.", "perbaiki", "Kipas macet",
				_fault(1, "aus", "ganti", "Pegas tutup lemah",
					"Tabung cadangan cepat penuh.", "Tutup membuka di 0,5 bar, selang kering.", "Pegas tutup memendek."),
				_fault(3, "bocor", "ganti", "Selang atas bocor",
					"Pagi tadi ada genangan di bawah mobil.", "Tekanan turun. Tisu di selang atas basah.", "Rembesan di lekukan karet."))
		"turbo":
			return _test("Tes simulasi boost", "Tekanan mengikuti target tanpa siulan.", "perbaiki", "Klem longgar",
				_fault(0, "karat", "perbaiki", "Aktuator macet",
					"Tenaga tiba-tiba melonjak saat menyalip.", "Tekanan lewat target, batang katup diam.", "Karat mengunci engsel aktuator."),
				_fault(4, "retak", "ganti", "Bilah kompresor retak",
					"Sekarang bersiul saat menanjak.", "Katup bekerja. Getaran naik seiring putaran roda.", "Ujung bilah aluminium terbelah."))
		"engine_car":
			return _test("Tes kompresi", "Empat silinder seimbang, pengapian rata.", "perbaiki", "Injektor kotor",
				_fault(0, "gosong", "ganti", "Koil terbakar",
					"Mesin pincang kalau sudah panas.", "Kompresi rata. Percikan kedua hilang saat panas.", "Resin koil kedua hangus."),
				_fault(4, "retak", "ganti", "Kepala silinder retak",
					"Air pendingin berkurang tanpa tetesan.", "Silinder tiga lemah, ada gelembung di pendingin.", "Retak menuju saluran air."))
		"differential":
			return _test("Tes celah gardan", "Celah 0,15 mm, tak ada ketukan.", "perbaiki", "Oli kurang",
				_fault(3, "aus", "ganti", "Shim menipis",
					"Gardan berdetak saat pindah maju ke mundur.", "Celah 0,42 mm merata di semua gigi.", "Permukaan shim terkikis rata."),
				_fault(4, "retak", "ganti", "Gigi mahkota pecah",
					"Ada ketukan tiap roda berputar penuh.", "Celah normal kecuali satu titik di ring gear.", "Satu gigi kehilangan sudutnya."))
		"compressor":
			return _test("Tes isi tangki", "Tangki terisi cepat dan tekanan bertahan.", "perbaiki", "Sabuk kendur",
				_fault(3, "kotor", "perbaiki", "Filter tersumbat",
					"Sekarang lama sekali mengisi ban.", "Isapan masuk lemah, tekanan bertahan saat mati.", "Debu padat di lipatan filter."),
				_fault(1, "bocor", "ganti", "Fitting bocor",
					"Malam penuh, besok pagi kosong lagi.", "Gelembung muncul di sambungan selang kuningan.", "Retakan halus di pangkal fitting."))
		"genset":
			return _test("Tes beban lampu", "Mesin stabil, lampu menyala rata.", "ganti", "Aki lemah",
				_fault(3, "kotor", "perbaiki", "Busi berjelaga",
					"Harus ditarik berkali-kali baru hidup.", "Bahan bakar ada, percikan kecil dan merah.", "Karbon menutup celah busi."),
				_fault(4, "gosong", "ganti", "AVR terbakar",
					"Lampu warung naik turun terangnya.", "Putaran tetap, tegangan keluaran berayun.", "Resin pengatur tegangan hangus."))
		"water_pump":
			return _test("Tes debit air", "Debit pulih dan poros kering.", "perbaiki", "Flensa longgar",
				_fault(2, "aus", "ganti", "Impeller terkikis",
					"Air tak sampai ke bak atas.", "Motor normal, tekanan keluar rendah tanpa bocor.", "Tepi sudu perunggu berlubang."),
				_fault(4, "bocor", "ganti", "Seal keramik bocor",
					"Air menetes dari belakang pompa.", "Debit normal, tetesan mengikuti poros.", "Jejak air di cincin keramik."))
		"ac_split":
			return _test("Tes kipas luar", "Kipas langsung berputar tanpa getaran.", "ganti", "Pipa bocor",
				_fault(3, "gosong", "ganti", "Kapasitor gagal",
					"Unit luar berdengung tapi kamar panas.", "Bilah bebas. Kapasitansi hanya seperempat nominal.", "Terminal kapasitor menghitam."),
				_fault(2, "retak", "ganti", "Bilah kipas pecah",
					"Dinding ikut bergetar kalau AC nyala.", "Motor mencapai RPM normal, ujung kipas oleng.", "Pangkal satu bilah terbelah."))
		"forklift_hyd":
			return _test("Tes tahan beban uji", "Garpu bertahan sejajar, lantai kering.", "perbaiki", "Katup macet",
				_fault(2, "bocor", "ganti", "Selang retak",
					"Ada oli di dekat roda depan.", "Tekanan turun, bagian luar selang basah.", "Rembesan di anyaman selang."),
				_fault(4, "karat", "perbaiki", "Batang piston kasar",
					"Garpu naik tersendat di tengah.", "Tekanan stabil, hambatan selalu di tinggi sama.", "Bintik korosi di lapisan krom."))
		"sewing_ind":
			return _test("Tes jahit kanvas", "Jarak tusuk rata dan simpul terkunci.", "ganti", "Jarum bengkok",
				_fault(2, "aus", "ganti", "Gigi pengumpan aus",
					"Jahitan saya menumpuk di satu titik.", "Jarum bergerak, kanvas tidak ikut maju.", "Puncak gigi pengumpan rata."),
				_fault(4, "retak", "ganti", "Kait looper patah",
					"Benang bawah tidak pernah terangkat.", "Kanvas maju, kait meleset dari lingkar benang.", "Ujung kait putar rompal."))
		"cargo_lift":
			return _test("Tes rem tanpa muatan", "Kabin berhenti rata tanpa melorot.", "ganti", "Sakelar lantai aus",
				_fault(0, "putus", "ganti", "Serat kabel putus",
					"Terdengar gesekan di ruang gulung.", "Pemindai mendeteksi serabut keluar dari pilinan.", "Ujung kawat mencuat."),
				_fault(4, "aus", "ganti", "Kopling rem aus",
					"Lantai kabin turun sedikit saat berhenti.", "Sinyal rem aktif, drum masih bergeser.", "Bidang gesek licin mengilap."))
		"wind_turbine":
			return _test("Tes angin buatan", "Rotor seimbang dan daya stabil.", "ganti", "Generator putus",
				_fault(4, "retak", "ganti", "Bilah turbin retak",
					"Menara bergoyang tiap angin kencang.", "Getaran memuncak sekali per putaran bilah.", "Retak memanjang di akar bilah."),
				_fault(0, "karat", "perbaiki", "Rem rotor seret",
					"Angin cukup tapi baling susah mulai.", "Torsi awal tinggi meski kunci sudah bebas.", "Karat di sendi rem."))
		"robot_arm":
			return _test("Tes ulang posisi", "Ujung lengan kembali persis ke titik nol.", "perbaiki", "Sensor batas kotor",
				_fault(2, "putus", "ganti", "Kabel servo putus",
					"Sumbu bahu mati kalau ditekuk penuh.", "Telemetri J2 hilang hanya di sudut tertentu.", "Inti kabel patah di tekukan."),
				_fault(4, "aus", "ganti", "Reducer aus",
					"Hasil las geser saat lengan balik arah.", "Encoder tepat, keluaran terlambat dua derajat.", "Gigi reducer menipis."))
		"ind_washer":
			return _test("Tes putar drum", "Drum mencapai putaran peras tanpa bocor.", "ganti", "Motor terbakar",
				_fault(3, "aus", "ganti", "Sabuk selip",
					"Seprai masih basah saat dikeluarkan.", "Motor cepat, drum melambat saat kain basah.", "Permukaan sabuk halus mengilap."),
				_fault(2, "bocor", "ganti", "Karet pintu bocor",
					"Busa keluar dari muka mesin.", "Jejak air dari bawah palka, drum seimbang.", "Celah di lipatan karet pintu."))
		"piston_aero":
			return _test("Tes magneto simulasi", "Kedua jalur pengapian seimbang.", "perbaiki", "Filter udara kotor",
				_fault(2, "kotor", "perbaiki", "Busi kiri kotor",
					"Silinder kiri dingin waktu pemanasan.", "Hanya silinder satu yang gagal menyalakan campuran.", "Kerak pada elektroda kiri."),
				_fault(4, "gosong", "ganti", "Magneto rusak",
					"RPM anjlok waktu cek jalur kanan.", "Semua silinder kehilangan percikan pada jalur B.", "Isolator magneto B hangus."))
		"mini_jet":
			return _test("Tes aliran dingin", "Aliran masuk rata tanpa getaran.", "perbaiki", "Selubung longgar",
				_fault(0, "kotor", "perbaiki", "Kisi intake buntu",
					"Daya dorong model saya turun sejak pameran.", "Tekanan turun sebelum roda kompresor.", "Serpihan kain tersangkut di kisi."),
				_fault(3, "retak", "ganti", "Sudu kompresor retak",
					"Ada denging baru saat rotor melambat.", "Intake bersih, roda tak seimbang di rig pasif.", "Retak di ujung sudu sentrifugal."))
		"rc_heli":
			return _test("Tes kemiringan rotor", "Cakram mengikuti stik dan kembali datar.", "ganti", "Baterai lemah",
				_fault(3, "aus", "ganti", "Swashplate oblak",
					"Gerak stik kecil tidak direspons.", "Servo bergerak, piringan baru ikut setelah jeda.", "Celah di sambungan bola."),
				_fault(4, "gosong", "ganti", "Giroskop rusak",
					"Heli miring sendiri saat stik dilepas.", "Posisi datar terbaca miring 12 derajat.", "Papan gyro hangus dekat sensor."))
		"satellite":
			return _test("Tes simulasi orbit", "Dua panel memasok daya sepanjang fase terang.", "perbaiki", "Engsel macet",
				_fault(1, "retak", "ganti", "Panel kiri pecah",
					"Daya turun sejak panel kiri dibuka.", "Cahaya sama, arus kiri setengah arus kanan.", "Jalur retak melintasi sel kiri."),
				_fault(3, "putus", "ganti", "Harness putus",
					"Data daya hilang saat sayap bergerak.", "Dua panel menghasilkan arus, bus pusat terputus.", "Konduktor terlepas di soket bus."))
		"rocket":
			return _test("Tes kebocoran inert", "Ruang latihan menahan tekanan dan panel rapat.", "perbaiki", "Katup tersumbat",
				_fault(4, "bocor", "ganti", "Segel bocor",
					"Tekanan simulator turun perlahan.", "Penanda bocor aktif di keliling cincin.", "Takik pada bibir segel."),
				_fault(1, "aus", "ganti", "Pengunci atas aus",
					"Panel bergetar saat latihan di rig.", "Tekanan tetap. Satu kait atas tidak mengunci.", "Kepala kait atas membulat."))
		"capsule":
			return _test("Tes palka simulasi", "Palka terkunci dan tekanan kembali seimbang.", "perbaiki", "Engsel kering",
				_fault(3, "bocor", "ganti", "Segel palka sobek",
					"Ada desis di tepi pintu latihan.", "Katup tertutup, udara lewat antara dua lapis karet.", "Robekan di segel luar."),
				_fault(4, "kotor", "perbaiki", "Katup berdebu",
					"Sulit menyamakan tekanan setelah sesi.", "Palka rapat. Aliran penyama sangat lambat.", "Debu di celah katup berlapis."))
		"humanoid":
			return _test("Tes langkah di rig", "Robot melangkah lurus dan lengan seimbang.", "ganti", "Baterai lemah",
				_fault(1, "aus", "ganti", "Servo kaki oblak",
					"Setiap menapak robot condong ke kanan.", "Pinggul rata, telapak kanan berputar bebas.", "Gerigi pergelangan terkikis."),
				_fault(4, "gosong", "ganti", "Servo bahu mati",
					"Tangan kiri diam saat berjalan.", "Perintah ayun masuk, arus bahu kiri nol.", "Lilitan bahu kiri menghitam."))
		"mini_reactor":
			return _test("Tes medan virtual", "Inti virtual stabil dan suhu kembali biru.", "perbaiki", "Sakelar macet",
				_fault(3, "retak", "ganti", "Kuarsa retak",
					"Cahaya inti gim bocor ke sisi kanan.", "Suhu stabil, pola cahaya pecah di lapis ketiga.", "Garis bercabang di kuarsa."),
				_fault(4, "putus", "ganti", "Koil pendingin putus",
					"Indikator simulator memerah terus.", "Perisai utuh, arus pendingin virtual nol.", "Lilitan koil terpisah."))
		"ship_engine":
			return _test("Tes putar poros", "Poros berputar bebas tanpa ketukan.", "ganti", "Pompa oli lemah",
				_fault(2, "aus", "ganti", "Bantalan aus",
					"Ada ketukan berat saat kapal langsam.", "Tekanan oli normal, celah bantalan terlalu besar.", "Lapisan tembaga terlihat di tutup."),
				_fault(3, "retak", "ganti", "Poros engkol retak",
					"Getaran muncul tiap satu putaran penuh.", "Celah normal. Pemindai menunjukkan garis di jurnal.", "Retak menyilang di leher engkol."))
		"telescope":
			return _test("Tes bintang buatan", "Cincin cahaya konsentris di pusat bidang.", "perbaiki", "Tutup berdebu",
				_fault(2, "aus", "perbaiki", "Spider kendur",
					"Bintang jadi berekor saat tabung dimiringkan.", "Bayangan sekunder bergeser mengikuti kemiringan.", "Satu lengan spider kendur."),
				_fault(4, "retak", "ganti", "Sel cermin retak",
					"Bintang malah berbentuk segitiga.", "Sekunder stabil, tiga titik tekan di cermin utama.", "Retak pada dudukan utama."))
	return {}

static func _test(label: String, success: String, action: String, alternative: String,
		a: Dictionary, b: Dictionary) -> Dictionary:
	return {"label": label, "success": success, "cases": [a, b],
		"alternative": {"label": alternative, "part": -1, "action": action}}

static func _fault(part: int, kind: String, action: String, label: String,
		complaint: String, observation: String, evidence: String) -> Dictionary:
	return {"part": part, "kind": kind, "action": action, "label": label,
		"complaint": complaint, "observation": observation, "evidence": evidence}
