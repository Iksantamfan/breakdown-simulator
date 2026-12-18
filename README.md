# Breakdown Simulator

Game bongkar barang untuk Android dengan Godot 4 dan GDScript. Pemain menangani pesanan pelanggan, memilih alat, menyimpan komponen dan mengembangkan bengkel dari pekerjaan sederhana sampai modul roket.

**Tahap 0, menunggu pilihan visual Iksan.** [Dokumen desain](DESAIN.md) menjelaskan alur permainan, quest, RPG, toko, pencahayaan dan suara. Belum ada implementasi game atau APK.

## Membandingkan mockup

Buka [mockup/a.html](mockup/a.html) di browser dalam posisi lanskap. Gulir ke bawah adegan untuk membaca penjelasan dan pilih A, B atau C untuk berpindah. Simpan seluruh folder `mockup` bersama gambar dan CSS agar bisa dibuka tanpa internet.

- [A / Bengkel Balap](mockup/a.html) menampilkan nama setiap alat dan tombol bersudut lebar.
- [B / Fokus Mesin](mockup/b.html) memakai ikon bulat dan hanya memberi nama pada alat aktif.
- [C / Meja Teknisi](mockup/c.html) memakai bilah alat bernomor dan menonjolkan ukuran baut.

Jika browser membatasi file lokal, jalankan perintah berikut dari direktori utama repo dengan Python 3.

```sh
python3 -m http.server 8051 --bind 127.0.0.1
```

Buka [mockup A di server lokal](http://127.0.0.1:8051/mockup/a.html). Tekan Ctrl+C di terminal untuk menghentikan server.

Ketiga mockup memakai gambar konsep bengkel yang sama. Navigasi arah visual aktif. Kontrol alat, tombol TAHAN LEPAS dan penghitung misi masih statis.
