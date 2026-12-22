# PixelDay · Struktur proyek, branch GitHub dan pembagian frontend

**Rencana untuk dua anggota.** Mulai dari frontend Flutter yang bisa didemokan tanpa jaringan. Setelah alur lengkap berjalan dengan data fiktif, integrasikan REST. Pembagian FE01–FE12 hanya mencakup frontend. [PRD.md](PRD.md) menjadi acuan perilaku dan uji penerimaan akhir.

## Skema branch

Gunakan **tiga branch permanen**. Ridwan bekerja di `ridwan` (FE01–FE06), Radit di `radit` (FE07–FE12). `main` menyimpan hasil integrasi yang bisa dijalankan setelah kerangka Flutter tersedia.

Satu anggota mengerjakan satu tiket aktif. Buka pull request (PR) dari branch pribadi ke `main` untuk setiap bagian yang siap diuji. Tunggu PR digabung sebelum mendorong tiket berikutnya karena commit baru pada branch yang sama ikut masuk ke PR terbuka. Setelah merge, pertahankan branch pribadi dan sinkronkan dari `main`.

### Urutan pengerjaan dan integrasi

| Urutan | Ridwan | Radit | Hasil setelah PR digabung ke `main` |
|---|---|---|---|
| 1. Fondasi | FE01: kerangka Android, tema dan rute | FE09a: model, kontrak dan seed | Hanya Ridwan membuat proyek Flutter. Radit menyiapkan model secara paralel. Gabungkan FE01 dahulu, lalu FE09a. |
| 2. Data lokal | FE02: login dan sesi simulasi | FE09b: store dan CRUD di memori | Dua akun fiktif, data terpisah. |
| 3. Komponen | FE04: detail dan dialog | FE10: palet, legenda dan widget | Kedua anggota mengambil fondasi dari `main` sebelum menguji kalender dan editor. |
| 4. Alur inti | FE03: kalender dan navigasi | FE08: editor tambah dan ubah | Ketuk tanggal → tambah → detail → ubah → hapus. |
| 5. Pelengkap | FE05: profil dan identitas tim | FE07: statistik, lalu FE11: Tentang | Profil memasok nama ke Tentang; grafik dan kalender membaca sumber yang sama. |
| 6. Integrasi UI | FE01 lanjutan: hubungkan rute dan Provider | Periksa editor dan statistik | Semua layar terhubung, demo dengan seed dapat diulang tanpa konfigurasi layanan. |
| 7. Regresi | FE06: sesi, navigasi dan kalender | FE12: jurnal, editor dan statistik | Jalankan [uji integrasi](#pengujian-frontend) pada commit `main` yang sama. |

Mulai tiket berikutnya setelah prasyaratnya masuk `main`, tanpa harus menunggu seluruh baris selesai. Ridwan memasang rute yang sudah tersedia secara bertahap di PR miliknya agar alur inti bisa didemokan sebelum langkah 6. Bila fitur perlu perubahan kontrak, gabungkan PR kecil milik pemilik kontrak lebih dahulu. Lihat [langkah GitHub](#github-dan-serah-terima) untuk contoh perintah.

## Sebelum memulai tugas

1. Periksa persetujuan perubahan tema. PDF A dan K (hlm. 1 dan 5) mewajibkan persetujuan dosen sebelum implementasi. Jadwal pengajuan semula 15–18 Desember sudah lewat. Ajukan judul PixelDay dan catat tanggapan dosen sebelum menulis aplikasi. Jangan menganggap judul lama mencakup tema baru.
2. Baca [AGENTS.md](AGENTS.md) dan PRD. Cocokkan pemilik, ID tugas, area berkas, dependensi dan hasil uji. Semua jalur diukur dari root repo Flutter PixelDay. Jangan mengerjakan proyek praktikum atau menimpa perubahan lokal milik pasangan.
3. Periksa `git status --short --branch`, issue dan kode yang nyata. Bila hanya diminta menjelaskan atau meninjau, jangan mengimplementasikan fitur. Saat ID jelas, tangani tiket itu saja. Bila permintaan ambigu memengaruhi pemilik, klarifikasi terlebih dahulu.
4. Mulai dari satu skenario pengguna. Tulis uji yang relevan, pastikan gagal karena fitur belum tersedia, kerjakan perubahan terkecil, jalankan kembali uji terkait lalu cek integrasi. Laporkan hal yang belum bisa diuji dan alasannya.
5. Catat status dan bukti di issue masing-masing agar dua branch tidak menyunting checklist bersama. Penggunaan AI mengikuti PDF I, hlm. 4 untuk belajar dan debugging. Setiap anggota memahami dan dapat menjelaskan kode yang diajukan atas namanya.

**Contoh permintaan untuk AI**

> Saya Ridwan. Baca AGENTS.md, PRD.md dan PEMBAGIAN-TUGAS.md. Bantu saya mengerjakan FE03 memakai fixture FE09a. Uji 29 Februari 2024, tanggal mendatang dan pemetaan warna. Jelaskan alur dari ketukan tanggal sampai halaman tujuan.

> Saya Radit. Bantu saya mengerjakan FE09a saja. Susun kontrak JournalEntry dan JournalDraft sesuai PRD, fixture lima entri Desember serta data seri November. Tunjukkan cara Ridwan memakainya tanpa menunggu backend Go.

## Struktur proyek Flutter

Gunakan root repo sebagai root Flutter agar `pubspec.yaml`, `lib/` dan `android/` sejajar dengan `docs/`. Ini rancangan jalur, bukan daftar berkas yang sudah tersedia.

```text
PixelDay/
├── README.md
├── docs/                         # PRD, panduan kerja dan tiket
├── android/
├── assets/team/
├── lib/
│   ├── main_mock.dart            # peluncur demo lokal
│   ├── main.dart                 # peluncur rilis REST, tahap kedua
│   ├── app/                      # tema, rute, Provider, bulan aktif
│   ├── contracts/                # model dan antarmuka jurnal
│   ├── mock/                     # data awal dan simulasi layanan
│   ├── features/
│   │   ├── auth/                 # sesi, kontrak login dan form
│   │   ├── journal/              # JournalStore
│   │   ├── calendar/
│   │   ├── detail/
│   │   ├── editor/
│   │   ├── stats/
│   │   ├── profile/
│   │   └── about/
│   └── shared/                   # mood, dates, feedback, dialogs
├── test/                         # cerminkan jalur fitur di lib/
├── pubspec.yaml
├── pubspec.lock
├── .gitignore
└── .env.example                  # nama variabel saja
```

### Batas kepemilikan berkas

| Pemilik | Area yang ditangani | Cara pasangan menggunakannya |
|---|---|---|
| Ridwan | `lib/main_mock.dart`, `lib/app/`, platform Android, pubspec dan lockfile, tema serta aset anggota. | Ajukan kebutuhan rute, dependensi atau aset lewat issue kecil. Hanya Ridwan merakit layar di app. |
| Radit | `lib/contracts/`, `lib/features/journal/`, `lib/mock/{journal_seed,mock_journal_gateway}.dart`. | Gunakan kontrak store. Jangan membuat model jurnal atau sumber data kedua di Kalender. |
| Ridwan | `lib/mock/mock_auth_gateway.dart` dan kontrak login di `lib/features/auth/`. | Gunakan ID akun fiktif yang disepakati dengan FE09a. |
| Ridwan | auth, calendar, detail, profile, shared/dialogs. | Dialog konfirmasi mengembalikan Future<bool>. Bila dialog ditutup, hasil false. Gunakan callback sampai dialog siap. |
| Radit | stats, editor, about, shared/mood, shared/dates dan shared/feedback. | Gunakan MoodStyle, MoodLegend, MonthPicker, StatePanel dan AsyncButton yang sama. Hindari menyalin palet. |

**Antarmuka bersama.** Ikuti tanda tangan pada PRD. FE09a menerbitkan `JournalGateway` dengan `Future<List<JournalEntry>> listYear(int year)`, `Future<JournalEntry> create(JournalDraft draft)`, `Future<JournalEntry> update(String id, JournalDraft draft)` dan `Future<String> remove(String id)`. FE09b membungkus hasil dalam MutationResult di store. FE01 menghubungkan perubahan sesi ke clear(), memasang pemilih bulan dan callback navigasi. FE05 memasok nama tim melalui app untuk FE11.

## Tahap 1 · Frontend dengan seed dan mock

**Seed** adalah data awal fiktif. **Mock** meniru respons layanan agar tombol Simpan, Ubah dan Hapus benar-benar mengubah tampilan selama demo. `main_mock.dart` memasang implementasi melalui Provider. Widget hanya memakai controller dan store, tanpa memeriksa mode aplikasi.

```text
Login → SessionController → AuthGateway → MockAuthGateway
Kalender, Detail, Editor, Statistik → JournalStore → JournalGateway → MockJournalGateway
                                                                        ↑
                                                             journal_seed.dart
```

1. Gunakan tanggal acuan **21 Desember 2026** untuk demo dan uji. Akun `demo-a` berisi lima entri Desember serta tiga entri November sesuai [contoh PRD](PRD.md#statistik-dan-filter-tanggal). Akun `demo-b` kosong. Kedua anggota memakai seed yang sama, termasuk dalam tes.
2. Salin seed sekali saat mock dimulai, pisahkan data per akun dan gunakan ID stabil. Baca ulang dari salinan aktif setelah mutasi. Jangan memuat ulang seed setiap berpindah tab atau bulan. Satu entri per akun per tanggal lokal; bentrok ditolak tanpa menimpa cerita.
3. Simulasikan login sukses, kredensial salah, koneksi gagal, respons lambat dan gagal muat setelah simpan. Saat logout kosongkan store, draf dan filter. Untuk uji buka ulang, simpan hanya ID sesi simulasi terpisah dari sesi rilis. Data jurnal mock kembali ke seed setelah proses dimulai ulang.
4. **Uji bersama:** mulai dengan 5 hari dan Senang 2/5. Tambah Marah pada 4 Desember → 6 hari. Ubah menjadi Senang → 3/6 (50%). Hapus → kembali 5 hari. Filter 2–5 Desember → statistik 3 hari, kalender tetap 5. Masuk akun kedua → kosong.

### Pengujian frontend

**Uji mandiri di branch pribadi.** Ambil prasyarat yang sudah masuk `main`. Setiap tes memakai salinan seed baru. Kalian tidak perlu mengambil branch pasangan atau menunggu semua layar selesai. Contoh: Ridwan bisa menguji tanggal yang dikirim ke `openEditor` memakai callback uji; Radit bisa membuka editor langsung dengan tanggal yang sama.

| Pemilik | Yang diuji sendiri | Yang disimulasikan saat fitur pasangan belum tersedia |
|---|---|---|
| Ridwan · `ridwan` | Validasi login, pemulihan sesi, batas tanggal, warna piksel, detail, konfirmasi hapus dan profil. | Gunakan seed untuk mengisi kalender, rekam ID dan tanggal tujuan navigasi, serta periksa panggilan `remove` setelah konfirmasi. |
| Radit · `radit` | CRUD lokal, validasi enam field, bentrok tanggal, grafik, filter, emoji dan Tentang. | Masukkan akun dan tanggal uji ke store, berikan callback pengganti navigasi dan nama tim fiktif pada widget Tentang. |

**Uji integrasi FE06 + FE12.** Setelah rute terkait terhubung di `main`, jalankan `flutter run -t lib/main_mock.dart` di perangkat masing-masing. Ulangi langkah yang sama dari seed awal. Catat commit, akun, langkah, hasil aktual dan bukti di issue. Pemilik modul memperbaiki kegagalan di branch pribadinya.

| Skenario | Ridwan memeriksa | Radit memeriksa |
|---|---|---|
| Tambah 4 Desember, lalu ubah Marah → Senang | Kalender membuka editor pada tanggal benar, piksel merah menjadi hijau, detail menampilkan enam field. | ID tetap, total 6 hari, Senang 3/6. |
| Batalkan hapus, lalu konfirmasi | Batal mempertahankan detail; konfirmasi mengosongkan tanggal 4. | Total tetap 6 saat batal lalu kembali 5. Filter 2–5 Desember menghasilkan 3 tanpa mengubah kalender. |
| Logout saat pemuatan tertunda, lalu masuk `demo-b` | Tombol kembali tidak membuka halaman privat, kalender kosong. | Store, draf dan filter bersih; respons akun lama diabaikan. |
| Profil → Tentang → kembali | Nama, NPM, foto dan navigasi profil benar. | Nama pembuat cocok dengan Profil, versi dan tujuan terbaca. |

## Tahap 2 · Integrasi REST setelah demo frontend

Pembagian tiket FE01–FE12 hanya untuk frontend. Setelah demo di atas lulus, siapkan backend Go untuk autentikasi, sesi dan CRUD jurnal dengan MongoDB. Gunakan `main.dart` untuk memasang implementasi `AuthGateway` dan `JournalGateway` berbasis Dio sesuai [kontrak REST](PRD.md#kontrak-rest-dan-sesi). Pertahankan antarmuka, aturan validasi dan widget. Peluncur rilis tidak mengimpor `lib/mock/` dan tidak beralih ke mock ketika jaringan gagal.

PDF B dan J menilai **CRUD API serta login, sesi dan logout**. Sebelum rilis, ulangi alur dengan akun uji nyata di Android. Pastikan data bertahan setelah aplikasi dibuka ulang, sesi pulih, mutasi diikuti refresh dan akun lain tidak dapat membaca, mengubah, atau menghapus jurnal. Uji juga jaringan terputus.

## Beban frontend

**Ridwan 25 jam atau 50%. Radit 25 jam atau 50%.** Masing-masing memegang 11 jam pekerjaan sulit, 12 jam sedang, dan 2 jam ringan. Bobot tiket adalah jam dibagi 50 jam. Penilaian dosen tidak mencantumkan persentase resmi. Periksa jam aktual pada setiap progres. Bila perkiraan berbeda lebih dari dua jam, alihkan satu komponen frontend utuh berikut pengujiannya setelah koordinasi.

| ID | Anggota | Halaman/Fitur | Komponen | Detail Pekerjaan Frontend | Tingkat Kesulitan | Estimasi Waktu | Bobot Pekerjaan | Kriteria Selesai |
|---|---|---|---|---|---|---:|---:|---|
| FE01 | Ridwan | Kerangka dan navigasi | AppShell, PeriodController | Siapkan proyek Flutter Android khusus PixelDay, tema pastel, tiga tab dan injeksi dependensi. Jangan membuat ulang jika sudah ada. | Sedang | 3 jam | 6% | Satu titik masuk, bulan konsisten antartab, dan tombol kembali tidak membuka halaman privat setelah logout. |
| FE02 | Ridwan | Login dan sesi | SessionController, SessionGate | Validasi email dan sandi. Uji tiga hasil login dengan MockAuthGateway. Tampilkan pesan dan kunci tombol saat menunggu. | Tinggi | 5 jam | 10% | Sesi simulasi dipulihkan saat buka ulang. Batal keluar aman dan data privat tidak pernah berpindah akun. |
| FE03 | Ridwan | Kalender bulanan dan tahunan | DayPixel, MonthGrid, YearGrid | Hitung offset hari Senin, banyak hari per bulan, tahun kabisat dan hari ini dari tanggal lokal yang bisa dikontrol pada uji. | Tinggi | 6 jam | 12% | Grid dan legenda benar, hari kosong bisa diisi, piksel berubah dari store dan tidak ada tanggal fiktif yang dapat diketuk. |
| FE04 | Ridwan | Detail dan hapus | JournalDetail, ConfirmDialog | Baca entri berdasarkan ID. Tampilkan seluruh enam nilai. Hubungkan Ubah ke editor dengan ID dan tanggal. | Sedang | 4 jam | 8% | Hapus terakhir mengosongkan kalender dan statistik. Batal atau gagal tidak menampilkan sukses palsu. |
| FE05 | Ridwan | Profil anggota | MemberCard | Gunakan foto lokal, nama lengkap, NPM dan peran asli kedua anggota setelah diverifikasi. Hindari data pribadi rekaan di build rilis. | Rendah | 2 jam | 4% | Dua identitas lengkap dapat dibaca pada lebar 320 dp dengan teks diperbesar. |
| FE06 | Ridwan | Regresi kalender dan sesi | Regresi sesi dan kalender | Uji hari berganti saat aplikasi kembali aktif, 29 Februari, tanggal hari ini dan pengubahan tanggal lintas tahun. | Sedang | 5 jam | 10% | Bukti hasil uji tersedia bersama PR. Regresi di luar wilayah Ridwan memiliki langkah reproduksi untuk Radit. |
| FE07 | Radit | Grafik, statistik dan filter | MoodBars, Summary, filter | Tulis summarize dari data contoh PRD. Hitung kelima mood, total dan seluruh label yang seri tanpa membagi dengan nol. | Sedang | 4 jam | 8% | Hasil sesuai fixture, lima batang menjumlah ke total hari dan filter tidak menyembunyikan piksel di Kalender. |
| FE08 | Radit | Editor jurnal dan emoji | MoodPicker, EnergyPicker | Gunakan satu form tambah dan edit untuk enam field. Tolak teks spasi, energi di luar 1–5 dan tanggal mendatang. | Tinggi | 6 jam | 12% | Enam field dapat diubah. Pindah tanggal mempertahankan ID. Bentrok tidak menimpa cerita atau membuang draf. |
| FE09 | Radit | Kontrak dan sinkronisasi jurnal | JournalStore, JournalGateway | FE09a: model, kontrak dan seed bersama. FE09b: CRUD di memori dan simulasi kegagalan. | Tinggi | 5 jam | 10% | Satu sumber data memperbarui kalender, detail dan grafik. Tidak ada pencampuran akun, tahun atau duplikasi. |
| FE10 | Radit | Komponen bersama dan palet | MoodStyle, MonthPicker | Tetapkan lima kode, warna, label, penanda dan emoji dalam MoodStyle. Gunakan satu urutan di seluruh tampilan. | Sedang | 3 jam | 6% | Kalender, grafik dan editor menyajikan mood dengan arti yang sama serta kondisi tunggu yang konsisten. |
| FE11 | Radit | Tentang PixelDay | AboutPage | Tampilkan deskripsi jurnal piksel, tujuan, versi rilis dan pembuat dari parameter lapisan aplikasi. | Rendah | 2 jam | 4% | Versi dan tim cocok dengan APK serta seluruh informasi dapat dibaca. |
| FE12 | Radit | Regresi jurnal dan statistik | Uji editor dan agregasi | Simulasikan konflik tanggal, timeout, gagal muat setelah simpan dan bulan kosong. | Sedang | 5 jam | 10% | Bukti uji mock tersedia; pengujian jaringan nyata menunggu tahap 2. |

## Kartu kerja FE01–FE12

Tanggal adalah target. Gunakan prasyarat sebagai acuan urutan merge. Pada tahap 1, uji U dan N menggunakan simulasi sebatas yang dapat dibuktikan dengan mock. Tandai hasilnya sebagai simulasi; ulangi pengujian rilis pada tahap 2.

### FE01 · Kerangka dan navigasi · Ridwan

**21–22 Des** · 3 jam · 6% · Sedang · `ridwan`

- **Prasyarat** — Fondasi
- **Area** — `lib/main_mock.dart, lib/app/{shell,routes,theme,period_controller}.dart, pubspec.yaml, pubspec.lock, android/, .gitignore, .env.example`
- **Uji** — U02, U09 · `flutter test test/app/shell_test.dart`

- [ ] Siapkan proyek Flutter Android khusus PixelDay, tema pastel, tiga tab dan injeksi dependensi. Jangan membuat ulang jika sudah ada.
- [ ] Siapkan peluncur mock, kontrol bulan bersama dan callback openEditor, openDetail serta openAbout. Gunakan halaman sementara untuk modul yang belum masuk tanpa mengimpor berkas dari branch lain.
- [ ] Periksa perpindahan Statistik–Kalender, pengaturan bulan, tombol kembali dan teks besar. Pasang layar akhir melalui PR integrasi kecil setelah modul tersedia.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Satu titik masuk, bulan konsisten antartab, dan tombol kembali tidak membuka halaman privat setelah logout.

### FE02 · Login dan sesi · Ridwan

**21–26 Des** · 5 jam · 10% · Tinggi · `ridwan`

- **Prasyarat** — FE01
- **Area** — `lib/features/auth/{session_controller,auth_gateway,session_storage,login_page,session_gate}.dart, lib/mock/mock_auth_gateway.dart`
- **Uji** — U01, U02 · `flutter test test/features/auth/session_test.dart`

- [ ] Validasi email dan sandi. Uji tiga hasil login melalui mock. Tampilkan pesan dan kunci tombol saat menunggu.
- [ ] Implementasikan restore, signIn dan signOut untuk sesi simulasi. Jangan mencetak kredensial, isi jurnal atau token.
- [ ] Hubungkan konfirmasi keluar melalui callback. Bersihkan JournalStore, draf, filter dan rute. Uji pergantian akun saat request lama belum selesai.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Sesi dipulihkan saat buka ulang. Batal keluar aman dan data privat tidak pernah berpindah akun.

### FE03 · Kalender bulanan dan tahunan · Ridwan

**23–28 Des** · 6 jam · 12% · Tinggi · `ridwan`

- **Prasyarat** — FE01, FE09b, FE10
- **Area** — `lib/features/calendar/{calendar_page,month_grid,day_pixel,year_grid,calendar_math}.dart`
- **Uji** — U03, U07 · `flutter test test/features/calendar/calendar_test.dart`

- [ ] Hitung offset hari Senin, banyak hari per bulan, tahun kabisat dan hari ini dari tanggal lokal yang bisa dikontrol pada uji.
- [ ] Bangun tampilan Bulan dan Tahun dengan 12 baris, 31 kolom, legenda bersama dan penanda nonwarna. Nonaktifkan tanggal mendatang.
- [ ] Hubungkan ketukan tanggal ke editor atau detail berdasarkan ID. Uji Februari 2024, April, Desember 2026 dan navigasi melintasi tahun.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Grid dan legenda benar, hari kosong bisa diisi, piksel berubah dari store dan tidak ada tanggal fiktif yang dapat diketuk.

### FE04 · Detail dan hapus · Ridwan

**23–26 Des** · 4 jam · 8% · Sedang · `ridwan`

- **Prasyarat** — FE01, FE09b
- **Area** — `lib/features/detail/journal_detail.dart, lib/shared/dialogs/confirm_dialog.dart`
- **Uji** — U05, U06 · `flutter test test/features/detail/detail_test.dart`

- [ ] Baca entri berdasarkan ID. Tampilkan seluruh enam nilai. Hubungkan Ubah ke editor dengan ID dan tanggal.
- [ ] Buat dialog bersama dengan hasil boolean untuk hapus, buang draf dan logout. Tutup dialog tanpa pilihan berarti batal.
- [ ] Uji tidak ada DELETE saat batal dan tepat satu ID saat konfirmasi. Tangani ID hilang, akses ditolak dan penyegaran gagal.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Hapus terakhir mengosongkan kalender dan statistik. Batal atau gagal tidak menampilkan sukses palsu.

### FE05 · Profil anggota · Ridwan

**29–30 Des** · 2 jam · 4% · Rendah · `ridwan`

- **Prasyarat** — FE01, FE02
- **Area** — `lib/features/profile/{profile_page,member_card,team_data}.dart, assets/team/, pubspec.yaml`
- **Uji** — U02, U10 · `flutter test test/features/profile/profile_test.dart`

- [ ] Gunakan foto lokal, nama lengkap, NPM dan peran asli kedua anggota setelah diverifikasi. Hindari data pribadi rekaan di build rilis.
- [ ] Kirim nama tim ke Tentang melalui lapisan app. Pasang tombol Tentang dan konfirmasi Keluar.
- [ ] Uji nama panjang, gambar lokal, tombol kembali dan batal keluar.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Dua identitas lengkap dapat dibaca pada lebar 320 dp dengan teks diperbesar.

### FE06 · Regresi kalender dan sesi · Ridwan

**30 Des–2 Jan** · 5 jam · 10% · Sedang · `ridwan`

- **Prasyarat** — FE01–FE05, build gabungan
- **Area** — `test/features/{auth,calendar,profile,detail}/ dan modul milik Ridwan`
- **Uji** — U01–U07, U09, U10 · `flutter test test/features/calendar/calendar_regression_test.dart`

- [ ] Uji hari berganti saat aplikasi kembali aktif, 29 Februari, tanggal hari ini dan pengubahan tanggal lintas tahun.
- [ ] Mulai GET lambat sebelum keluar. Buka akun kedua dan cek bahwa respons lama tidak mengisi kalender baru.
- [ ] Ulangi alur masuk, tambah, ubah, hapus dan keluar pada build mock Android. Catat hasil simulasi N04 dan N05. N01 memerlukan APK release tahap 2.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Bukti hasil uji tersedia bersama PR. Regresi di luar wilayah Ridwan memiliki langkah reproduksi untuk Radit.

### FE07 · Grafik, statistik dan filter · Radit

**23–28 Des** · 4 jam · 8% · Sedang · `radit`

- **Prasyarat** — FE01, FE09b, FE10
- **Area** — `lib/features/stats/{stats_page,summary,mood_bars,date_range_filter}.dart`
- **Uji** — U08, U11 · `flutter test test/features/stats/summary_test.dart`

- [ ] Tulis summarize dari data contoh PRD. Hitung kelima mood, total dan seluruh label yang seri tanpa membagi dengan nol.
- [ ] Buat grafik batang berlabel, pilihan bulan dari FE01, daftar tanggal dan aksi buka detail berdasarkan ID.
- [ ] Implementasikan rentang inklusif satu bulan serta Reset. Periksa 2–5 Desember, 4 Desember, rentang terbalik dan perubahan bulan.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Hasil sesuai fixture, lima batang menjumlah ke total hari dan filter tidak menyembunyikan piksel di Kalender.

### FE08 · Editor jurnal dan emoji · Radit

**23–28 Des** · 6 jam · 12% · Tinggi · `radit`

- **Prasyarat** — FE09b, FE10
- **Area** — `lib/features/editor/{editor_page,journal_form,mood_picker,energy_picker,validators}.dart`
- **Uji** — U04, U05, U09, U12 · `flutter test test/features/editor/editor_test.dart`

- [ ] Gunakan satu form tambah dan edit untuk enam field. Tolak teks spasi, energi di luar 1–5 dan tanggal mendatang.
- [ ] Hubungkan pemilihan emoji, status terpilih, transisi ringan dan mode gerak terbatas. Simpan perubahan sebagai draf terpisah.
- [ ] Cegah kirim ganda. Tangani konflik tanggal, pembatalan draf, hasil simpan belum pasti dan refresh gagal. Pastikan keyboard tidak menutupi aksi.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Enam field dapat diubah. Pindah tanggal mempertahankan ID. Bentrok tidak menimpa cerita atau membuang draf.

### FE09 · Kontrak dan sinkronisasi jurnal · Radit

**21–25 Des** · 5 jam total · 10% · Tinggi · `radit` · dua PR berurutan: FE09a lalu FE09b

- **Prasyarat** — Fondasi, FE01 untuk integrasi
- **Area** — `lib/contracts/{journal_entry,journal_draft,journal_gateway,mutation_result}.dart, lib/features/journal/journal_store.dart, lib/mock/{journal_seed,mock_journal_gateway}.dart`
- **Uji** — U02–U06, U08 · `flutter test test/features/journal/store_test.dart`

- [ ] FE09a. Buat model, kontrak publik, serialisasi JSON dan fixture contoh PRD. Buka PR kontrak lebih awal agar kedua anggota bisa memakai data yang sama.
- [ ] FE09b. Setelah FE09a masuk ke main, implementasikan JournalStore dan MockJournalGateway. Simulasikan pembacaan per tahun dan tiga mutasi. Bedakan synced, savedNeedsRefresh, rejected dan unknown.
- [ ] Cegah respons usang dan data parsial. Periksa revisi dua tahun saat tanggal berpindah. Uji retry GET setelah POST terkonfirmasi tanpa POST ulang.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Satu sumber data memperbarui kalender, detail dan grafik. Tidak ada pencampuran akun, tahun atau duplikasi.

### FE10 · Komponen bersama dan palet · Radit

**23–25 Des** · 3 jam · 6% · Sedang · `radit`

- **Prasyarat** — FE01 untuk tema
- **Area** — `lib/shared/{mood/mood_style,mood/mood_legend,dates/month_picker,feedback/state_panel,feedback/async_button}.dart`
- **Uji** — U03, U08, U09, U12 · `flutter test test/shared/mood_test.dart`

- [ ] Tetapkan lima kode, warna, label, penanda dan emoji dalam MoodStyle. Gunakan satu urutan di seluruh tampilan.
- [ ] Sediakan MonthPicker, StatePanel dan AsyncButton dengan callback. Cegah bulan mendatang serta aksi ganda.
- [ ] Periksa label pembaca layar dan kontras. Kirim kontrak widget untuk dipakai Ridwan tanpa menyunting halamannya.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Kalender, grafik dan editor menyajikan mood dengan arti yang sama serta kondisi tunggu yang konsisten.

### FE11 · Tentang PixelDay · Radit

**29–30 Des** · 2 jam · 4% · Rendah · `radit`

- **Prasyarat** — FE01, data dari FE05
- **Area** — `lib/features/about/about_page.dart`
- **Uji** — U10 · `flutter test test/features/about/about_test.dart`

- [ ] Tampilkan deskripsi jurnal piksel, tujuan, versi rilis dan pembuat dari parameter lapisan aplikasi.
- [ ] Jelaskan cara membaca legenda dan membuka hari. Hindari menampilkan fitur yang belum dirilis.
- [ ] Uji scroll pada layar kecil dan kembali ke Profil tanpa mengubah sesi.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Versi dan tim cocok dengan APK serta seluruh informasi dapat dibaca.

### FE12 · Regresi jurnal dan statistik · Radit

**30 Des–2 Jan** · 5 jam · 10% · Sedang · `radit`

- **Prasyarat** — FE07–FE11, build gabungan
- **Area** — `test/features/{journal,stats,editor,about}/ dan modul milik Radit`
- **Uji** — U02, U04–U06, U08–U12 · `flutter test test/features/journal/sync_regression_test.dart`

- [ ] Atur mock untuk menyimulasikan konflik tanggal, timeout saat simpan dan gagal muat setelah sukses. Uji bulan kosong.
- [ ] Buktikan perpindahan entri dari Desember ke November memperbarui kedua grafik saat dikunjungi dan tidak merusak entri lain.
- [ ] Ukur perpindahan bulan dengan 366 entri, ulangi alur editor pada keyboard aktif dan cek pemulihan setelah kegagalan simulasi.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Bukti simulasi N02, N03 dan N05 tersedia. Catat pengujian jaringan dan dua perangkat untuk tahap 2.

## Jadwal revisi per 21 Desember

| Waktu | Sasaran untuk dua anggota | Jam frontend per orang |
|---|---|---:|
| 21–22 Des · Progres 1 pada 22 Des | Konfirmasi judul, tunjukkan rancangan kalender, skema dan pembagian. Bila persetujuan sudah ada, mulai fondasi. Laporkan keadaan nyata termasuk pekerjaan yang belum berjalan. | 3 |
| 23–25 Des | Login simulasi, seed, store lokal, detail dan komponen bersama. | 6 |
| 26–28 Des | Kalender, editor, CRUD lokal, tampilan setahun, grafik dan filter. | 7 |
| 29 Des · Progres 2 | Demo alur inti dengan mock. Tunjukkan satu kegagalan dan pemulihannya. | 1 |
| 30–31 Des | Lengkapi Profil dan Tentang, gabungkan UI dan uji regresi mock. Setelah lulus, mulai integrasi REST. | 4 |
| 1–2 Jan 2027 | Verifikasi REST dan APK Android, uji ulang, perbaikan, video, laporan dan arsip. | 4 |
| 3 Jan 2027 | Target unggah 16.00 WIB, batas resmi Edlink pukul 20.00 WIB. Terlambat mengurangi nilai. | 0 |
| 5 Jan 2027 | Demo langsung dan tanya jawab individu. | — |

**Kapasitas.** Estimasi 25 jam frontend dan 4,5 jam pendukung per anggota belum mencakup tahap REST. Sisakan waktu untuk integrasi dan uji APK sebelum pengumpulan. Jika waktu sempit, sederhanakan F08 lalu F07 sesuai PRD.

## Tugas pendukung terpisah

| Alokasi per orang | Ridwan | Radit |
|---|---|---|
| 0,5 jam progres | Isi kontribusi sesi dan kalender. | Isi kontribusi editor dan distribusi mood. |
| 2 jam dokumentasi | Cover, tujuan, alur, screenshot modul sendiri, README. | Teknologi, API, screenshot modul sendiri, satukan PDF. |
| 1 jam video dan latihan | Rekam alur sesi dan kalender. | Rekam form dan grafik, susun video. |
| 1 jam penyerahan | Buat APK dan unggah arsip. | Periksa isi setelah ekstraksi, akun serta tautan dari luar. |

Setiap minggu isi Lembar Progress TB dengan progres aktual, kendala, solusi, rencana dan bukti commit. Keduanya hadir, berbicara dan mengulas kode sendiri. Pekerjaan layanan, desain dan dokumentasi tidak menggantikan kontribusi frontend.
## Pemetaan rubrik dan presentasi

PDF J (hlm. 4–5) menyebut sembilan komponen tanpa bobot numerik. Tabel berikut memisahkan bukti per anggota agar masing-masing siap menjawab pertanyaan.

| Kriteria Penilaian | Bobot Nilai | Implementasi pada PixelDay | Halaman/Fitur Terkait | Penanggung Jawab | Cara Membuktikan |
|---|---|---|---|---|---|
| 1. CRUD API | Tidak tercantum | Enam field dengan refresh | Editor, detail, kalender | Radit tambah/ubah dan store, Ridwan detail/hapus | U04–U06, tutup dan buka ulang setelah mutasi. |
| 2. Login dan sesi | Tidak tercantum | Masuk, sesi, keluar | Login, Profil | Ridwan, Radit menguji clear | U01–U02, dua akun dan putus koneksi. |
| 3. UI/UX | Tidak tercantum | Tiga tab dan piksel adaptif | Kalender, grafik | Keduanya | Perlihatkan N05 dan kesamaan palet. |
| 4. Validasi dan kondisi | Tidak tercantum | Tanggal bentrok dan draf tetap ada | Editor, Login | Keduanya | U09, tombol sibuk dan pemulihan GET. |
| 5. Profil dan Tentang | Tidak tercantum | Identitas dan tujuan lengkap | Profil, Tentang | Ridwan dan Radit | U10, cocokkan nama dan versi. |
| 6. Hal baru | Tidak tercantum | Perhitungan hari, grafik, Provider dan filter | Tahun, Statistik | Keduanya | Jelaskan tahun kabisat, seri dan alasan filter inklusif. Dokumentasikan semua tambahan. |
| 7. Dokumentasi | Tidak tercantum | Template, API dan bukti tiap layar | PDF dan README | Keduanya | Cocokkan dengan APK dan uji tautan. |
| 8. Progres | Tidak tercantum | Dua laporan mingguan | Pertemuan 14 dan 15 | Keduanya | Buka PR dan Lembar Progress TB. |
| 9. Demo dan pemahaman | Tidak tercantum | Telusuri ketukan sampai UI diperbarui | Pertemuan 16 | Keduanya | Ridwan menjelaskan tanggal, Radit menjelaskan agregasi. |

**Video usulan 6 menit 30 detik.** Menit 0–1 Ridwan mendemokan login dan pemulihan sesi. Menit 1–3 Radit memperlihatkan validasi dan tambah 4 Desember. Menit 3–4 Ridwan membuka detail dan tahun. Menit 4–5 Radit mengubah mood dan membuktikan grafik 50% serta filter bila tersedia. Menit 5–6 Ridwan membatalkan lalu menyetujui hapus dan membuka Profil. Sisa 30 detik untuk Tentang, logout dan penutup. Gunakan cerita fiktif. Presentasi akhir tetap berupa demo langsung.

## GitHub dan serah terima

**Sekali di GitHub.** Undang pasangan melalui Settings → Collaborators. Jika tersedia, lindungi `main` dengan aturan wajib PR, satu persetujuan dan larangan force push. Gunakan akun serta identitas Git masing-masing agar kontribusi keduanya terlihat. Buat issue per tiket berisi pemilik, dependensi, area berkas dan kriteria selesai.

**Siapkan branch sekali.** Di GitHub, buat `ridwan` dan `radit` dari `main` jika belum tersedia. Nonaktifkan penghapusan otomatis branch setelah merge. Contoh berikut untuk Ridwan; Radit mengganti `ridwan` dengan `radit` dan menggunakan jalur berkas sesuai tiketnya.

**Setiap mulai tugas atau setelah PR digabung.** Pastikan status lokal bersih. `git switch` otomatis membuat branch lokal dari branch bernama sama di `origin` pada penggunaan pertama.

```bash
git status --short --branch
git fetch origin
git switch ridwan
git merge --ff-only origin/ridwan
git merge origin/main
```

**Sebelum membuka PR.** Setelah kerangka tersedia, jalankan dari root Flutter. Uji alur terkait di emulator atau ponsel, lalu hentikan aplikasi sebelum melanjutkan.

```bash
flutter pub get
flutter analyze
flutter test
flutter run -t lib/main_mock.dart
```

```bash
git status --short
git add lib/features/calendar test/features/calendar
git diff --cached
git commit -m "feat(calendar): tampilkan kalender piksel bulanan (FE03)"
flutter clean
git push -u origin ridwan
```

**Review dan merge.** Buka PR `ridwan` → `main` atau `radit` → `main`. Cantumkan ID tiket, tautan issue, screenshot, langkah uji, hasil aktual dan bagian yang belum diuji. Pasangan mencoba kasus utama. Setelah disetujui, gunakan **Create a merge commit** agar Git mengenali commit lama pada PR berikutnya. Kedua anggota kemudian menyinkronkan branch pribadi dari `main`.

**Jika `main` berubah saat PR berjalan:** ulangi langkah sinkronisasi di branch pribadi. Jika konflik, sepakati hasil dengan pemilik berkas, perbaiki bagian yang ditandai, lalu `git add` hanya berkas terkait dan `git merge --continue`. Jika belum yakin, gunakan `git merge --abort` selama merge masih berjalan. Ulangi pemeriksaan dan **`flutter clean` sebelum setiap push** (PDF D).

**Uji gabungan sebelum merge (opsional).** Jika kedua fitur sudah di-push tetapi belum masuk `main`, gunakan branch lokal sementara dari status bersih. Contoh untuk Ridwan:

```bash
git fetch origin
git switch -c test-integrasi origin/main --no-track
git merge origin/ridwan
git merge origin/radit
flutter pub get
flutter analyze
flutter test
flutter run -t lib/main_mock.dart
```

Lanjutkan hanya jika kedua merge berhasil. Jika terjadi konflik, hentikan merge dengan `git merge --abort` dan koordinasikan perbaikan. Setelah pengujian, kembali dengan `git switch ridwan`. Branch `test-integrasi` hanya untuk pengujian lokal; jangan push atau gabungkan hasilnya ke branch permanen. Untuk percobaan berikutnya gunakan nama lokal baru.

**Konfigurasi.** FE01 menyiapkan `.gitignore` untuk `.env`, `config.local.json`, kredensial dan build. `.env.example` mencantumkan `API_BASE_URL` tanpa nilai. Pada tahap REST, isi `API_BASE_URL` di `config.local.json`, lalu jalankan `flutter run --dart-define-from-file=config.local.json`. Mock tidak memerlukan URL. Simpan URI MongoDB dan rahasia autentikasi hanya di konfigurasi privat backend Go.

## Dokumentasi dan pengumpulan

**Wajib • PDF G, hlm. 3.** Gunakan TEMPLATE DOKUMEN TB - PEMROGRAMAN IV. PRD produk memandu pengembangan. Susun laporan akhir berdasarkan hasil aktual. Berkas template resmi belum tersedia di folder `docs/` saat penyusunan.

| Isi minimal | Bukti yang dikumpulkan sejak awal |
|---|---|
| 1. Cover | Judul disetujui, nama kelompok, nama lengkap dan NPM kedua anggota, logo ULBI. |
| 2. Pendahuluan | Latar belakang kesulitan menelusuri jurnal harian, tujuan dan ringkasan solusi. |
| 3. Anggota dan pembagian tugas | Tanggung jawab aktual, perubahan dari rencana, tautan PR atau commit tiap orang. |
| 4. Teknologi | Versi Flutter aktual, package yang dipakai, API atau backend dan perannya. |
| 5. Rancangan aplikasi | Alur pengguna atau wireframe/mockup yang sudah disesuaikan dengan hasil akhir. |
| 6. Dokumentasi API | Tabel per endpoint dengan method, URL aktual, contoh request dan response. Samarkan kredensial dan token termasuk pada contoh login. |
| 7. Output dan penjelasan | Screenshot setiap halaman dan fitur, termasuk validasi, loading, error, kosong, dialog dan tambahan. Jelaskan input, aksi dan hasil. |
| 8. Kendala dan solusi | Catatan masalah nyata dari lembar progres, perubahan yang dilakukan dan hasil uji ulang. |
| 9. Penutup | Kesimpulan berdasarkan uji, keterbatasan dan saran pengembangan yang masuk akal. |
| 10. Lampiran | Tautan GitHub dan video demo yang bisa dibuka dosen. |

### Syarat rilis internal

- [ ] U01–U10 dan N01–N05 lulus. U11–U12 lulus jika disertakan. Periksa sekali lagi setiap field, sesi, loading, error, kosong, kalender, statistik, refresh, Profil dan Tentang pada build gabungan.
- [ ] Buat APK dengan `flutter build apk --release --dart-define-from-file=config.local.json`. Pastikan izin INTERNET ada di manifest Android utama. Pasang APK pada perangkat, masuk lewat jaringan luar, jalankan CRUD dan cek akun kedua.
- [ ] Salin APK release keluar folder build **sebelum** menjalankan `flutter clean` untuk arsip. Buka ulang APK salinan dan catat versi yang diuji. Simpan laporan uji terpisah dari rencana ini.
- [ ] Seluruh fitur tambahan terjelaskan dalam dokumen dan presentasi (PDF C, hlm. 2). Tautan repo serta video teruji dan kontribusi keduanya terlihat.

### Paket Edlink • PDF H, hlm. 3–4

| Isi atau tindakan wajib | Pemeriksaan terakhir |
|---|---|
| Satu ZIP atau RAR | Gunakan pola dua anggota di bawah. Nama tanpa spasi, NPM dan nama setiap orang berurutan. |
| Folder proyek Flutter | Jalankan flutter clean sebelum kompresi. Jangan ikutkan build, .env, config.local.json atau rahasia. Sertakan .env.example kosong dan petunjuk konfigurasi. |
| Folder proyek backend | Sertakan sumber backend Go tanpa `.env` atau kredensial MongoDB. Pastikan REST API sudah di-deploy dan dapat diuji. |
| README.md | Nama dan NPM keduanya, deskripsi aplikasi, cara menjalankan, URL API, akun demo login serta tautan video. |
| APK dan laporan | Sertakan APK release yang telah diuji dan dokumentasi PDF sesuai template. |
| Video terpisah | Maksimal tujuh menit. Unggah ke YouTube atau Google Drive yang bisa diakses dosen. Cantumkan tautan di README dan dokumentasi. File video tidak masuk arsip. |

```text
TB_PemrogramanIV_NPM1_NamaLengkap1_NPM2_NamaLengkap2.zip
```

**Rekonsiliasi aturan D dan H.** Gunakan README publik tanpa sandi. Berikan konfigurasi klien yang diperlukan untuk menjalankan sumber melalui jalur privat yang disetujui tim dan dosen. Masukkan akses akun demo terbatas pada salinan README khusus arsip Edlink di luar Git. Pastikan dosen dapat menjalankan aplikasi dengan konfigurasi yang diperlukan tanpa kunci administratif. Ekstrak arsip ke folder baru, periksa isi, unggah paling lambat **3 Januari 2027 pukul 20.00 WIB** dan simpan bukti.
