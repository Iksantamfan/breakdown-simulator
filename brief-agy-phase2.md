# Phase 2 Breakdown Simulator

Baca DESAIN.md, ~/workspace/proactivity/rencana-50-barang-breakdown-20261219.md, dan skill di .agents/skills. Skala dunia 1 satuan = 1 meter, permukaan meja y=0. UI black glass dan grey glass jangan diubah gayanya. Semua fitur lama tetap bekerja: 3 mode kamera, pinch zoom, orbit, tahan layar, putar baut kiri kanan, alat 3D masuk baut, zoom cinematic komponen, SFX soft, save permanen, 5 barang pertama, Bengkel Lv.2, pelanggan, quest harian.

Kerjakan phase 2 tahap ini:
1. Barang 6 sampai 10 tingkat pertama sesuai roster 50 barang, masing-masing model 3D per komponen yang bisa dilepas pasang dengan quest sendiri dan tantangan uniknya, alat yang sesuai, komponen langka tersembunyi, kunci bintang dan level berurutan dari barang 5. Hapus teaser Sepeda/Mesin/Roket, ganti daftar papan quest sesuai roster.
2. Pelanggan jadi karakter 3D fisik yang berjalan masuk ke konter, menunggu, lalu pergi setelah pesanan selesai atau gagal. Animasi jalan sederhana prosedural, skala manusia 1,7 m, tidak menembus meja.
3. Upgrade tempat bengkel level 3 yang terlihat wujudnya di world dan membuka fungsi, dibeli dari menu upgrade dengan harga dan syarat, di atas Bengkel Lv.2.
4. Rak pajangan komponen langka di world yang terisi visual sesuai komponen langka yang sudah ditemukan pemain.
5. Uji headless Godot 4.8 dan smoke test diperluas untuk 10 barang, kunci berurutan, pelanggan fisik, bengkel level 3, rak langka, save/load tetap jalan. Render screenshot barang baru, pelanggan di konter, bengkel level 3, rak langka ke mockup/. Laporkan jujur yang belum sempurna.

Godot di ~/workspace/tools/godot/Godot_v4.8-stable_linux.x86_64. Jangan push GitHub.
