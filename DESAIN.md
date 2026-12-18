# Breakdown Simulator

Tahap 0 | Rancangan untuk Android lanskap, Godot 4 dan GDScript

## Satu putaran kerja

1. Jelajahi bengkel. Temui pelanggan yang membawa barang rusak atau ambil pekerjaan di papan quest.
2. Periksa barang di meja. Putar tampilan, ketuk komponen, lalu baca nama dan ukuran pada garis penunjuk.
3. Pilih alat di bawah dan tahan **TAHAN LEPAS**. Lepaskan jari untuk berhenti. Baut masuk ke nampan logam, bagian besar masuk ke inventaris pekerjaan.
4. Periksa kondisi dan jumlah komponen. Cari bagian yang jatuh di sekitar meja atau beli pengganti di toko. Serahkan hasil setelah daftar komponen lengkap.
5. Terima koin, XP, bintang dan reputasi. Pajang miniatur barang di rak koleksi dan pilih pekerjaan berikutnya.

## Quest dan akses barang

Setiap barang punya rantai quest utama. Langkah berikutnya aktif setelah prasyarat fisiknya terpenuhi. Pada mesin 125 cc, penutup sudah terbuka. Lepas empat baut secara menyilang, angkat pelat penekan, lalu susun kampas sesuai urutan. Penghitung 0/4 bertambah setiap baut masuk nampan. Quest pengenalan alat memberi alat sebelum langkah pertama yang membutuhkannya.

Usulan penilaian per barang adalah satu bintang untuk menyelesaikan rantai, satu untuk menjaga semua bagian tetap utuh dan satu untuk menyimpan semua bagian asli. Barang berikutnya terbuka setelah rantai utama selesai dan pemain meraih minimal dua bintang pada barang sebelumnya. Ulangi untuk memperbaiki skor terbaik. Quest sampingan seperti memilah baut memberi koin tambahan. Quest harian berganti tiap hari, misalnya menyelesaikan dua pesanan tanpa salah alat, dan hanya memakai barang yang sudah terbuka.

| Urutan | Barang | Quest pertama |
|---|---|---|
| 1 | Korek api | Angkat pelindung logam pada korek latihan kosong dengan tang kecil. |
| 2 | Jam weker | Lepas dua sekrup penutup belakang dengan obeng plus. |
| 3 | Radio | Geser penutup baterai dan keluarkan dua baterai. |
| 4 | Kipas angin | Buka empat klip pelindung depan setelah steker dicabut. |
| 5 | Sepeda | Buka pengunci cepat dan angkat roda depan dari garpu. |
| 6 | Mesin motor 125 cc | Lepas empat baut kopling dengan kunci sok 10 mm. |
| 7 | Mesin mobil | Lepas empat konektor koil pada mesin di dudukan. |
| 8 | Roket | Lepas enam pengunci panel inspeksi pada modul latihan tanpa bahan bakar. |

## Mekanik, pelanggan dan toko

XP dari quest menaikkan level mekanik. Tiap kenaikan memberi satu poin untuk pohon keterampilan dengan tiga cabang. Presisi memperpanjang waktu koreksi alat, ketelitian membantu menemukan bagian jatuh, dan niaga memberi diskon toko. Reputasi bengkel naik lewat pesanan lengkap dan membuka pelanggan dengan pekerjaan lebih rumit.

Inventaris memisahkan alat permanen, bagian per pesanan dan stok cadangan menurut ukuran, jumlah dan kondisi. Alat salah akan selip dan memicu peringatan. Jika tetap ditahan, kepala baut bisa aus atau komponen bisa terpental dan hilang. Toko menampilkan suku cadang yang cocok beserta harga koin. Pengganti memulihkan progres tanpa mengembalikan bonus bagian asli. Jika koin habis, pemain bisa mengambil tugas sortir gratis di papan.

## Arahan visual dan cahaya

Setiap bagian yang dapat dilepas memiliki model, titik putar dan area sentuh terpisah. Tekstur PBR memakai warna dasar, normal, metalik dan kekasaran untuk membedakan aluminium cor, baja poles, karet dan kayu. UI hitam kuning menjaga teks di atas bidang gelap. Garis berakhir di lingkaran yang membingkai baut tanpa menutup kepalanya.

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
| Simpan, beli atau terima koin | Laci bergeser, suku cadang masuk kotak dan gemerincing koin saat saldo berubah. |
| Quest selesai, naik level, buka alat | Dua nada pendek untuk quest, akor naik untuk level dan bunyi pengait kotak alat saat terbuka. |
| Pasang koleksi | Ketukan dudukan kayu dan klik pengunci. |
