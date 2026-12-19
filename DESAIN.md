# Breakdown Simulator

Tahap 1 | Fondasi Android lanskap, Godot 4 dan GDScript

## Keputusan visual dan batas prototipe

Iksan memilih B / Fokus Mesin. Kartu memakai Barlow Bold untuk judul dan Barlow SemiBold untuk keterangan. Black glass menandai komponen, alat terpilih dan aksi utama. Grey glass menampung misi, informasi, upgrade, toko dan papan quest. Shader memburamkan adegan di balik kartu dengan mipmap. Garis tersegmentasi menunjukkan langkah aktif. Label atas di menu upgrade menunjukkan syarat level mekanik. Indikator bawah membedakan level dasar 0 dan level maksimal 1. Meja, jendela, lemari merah, lampu dan jam dibuat dari primitif Godot tanpa gambar latar. Kayu memakai shader prosedural. Logam, enamel dan plastik dibedakan oleh metalik dan kekasaran material PBR. Peta normal prosedural memberi tekstur halus pada logam, enamel dan permukaan bengkel.

## Revisi uji HP

Target permainan lengkap adalah 50 barang dengan tantangan masing-masing dan lima level tempat bengkel. Papan berisi delapan contoh dari rancangan awal. Hanya jam weker memiliki model dan rantai aksi di tahap ini. Tingkatan tempat bengkel terpisah dari upgrade peralatan.

Area 3D mengikuti rasio layar. HUD tetap berada di area aman. Sentuhan yang bergerak lebih dari 12 satuan sebelum 0,18 detik memulai orbit. Jika jari diam, kamera mendekat ke titik kerja dan waktu aksi dimulai. Tetap tahan untuk melanjutkan secara otomatis atau putar mengelilingi pusat sekrup untuk mengambil alih. Gerakan berlawanan arah mengurangi kemajuan. Pelepasan dini membatalkan aksi dan mengembalikan komponen.

Tombol kamera menggilir FPP, Cinematic dan Third person. Perubahan mode memakai interpolasi sinus selama 0,62 detik. Zoom mengikuti jalur melengkung agar kamera dari arah belakang tidak menembus jam. Mode ringan mengurangi perubahan jarak. Cinematic mengikuti komponen besar dengan UI minimal. Third person menampilkan karakter di sisi meja dan membuka pandangan ke tangan saat zoom. Model mekanik menggunakan bentuk prosedural, sarung tangan kerja, lengan baju dan pelindung telinga.

Obeng mengikuti sumbu lokal sekrup. Tang memegang tepian pelat dan jari bersarung menjepit muka jam. Tiga gir berada di atas pelat bertekstur dengan jembatan, spiral, bushing, kepala sekrup dan poros. Belakang jam memiliki dua pemutar, kisi dan penutup baterai. Suara memakai awal dan akhir halus, noise tersaring dan level lebih rendah. Klik mengikuti kemajuan putaran.

Pesanan yang dapat diulang memakai dua sekrup depan PH1, muka jam yang diangkat dengan tangan dan sekrup poros PH0. Empat langkah berikutnya memasang kembali dalam urutan terbalik. Alat salah selama 1,25 detik merusak bagian. Pengganti seharga 16 Sekrup, atau ambil tugas sortir instan senilai 16 jika uang kurang. Komponen hilang dan pencarian di lantai masih rancangan.

## Ekonomi yang dapat diuji

Saldo awal 90 Sekrup. Pesanan memberi 65 Sekrup dan 100 XP. Setiap 100 XP menaikkan satu level. Pesanan tanpa kerusakan memberi tiga bintang dan dua reputasi. Pesanan dengan penggantian memberi satu bintang dan satu reputasi. Skor terbaik minimal dua membuka entri korek api. Baru jam weker yang dapat dimainkan. Semua nilai dan pembelian direset saat aplikasi ditutup. Angka ini usulan awal untuk uji keseimbangan.

| Upgrade sekali beli | Sekrup | Syarat | Efek |
|---|---:|---|---|
| Obeng PH1 | 35 | Lv. 1 | Waktu PH1 turun 30%. |
| Obeng PH0 | 45 | Lv. 2 | Waktu PH0 turun 35%. |
| Tang | 40 | Lv. 1 | Rahang karet memungkinkan lepas dan pasang muka jam 40% lebih cepat dibanding tangan. |
| Meja kerja | 55 | Lv. 1 | Waktu semua alat turun 15% setelah bonus alat. |
| Lampu kerja | 30 | Lv. 1 | Energi sorot naik dari 5 ke 9 dan penanda membesar. |
| Rak sortir | 50 | Lv. 2 | Tambah nampan dan 10 Sekrup per pesanan. |
| Toko komponen | 60 | Lv. 2 | Harga pengganti turun menjadi 12 Sekrup. |
| Mekanik dasar | 40 | Lv. 1 | Tambah 20 XP per pesanan. |
| Presisi | 55 | Lv. 2 dan Dasar | Cegah kerusakan pertama per pesanan. |
| Niaga | 70 | Lv. 3 dan Dasar | Tambah 15 Sekrup per pesanan. |

## Target permainan lengkap

Bagian berikut merupakan rancangan lanjutan. Prototipe sudah punya papan quest dan toko berbentuk menu. Eksplorasi, pelanggan fisik, inventaris lintas pesanan, koleksi, quest sampingan terjadwal dan harian belum tersedia. SFX saat ini berupa sintesis untuk kipas, pemilihan alat, putaran, selip, angkat, nampan, penguncian, transaksi dan penyelesaian. Warna cahaya di meja didekati lewat RGB, angka Kelvin di bawah merupakan target artistik.

## Satu putaran kerja

1. Jelajahi bengkel. Temui pelanggan yang membawa barang rusak atau ambil pekerjaan di papan quest.
2. Periksa barang di meja. Putar tampilan, ketuk komponen, lalu baca nama dan ukuran pada garis penunjuk.
3. Pilih alat di bawah dan tahan area kerja atau mulai putaran setelah zoom. Lepaskan jari untuk berhenti. Baut masuk ke nampan logam, bagian besar masuk ke inventaris pekerjaan.
4. Periksa kondisi dan jumlah komponen. Cari bagian yang jatuh di sekitar meja atau beli pengganti di toko. Serahkan hasil setelah daftar komponen lengkap.
5. Terima Sekrup, XP, bintang dan reputasi. Pajang miniatur barang di rak koleksi dan pilih pekerjaan berikutnya.

## Quest dan akses barang

Setiap barang punya rantai quest utama. Langkah berikutnya aktif setelah prasyarat fisiknya terpenuhi. Pada mesin 125 cc, penutup sudah terbuka. Lepas empat baut secara menyilang, angkat pelat penekan, lalu susun kampas sesuai urutan. Penghitung 0/4 bertambah setiap baut masuk nampan. Quest pengenalan alat memberi alat sebelum langkah pertama yang membutuhkannya.

Usulan penilaian per barang adalah satu bintang untuk menyelesaikan rantai, satu untuk menjaga semua bagian tetap utuh dan satu untuk menyimpan semua bagian asli. Barang berikutnya terbuka setelah rantai utama selesai dan pemain meraih minimal dua bintang pada barang sebelumnya. Ulangi untuk memperbaiki skor terbaik. Quest sampingan seperti memilah baut memberi Sekrup tambahan. Quest harian berganti tiap hari, misalnya menyelesaikan dua pesanan tanpa salah alat, dan hanya memakai barang yang sudah terbuka.

| Urutan | Barang | Quest pertama |
|---|---|---|
| 1 | Jam weker | Lepas dua sekrup depan PH1 dan periksa poros. |
| 2 | Korek api | Angkat pelindung logam pada korek latihan kosong dengan tang kecil. |
| 3 | Radio | Geser penutup baterai dan keluarkan dua baterai. |
| 4 | Kipas angin | Buka empat klip pelindung depan setelah steker dicabut. |
| 5 | Sepeda | Buka pengunci cepat dan angkat roda depan dari garpu. |
| 6 | Mesin motor 125 cc | Lepas empat baut kopling dengan kunci sok 10 mm. |
| 7 | Mesin mobil | Lepas empat konektor koil pada mesin di dudukan. |
| 8 | Roket | Lepas enam pengunci panel inspeksi pada modul latihan tanpa bahan bakar. |

## Mekanik, pelanggan dan toko

XP dari quest menaikkan level mekanik. Level membuka akses pembelian keterampilan memakai Sekrup. Setelah Dasar, pemain memilih Presisi atau Niaga dan bisa mempelajari keduanya. Reputasi bengkel naik lewat pesanan lengkap dan membuka pelanggan dengan pekerjaan lebih rumit.

Inventaris memisahkan alat permanen, bagian per pesanan dan stok cadangan menurut ukuran, jumlah dan kondisi. Alat salah akan selip dan memicu peringatan. Jika tetap ditahan, kepala baut bisa aus atau komponen bisa terpental dan hilang. Toko menampilkan suku cadang yang cocok beserta harga Sekrup. Pengganti memulihkan progres tanpa mengembalikan bonus bagian asli. Jika Sekrup habis, pemain bisa mengambil tugas sortir gratis di papan.

## Arahan visual dan cahaya

Setiap bagian yang dapat dilepas memiliki model, titik putar dan area sentuh terpisah. Tekstur PBR memakai warna dasar, normal, metalik dan kekasaran untuk membedakan aluminium cor, baja poles, karet dan kayu. Teks putih berada di atas kaca gelap. Garis berakhir di lingkaran yang membingkai baut tanpa menutup kepalanya.

| Area | Sumber dan arah cahaya | Alasan |
|---|---|---|
| Jalur bengkel | Cahaya utama dari jendela kiri, sekitar 5600 K, dengan pantulan lantai dan bayangan lembut ke kanan | Menyatukan arah bayangan saat pemain berjalan dan memisahkan jalur dari area kerja. |
| Meja bongkar | Lampu kerja hangat 3200 K dari kanan atas menyapu sisi logam, dipadukan dengan cahaya jendela | Tepi baut dan ulir terbaca tanpa pantulan putih yang menutupi ukuran. |
| Rak alat dan lemari merah | Cahaya netral memanjang dari atas rak | Siluet alat mudah dicari dan warna gagang tetap akurat. |
| Penerimaan pelanggan | Pantulan jendela dari depan dan lampu hangat di atas konter | Wajah dan barang bawaan terlihat meski pintu terang di belakang. |
| Papan quest | Cahaya menyebar dari atas, mengarah ke bidang papan | Catatan mudah dibaca tanpa silau. |
| Toko komponen | Lampu netral 4500 K di bawah ambalan dengan pengisi depan | Ukuran, label harga dan kondisi suku cadang mudah dibandingkan. |
| Rak koleksi | Sorot hangat sempit per tingkat dengan latar lebih redup | Bentuk miniatur menonjol tanpa menarik perhatian dari meja. |

## Suara berdasarkan aktivitas

| Aktivitas | SFX dan respons |
|---|---|
| Masuk dan berjalan | Dengung kipas, lalu lintas jauh dari jendela, langkah di beton. Ambience merendah saat membongkar. |
| Terima pesanan, ambil quest | Barang menyentuh alas kayu, kertas bergeser dan klip papan berbunyi. |
| Periksa dan pilih alat | Ketukan ringan sesuai bahan, lalu denting baja atau gesekan gagang karet saat diambil. |
| Putar baut atau sekrup | Klik ratchet berulang sesuai putaran atau gesek obeng pada alur. Berhenti saat jari dilepas. |
| Buka klip, angkat komponen | Klik plastik, desis karet terlepas atau gesekan pendek pelat logam sesuai bahan. |
| Baut masuk nampan | Denting baja di nampan logam diikuti pantulan kecil dengan variasi nada. |
| Alat salah, rusak atau hilang | Selip pendek saat salah, gerus kasar saat aus, lalu pantulan di beton dari arah jatuh jika terpental. |
| Simpan, beli atau terima Sekrup | Laci bergeser, suku cadang masuk kotak dan gemerincing Sekrup saat saldo berubah. |
| Quest selesai, naik level, buka alat | Dua nada pendek untuk quest, akor naik untuk level dan bunyi pengait kotak alat saat terbuka. |
| Pasang koleksi | Ketukan dudukan kayu dan klik pengunci. |
