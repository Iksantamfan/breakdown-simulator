# Uji jam weker setelah revisi HP

Linux, Godot v4.7.2.stable.official.ed1daf0bf, renderer Compatibility. Semua perintah headless di bawah dijalankan dari akar repo dan selesai dengan kode 0.

```sh
godot --headless --import
godot --headless --quit-after 60
godot --headless --fixed-fps 60 --script res://tests/smoke.gd
godot --headless --fixed-fps 60 --resolution 2048x932 --script res://tests/smoke.gd
```

Keluaran kedua uji perilaku pada 1280 × 720 dan 2048 × 932

```text
Checked focus, cancellation and return
Checked safe area, rear orbit, screw contact, manual turn and three camera modes
Checked purchase, level gate, damage and replacement
Checked 16 actions, transforms, stars, XP, reputation and rewards
Checked glass, quest bounds, 10 upgrade cards, 10 previews and pliers
PASS: workshop smoke test
```

Uji memasukkan event mouse dan sentuhan sintetis. Skenario kamera mencakup orbit sampai sisi belakang, pembatalan saat bekerja, sentuhan jari kedua untuk beralih ke Cinematic ketika jari pertama masih menahan sekrup, kemunculan mekanik di Third person dan kembali ke FPP. Uji memeriksa jarak titik alat ke sekrup, arah putaran, batas aman simulasi serta pengembalian komponen ke posisi semula. Dua pesanan menguji progres, kerusakan, pembelian, bintang dan hadiah. Uji tang memeriksa syarat pembelian dan durasi kerja.

## Render grafis

```sh
godot --audio-driver Dummy --fixed-fps 30 --resolution 2048x932 --script res://tests/render.gd
```

Perintah ini menimpa sebelas PNG di [galeri B](../mockup/b.html). Render memakai layar virtual dan OpenGL Mesa llvmpipe. Driver tidak mendukung pengaturan V-Sync. Angka 30 mengatur langkah waktu simulasi. FPS perangkat belum diukur.

Uji ini belum mencakup ekspor dan pemasangan APK baru, inset kamera depan fisik, respons sentuhan di HP atau kenyamanan SFX di pengeras suara. Pada HP, periksa tepi layar di kedua orientasi lanskap, cobalah orbit dan tahan sambil mengetuk tombol kamera dengan jari kedua, lalu coba lepas dan pasang kembali sekrup dengan satu putaran.
