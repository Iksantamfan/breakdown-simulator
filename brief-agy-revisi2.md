# Revisi 2 Breakdown Simulator, hasil tes HP Iksan 19 Des 2026 02.36 WIB

Baca dulu DESAIN.md dan skill di .agents/skills (godot-3d-essentials, camera-systems, game-feel, game-visuals, godot-animation, godot-ui-control, game-ui-ux). Ikuti aturan skill itu. Jangan ubah gaya UI black glass dan grey glass yang sudah disetujui. Jangan tambah barang baru.

Perbaikan wajib:
1. Zoom kamera: pemain bisa pinch zoom dan zoom halus mendekat atau menjauh dari barang di semua mode kamera (third person, FPP, cinematic), batas min dan max masuk akal, smooth dengan damping.
2. Skala mekanik salah: di screenshot, orangnya kecil sekali, sama besar dengan jam weker raksasa di meja, dan badannya menembus meja. Perbaiki skala dunia: jam weker ukuran wajar di atas meja, mekanik berdiri di lantai di samping meja dengan proporsi manusia benar, tidak menembus meja atau lantai, tangan mencapai barang secara wajar. Barang berikutnya mengikuti skala yang sama.
3. Pastikan orbit, zoom cinematic komponen, tahan layar, putar baut kiri kanan, dan tiga mode kamera tetap bekerja setelah perubahan skala.
4. Uji headless Godot, render screenshot baru third person, FPP, cinematic, dan zoom dekat komponen ke mockup/. Laporkan file yang diubah dan hasil uji dengan jujur.

Proyek Godot 4 di folder ini. Godot 4.8 di ~/workspace/tools/godot/Godot_v4.8-stable_linux.x86_64.
