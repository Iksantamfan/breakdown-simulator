# Breakdown Simulator

Prototipe bengkel 3D untuk Android lanskap dengan Godot 4 dan GDScript. Iksan memilih **B / Fokus Mesin**. Versi ini berisi satu pesanan jam weker yang bisa diulang, delapan langkah bongkar pasang, toko pengganti, papan quest dan sepuluh upgrade. Progres berlaku selama sesi berjalan.

![Tampilan langsung dari Godot](mockup/fokus.png)

## Menjalankan

1. Unduh atau klon seluruh repo. Gunakan Godot standar, diuji pada 4.7.2 dengan renderer Compatibility.
2. Di Project Manager pilih Import dan buka `project.godot`. Tunggu impor font selesai. Tekan F5 untuk menjalankan `game/bengkel.tscn`. Geometri dibuat saat scene dijalankan.
3. Pilih Obeng PH1 lalu tahan satu jari di area adegan. Setelah kamera mendekat, tetap tahan untuk memutar otomatis atau usap melingkar mengitari sekrup. Putar berlawanan arah jarum jam untuk melepas dan searah jarum jam untuk memasang. Satu putaran penuh menyelesaikan langkah manual. Lepas sebelum selesai untuk membatalkan.
4. Setelah kedua sekrup terangkat, pilih Tangan atau Tang yang sudah ditingkatkan untuk memindahkan muka jam. Gunakan PH0 pada poros. Pasang kembali dalam urutan terbalik. Setelah pesanan selesai, tahan lagi untuk memulai pesanan baru.
5. Jika alat salah, segera lepas. Beli pengganti di **Upgrade / Toko** bila rusak. Tombol yang sama menawarkan tugas sortir saat saldo kurang. Escape menutup menu.

## Kamera dan sentuhan

Geser langsung tanpa menahan untuk orbit horizontal 360 derajat dan mengatur ketinggian. Di komputer gunakan tombol kiri mouse. Ketuk nama kamera di atas untuk berpindah mode. Saat sedang menahan, gunakan jari kedua.

- **FPP** adalah tampilan awal dengan pandangan dari sisi mekanik ke meja. Saat bekerja, lihat ujung alat dan tangan dari dekat.
- **Cinematic** mengikuti gerakan komponen dengan bidang pandang yang berubah halus. Pilihan alat ditampilkan di antara aksi. Beralih ke mode lain untuk mengakses menu lengkap.
- **Third person** menampilkan mekanik dari luar. Kamera mendekat ke dudukan saat bekerja dan kembali ke sudut orbit semula.

Opsi kamera ringan di menu upgrade mengurangi jarak zoom. Rasio layar memakai expand. Area 3D mengisi layar dan posisi HUD menyesuaikan batas aman perangkat.

## Pengujian dari direktori repo

```sh
godot --headless --import
godot --headless --quit-after 60
godot --headless --fixed-fps 60 --resolution 2048x932 --script res://tests/smoke.gd
```

Uji terakhir harus mencetak `PASS: workshop smoke test` dan keluar dengan kode 0. Lihat [catatan uji](tests/BUKTI.md) dan [desain berikut batas implementasi](DESAIN.md).

## Tinjauan visual

Buka [mockup/b.html](mockup/b.html) secara lokal untuk melihat tangkapan layar Godot. Gambar lama untuk alternatif A dan C berada di folder mockup yang dikecualikan dari impor Godot. Game membangun seluruh adegan dari geometri, material dan cahaya. Font Barlow dan Barlow Condensed dari Google Fonts memakai lisensi OFL di folder assets.

Target akhir adalah 50 barang dengan tantangan masing-masing dan 5 level tempat bengkel. Revisi ini hanya mengubah pengalaman jam weker. Belum ada penyimpanan permanen atau eksplorasi bebas. APK revisi belum diuji di HP fisik.

## Kartu glass

Panel misi memuat tombol **Papan**. Kartu komponen menampilkan alat yang dibutuhkan. Ketuk **Pilih alat** untuk langsung memilihnya. Di menu **Upgrade / Toko**, angka di atas judul adalah syarat level mekanik. Level di bawah efek menunjukkan perubahan alat atau fasilitas. Tombol harga membeli upgrade sekali per sesi. Pada sepuluh kartu upgrade, gambar kiri menunjukkan versi dasar dan gambar kanan menunjukkan hasil upgrade.

Ikon obeng, tang, meja, lampu dan rak digambar untuk proyek ini. Ikon lain diadaptasi dari [Lucide](https://lucide.dev) dengan perubahan ketebalan, warna dan ukuran. Lisensi tersedia di [assets/icons/LICENSE.txt](assets/icons/LICENSE.txt).
