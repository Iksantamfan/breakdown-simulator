# Breakdown Simulator

Prototipe bengkel 3D untuk Android lanskap dengan Godot 4 dan GDScript. Iksan memilih **B / Fokus Mesin**. Versi ini berisi satu pesanan jam weker yang bisa diulang, delapan langkah bongkar pasang, toko pengganti, papan quest dan sepuluh upgrade. Progres berlaku selama sesi berjalan.

![Tampilan langsung dari Godot](mockup/fokus.png)

## Menjalankan

1. Unduh atau klon seluruh repo. Gunakan Godot standar, diuji pada 4.7.2 dengan renderer Compatibility.
2. Di Project Manager pilih Import dan buka `project.godot`. Tunggu impor font selesai. Tekan F5 untuk menjalankan `game/bengkel.tscn`. Geometri dibuat saat scene dijalankan.
3. Pilih Obeng PH1. Tahan tombol hitam di kanan bawah sampai kamera mendekat dan garis selesai terisi. Angkat jari lebih awal untuk membatalkan. Setelah dua sekrup, pilih Tangan atau Tang yang telah di-upgrade, lalu Obeng PH0. Ikuti penunjuk untuk memasang kembali dalam urutan terbalik.
4. Jika alat salah, segera lepas. Jika bagian rusak, buka **Upgrade / Toko** dan beli pengganti. Jika saldo kurang, ambil tugas sortir di tombol yang sama. Escape menutup panel. Opsi kurangi gerak tersedia di menu upgrade.

## Pengujian dari direktori repo

```sh
godot --headless --import
godot --headless --quit-after 60
godot --headless --fixed-fps 60 --script res://tests/smoke.gd
```

Uji terakhir harus mencetak `PASS: workshop smoke test` dan keluar dengan kode 0. Lihat [catatan uji](tests/BUKTI.md) dan [desain berikut batas implementasi](DESAIN.md).

## Tinjauan visual

Buka [mockup/b.html](mockup/b.html) secara lokal untuk melihat tangkapan layar Godot. Gambar lama untuk alternatif A dan C berada di folder mockup yang dikecualikan dari impor Godot. Game membangun seluruh adegan dari geometri, material dan cahaya. Font Barlow dan Barlow Condensed dari Google Fonts memakai lisensi OFL di folder assets.

Belum ada APK, penyimpanan permanen, pelanggan berjalan, eksplorasi bebas atau tujuh model berikutnya. Belum diuji di perangkat Android.

## Kartu glass

Panel misi memuat tombol **Papan**. Kartu komponen menampilkan alat yang dibutuhkan. Ketuk **Pilih alat** untuk langsung memilihnya. Di menu **Upgrade / Toko**, angka di atas judul adalah syarat level mekanik. Level di bawah efek menunjukkan perubahan alat atau fasilitas. Tombol harga membeli upgrade sekali per sesi. Pada sepuluh kartu upgrade, gambar kiri menunjukkan versi dasar dan gambar kanan menunjukkan hasil upgrade.

Ikon obeng, tang, meja, lampu dan rak digambar untuk proyek ini. Ikon lain diadaptasi dari [Lucide](https://lucide.dev) dengan perubahan ketebalan, warna dan ukuran. Lisensi tersedia di [assets/icons/LICENSE.txt](assets/icons/LICENSE.txt).
