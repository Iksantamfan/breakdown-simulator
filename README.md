# Breakdown Simulator

Game bengkel 3D untuk Android lanskap, dibuat dengan Godot 4 dan GDScript. Ada 50 barang, 103 kasus servis, lima tingkat bengkel dan tantangan final tiga ronde. Progres karier tersimpan di perangkat.

![Inspeksi pegas jam di Godot](mockup/servis-rusak.png)

## Menjalankan

1. Unduh atau klon seluruh repo. Gunakan Godot standar, diuji pada 4.7.2 dengan renderer Compatibility.
2. Di Project Manager pilih Import dan buka `project.godot`. Tunggu impor font selesai. Tekan F5 untuk menjalankan `game/bengkel.tscn`. Geometri dibuat saat scene dijalankan.
3. Baca keluhan, tekan tombol tes dan pilih dugaan. Uji pembanding opsional mencoret satu pilihan dengan biaya seperempat jatah waktu.
4. Untuk jam, pilih Obeng PH1 lalu tahan satu jari di area adegan. Setelah kamera mendekat, tetap tahan untuk memutar otomatis atau usap melingkar mengitari sekrup. Putar berlawanan arah jarum jam untuk melepas dan searah jarum jam untuk memasang. Satu putaran penuh menyelesaikan langkah manual. Lepas sebelum selesai untuk membatalkan.
5. Setelah kedua sekrup terangkat, pilih Tangan atau Tang yang sudah ditingkatkan untuk memindahkan muka jam. Gunakan PH0 pada poros. Periksa foto dan gejalanya. Koreksi dugaan bila perlu, bayar komponen dengan Sekrup, lalu pasang kembali dalam urutan terbalik.
6. Jalankan **Tes akhir** untuk menerima upah. Pilih **Order berikutnya** atau buka **Papan** untuk memilih barang.
7. Jika alat salah, segera lepas. Beli pengganti di **Upgrade / Toko** bila rusak. Tombol yang sama menawarkan tugas sortir saat saldo kurang. Escape menutup menu.

## Kamera dan sentuhan

Cubit dengan dua jari untuk zoom di ketiga mode. Geser langsung tanpa menahan untuk orbit horizontal 360 derajat dan mengatur ketinggian. Di komputer gunakan tombol kiri mouse. Ketuk nama kamera di atas untuk berpindah mode. Saat sedang menahan, gunakan jari kedua.

- **FPP** adalah tampilan awal dengan pandangan dari sisi mekanik ke meja. Saat bekerja, lihat ujung alat dan tangan dari dekat.
- **Cinematic** mengikuti gerakan komponen dengan bidang pandang yang berubah halus. Pilihan alat ditampilkan di antara aksi. Beralih ke mode lain untuk mengakses menu lengkap.
- **Third person** menampilkan mekanik dari luar. Kamera mendekat ke dudukan saat bekerja dan kembali ke sudut orbit semula.

Opsi kamera ringan di menu upgrade mengurangi jarak zoom. Rasio layar memakai expand. Area 3D mengisi layar dan posisi HUD menyesuaikan batas aman perangkat.

## Pengujian dari direktori repo

```sh
godot --headless --import
godot --headless --quit-after 60
godot --headless --fixed-fps 60 --resolution 2048x932 -s tests/smoke_catalog.gd
godot --headless --fixed-fps 60 --resolution 2048x932 -s tests/smoke_service.gd
godot --headless --fixed-fps 60 --resolution 2048x932 -s tests/smoke.gd
```

Ketiga smoke test harus mencetak PASS dan keluar dengan kode 0. [Audit, hasil uji dan 12 render](tests/SERVIS.md) menjelaskan cakupan dan batas verifikasi. [Catatan uji jam](tests/BUKTI.md) adalah arsip versi sebelumnya.

## Aset

Adegan dibuat dari geometri, material dan cahaya di Godot. Font Barlow dan Barlow Condensed memakai lisensi OFL di folder assets. Alternatif mockup lama tetap tersedia di folder mockup dan dikecualikan dari impor game.
