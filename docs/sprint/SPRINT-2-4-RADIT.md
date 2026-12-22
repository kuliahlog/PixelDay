# PixelDay · Hasil Sprint 2–4 Radit

**22 Desember 2026 · `radit` · Frontend mock Android**

**Pembaruan setelah FE05 dan FE06:** lihat [hasil mandiri Radit](radit/README.md) untuk peluncur tiga tab, uji 103 tes dari ekstraksi ZIP, materi presentasi dan bukti Android terbaru. Catatan di bawah merekam pengujian awal sebelum FE05.

Basis akhir: `origin/main` di `1b1d902` (FE01, FE02, FE03, FE04 dan [Sprint 1 Radit](SPRINT-1-RADIT.md)). Uji lengkap pada `6ccba4e`: **88/88 lulus**, `flutter analyze` bersih. Hasil ini mencakup modul Radit di branch lokal. Perakitan akhir `main_mock.dart` dan Profil FE05 masih menunggu Ridwan.

Acuan: [rencana sprint](../SPRINT-TASK.md), [PRD](../PRD.md), [kartu FE07–FE12](../PEMBAGIAN-TUGAS.md#fe07--grafik-statistik-dan-filter--radit).

## Perubahan per tugas

| Sprint | Tiket dan commit | Hasil |
|---|---|---|
| 2 | FE08 `71a0eed` | [Editor](../../lib/features/editor/editor_page.dart) dan [form](../../lib/features/editor/journal_form.dart) bersama untuk tambah dan ubah. Enam field, validasi, satu emoji aktif, energi 1–5, konfirmasi buang draf, dan pemeriksaan hasil saat timeout. |
| 2 | FE07 `6fe5237` | [Statistik](../../lib/features/stats/stats_page.dart), [ringkasan](../../lib/features/stats/summary.dart), [grafik](../../lib/features/stats/mood_bars.dart), [filter](../../lib/features/stats/date_range_filter.dart), serta penanda mutasi terkonfirmasi pada store. |
| 3 | FE11 `ecdbc17` | [Tentang](../../lib/features/about/about_page.dart) menerima nama tim dan versi dari lapisan app. Ada tujuan, panduan, legenda dan navigasi kembali. |
| 3–4 | FE07 + FE08 `2406363`, `a357dc7` | Peluncur uji dan verifikasi navigasi. Setelah PR #4/#5 masuk, Detail simulasi diganti `JournalDetail` FE04 dan editor menggunakan `showConfirmDialog` bersama. |
| 4 | FE12 `d73a31d`, `94d28e9`, `6ccba4e` | Regresi sinkronisasi, daftar statistik yang dibangun saat digulir, pemulihan tahun setelah menjelajah Kalender, dan logout saat pemuatan lambat. |

## Menjalankan dan mengulang uji

Flutter 3.50.1 stable, Dart 3.14.0, Linux x64. Perangkat uji: emulator Pixel 6a, Android 14/API 34, debug. Tanggal acuan **21 Desember 2026**, data fiktif dari `demo-a` dan `demo-b`.

```bash
flutter pub get
flutter analyze
flutter test test/features/editor/editor_test.dart
flutter test test/features/stats/summary_test.dart
flutter test test/features/about/about_test.dart
flutter test test/features/stats/editor_flow_test.dart
flutter test test/features/journal/sync_regression_test.dart
flutter test
flutter run -t test/features/journal/demo_radit.dart
```

[Peluncur uji Radit](../../test/features/journal/demo_radit.dart) membuka Statistik dengan satu `JournalStore`, `PeriodController`, rute FE01, Detail FE04, Editor FE08 dan Tentang FE11. Tanda **+** membuka 4 Desember, ikon awan memicu satu GET gagal, dan **ⓘ** membuka Tentang. Mulai ulang proses untuk mengembalikan seed. `flutter run -t lib/main_mock.dart` juga berhasil dibangun, dipasang dan membuka Login pada emulator; rute akhir modul Radit belum dipasang di peluncur tersebut.

### Progres 2 · Hasil ketukan aktual di emulator

| Langkah pada `demo-a` | Hasil di layar |
|---|---|
| Buka Statistik Desember | 5 hari; Senang 2/5 (40%). |
| Ketuk awan lalu **+**. Pilih Marah, energi 3, isi judul, cerita dan aktivitas. Ketuk Simpan saat keyboard aktif. | Tombol dapat diketuk di atas keyboard. Sesudah mutasi muncul peringatan “Jurnal tersimpan. Muat ulang kalender.” |
| Ketuk **Muat ulang** | 6 hari, Marah 1/6. Tidak ada entri ganda. |
| Ketuk entri 4 Desember → Ubah → Senang → Simpan | 6 hari, Senang 3/6 (50%), Marah 0. |
| Buka lagi → Hapus → Batal → Hapus → konfirmasi | Batal tetap di Detail. Konfirmasi kembali ke 5 hari dan Senang 2/5. |
| Filter tanggal → Mulai 2 → Sampai 5 → Terapkan. Buka 2 Desember lalu kembali. | 3 hari, Senang/Biasa/Lelah masing-masing 1. Filter tetap 2–5. |
| Buka Tentang lalu kembali | Legenda, panduan, versi `1.0.0+1` dan dua nama contoh terlihat. Kembali ke layar pemanggil. |

| Editor dengan keyboard | GET gagal setelah simpan | Grafik sesudah edit |
|---|---|---|
| ![Simpan tetap terjangkau](bukti/fe08-keyboard.png) | ![Tersimpan dan aksi muat ulang](bukti/fe12-retry.png) | ![Senang 50 persen](bukti/fe07-grafik.png) |

| Rentang 2–5 Desember | Tentang dengan nama contoh |
|---|---|
| ![Tiga mood seri](bukti/fe07-filter.png) | ![Versi dan panduan kalender](bukti/fe11-tentang.png) |

## Bukti regresi FE12

- **U04, U05, U09, U12:** [uji editor](../../test/features/editor/editor_test.dart) membuktikan dua ketukan menghasilkan satu POST. Edit 5 → 3 Desember ditolak tanpa menghilangkan draf maupun kedua entri. Pindah ke 4 Desember mempertahankan ID. Batal buang draf mempertahankan pilihan.
- **U08, U11:** [uji ringkasan](../../test/features/stats/summary_test.dart) memeriksa urutan lima mood, persentase, seri, rentang satu hari, Reset, dan penolakan rentang terbalik/lintas bulan/mendatang. Tanggal 4 saja kosong tanpa pemenang. Jumlah batang memakai hitungan mentah, pembulatan hanya untuk label.
- **U05, U06, U11:** [uji lintas layar](../../test/features/stats/editor_flow_test.dart) memakai `AppShell`, `CalendarPage`, `JournalDetail` dan dialog asli. Filter 3 hari mempertahankan 5 piksel Desember. Kembali tanpa mutasi menjaga filter, sedangkan edit atau hapus berhasil menghapusnya. Batal hapus tidak mengirim DELETE. Sebelum perbaikan `94d28e9`, jelajah Tahun 2025 membuat Statistik menunggu 2026; sekarang tahun aktif dibaca dari cache tanpa GET tambahan.
- **U02, N04:** [uji regresi](../../test/features/journal/sync_regression_test.dart) menjalankan `PixelDayMockApp`, memulai GET 10 detik, logout lewat Profil, lalu memulihkan sesi `demo-b` lewat storage uji. Filter bersih, tumpukan rute privat kosong, dan akun B tetap kosong setelah GET lama selesai.
- **U05, N03:** setelah bentrok 3 November, pindah 5 Desember → 30 November dengan mood Lelah. ID tetap, total delapan entri. Grafik Desember menjadi `[1,1,1,0,1]`, November `[1,1,0,0,2]`, masing-masing empat hari dalam urutan legenda.
- **N03:** gagal GET awal berbeda dari bulan kosong. Saat PATCH berhasil dan dua GET berikutnya gagal, pemulihan menghasilkan satu PATCH dan empat GET termasuk muat awal. Timeout sebelum komit memerlukan pemeriksaan lalu kirim ulang manual. Timeout sesudah komit pulih dengan pemeriksaan saja.
- **N05:** widget diuji pada lebar 320/390/800 dp, teks 1,3×, pengurangan gerak dan keyboard simulasi 280 dp. Editor bisa disimpan tanpa overflow. [Uji Tentang](../../test/features/about/about_test.dart) memeriksa teks panjang dan tombol kembali pada 320 dp.

### N02 · Pengukuran 366 hari

```bash
flutter run --dart-define=BENCHMARK=true -t test/features/journal/demo_radit.dart
```

Peluncur membuat satu entri untuk tiap hari tahun kabisat 2024, memuat tahun itu, lalu menunggu frame pertama selesai dirasterisasi. Pengukuran memakai `Stopwatch` dari pemilihan bulan hingga `endOfFrame` Flutter, termasuk permintaan tahun dari cache dan pembangunan grafik. Cari baris `N02:` di log Flutter. Uji widget terpisah memastikan jumlah hari tiap bulan dan total 366 dengan satu GET tahunan.

| Jan | Feb | Mar | Apr | Mei | Jun | Jul | Agu | Sep | Okt | Nov | Des |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 213,99 | 62,41 | 64,69 | 46,72 | 60,69 | 44,00 | 40,77 | 45,36 | 36,73 | 35,21 | 39,01 | 26,74 |

Satuan ms. **Median 44,68 ms, maksimum 213,99 ms**, 12/12 sampel di bawah 300 ms pada pengukuran akhir. Dua percobaan awal yang dimulai sebelum frame awal selesai dirasterisasi mencapai 488,04 dan 532,01 ms. Hasil akhir menggambarkan perpindahan setelah tampilan siap, bukan waktu startup atau latensi layar fisik. Target ponsel perlu diukur lagi pada perangkat uji.

## Serah terima dan pekerjaan yang masih bergantung pada tim

1. Pasang `StatsPage(openDetail: navigation.openDetail, openEditor: navigation.openEditor)` di `statsBuilder`. Provider `JournalStore` dan `PeriodController` harus sama dengan Kalender.
2. Pasang `EditorPage(date: args.date, id: args.id, onSaved: ...)` di `editorBuilder`. Editor memilih bulan hasil dan menampilkan umpan balik; callback app menutup rute privat terkait dan mengaktifkan tab Kalender. Peluncur uji kembali ke Statistik untuk memudahkan pemeriksaan angka.
3. Pasang `AboutPage(teamNames: ..., version: ...)` di `aboutBuilder`. Gunakan nama terverifikasi dari FE05 dan versi build aktual. Nama contoh di peluncur uji hanya untuk simulasi.
4. Setelah rute akhir tersedia, sepakati commit `main` untuk uji FE06 + FE12 di perangkat masing-masing, termasuk Profil → Tentang → kembali, logout dan navigasi Kalender sesudah mutasi. Lampirkan hasil di issue/PR. Regresi gabungan ini menjadi prasyarat tahap REST dan APK rilis.
