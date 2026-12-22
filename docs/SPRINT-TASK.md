# PixelDay · Sprint Task Ridwan dan Radit

Rencana kerja frontend berdasarkan [Pembagian Tugas](PEMBAGIAN-TUGAS.md) dan [kriteria penerimaan PRD](PRD.md#user-stories-dan-kriteria-penerimaan). Target pertama adalah demo Flutter Android dengan data fiktif yang berjalan tanpa jaringan. Integrasi REST API Go dan MongoDB dimulai setelah regresi demo mock lulus.

| Sprint | Target | Hasil | Ridwan (`ridwan`) | Radit (`radit`) |
|---|---|---|---:|---:|
| 1 · Fondasi dan data lokal | 21–26 Des 2026 | Kerangka, sesi mock, kontrak, store, detail, dan komponen bersama | 12 jam | 8 jam |
| 2 · Alur inti jurnal | 26–29 Des 2026 | Kalender, editor, statistik, dan demo Progres 2 | 6 jam | 10 jam |
| 3 · Profil dan integrasi UI | 29–30 Des 2026 | Profil, Tentang, dan semua layar terhubung di `main` | 2 jam | 2 jam |
| 4 · Regresi frontend | 30 Des 2026–2 Jan 2027 | Uji Android pada build mock gabungan dan bukti regresi | 5 jam | 5 jam |
| **Total frontend** | | | **25 jam (50%)** | **25 jam (50%)** |

Tanggal sprint adalah target serah terima. Pekerjaan dapat dimulai lebih awal jika prasyarat sudah masuk `main` dan PR sebelumnya sudah digabung. Estimasi mengikuti tiket asli: FE09a dan FE09b berbagi total 5 jam; FE01 lanjutan termasuk dalam FE01.

## Sprint 1 · Fondasi dan data lokal

**Target 22 Des – Progres 1:** catat tanggapan dosen atas perubahan tema, tunjukkan rancangan kalender, skema data, dan pembagian kerja. Mulai implementasi setelah tema disetujui; laporkan progres aktual.

### Ridwan · `ridwan`

- [ ] **FE01 · Kerangka dan navigasi (3 jam).** Gunakan kerangka Flutter Android yang sudah ada jika tersedia. Siapkan `main_mock.dart`, tema pastel, tiga tab, bulan aktif bersama, dan callback navigasi. Layar yang belum tersedia boleh memakai halaman sementara. **Terima:** peluncur mock berjalan dan bulan aktif tetap sama saat berpindah antara Kalender dan Statistik.
- [ ] **FE02 · Login dan sesi (5 jam; setelah FE01).** Validasi email dan sandi, simulasikan login berhasil, kredensial salah, dan koneksi gagal, serta nonaktifkan tombol saat menunggu. Pulihkan sesi mock saat aplikasi dibuka ulang; saat logout, bersihkan data privat, draf, filter, dan rute. **Terima:** batal logout mempertahankan sesi, tombol kembali tidak membuka layar privat setelah logout, dan respons tertunda dari akun lama diabaikan.
- [ ] **FE04 · Detail dan hapus (4 jam; setelah FE01 dan FE09b).** Buka detail berdasarkan ID, tampilkan enam field, teruskan ID dan tanggal saat membuka editor, dan sediakan dialog konfirmasi bersama. **Terima:** batal tidak memanggil penghapusan, konfirmasi menghapus tepat satu ID dan memperbarui Kalender serta Statistik, dan kegagalan tidak ditampilkan sebagai sukses.

### Radit · `radit`

- [ ] **FE09a · Model, kontrak, dan seed (bagian dari FE09).** Siapkan model, serialisasi JSON, `JournalGateway`, dan seed bersama: lima entri Desember dan tiga entri November untuk `demo-a`, serta `demo-b` kosong. **Terima:** kedua anggota dapat memakai model, ID akun, dan fixture yang sama. Siapkan pekerjaan ini paralel dengan FE01; gabungkan FE01 lebih dahulu.
- [ ] **FE09b · Store dan CRUD lokal (bersama FE09a: 5 jam; setelah FE09a).** Buat `JournalStore` dan `MockJournalGateway` dengan pembacaan per tahun dan mutasi tambah, ubah, serta hapus. Simulasikan kegagalan dan bedakan hasil mutasi dari hasil penyegaran data. **Terima:** data per akun tetap terpisah, tanggal ganda ditolak, dan retry setelah simpan terkonfirmasi mengulang pembacaan tanpa mengirim ulang mutasi.
- [ ] **FE10 · Komponen bersama dan palet (3 jam; setelah tema FE01).** Buat `MoodStyle`, `MoodLegend`, `MonthPicker`, `StatePanel`, dan `AsyncButton`. Serahkan antarmuka widget ke Ridwan. **Terima:** lima mood memakai pemetaan dan urutan yang sama; label dapat dibaca pembaca layar, bulan mendatang tidak bisa dipilih, dan aksi tidak terkirim dua kali.

**Serah terima:** kontrak serta seed FE09a tersedia lebih awal; FE09b dan FE10 masuk `main` sebelum Kalender, Editor, dan Statistik menggunakan keduanya. FE04 dapat memakai callback sementara sampai Editor terhubung.

## Sprint 2 · Alur inti jurnal

### Ridwan · `ridwan`

- [ ] **FE03 · Kalender bulanan dan tahunan (6 jam; setelah FE01, FE09b, dan FE10).** Buat grid bulan yang dimulai Senin, tampilan tahun 12 × 31, legenda bersama, dan aksi buka editor atau detail. **Terima:** 29 Februari 2024 sah, tanggal fiktif dan tanggal mendatang tidak dapat diketuk untuk menulis, hari kosong membuka editor dengan tanggal yang benar, dan warna piksel mengikuti store setelah mutasi.

### Radit · `radit`

- [ ] **FE08 · Editor jurnal dan emoji (6 jam; setelah FE09b dan FE10).** Buat satu form tambah dan ubah dengan enam field, validasi PRD, pemilihan emoji, energi 1–5, dan konfirmasi buang draf. **Terima:** pindah tanggal mempertahankan ID; jika bentrok, entri asli dan draf tetap utuh; tombol Simpan tidak bisa mengirim ganda; aksi tetap bisa dicapai saat keyboard terbuka.
- [ ] **FE07 · Statistik dan filter (4 jam; setelah FE01, FE09b, dan FE10; kerjakan setelah FE08 sesuai urutan PR).** Buat lima batang mood, total hari, daftar tanggal yang membuka Detail, serta filter rentang inklusif dalam satu bulan dengan Reset. **Terima:** jumlah kelima batang sama dengan total hari, semua mood yang seri ditampilkan, dan filter tidak mengubah Kalender.

### Target Progres 2 · 29 Desember

- [ ] **Ridwan:** hubungkan rute Kalender, Editor, dan Detail yang sudah tersedia; peragakan ketuk tanggal → tambah → detail → ubah → hapus.
- [ ] **Radit:** peragakan pembaruan statistik dari store yang sama dan satu kegagalan simulasi beserta pemulihannya.

Gunakan tanggal acuan **21 Desember 2026**. Pada `demo-a`, Desember mulai dari **5 hari, Senang 2/5**. Tambah **Marah pada 4 Desember** → **6 hari**; ubah menjadi **Senang** → **3/6 (50%)**; hapus → kembali **5 hari**. Dengan filter **2–5 Desember**, Statistik menampilkan **3 hari** sementara Kalender tetap **5**. `demo-b` dimulai kosong.

## Sprint 3 · Profil dan integrasi UI

### Ridwan · `ridwan`

- [ ] **FE05 · Profil anggota (2 jam; setelah FE01 dan FE02).** Tampilkan foto lokal, nama, NPM, dan peran kedua anggota yang telah diverifikasi. Pasang tombol Tentang dan Keluar, lalu teruskan nama tim ke Tentang lewat lapisan app. **Terima:** kedua identitas terbaca pada lebar 320 dp dengan teks diperbesar; membatalkan logout mempertahankan sesi.
- [ ] **FE01 lanjutan · Integrasi layar dan Provider (termasuk FE01; setelah modul terkait tersedia).** Hubungkan rute akhir, pemilih bulan, controller sesi, dan `JournalStore` bersama. **Terima:** demo dengan seed dapat diulang dari `main` tanpa konfigurasi layanan.

### Radit · `radit`

- [ ] **FE11 · Tentang PixelDay (2 jam; setelah FE01 dan data tim FE05).** Tampilkan tujuan, cara membaca legenda dan membuka hari, versi, dan nama pembuat dari lapisan app. **Terima:** nama cocok dengan Profil, versi cocok dengan build, dan tombol kembali tidak mengubah sesi.
- [ ] **Verifikasi integrasi FE07 dan FE08.** Coba membuka Detail dari Statistik, kembali tanpa perubahan, lalu lakukan mutasi. Pastikan filter dipertahankan saat kembali tanpa perubahan dan dibersihkan setelah mutasi berhasil sesuai PRD.

**Serah terima:** Ridwan merakit rute dan Provider; kedua anggota menyepakati commit `main` yang sama untuk diuji pada Sprint 4.

## Sprint 4 · Regresi frontend

### Ridwan · `ridwan`

- [ ] **FE06 · Regresi sesi dan kalender (5 jam; setelah FE01–FE05 dan build gabungan).** Ulangi login, tambah, ubah, hapus, dan logout di Android. Uji pergantian hari saat aplikasi kembali aktif, 29 Februari, hari ini, dan pindah tanggal lintas tahun. Mulai pemuatan lambat sebelum logout, lalu masuk `demo-b`. **Terima:** akun kedua tetap kosong, tombol kembali tidak membuka rute privat, dan bukti uji tersedia di issue atau PR.

### Radit · `radit`

- [ ] **FE12 · Regresi jurnal dan statistik (5 jam; setelah FE07–FE11 dan build gabungan).** Uji bentrok tanggal, timeout, gagal muat setelah simpan sukses, dan bulan kosong. Pindahkan entri dari Desember ke November dan periksa kedua grafik, ukur perpindahan bulan dengan 366 entri, dan uji editor saat keyboard aktif. **Terima:** tidak ada duplikasi atau kehilangan data, grafik kedua bulan benar, dan bukti simulasi N02, N03, serta N05 tersedia.

### Uji gabungan FE06 + FE12

- [ ] Jalankan `flutter run -t lib/main_mock.dart` pada perangkat masing-masing dari commit `main` yang sama. Ulangi skenario Progres 2 dari seed baru, termasuk batal hapus sebelum konfirmasi, logout saat pemuatan tertunda, dan Profil → Tentang → kembali.
- [ ] Catat commit, akun, langkah, hasil aktual, dan bukti di issue masing-masing. Tandai hasil mock sebagai simulasi; verifikasi jaringan nyata dan APK rilis dilakukan pada tahap REST.

## Pascasprint · REST, rilis, dan pengumpulan

- [ ] **Bersama · Setelah regresi mock lulus.** Siapkan REST API Go untuk autentikasi, sesi, dan CRUD jurnal dengan MongoDB. Hubungkan Flutter lewat Dio sesuai [kontrak REST](PRD.md#kontrak-rest-dan-sesi). Verifikasi login, pemulihan sesi, logout, CRUD, data yang bertahan setelah aplikasi dibuka ulang, pemisahan akun, dan putus jaringan pada Android. Estimasi REST di luar 25 jam frontend per orang.
- [ ] **Ridwan · Tugas pendukung (4,5 jam).** Isi progres sesi dan kalender (0,5 jam); kerjakan cover, tujuan, alur, tangkapan layar modul sendiri, dan README (2 jam); rekam sesi dan kalender (1 jam); buat APK dan unggah arsip (1 jam).
- [ ] **Radit · Tugas pendukung (4,5 jam).** Isi progres editor dan distribusi mood (0,5 jam); dokumentasikan teknologi, API, dan tangkapan layar modul sendiri serta satukan PDF (2 jam); rekam form dan grafik serta susun video (1 jam); periksa isi arsip setelah ekstraksi, akun demo, dan akses tautan (1 jam).
- [ ] **3 Januari 2027:** target unggah Edlink **16.00 WIB**, dengan batas resmi **20.00 WIB**. **5 Januari 2027:** kedua anggota mengikuti demo langsung dan tanya jawab individu.

## Kapan tiket dapat ditutup?

1. Kerjakan satu tiket aktif per orang di branch pribadi. Sinkronkan dari `main` setelah merge dan tunggu PR sebelumnya digabung sebelum mendorong tiket berikutnya. FE09a dan FE09b memakai PR terpisah dan berurutan.
2. Jalankan `flutter analyze`, `flutter test`, serta uji khusus yang tercantum pada kartu tiket. Coba skenario utama pada emulator atau ponsel dan jalankan `flutter clean` sebelum push.
3. Cantumkan ID tiket, tautan issue, langkah uji, hasil aktual, dan bukti pada PR. Setelah kriteria penerimaan terpenuhi dan pasangan menyetujui, gabungkan PR ke `main` dan perbarui status di issue masing-masing.
