# Phase 1 lanjutan Breakdown Simulator

Baca DESAIN.md, ~/workspace/proactivity/rencana-50-barang-breakdown-20261219.md, dan skill di .agents/skills. Skala dunia 1 satuan = 1 meter, permukaan meja y=0. UI black glass dan grey glass jangan diubah gayanya. Semua fitur lama tetap bekerja: 3 mode kamera, pinch zoom, orbit, tahan layar, putar baut kiri kanan, alat 3D masuk baut, zoom cinematic komponen, SFX soft.

Kerjakan phase 1 tahap ini:
1. Simpan progres permanen di HP (user:// save): level, XP, reputasi, Sekrup, upgrade terbeli, barang selesai dan bintang, upgrade tempat. Muat otomatis saat game dibuka.
2. Barang 2 sampai 5 tingkat pertama sesuai roster 50 barang, masing-masing model 3D per komponen yang bisa dilepas pasang dengan quest sendiri dan tantangan uniknya, alat yang sesuai, komponen langka tersembunyi. Papan quest memilih barang, barang berikutnya terkunci sampai syarat bintang atau level terpenuhi.
3. Upgrade tempat bengkel level 2 yang terlihat wujudnya di world dan membuka fungsi, dibeli dari menu upgrade dengan harga dan syarat.
4. Pelanggan pertama: pesanan datang dengan batas waktu dan bayaran Sekrup, selesai tepat waktu dapat bonus reputasi.
5. Quest harian sederhana yang berganti tiap hari.
6. Uji headless Godot 4.8 dan smoke test diperluas untuk save/load, 5 barang, kunci barang, upgrade tempat, pelanggan, quest harian. Render screenshot barang baru dan bengkel level 2 ke mockup/. Laporkan jujur yang belum sempurna.

Godot di ~/workspace/tools/godot/Godot_v4.8-stable_linux.x86_64. Jangan push GitHub.
