# PixelDay · Panduan kerja Ridwan dan Radit

**Tujuan.** PixelDay menampilkan satu cerita dan satu warna per hari. [PRD.md](PRD.md) mendefinisikan fitur F01–F09, model, antarmuka Dart, target N01–N05 dan uji U01–U12. Dokumen ini menentukan pemilik dan cara integrasi. Semua tiket adalah rencana hingga dibuktikan oleh commit dan hasil uji.

## Sebelum memulai tugas

1. Periksa persetujuan perubahan tema. PDF A dan K (hlm. 1 dan 5) mewajibkan persetujuan dosen sebelum implementasi. Jadwal pengajuan semula 15–18 Desember sudah lewat. Ajukan judul PixelDay dan catat tanggapan dosen sebelum menulis aplikasi. Jangan menganggap judul lama mencakup tema baru.
2. Baca [AGENTS.md](AGENTS.md) dan PRD. Cocokkan pemilik, ID tugas, area berkas, dependensi dan hasil uji. Semua jalur diukur dari root repo Flutter PixelDay. Jangan mengerjakan proyek praktikum atau menimpa perubahan lokal milik pasangan.
3. Periksa `git status --short --branch`, issue dan kode yang nyata. Bila hanya diminta menjelaskan atau meninjau, jangan mengimplementasikan fitur. Saat ID jelas, tangani tiket itu saja. Bila permintaan ambigu memengaruhi pemilik, klarifikasi terlebih dahulu.
4. Mulai dari satu skenario pengguna. Tulis uji yang relevan, pastikan gagal karena fitur belum tersedia, kerjakan perubahan terkecil, jalankan kembali uji terkait lalu cek integrasi. Laporkan hal yang belum bisa diuji dan alasannya.
5. Catat status dan bukti di issue masing-masing agar dua branch tidak menyunting checklist bersama. Penggunaan AI mengikuti PDF I, hlm. 4 untuk belajar dan debugging. Setiap anggota memahami dan dapat menjelaskan kode yang diajukan atas namanya.

**Contoh permintaan untuk AI**

> Saya Ridwan. Baca AGENTS.md, PRD.md dan PEMBAGIAN-TUGAS.md. Bantu saya mengerjakan FE03 memakai fixture FE09a. Uji 29 Februari 2024, tanggal mendatang dan pemetaan warna. Jelaskan alur dari ketukan tanggal sampai halaman tujuan.

> Saya Radit. Bantu saya mengerjakan FE09a saja. Susun kontrak JournalEntry dan JournalDraft sesuai PRD, fixture lima entri Desember serta data seri November. Tunjukkan cara Ridwan memakainya tanpa menunggu Supabase.

## Batas kepemilikan berkas

| Pemilik | Area yang ditangani | Cara pasangan menggunakannya |
|---|---|---|
| Ridwan | `main.dart`, `app/`, `core/http/`, platform Android, pubspec dan lockfile, tema serta aset anggota. | Ajukan kebutuhan rute, dependensi atau aset lewat issue kecil. Hanya Ridwan merakit layar di app. |
| Radit | `lib/contracts/`, `features/journal/`, `test/fixtures/` serta `supabase/migrations/` untuk pekerjaan pendukung. | Gunakan kontrak store. Dilarang membuat model jurnal atau klien akses data kedua di Kalender. |
| Ridwan | auth, calendar, detail, profile, shared/dialogs. | Dialog konfirmasi mengembalikan Future<bool>. Bila dialog ditutup, hasil false. Gunakan callback sampai dialog siap. |
| Radit | stats, editor, about, shared/mood, shared/dates dan shared/feedback. | Gunakan MoodStyle, MoodLegend, MonthPicker, StatePanel dan AsyncButton yang sama. Hindari menyalin palet. |

**Antarmuka bersama.** Ikuti tanda tangan pada PRD. FE09a menerbitkan `JournalGateway` dengan `Future<List<JournalEntry>> listYear(int year)`, `Future<JournalEntry> create(JournalDraft draft)`, `Future<JournalEntry> update(String id, JournalDraft draft)` dan `Future<String> remove(String id)`. FE09b membungkus hasil dalam MutationResult di store. FE01 menghubungkan perubahan sesi ke clear(), memasang pemilih bulan dan callback navigasi. FE05 memasok nama tim melalui app untuk FE11.

## Urutan integrasi

| Gelombang | Ridwan | Radit | Bukti sebelum lanjut |
|---|---|---|---|
| Fondasi | FE01 kerangka, izin Android, tema dan callback. | FE09a model dan data uji. FE10 palet. | Keduanya dapat menggunakan fixture identik setelah kerangka tersedia. |
| Akses | FE02 sesi dan FE03 kalender awal. | FE09b GET dan FE10 widget. | Masuk dan lihat piksel dari akun sebenarnya. |
| Tulis dan baca | FE03 tahunan, FE04 detail dan hapus. | FE08 editor, FE09b mutasi, FE07 grafik. | Tambah, edit, pindahkan tanggal, hapus. Kalender dan statistik cocok. |
| Rilis | FE05 profil, FE06 pengujian dan rute akhir. | FE11 Tentang, FE12 pengujian. | Alur gabungan di APK Android release dan jaringan berbeda. |

FE09a dan FE09b berbagi lima jam FE09. Gabungkan kontrak lebih awal melalui PR kecil dengan akhiran branch `-contract`. Lanjutkan adapter pada `-rest`. Pengembangan UI dapat memakai data tiruan pada test, sedangkan rilis harus memakai REST. Jika dibutuhkan perubahan lintas area, sepakati pemilik terlebih dahulu dan gabungkan kontrak sebelum kode pemanggil.

## Beban frontend

**Ridwan 25 jam atau 50%. Radit 25 jam atau 50%.** Masing-masing memegang 11 jam pekerjaan sulit, 12 jam sedang, dan 2 jam ringan. Bobot tiket adalah jam dibagi 50 jam. Penilaian dosen tidak mencantumkan persentase resmi. Periksa jam aktual pada setiap progres. Bila perkiraan berbeda lebih dari dua jam, alihkan satu komponen frontend utuh berikut pengujiannya setelah koordinasi.

| ID | Anggota | Halaman/Fitur | Komponen | Detail Pekerjaan Frontend | Tingkat Kesulitan | Estimasi Waktu | Bobot Pekerjaan | Kriteria Selesai |
|---|---|---|---|---|---|---:|---:|---|
| FE01 | Ridwan | Kerangka dan navigasi | AppShell, PeriodController | Siapkan proyek Flutter Android khusus PixelDay, tema pastel, tiga tab dan injeksi dependensi. Jangan membuat ulang jika sudah ada. | Sedang | 3 jam | 6% | Satu titik masuk, bulan konsisten antartab, dan tombol kembali tidak membuka halaman privat setelah logout. |
| FE02 | Ridwan | Login dan sesi | SessionController, SessionGate | Validasi email dan sandi. Uji tiga hasil login melalui respons tiruan lalu REST nyata. Tampilkan pesan dan kunci tombol saat menunggu. | Tinggi | 5 jam | 10% | Sesi dipulihkan saat buka ulang. Batal keluar aman dan data privat tidak pernah berpindah akun. |
| FE03 | Ridwan | Kalender bulanan dan tahunan | DayPixel, MonthGrid, YearGrid | Hitung offset hari Senin, banyak hari per bulan, tahun kabisat dan hari ini dari tanggal lokal yang bisa dikontrol pada uji. | Tinggi | 6 jam | 12% | Grid dan legenda benar, hari kosong bisa diisi, piksel berubah dari store dan tidak ada tanggal fiktif yang dapat diketuk. |
| FE04 | Ridwan | Detail dan hapus | JournalDetail, ConfirmDialog | Baca entri berdasarkan ID. Tampilkan seluruh enam nilai. Hubungkan Ubah ke editor dengan ID dan tanggal. | Sedang | 4 jam | 8% | Hapus terakhir mengosongkan kalender dan statistik. Batal atau gagal tidak menampilkan sukses palsu. |
| FE05 | Ridwan | Profil anggota | MemberCard | Gunakan foto lokal, nama lengkap, NPM dan peran asli kedua anggota setelah diverifikasi. Hindari data pribadi rekaan di build rilis. | Rendah | 2 jam | 4% | Dua identitas lengkap dapat dibaca pada lebar 320 dp dengan teks diperbesar. |
| FE06 | Ridwan | Regresi kalender dan sesi | Regresi sesi dan kalender | Uji hari berganti saat aplikasi kembali aktif, 29 Februari, tanggal hari ini dan pengubahan tanggal lintas tahun. | Sedang | 5 jam | 10% | Bukti hasil uji tersedia bersama PR. Regresi di luar wilayah Ridwan memiliki langkah reproduksi untuk Radit. |
| FE07 | Radit | Grafik, statistik dan filter | MoodBars, Summary, filter | Tulis summarize dari data contoh PRD. Hitung kelima mood, total dan seluruh label yang seri tanpa membagi dengan nol. | Sedang | 4 jam | 8% | Hasil sesuai fixture, lima batang menjumlah ke total hari dan filter tidak menyembunyikan piksel di Kalender. |
| FE08 | Radit | Editor jurnal dan emoji | MoodPicker, EnergyPicker | Gunakan satu form tambah dan edit untuk enam field. Tolak teks spasi, energi di luar 1–5 dan tanggal mendatang. | Tinggi | 6 jam | 12% | Enam field dapat diubah. Pindah tanggal mempertahankan ID. Bentrok tidak menimpa cerita atau membuang draf. |
| FE09 | Radit | Kontrak dan sinkronisasi jurnal | JournalStore, JournalGateway | FE09a. Buat model, kontrak publik, serialisasi JSON dan fixture contoh PRD. Buka PR kontrak lebih awal agar kedua anggota bisa memakai data yang sama. | Tinggi | 5 jam | 10% | Satu sumber data memperbarui kalender, detail dan grafik. Tidak ada pencampuran akun, tahun atau duplikasi. |
| FE10 | Radit | Komponen bersama dan palet | MoodStyle, MonthPicker | Tetapkan lima kode, warna, label, penanda dan emoji dalam MoodStyle. Gunakan satu urutan di seluruh tampilan. | Sedang | 3 jam | 6% | Kalender, grafik dan editor menyajikan mood dengan arti yang sama serta kondisi tunggu yang konsisten. |
| FE11 | Radit | Tentang PixelDay | AboutPage | Tampilkan deskripsi jurnal piksel, tujuan, versi rilis dan pembuat dari parameter lapisan aplikasi. | Rendah | 2 jam | 4% | Versi dan tim cocok dengan APK serta seluruh informasi dapat dibaca. |
| FE12 | Radit | Regresi jurnal dan statistik | Uji editor dan agregasi | Uji konflik tanggal di dua perangkat, POST timeout, GET gagal setelah sukses dan kasus jumlah hari kosong. | Sedang | 5 jam | 10% | Bukti N02, N03 dan N05 tersedia. Laporkan status aktual untuk fitur bersyarat dan risiko yang masih tersisa. |

## Kartu kerja FE01–FE12

Gunakan nama berkas ini ketika menyiapkan proyek baru. Tanda kurung kurawal merangkum beberapa nama dalam folder yang sama. Pada proyek yang sudah berjalan, gunakan berkas setara dan koordinasikan perubahan jalur.

### FE01 · Kerangka dan navigasi · Ridwan

**21–22 Des** · 3 jam · 6% · Sedang · `feat/ridwan-shell`

- **Prasyarat** — Fondasi
- **Area** — `lib/main.dart, lib/app/{shell,routes,theme,period_controller}.dart, lib/core/http/, pubspec.yaml, pubspec.lock, android/app/src/main/AndroidManifest.xml, .gitignore, .env.example`
- **Uji** — U02, U09 · `flutter test test/app/shell_test.dart`

- [ ] Siapkan proyek Flutter Android khusus PixelDay, tema pastel, tiga tab dan injeksi dependensi. Jangan membuat ulang jika sudah ada.
- [ ] Pasang klien Dio, izin INTERNET utama, kontrol bulan bersama dan callback openEditor, openDetail serta openAbout. Pakai layar tiruan hanya saat uji.
- [ ] Periksa perpindahan Statistik–Kalender, pengaturan bulan, tombol kembali dan teks besar. Pasang layar akhir melalui PR integrasi kecil setelah modul tersedia.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Satu titik masuk, bulan konsisten antartab, dan tombol kembali tidak membuka halaman privat setelah logout.

### FE02 · Login dan sesi · Ridwan

**21–26 Des** · 5 jam · 10% · Tinggi · `feat/ridwan-auth`

- **Prasyarat** — FE01
- **Area** — `lib/features/auth/{session_controller,auth_api,session_storage,login_page,session_gate}.dart`
- **Uji** — U01, U02 · `flutter test test/features/auth/session_test.dart`

- [ ] Validasi email dan sandi. Uji tiga hasil login melalui respons tiruan lalu REST nyata. Tampilkan pesan dan kunci tombol saat menunggu.
- [ ] Implementasikan restore, signIn dan signOut. Hindari refresh token paralel. Jangan mencetak kredensial, isi jurnal atau token.
- [ ] Hubungkan konfirmasi keluar melalui callback. Bersihkan JournalStore, draf, filter dan rute. Uji pergantian akun saat request lama belum selesai.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Sesi dipulihkan saat buka ulang. Batal keluar aman dan data privat tidak pernah berpindah akun.

### FE03 · Kalender bulanan dan tahunan · Ridwan

**23–28 Des** · 6 jam · 12% · Tinggi · `feat/ridwan-kalender`

- **Prasyarat** — FE01, FE09a, FE10
- **Area** — `lib/features/calendar/{calendar_page,month_grid,day_pixel,year_grid,calendar_math}.dart`
- **Uji** — U03, U07 · `flutter test test/features/calendar/calendar_test.dart`

- [ ] Hitung offset hari Senin, banyak hari per bulan, tahun kabisat dan hari ini dari tanggal lokal yang bisa dikontrol pada uji.
- [ ] Bangun tampilan Bulan dan Tahun dengan 12 baris, 31 kolom, legenda bersama dan penanda nonwarna. Nonaktifkan tanggal mendatang.
- [ ] Hubungkan ketukan tanggal ke editor atau detail berdasarkan ID. Uji Februari 2024, April, Desember 2026 dan navigasi melintasi tahun.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Grid dan legenda benar, hari kosong bisa diisi, piksel berubah dari store dan tidak ada tanggal fiktif yang dapat diketuk.

### FE04 · Detail dan hapus · Ridwan

**26–28 Des** · 4 jam · 8% · Sedang · `feat/ridwan-detail`

- **Prasyarat** — FE01, FE09a
- **Area** — `lib/features/detail/journal_detail.dart, lib/shared/dialogs/confirm_dialog.dart`
- **Uji** — U05, U06 · `flutter test test/features/detail/detail_test.dart`

- [ ] Baca entri berdasarkan ID. Tampilkan seluruh enam nilai. Hubungkan Ubah ke editor dengan ID dan tanggal.
- [ ] Buat dialog bersama dengan hasil boolean untuk hapus, buang draf dan logout. Tutup dialog tanpa pilihan berarti batal.
- [ ] Uji tidak ada DELETE saat batal dan tepat satu ID saat konfirmasi. Tangani ID hilang, akses ditolak dan penyegaran gagal.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Hapus terakhir mengosongkan kalender dan statistik. Batal atau gagal tidak menampilkan sukses palsu.

### FE05 · Profil anggota · Ridwan

**29–30 Des** · 2 jam · 4% · Rendah · `feat/ridwan-profil`

- **Prasyarat** — FE01, FE02
- **Area** — `lib/features/profile/{profile_page,member_card,team_data}.dart, assets/team/, pubspec.yaml`
- **Uji** — U02, U10 · `flutter test test/features/profile/profile_test.dart`

- [ ] Gunakan foto lokal, nama lengkap, NPM dan peran asli kedua anggota setelah diverifikasi. Hindari data pribadi rekaan di build rilis.
- [ ] Kirim nama tim ke Tentang melalui lapisan app. Pasang tombol Tentang dan konfirmasi Keluar.
- [ ] Uji nama panjang, gambar lokal, tombol kembali dan batal keluar.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Dua identitas lengkap dapat dibaca pada lebar 320 dp dengan teks diperbesar.

### FE06 · Regresi kalender dan sesi · Ridwan

**30 Des–2 Jan** · 5 jam · 10% · Sedang · `test/ridwan-uji-kalender`

- **Prasyarat** — FE01–FE05, build gabungan
- **Area** — `test/features/{auth,calendar,profile,detail}/ dan modul milik Ridwan`
- **Uji** — U01–U07, U09, U10 · `flutter test test/features/calendar/calendar_regression_test.dart`

- [ ] Uji hari berganti saat aplikasi kembali aktif, 29 Februari, tanggal hari ini dan pengubahan tanggal lintas tahun.
- [ ] Mulai GET lambat sebelum keluar. Buka akun kedua dan cek bahwa respons lama tidak mengisi kalender baru.
- [ ] Uji APK release di perangkat, ulangi alur masuk, tambah, ubah, hapus dan keluar. Catat hasil N01, N04 dan N05.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Bukti hasil uji tersedia bersama PR. Regresi di luar wilayah Ridwan memiliki langkah reproduksi untuk Radit.

### FE07 · Grafik, statistik dan filter · Radit

**23–28 Des** · 4 jam · 8% · Sedang · `feat/radit-statistik`

- **Prasyarat** — FE01, FE09a, FE10
- **Area** — `lib/features/stats/{stats_page,summary,mood_bars,date_range_filter}.dart`
- **Uji** — U08, U11 · `flutter test test/features/stats/summary_test.dart`

- [ ] Tulis summarize dari data contoh PRD. Hitung kelima mood, total dan seluruh label yang seri tanpa membagi dengan nol.
- [ ] Buat grafik batang berlabel, pilihan bulan dari FE01, daftar tanggal dan aksi buka detail berdasarkan ID.
- [ ] Implementasikan rentang inklusif satu bulan serta Reset. Periksa 2–5 Desember, 4 Desember, rentang terbalik dan perubahan bulan.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Hasil sesuai fixture, lima batang menjumlah ke total hari dan filter tidak menyembunyikan piksel di Kalender.

### FE08 · Editor jurnal dan emoji · Radit

**23–28 Des** · 6 jam · 12% · Tinggi · `feat/radit-editor`

- **Prasyarat** — FE09a, FE10
- **Area** — `lib/features/editor/{editor_page,journal_form,mood_picker,energy_picker,validators}.dart`
- **Uji** — U04, U05, U09, U12 · `flutter test test/features/editor/editor_test.dart`

- [ ] Gunakan satu form tambah dan edit untuk enam field. Tolak teks spasi, energi di luar 1–5 dan tanggal mendatang.
- [ ] Hubungkan pemilihan emoji, status terpilih, transisi ringan dan mode gerak terbatas. Simpan perubahan sebagai draf terpisah.
- [ ] Cegah kirim ganda. Tangani konflik tanggal, pembatalan draf, hasil simpan belum pasti dan refresh gagal. Pastikan keyboard tidak menutupi aksi.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Enam field dapat diubah. Pindah tanggal mempertahankan ID. Bentrok tidak menimpa cerita atau membuang draf.

### FE09 · Kontrak dan sinkronisasi jurnal · Radit

**21–28 Des** · 5 jam · 10% · Tinggi · `feat/radit-store`

- **Prasyarat** — Fondasi, FE01 untuk integrasi
- **Area** — `lib/contracts/{journal_entry,journal_draft,journal_gateway,mutation_result}.dart, lib/features/journal/{journal_store,journal_api}.dart, test/fixtures/journal_data.dart`
- **Uji** — U02–U06, U08 · `flutter test test/features/journal/store_test.dart`

- [ ] FE09a. Buat model, kontrak publik, serialisasi JSON dan fixture contoh PRD. Buka PR kontrak lebih awal agar kedua anggota bisa memakai data yang sama.
- [ ] FE09b. Terima Dio dari FE01. Hubungkan GET tahun dan tiga mutasi. Jaga keunikan tanggal, ID serta respons server. Bedakan synced, savedNeedsRefresh, rejected dan unknown.
- [ ] Cegah respons usang dan data parsial. Periksa revisi dua tahun saat tanggal berpindah. Uji retry GET setelah POST terkonfirmasi tanpa POST ulang.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Satu sumber data memperbarui kalender, detail dan grafik. Tidak ada pencampuran akun, tahun atau duplikasi.

### FE10 · Komponen bersama dan palet · Radit

**21–23 Des** · 3 jam · 6% · Sedang · `feat/radit-widget`

- **Prasyarat** — FE01 untuk tema
- **Area** — `lib/shared/{mood/mood_style,mood/mood_legend,dates/month_picker,feedback/state_panel,feedback/async_button}.dart`
- **Uji** — U03, U08, U09, U12 · `flutter test test/shared/mood_test.dart`

- [ ] Tetapkan lima kode, warna, label, penanda dan emoji dalam MoodStyle. Gunakan satu urutan di seluruh tampilan.
- [ ] Sediakan MonthPicker, StatePanel dan AsyncButton dengan callback. Cegah bulan mendatang serta aksi ganda.
- [ ] Periksa label pembaca layar dan kontras. Kirim kontrak widget untuk dipakai Ridwan tanpa menyunting halamannya.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Kalender, grafik dan editor menyajikan mood dengan arti yang sama serta kondisi tunggu yang konsisten.

### FE11 · Tentang PixelDay · Radit

**29–30 Des** · 2 jam · 4% · Rendah · `feat/radit-tentang`

- **Prasyarat** — FE01, data dari FE05
- **Area** — `lib/features/about/about_page.dart`
- **Uji** — U10 · `flutter test test/features/about/about_test.dart`

- [ ] Tampilkan deskripsi jurnal piksel, tujuan, versi rilis dan pembuat dari parameter lapisan aplikasi.
- [ ] Jelaskan cara membaca legenda dan membuka hari. Hindari menampilkan fitur yang belum dirilis.
- [ ] Uji scroll pada layar kecil dan kembali ke Profil tanpa mengubah sesi.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Versi dan tim cocok dengan APK serta seluruh informasi dapat dibaca.

### FE12 · Regresi jurnal dan statistik · Radit

**30 Des–2 Jan** · 5 jam · 10% · Sedang · `test/radit-uji-jurnal`

- **Prasyarat** — FE07–FE11, build gabungan
- **Area** — `test/features/{journal,stats,editor,about}/ dan modul milik Radit`
- **Uji** — U02, U04–U06, U08–U12 · `flutter test test/features/journal/sync_regression_test.dart`

- [ ] Uji konflik tanggal di dua perangkat, POST timeout, GET gagal setelah sukses dan kasus jumlah hari kosong.
- [ ] Buktikan perpindahan entri dari Desember ke November memperbarui kedua grafik saat dikunjungi dan tidak merusak entri lain.
- [ ] Ukur perpindahan bulan dengan 366 entri, ulangi alur editor pada keyboard aktif dan cek pemulihan jaringan bersama Ridwan.
- [ ] Jalankan uji di atas, cek integrasi dan lampirkan bukti aktual pada PR.

**Selesai bila** — Bukti N02, N03 dan N05 tersedia. Laporkan status aktual untuk fitur bersyarat dan risiko yang masih tersisa.

## Jadwal revisi per 21 Desember

| Waktu | Sasaran untuk dua anggota | Jam frontend per orang |
|---|---|---:|
| 21–22 Des · Progres 1 pada 22 Des | Konfirmasi judul, tunjukkan rancangan kalender, skema dan pembagian. Bila persetujuan sudah ada, mulai fondasi. Laporkan keadaan nyata termasuk pekerjaan yang belum berjalan. | 3 |
| 23–25 Des | Sesi, akses data, kalender awal, pemilih emoji dan form awal. | 6 |
| 26–28 Des | CRUD penuh, tampilan setahun, grafik dan filter. Jalankan contoh uji PRD. | 7 |
| 29 Des · Progres 2 | Demo integrasi, jelaskan satu kegagalan serta solusinya. Bekukan fitur tambahan. | 1 |
| 30–31 Des | Profil dan Tentang, integrasi, uji APK pertama. | 4 |
| 1–2 Jan 2027 | Uji ulang, perbaikan, video, laporan dan arsip. | 4 |
| 3 Jan 2027 | Target unggah 16.00 WIB, batas resmi Edlink pukul 20.00 WIB. Terlambat mengurangi nilai. | 0 |
| 5 Jan 2027 | Demo langsung dan tanya jawab individu. | — |

**Kelayakan.** 25 jam frontend + 6 jam pendukung per anggota memerlukan sekitar 2 jam 35 menit per hari bila tersedia 12 hari aktif, 22 Desember–2 Januari. Ini asumsi perencanaan. Bila persetujuan terlambat, hitung ulang kapasitas dan sederhanakan F08 lalu F07 sesuai PRD. Hindari menunda uji APK sampai tanggal pengumpulan.

## Tugas pendukung terpisah

| Alokasi per orang | Ridwan | Radit |
|---|---|---|
| 1,5 jam layanan | Konfigurasi Supabase Auth, dua akun dan akses dari ponsel. | Siapkan `supabase/migrations/001_journal_entries.sql` berisi skema, keunikan dan RLS. Uji isolasi dengan akun biasa. |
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

1. Gunakan repo GitHub khusus PixelDay. Awali branch dari main terbaru, satu fitur aktif per orang. Tautkan issue dan ID tiket. Jangan menyalin Contacts API atau proyek kelompok lain. Riwayat kontribusi individu harus tampak dengan identitas Git sendiri.
2. Ridwan menyiapkan `.gitignore` untuk `.env`, `config.local.json`, kredensial dan build. Sertakan `.env.example` berisi nama SUPABASE_URL serta SUPABASE_PUBLISHABLE_KEY tanpa nilai. Dua properti JSON lokal itu dibaca dengan String.fromEnvironment. Jangan commit API key, password, connection string, token, data jurnal asli atau berkas kunci. Jangan pasang kunci administratif dalam aplikasi.
3. Jalankan uji tiket lalu pemeriksaan gabungan berikut dari root Flutter. Dua perintah terakhir membutuhkan lingkungan nyata. Jika alat belum tersedia, laporkan pemeriksaan yang belum berjalan dan penyebabnya.

```bash
flutter --version
flutter pub get
flutter analyze
flutter test
flutter run --dart-define-from-file=config.local.json
flutter build apk --release --dart-define-from-file=config.local.json
```

4. Cek diff dan staging, pisahkan commit yang dapat ditinjau dan jalankan `flutter clean` sebelum push sesuai PDF D, hlm. 3. Salin APK release ke luar build lebih dahulu bila diperlukan. Jalankan pub get lagi setelah clean untuk pengembangan berikutnya.
5. PR menyebut ID, pemilik, area, perilaku lama/baru, ID uji, hasil aktual, bukti layar dan bagian belum diuji. Pasangan menjalankan kasus utama. Selesaikan konflik dengan pemilik file. Jangan memformat seluruh repo dalam PR fitur.
6. **Selesai** bila kriteria tiket dan regresi terdampak lulus, perubahan telah ditinjau, tidak ada rahasia dan pemilik mampu menjelaskan alur kode. Jangan mengklaim fitur siap rilis hanya dari fixture. Uji N01–N05 pada kandidat APK akhir.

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
| Folder proyek backend | Wajib bila backend dibuat sendiri, tanpa .env. Pastikan layanan sudah di-deploy dan dapat diuji. Untuk BaaS terkelola, jelaskan konfigurasi yang digunakan. |
| README.md | Nama dan NPM keduanya, deskripsi aplikasi, cara menjalankan, URL API, akun demo login serta tautan video. |
| APK dan laporan | Sertakan APK release yang telah diuji dan dokumentasi PDF sesuai template. |
| Video terpisah | Maksimal tujuh menit. Unggah ke YouTube atau Google Drive yang bisa diakses dosen. Cantumkan tautan di README dan dokumentasi. File video tidak masuk arsip. |

```text
TB_PemrogramanIV_NPM1_NamaLengkap1_NPM2_NamaLengkap2.zip
```

**Rekonsiliasi aturan D dan H.** Gunakan README publik tanpa sandi. Berikan konfigurasi klien yang diperlukan untuk menjalankan sumber melalui jalur privat yang disetujui tim dan dosen. Masukkan akses akun demo terbatas pada salinan README khusus arsip Edlink di luar Git. Pastikan dosen dapat menjalankan aplikasi dengan konfigurasi yang diperlukan tanpa kunci administratif. Ekstrak arsip ke folder baru, periksa isi, unggah paling lambat **3 Januari 2027 pukul 20.00 WIB** dan simpan bukti.
