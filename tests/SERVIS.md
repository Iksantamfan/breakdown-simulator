# Bengkel servis pelanggan

## Menit pertama setelah uji HP

Pada revisi 67c51c9, statistik dan tombol bengkel berebut perhatian dengan tes pertama. Delapan gerakan jam meminta input berulang. Sekarang satu kartu mengantar ke Tes alarm. Menu menyimpan panel karier. Selama obeng bekerja hanya kamera dan penanda titik kerja yang terlihat.

Khusus jam pertama pada profil baru, dua dugaan menggantikan tiga pilihan dan uji pembanding. Kesabaran pelanggan tetap penuh sehingga bonus cepat berlaku sekalipun pemain membaca lama. Menahan jari meneruskan urutan alat sampai inspeksi atau tes akhir. Pemain tetap memilih dugaan, bisa mengoreksi dan harus membayar tindakan. Putaran manual tetap per langkah. Simpanan yang sudah pernah menyelesaikan atau gagal servis langsung memakai aturan reguler.

Pada 60 fps simulasi, delapan langkah lewat pemanggilan langsung pilih alat dan mulai, tanpa waktu baca atau sentuhan, turun dari 20,60 ke 7,78 detik. Uji terpisah [first_minute.gd](first_minute.gd) mengirim klik tombol dan dua sentuhan tahan melalui viewport. Jeda skrip total 9,6 detik mencakup waktu baca sebelum order berikutnya. Tahan buka 4,80 detik, tahan rakit 3,22 detik, tes akhir pada detik 15,75 dan order berikutnya pada 17,78. Waktu dimulai sesudah scene siap. Angka ini tidak mengukur waktu muat, pemahaman atau kecepatan orang bermain.

## Catatan audit pada ae7c50f

| Masalah yang ditemukan | Perubahan dan alasan |
|---|---|
| Pemain bisa melewati dugaan awal. Petunjuk tes menghilang saat alat dipilih. | Hasil tes tetap di kartu. Pemain mengunci satu dugaan sebelum membongkar dan baru bisa mengubahnya ketika komponen terbuka. |
| Jawaban mudah dihafal dari urutan tombol. Pemain tak punya pilihan saat ragu. | Urutan pilihan diacak. Uji pembanding sekali per order mencoret satu dugaan yang salah. Biayanya 25% jatah waktu, dibulatkan ke atas dalam detik. Waktu itu juga dihitung untuk misi cepat. |
| Cacat kecil sulit dilihat setelah komponen masuk baki. | Foto ortografis sekali saat inspeksi, dengan keterangan fisik. Kamera utama tetap bisa diorbit dan dicubit. Untuk kasus alarm mati, ujung pegas lepas terlihat langsung di mekanisme jam. |
| Tombol berikutnya hanya memeriksa indeks 0 sampai 2. Kartu konter disembunyikan selama servis. | Seluruh katalog tersedia sesuai syarat bintang, level dan bengkel. Saat gagal pemain bisa mencoba barang yang sama. Konter tersedia lewat Menu dan saat menutup order. |
| Pesanan konter yang gagal tetap memanggil fungsi pembayaran. Batas waktu konter tidak dipakai. | Order konter memakai satu penghitung waktu dan hanya memberi bonus saat tes akhir lulus. Gagal atau kehabisan waktu mengeluarkan pelanggan dari antrean. |
| Hadiah servis melewati berbagai peningkatan karier. | Perhitungan upah dan XP memakai bonus bengkel, perkakas dan skill. Kartu hasil terbaru menunjukkan neto servis dan perubahan reputasi. Saldo juga mencakup hadiah terpisah seperti barang langka dan misi sampingan. |

## Isi dan ekonomi

Sembilan kasus awal tetap ada. [Katalog](../game/service_catalog.gd) menambah dua kasus untuk setiap barang dari radio sampai teleskop. Setiap pasangan memakai tes fungsi yang sama dengan dua kemungkinan hasil abnormal. Misalnya, pada radio, putusnya suara ketika kabel digoyang dan turunnya tegangan di terminal mengarah ke dua komponen berbeda. Urutan bongkar, alat, syarat keselamatan dan tantangan khusus tetap mengikuti model barang. Tantangan final mempertahankan format tiga ronde.

Untuk 47 barang tambahan, perbaikan memakai sekitar 12% dan penggantian 24% upah dasar sebelum diskon. Tindakan mengikuti komponen yang dipilih. Upah servis cepat naik 10% bila sedikitnya 60% waktu tersisa. Bila sisa waktu di bawah 25%, upah turun 15%. Kerusakan saat bekerja mengurangi upah 40%. Faktor berlaku berturut-turut dan dibulatkan per tahap.

Koreksi diagnosis yang meleset menurunkan upah 10% dan mengurangi kenaikan reputasi satu poin hingga minimal +1. Jika komponen yang dibayar ternyata sehat, upah nol, biaya hangus dan reputasi turun satu hingga batas nol. Bonus konter dihitung terpisah. Sortir hanya tersedia saat kekurangan dana dan memberi maksimal 16 Sekrup per ketukan hingga biaya pilihan terpenuhi.

## Bukti visual

Render Godot Compatibility 1600 × 720. Adegan jam memakai profil baru. Adegan konter, teleskop dan radio memakai profil uji bengkel tingkat lima agar bagian akhir bisa ditinjau langsung.

| Tahap | Tangkapan layar |
|---|---|
| Penerimaan | [Keluhan](../mockup/servis-order.png) · [Tes awal](../mockup/servis-uji.png) · [Dugaan](../mockup/servis-diagnosis.png) |
| Pengerjaan | [Obeng](../mockup/servis-obeng.png) · [Poros](../mockup/servis-poros.png) · [Inspeksi pegas](../mockup/servis-rusak.png) · [Tes akhir](../mockup/servis-tes-akhir.png) |
| Hasil | [Dibayar](../mockup/servis-dibayar.png) · [Gagal](../mockup/servis-gagal.png) |
| Bengkel tingkat lima | [Antrean](../mockup/servis-konter.png) · [Teleskop](../mockup/servis-teleskop.png) · [Uji pembanding radio](../mockup/servis-radio.png) · [Inspeksi terminal](../mockup/servis-radio-inspeksi.png) |

Jalankan dengan display grafis untuk membuat ulang bukti.

```sh
godot --resolution 1600x720 --audio-driver Dummy --fixed-fps 60 -s tests/render_service.gd
```

## Batas verifikasi

Grafik respons adalah ilustrasi relatif berdasarkan jenis gangguan. Gerak atau cahaya saat pengujian khusus tersedia pada jam, korek, senter, radio dan kipas. Cacat lain memakai geometri bersama yang ditempatkan pada komponen terkait. Sebagian komponen kecil diwakili rakitan atau sekrup terdekat. Keterbacaan di layar fisik, suhu, performa GPU Android dan tingkat kesulitan untuk pemain baru masih perlu diuji di perangkat. Menutup aplikasi menyimpan karier, tetapi tahap bongkar yang sedang berlangsung dimulai ulang saat kembali.

## Hasil pengujian

Godot 4.7.2 di Linux, headless, 60 fps tetap, 2048 × 932. Perintah lengkap ada di [README](../README.md). Startup 60 frame dan keempat uji keluar dengan kode 0. Lihat [log pengujian](servis-hasil.txt).

- `smoke_catalog.gd` memeriksa 103 kasus unik dengan empat jalur per kasus. Tes ini mengatur fase bongkar dan pasang secara langsung. Ukuran tombol serta teks utama kartu dicek pada enam fase per kasus, total 618 tampilan.
- `smoke_service.gd` menjalankan 60 pemeriksaan pada lima order memakai tombol UI. Jam dan senter sukses, korek gagal, radio berhasil setelah koreksi, satu order konter gagal tanpa bonus.
- `smoke.gd` memeriksa servis berbayar melalui langkah 3D di seluruh 50 barang, tiga mode kamera, kontrol baut, zoom, peningkatan bengkel, antrean, tantangan final, papan skor dan pemuatan ulang save.

Uji UI memicu sinyal tombol lewat kode. Pemeriksaan sentuhan memakai input sintetis. Render menggunakan Mesa llvmpipe dengan V-Sync tidak tersedia.
