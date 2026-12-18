# Uji fondasi jam weker

Linux, Godot v4.7.2.stable.official.ed1daf0bf, renderer Compatibility. Perintah dari akar repo.

| Perintah | Kode keluar | Hasil |
|---|---:|---|
| `godot --headless --import` | 0 | Impor selesai. |
| `godot --headless --quit-after 60` | 0 | Scene utama berjalan sampai batas iterasi. |
| `godot --headless --fixed-fps 60 --script res://tests/smoke.gd` | 0 | Pemeriksaan perilaku lulus. |

Keluaran uji perilaku terakhir

```text
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

Checked focus, cancellation and return
Checked purchase, level gate, damage and replacement
Checked 16 actions, transforms, stars, XP, reputation and rewards
Checked glass, quest bounds, 10 upgrade cards, 10 previews and pliers
PASS: workshop smoke test
```

Uji memasukkan event mouse sintetis pada tombol aksi untuk fokus dan pembatalan. Skenario berikutnya memicu sinyal kontrol dan memeriksa state, transformasi, penggantian komponen, dua pesanan, pembatasan level, cabang keterampilan dan efek ekonomi. Jam simulasi dipercepat, lalu uji menunggu pemutar SFX selesai. Loop kipas tidak diputar di mode headless.

Pemeriksaan visual terpisah memakai OpenGL Mesa llvmpipe dan layar virtual 1280 × 720. Driver virtual tidak mendukung pengaturan V-Sync. Hasil render tersimpan di [galeri B](../mockup/b.html). Empat tautan galeri diuji di Chromium pada 844 × 390. Belum ada pengukuran FPS di ponsel, uji input sentuh fisik atau penilaian suara lewat pengeras suara.

## Revisi glass

Uji memeriksa material grey dan black, batas teks quest, sepuluh kartu upgrade, pratinjau ikon, status maksimal setelah pembelian, dan syarat membuka tang. Skenario tambahan melepas dua sekrup dan menggunakan tang berlapis karet untuk mengangkat muka jam. Durasi diperiksa terhadap waktu kerja tangan.

Untuk membuat ulang berkas fokus, papan, upgrade dan detail, jalankan `godot --audio-driver Dummy --script res://tests/render.gd` dari akar repo pada layar grafis. Perintah ini menimpa empat PNG di folder mockup. Uji headless tidak menilai kualitas blur.
