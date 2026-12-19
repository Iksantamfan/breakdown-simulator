# Breakdown Simulator

Game bengkel 3D untuk Android lanskap, dibuat dengan Godot 4 dan GDScript. Ada 50 barang, 103 kasus servis, lima tingkat bengkel dan tantangan final tiga ronde. Progres karier tersimpan di perangkat.

![Order pertama Pak Budi](mockup/servis-order.png)

## Menjalankan

1. Unduh atau klon seluruh repo. Gunakan Godot standar, diuji pada 4.7.2 dengan renderer Compatibility.
2. Di Project Manager pilih Import dan buka `project.godot`. Tunggu impor font selesai. Tekan F5 untuk menjalankan `game/bengkel.tscn`. Geometri dibuat saat scene dijalankan.
3. Di profil baru tekan **Tes alarm**. Amati jarum dan pilih dugaan. Tahan jam sampai muka jam dan poros terangkat. Alat berpindah sendiri selama jari tetap menempel.
4. Lepas jari saat foto pegas muncul. Koreksi dugaan bila perlu dan bayar komponen dengan Sekrup. Tahan lagi untuk merakit, lalu tekan **Tes akhir** dan **Order berikutnya**.
5. Pada order selanjutnya, ketuk tombol alat yang disarankan bila alat perlu diganti. Tahan per langkah. Untuk putaran manual, usap melingkar sesudah obeng menempel, ke kiri untuk melepas dan ke kanan untuk memasang. Lepas saat memutar untuk membatalkan. Uji pembanding opsional mencoret satu dugaan dengan biaya seperempat jatah waktu.
6. Buka **Menu** untuk melihat progres, perkakas, Papan, Skill Tree, Harian dan Upgrade / Toko. Kalau komponen rusak, beli pengganti. Sortir tersedia saat saldo kurang. Escape menutup menu.

## Kamera dan sentuhan

Cubit dengan dua jari untuk zoom di ketiga mode. Geser langsung tanpa menahan untuk orbit horizontal 360 derajat dan mengatur ketinggian. Di komputer gunakan tombol kiri mouse. Ketuk nama kamera di atas untuk berpindah mode. Saat sedang menahan, gunakan jari kedua.

- **FPP** adalah tampilan awal dengan pandangan dari sisi mekanik ke meja. Saat bekerja, lihat ujung alat dan tangan dari dekat.
- **Cinematic** mengikuti gerakan komponen dengan bidang pandang yang berubah halus. Menu tersedia di antara aksi.
- **Third person** menampilkan mekanik dari luar. Kamera mendekat ke dudukan saat bekerja dan kembali ke sudut orbit semula.

Opsi kamera ringan di menu upgrade mengurangi jarak zoom. Rasio layar memakai expand. Area 3D mengisi layar dan posisi HUD menyesuaikan batas aman perangkat.

## Pengujian dari direktori repo

```sh
godot --headless --import
godot --headless --quit-after 60
godot --headless --fixed-fps 60 --resolution 2048x932 -s tests/first_minute.gd
godot --headless --fixed-fps 60 --resolution 2048x932 -s tests/smoke_catalog.gd
godot --headless --fixed-fps 60 --resolution 2048x932 -s tests/smoke_service.gd
godot --headless --fixed-fps 60 --resolution 2048x932 -s tests/smoke.gd
```

Keempat uji harus mencetak PASS dan keluar dengan kode 0. [Audit, hasil uji dan 13 render](tests/SERVIS.md) menjelaskan cakupan dan batas verifikasi. [Catatan uji jam](tests/BUKTI.md) adalah arsip versi sebelumnya.

## Aset

Adegan dibuat dari geometri, material dan cahaya di Godot. Font Barlow dan Barlow Condensed memakai lisensi OFL di folder assets. Alternatif mockup lama tetap tersedia di folder mockup dan dikecualikan dari impor game.
