# PixelDay · Sprint 1 Radit

**22 Desember 2026 · Branch `radit` · Implementasi dan uji lokal**

Radit mengonfirmasi bahwa dosen sudah menyetujui perubahan tema ke PixelDay.
Rujukan: [Sprint 1](../SPRINT-TASK.md), [PRD](../PRD.md), [pembagian tugas](../PEMBAGIAN-TUGAS.md).

## Hasil screening dan sinkronisasi

- Area kerja awal bersih. `git pull --ff-only origin main` mempertahankan `main` di `2fbc31e` (PR #3, FE01).
- `radit` lokal tertinggal dua commit. Setelah `git fetch origin`, sinkronisasi `72362be` → `a4bfe01` (`origin/radit`) → `2fbc31e` (`main`) berlangsung secara fast-forward tanpa konflik.
- FE01 menyediakan tema, `PeriodController`, rute, shell, dan peluncur mock. Halaman Kalender, Statistik, dan Profil di basis ini masih sementara. FE02 diperiksa terpisah di `10fd376`; lihat catatan review di bawah.
- Ketiga tiket berikut sudah di-commit lokal. Belum ada push, PR Radit, atau merge tiket ini ke `main`.

| Tiket | Commit | Hasil | Bukti |
|---|---|---|---|
| FE09a | `6ac7e7e` | Model, JSON, `JournalGateway`, dua akun dan fixture bersama | [3 uji kontrak](../../test/contracts/journal_test.dart) |
| FE09b | `fd532fa` | Store, CRUD per akun, cache tahunan, simulasi kegagalan, dan retry GET | [11 uji store](../../test/features/journal/store_test.dart) |
| FE10 | `41c61e2` | Palet, legenda, pemilih bulan, panel status, dan tombol asinkron | [7 uji komponen](../../test/shared/mood_test.dart) |

## Serah terima untuk Ridwan

### FE09a · Format data

- [JournalDraft](../../lib/contracts/journal_draft.dart) memvalidasi tanggal `YYYY-MM-DD`, lima kode mood, teks setelah trim dan energi 1–5. `draft.toJson()` menghasilkan `entry_date`, `mood`, `title`, `body`, `activity`, `energy`. Tanggal jurnal tidak dikonversi ke UTC.
- [JournalEntry](../../lib/contracts/journal_entry.dart) menyediakan enam nilai tersebut, `id`, `createdAt`, `updatedAt`, dan `draft` untuk inisialisasi editor. [JournalGateway](../../lib/contracts/journal_gateway.dart) mengikat operasi ke sesi, tanpa ID pemilik di dalam payload.
- [Seed](../../lib/mock/journal_seed.dart): `demoA` (`demo-a`) memiliki 1, 2, 3 November dan 1, 2, 3, 5, 6 Desember 2026. `demoB` (`demo-b`) kosong. `demoToday` adalah 21 Desember 2026.

### FE09b · Provider, sesi, dan Detail

Buat satu [database mock](../../lib/mock/mock_journal_gateway.dart) per proses. Pasang satu [JournalStore](../../lib/features/journal/journal_store.dart) melalui Provider untuk Kalender, Detail, Editor, dan Statistik. Contoh setelah sesi sah, dengan `userId` dari FE02 dan `period` dari FE01:

```dart
final database = MockJournalDatabase(today: () => period.today);
final store = JournalStore(database.forAccount(userId));
await store.loadYear(period.activeYear);
```

Saat logout, panggil `store.clear()` bersama `period.resetForLogout()` dan bersihkan rute privat. Untuk memakai kembali store setelah login, panggil `store.startSession(database.forAccount(userId))`, lalu `loadYear` lagi. Respons sesi lama diabaikan. Database tetap menyimpan perubahan per akun sampai proses demo berakhir.

`entries` hanya berisi tahun aktif. Gunakan `byDate(date)` untuk piksel, `byId(id)` untuk Detail dan `remove(id)` setelah konfirmasi. Gunakan `loadState` untuk membedakan data kosong, pemuatan dan gagal muat; `hasStaleData` menandai data lama. Perubahan tahun memuat tahun tujuan. Setelah edit lintas tahun, tahun asal dibaca ulang saat dikunjungi.

| [Hasil mutasi](../../lib/contracts/mutation_result.dart) | Tindakan layar |
|---|---|
| `synced` | Gunakan `id` dan `entryDate` hasil. Tampilkan sukses dan pilih bulan hasil. |
| `savedNeedsRefresh` | Mutasi sudah dikonfirmasi. Tampilkan “Jurnal tersimpan. Muat ulang kalender.” atau “Jurnal dihapus. Muat ulang kalender.” Hubungkan aksi ke `store.retry()`. |
| `rejected` | Periksa `reason`; misalnya `dateConflict` mempertahankan entri asli dan draf. |
| `unknown` | Tawarkan pemeriksaan lewat `store.retry()`. Store memblokir mutasi saat `needsVerification` aktif. Setelah GET berhasil, periksa hasil sebelum menawarkan pengiriman manual. |

Untuk simulasi, atur `gateway.failNextRead = true` sebelum mutasi, `gateway.nextWriteFailure` ke `MockWriteFailure.timeoutBeforeCommit` atau `timeoutAfterCommit`, atau atur `gateway.delay` untuk respons tertunda. `readCount` dan `writeCount` menghitung pemanggilan gateway.

### FE10 · Komponen bersama

| Berkas | Pemakaian |
|---|---|
| [MoodStyle](../../lib/shared/mood/mood_style.dart) | `MoodStyle.fromCode(entry.mood)` → `color`, `marker`, `emoji`, `label`. `MoodStyle.values` mengikuti Senang, Biasa, Sedih, Marah, Lelah. Tanggal kosong tidak memiliki mood. |
| [MoodLegend](../../lib/shared/mood/mood_legend.dart) | `const MoodLegend()` untuk legenda dengan penanda dan label semantik. |
| [MonthPicker](../../lib/shared/dates/month_picker.dart) | `MonthPicker(period: period, onChanged: (year, month) => store.loadYear(year))`. Widget memperbarui `PeriodController` dan menolak bulan mendatang. |
| [StatePanel](../../lib/shared/feedback/state_panel.dart) | `StatePanel(message: 'Memuat jurnal…', loading: true)` atau `StatePanel(message: 'Gagal memuat jurnal.', onAction: store.retry)`. |
| [AsyncButton](../../lib/shared/feedback/async_button.dart) | `AsyncButton(label: 'Hapus', onPressed: hapus)` menerima `Future<void> Function()?`. `null` menonaktifkan aksi. Ketukan kedua dikunci sampai operasi selesai. |

## Hasil uji lokal

Flutter **3.50.1** stable, Dart **3.14.0**, Linux x64. Jalankan dari root repo:

```bash
flutter pub get
flutter analyze
flutter test test/contracts/journal_test.dart
flutter test test/features/journal/store_test.dart
flutter test test/shared/mood_test.dart
flutter test
flutter run -t lib/main_mock.dart
```

- Analisis bersih. **34/34 tes lulus**: 13 tes dasar dan 21 tes Radit. `git diff --check` bersih. `flutter clean` dijalankan sesudah uji Android.
- Uji store mencakup 29 Februari 2024, pemindahan ID lintas tahun, bentrok tanpa penimpaan, ID yang sudah hilang, timeout sebelum/sesudah mutasi, GET tertunda, logout dan isolasi akun.
- Uji widget memeriksa semantik legenda, teks 1,3× pada 320/390/800 dp, kontras teks minimal 4,5:1 pada kelima warna, navigasi lintas tahun, larangan bulan mendatang, ketukan ganda, dan operasi yang selesai setelah halaman ditutup.

### Bukti emulator · Simulasi lokal

**Pixel 6a AVD, Android 14 API 34, debug, `41c61e2`.** `main_mock.dart` berhasil dibangun, dipasang, dan membuka Kalender sementara FE01. Untuk menguji modul Radit sebelum perakitan rute, layar uji sementara di luar repo memasang komponen FE10 dan menghitung jumlah hari dari `store.entries`. Tabel berikut berasal dari ketukan Android dan pembacaan label UI di layar uji itu. Perilaku datanya dapat diulang lewat `store_test.dart`.

| Langkah (`demo-a`, acuan 21 Desember 2026) | Hasil aktual | GET / mutasi kumulatif |
|---|---|---|
| Buka Desember | 5 hari, Senang 2/5 | 1 / 0 |
| Bulan sebelumnya → Hari ini | November 3 hari → Desember 5 hari | 1 / 0 |
| Set `failNextRead`, tambah Marah pada 4 Desember | 6 hari; peringatan tersimpan dan tombol Muat ulang muncul | 2 / 1 |
| Ketuk Muat ulang | Tetap 6 hari, Marah tetap ada; hanya GET bertambah | 3 / 1 |
| Ubah 4 Desember ke Senang | 6 hari, Senang 3/6 (50%) | 4 / 2 |
| Hapus entri uji | Kembali 5 hari, Senang 2/5 | 5 / 3 |

| GET gagal setelah simpan | Setelah pemulihan dan edit |
|---|---|
| ![Peringatan setelah tambah Marah, satu mutasi](bukti/fe09b-get-gagal.png) | ![Legenda dan hasil Senang tiga dari enam hari](bukti/fe10-legenda.png) |

Uji ini belum mencakup rute gabungan Kalender → Detail → Editor, grafik FE07, TalkBack manual, jaringan REST, atau APK rilis.

## Review terpisah · PR #4 FE02

[PR #4](https://github.com/kuliahlog/PixelDay/pull/4), head `10fd376`: analisis bersih dan **23/23 tes bawaan lulus** di worktree terpisah. **Satu uji tambahan gagal**; PR belum digabung.

1. Inisialisasi `InMemorySessionStorage(initialSessionId: 'demo-a', failOnClear: true)` dan `SessionController` dengan `MockAuthGateway`.
2. Panggil `restore()` lalu `signOut()`. `isAuthenticated` menjadi `false`.
3. Simulasikan buka ulang dengan controller dan gateway baru yang memakai storage yang sama. Panggil `restore()` lagi.
4. Harapan: tetap keluar. Aktual: `isAuthenticated == true`. `SessionController._clearStorageSilently()` mengabaikan kegagalan hapus sehingga ID lama masih dapat dipulihkan.

**Tindak lanjut Ridwan:** tangani kegagalan menghapus sesi lokal, tampilkan pilihan pemulihan, dan tambahkan uji buka ulang di atas sebelum persetujuan PR. Setelah perbaikan direview, gunakan **Create a merge commit** untuk PR #4 dan sinkronkan `radit` dari `main`.

## Urutan serah terima

Ajukan FE09a → FE09b → FE10 secara terpisah. Karena commit lokal sudah bertumpuk, dorong hanya sampai commit tiket yang sedang diajukan. Tunggu merge dan sinkronkan `main` sebelum tiket berikutnya. Perbarui bukti dan tautan issue di masing-masing PR. Beri tahu Ridwan setelah FE09b dan FE10 benar-benar tersedia di `main` agar FE04 dan FE03 dapat diintegrasikan.
