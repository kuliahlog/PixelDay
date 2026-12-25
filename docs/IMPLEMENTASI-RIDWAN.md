# Panduan & Progres Implementasi Ridwan · PixelDay

- **Proyek:** PixelDay — A Year in Pixels (nama paket Dart: `pixelday`, org Android: `id.ac.ulbi`)
- **Anggota & Branch:** Ridwan · branch pribadi `ridwan`
- **Cakupan Tiket:** `FE01`–`FE06` (25 jam / 50% porsi frontend) + koordinasi Tahap 2 (REST API Go, MongoDB & APK release)
- **Acuan Baca (read-only):** [SPRINT-TASK.md](SPRINT-TASK.md) · [PRD.md](PRD.md) · [PEMBAGIAN-TUGAS.md](PEMBAGIAN-TUGAS.md) · [AGENTS.md](AGENTS.md) · [Syarat Tugas Besar - 2026.pdf](Syarat%20Tugas%20Besar%20-%202026.pdf)
- **Tanggal Dibuat:** 22 Desember 2026

> Dokumen `SPRINT-TASK.md` dan dokumen bersama lainnya **tidak diubah** (cukup dibaca sebagai acuan). **Seluruh progres kerja dan checklist Ridwan dicatat terpusat di file ini** agar Anda cukup fokus di satu dokumen saja, aman dari konflik merge dengan branch `radit`, dan setiap tiket memenuhi kriteria uji PRD.

---

## Ringkasan Progres

| Sprint | Tahap | Tiket | Status | Estimasi | Target | Prasyarat di `main` |
|---|---|---|---|---:|---|---|
| **Pra-Sprint 1** | Tahap 0 | Fondasi idle `main` (Flutter Android, paket, `.gitignore`, `.env.example`, struktur `.gitkeep`) | **Selesai** | — | 22 Des | — |
| **Sprint 1** (12 jam) | Tahap 1 | **FE01** · Kerangka aplikasi, tema, `PeriodController`, `AppShell` | **Selesai (merged PR #3)** | 3 jam | 21–26 Des | Tahap 0 |
| **Sprint 1** | Tahap 2 | **FE02** · Login, `SessionController`, `SessionGate`, `MockAuthGateway` | **Selesai (merged PR #4)** | 5 jam | 21–26 Des | FE01 |
| **Sprint 1** | Tahap 3 | **FE04** · Detail jurnal & `ConfirmDialog` bersama | **Selesai (merged PR #5)** | 4 jam | 21–26 Des | FE01, FE09b (Radit) |
| **Sprint 2** (6 jam) | Tahap 4 | **FE03** · Kalender bulanan & tahunan (*A Year in Pixels*) + Target Progres 2 | **Selesai (merged PR #6)** | 6 jam | 26–29 Des | FE01, FE09b & FE10 (Radit) |
| **Sprint 3** (2 jam) | Tahap 5 | **FE05** · Profil anggota tim & `assets/team/` | **Selesai (merged PR #7)** | 2 jam | 29–30 Des | FE01, FE02, FE04 |
| **Sprint 3** | Tahap 6 | **FE01 Lanjutan** · Integrasi akhir semua layar, rute & Provider | **Selesai (PR #9)** | *(termasuk FE01)* | 29–30 Des | FE01–FE05 + FE07–FE11 (Radit) |
| **Sprint 4** (5 jam) | Tahap 7 | **FE06** · Regresi sesi & kalender + uji gabungan FE06 & FE12 | **Sebagian selesai (regresi & uji integrasi widget lulus; sisa uji perangkat fisik)** | 5 jam | 30 Des–2 Jan | Tahap 6 |
| **Pascasprint** | Tahap 8 | **Tahap 2** · REST API Go, MongoDB, `main.dart`, tugas pendukung (4,5 jam), APK release & Edlink | Belum | Di luar 25 jam FE | 31 Des–5 Jan | Tahap 7 lulus |

---

## Aturan Kerja & Batas Anti-Konflik

### Kepemilikan Berkas (Agar Merge dengan `radit` Aman)

| Wilayah | Pemilik | Aturan |
|---|---|---|
| `pubspec.yaml`, `pubspec.lock`, `android/`, `.gitignore`, `.env.example`, `assets/team/` | **Ridwan** | Hanya Ridwan mengubah dependensi, manifest Android, dan aset anggota. Radit ajukan kebutuhan lewat issue. |
| `lib/main_mock.dart`, `lib/app/` | **Ridwan** | Merakit rute, tema, `PeriodController`, dan Provider semua layar. |
| `lib/features/{auth,calendar,detail,profile}/` | **Ridwan** | Area implementasi fitur utama Ridwan. |
| `lib/mock/mock_auth_gateway.dart` | **Ridwan** | Simulasi login/sesi memakai ID akun fiktif `demo-a` dan `demo-b`. |
| `lib/shared/dialogs/` | **Ridwan** | Dialog konfirmasi bersama (`Future<bool>`). Dipakai juga oleh editor Radit untuk konfirmasi buang draf. |
| `lib/contracts/`, `lib/features/{journal,editor,stats,about}/`, `lib/mock/{journal_seed,mock_journal_gateway}.dart`, `lib/shared/{mood,dates,feedback}/` | **Radit** | **Jangan disentuh atau diubah oleh Ridwan.** Jangan membuat model jurnal kedua atau menyalin palet warna mood. |

### Alur Git & Pull Request Wajib

1. **Satu tiket aktif = satu PR** dari `ridwan` → `main`.
2. Tunggu PR digabung (*Create a merge commit*) sebelum mendorong tiket berikutnya agar commit baru tidak ikut masuk ke PR terbuka.
3. Setelah PR digabung, sinkronkan branch `ridwan` dari `main` sebelum mulai tiket berikutnya.
4. **Wajib sebelum setiap `git push`:**
   ```bash
   flutter --no-version-check --suppress-analytics analyze
   flutter --no-version-check --suppress-analytics test
   flutter --no-version-check --suppress-analytics clean
   ```
5. Jangan pernah melakukan commit `.env`, `config.local.json`, kredensial, sandi, token, isi jurnal pribadi, atau folder `build/`.
6. Gunakan `dio` untuk mengakses REST API Go pada Tahap 2. Driver dan kredensial MongoDB hanya ada di backend.
7. Jangan mengimpor `lib/mock/` dari `lib/main.dart`.
8. **Syarat penutupan tiket:** cantumkan ID tiket, tautan issue, langkah uji, hasil aktual, dan bukti pada PR. Tunggu persetujuan pasangan sebelum merge ke `main`, lalu perbarui status di issue masing-masing.

### Standar Desain & Data Acuan PRD

- **Warna inti:** latar `#FAF9FD`, kartu `#FFFFFF`, teks `#27243B`, aksi utama `#57409A` (teks putih), sel kosong `#ECEBF2`, error `#A52B37`.
- **Palet mood:** Wajib diambil dari `MoodStyle` milik Radit (FE10), bukan didefinisikan ulang di kalender (`happy #A8E5C1 / S`, `normal #FFE39B / N`, `sad #ACD4FF / D`, `angry #FFAFAE / M`, `tired #CDBBFA / L`).
- **Tipografi & spasi:** Judul `26 sp` tebal, subjudul `20 sp`, isi `16 sp`, label `14 sp`; spasi `4 / 8 / 12 / 16 / 24 dp`; radius kartu `18 dp`, piksel `5 dp`.
- **Responsif & aksesibilitas:** Wajib terbaca pada lebar `320`, `390`, dan `800 dp` dengan skala teks `1,3×`. Label pembaca layar menyertakan tanggal, mood, dan aksi.
- **Data acuan mock:** Tanggal acuan uji **`2026-12-21`**. Akun **`demo-a`** berisi 5 entri Desember 2026 + 3 entri November 2026 (uji seri) dari seed FE09a; akun **`demo-b`** kosong.

---

## Fokus Risiko (*Review Focus*)

1. **Pergeseran tanggal akibat UTC:** Konversi `DateTime` lokal ke UTC bisa menggeser tanggal jurnal; seluruh logika kalender wajib memakai tanggal kalender lokal murni (`YYYY-MM-DD`). Diuji di **FE03** & **FE06**.
2. **Race condition saat logout / ganti akun:** Respons `GET` lambat dari `demo-a` yang datang setelah user masuk `demo-b` tidak boleh mengisi kalender `demo-b`. Diuji di **FE02** & **FE06**.
3. **Tombol kembali Android pasca-logout:** Menekan Back setelah keluar tidak boleh membuka ulang halaman privat atau menampilkan data sesi sebelumnya. Diuji di **FE01**, **FE02**, & **FE06**.
4. **Tanggal tak sah & pergantian hari:** `29 Februari 2024` (sah) vs `29 Februari 2025` dan `31 April` (celah kosong), tanggal mendatang nonaktif, dan `today` diperbarui saat aplikasi *resume* lewat tengah malam. Diuji di **FE03** & **FE06**.
5. **Kompatibilitas OpenJDK 27 dengan Gradle Android:** Mesin lokal memakai OpenJDK `27.0.1.1` dengan Gradle `9.5.0`. Build debug bersih & instalasi `flutter run -t lib/main_mock.dart` pada emulator `Pixel_5_Light` (Android 14 / API 34) **berhasil** (`assembleDebug` 10–28 detik tanpa error versi JDK). Kegagalan sebelumnya hanya berasal dari artefak stale/interupsi di `build/` dan `.dart_tool/hooks_runner/`. Tetap uji ulang build rilis bersih tanpa proses paralel sebelum pengumpulan.

---

## Checklist Detail per Sprint

## Pra-Sprint 1 · Tahap 0 — Fondasi Idle di `main` (Anti-Konflik)

- [x] Inisialisasi proyek Flutter Android (`--project-name=pixelday --org=id.ac.ulbi --platforms=android`).
- [x] Pertahankan `README.md`, `docs/AGENTS.md`, `docs/PRD.md`, `docs/PEMBAGIAN-TUGAS.md`, dan `docs/Syarat Tugas Besar - 2026.pdf` tanpa perubahan.
- [x] Tambah dependensi `provider`, `dio`, dan `flutter_secure_storage` (tanpa SDK BaaS langsung; koneksi ke REST API Go via Dio).
- [x] Tambahkan `<uses-permission android:name="android.permission.INTERNET" />` di `android/app/src/main/AndroidManifest.xml`.
- [x] Perbarui `.gitignore` untuk `.env`, `.env.*` (`!.env.example`), `config.local.json`, `*.jks`, `*.keystore`, `key.properties` dan pastikan `pubspec.lock` tetap dilacak Git.
- [x] Buat `.env.example` untuk konfigurasi klien. Nama variabel saat ini: `API_BASE_URL`.
- [x] Siapkan `lib/main.dart` minimal (idle, tanpa impor `lib/mock/`), ganti `test/widget_test.dart` menjadi `test/smoke_test.dart`.
- [x] Buat struktur folder sesuai `PEMBAGIAN-TUGAS.md` memakai `.gitkeep` (tanpa `.dart` di wilayah Radit).
- [x] Verifikasi `flutter analyze`, `flutter test`, dan jalankan `flutter clean` sebelum commit.
- [x] Commit fondasi di `main` dan pindahkan branch aktif ke `ridwan` (fast-forward dari `main`).

---

## Sprint 1 · Fondasi dan Data Lokal (21–26 Des 2026 · 12 jam Ridwan)

> **Catatan sinkron paralel (Radit):** Radit menyiapkan `FE09a` (model, kontrak, seed), `FE09b` (`JournalStore` & `MockJournalGateway`), dan `FE10` (`MoodStyle`, `MoodLegend`, `MonthPicker`, `StatePanel`, `AsyncButton`). Pastikan `FE09b` sudah masuk `main` sebelum memulai **FE04**, dan `FE09b` + `FE10` sebelum **FE03**.

### Tahap 1 · FE01 — Kerangka Aplikasi, Tema, dan Navigasi (3 jam · 6%)

- **Prasyarat:** Tahap 0 selesai. (**Critical path** agar kerangka UI siap dipakai integrasi.)
- **Berkas:**
  - Buat: `lib/main_mock.dart`, `lib/app/theme.dart`, `lib/app/period_controller.dart`, `lib/app/routes.dart`, `lib/app/shell.dart`
  - Uji: `test/app/shell_test.dart`
- **Antarmuka:**
  - **Menghasilkan:**
    - `PeriodController` (`ChangeNotifier`): `int activeYear`, `int activeMonth`, `DateTime today`, `void selectMonth(int year, int month)`, `void resetRange()`, `void refreshToday()`. Menerima `DateTime Function()? nowProvider` untuk uji `2026-12-21`. Mencegah maju melewati bulan/tahun saat ini.
    - `AppNavigation` / callback rute: `Future<void> openEditor(String date, {String? id})`, `Future<void> openDetail(String id)`, `Future<void> openAbout()`.
    - `AppShell`: 3 tab utama (**Kalender**, **Statistik**, **Profil**) dengan placeholder sementara (tanpa mengimpor berkas Radit).
- **Langkah TDD:**
  - [x] Tulis uji gagal di `test/app/shell_test.dart` (perpindahan tab mempertahankan bulan aktif, batas bulan mendatang ditolak, `back` tidak membuka rute privat setelah reset, lebar `320/390/800 dp` dan teks `1,3×`).
  - [x] Jalankan uji dan pastikan gagal karena implementasi belum ada.
  - [x] Implementasikan `theme.dart`, `period_controller.dart`, `routes.dart`, `shell.dart`, dan `main_mock.dart`.
  - [x] Jalankan `flutter --no-version-check --suppress-analytics test test/app/shell_test.dart` → **PASS** (13/13 seluruh suite lulus bersama `smoke_test.dart`).
  - [x] Verifikasi `flutter analyze` (`No issues found!`).
  - [ ] Uji manual `flutter run -t lib/main_mock.dart` di emulator/ponsel Android (sekalian cek kompatibilitas OpenJDK 27 dengan Gradle).
  - [x] Jalankan `flutter clean`, commit di `ridwan`, dan push ke `origin/ridwan` (siap buka PR `ridwan` → `main`).
- **Selesai bila:** Satu titik masuk mock, bulan konsisten antartab, tema pastel PRD terpasang, dan tombol kembali tidak membuka halaman privat setelah logout.

---

### Tahap 2 · FE02 — Login dan Sesi Simulasi (5 jam · 10%)

- **Prasyarat:** FE01 sudah masuk `main`. Bisa dikerjakan paralel saat Radit mengerjakan FE09a/FE09b.
- **Berkas:**
  - Buat: `lib/features/auth/auth_gateway.dart`, `lib/features/auth/session_storage.dart`, `lib/features/auth/session_controller.dart`, `lib/features/auth/login_page.dart`, `lib/features/auth/session_gate.dart`, `lib/mock/mock_auth_gateway.dart`
  - Uji: `test/features/auth/session_test.dart`
- **Antarmuka:**
  - **Mengonsumsi:** `onClearSessionData` callback dari lapisan `app` (akan dihubungkan ke `JournalStore.clear()` & `PeriodController.resetRange()` di Tahap 6), callback konfirmasi logout.
  - **Menghasilkan:** `AuthGateway`, `SessionStorage`, `SessionController` (`restore()`, `signIn(String email, String password)`, `signOut()`), `MockAuthGateway` (simulasi `demo-a`, `demo-b`, kredensial salah, server tidak terjangkau, respons lambat), `SessionGate` (Layar 01 Pembuka tanpa jeda buatan; fallback *Coba Lagi / Masuk Ulang* saat storage gagal), `LoginPage` (Layar 02).
- **Naskah wajib PRD:**
  - Sukses: *"Berhasil masuk"*
  - Kredensial salah: *"Email atau sandi salah"*
  - Koneksi gagal: *"Server tidak dapat dihubungi"*
- **Langkah TDD:**
  - [x] Tulis uji gagal di `test/features/auth/session_test.dart` (U01: email cacat / sandi kosong tidak kirim request, 3 skenario respons, tombol terkunci saat menunggu; U02: pemulihan sesi simulasi, batal keluar menjaga data, setuju keluar membersihkan sesi & rute, abaikan request usang).
  - [x] Jalankan uji dan pastikan gagal.
  - [x] Implementasikan kontrak, storage (ID sesi simulasi terpisah dari sesi rilis, tanpa menyimpan sandi), controller, mock gateway, `SessionGate`, dan `LoginPage`.
  - [x] Jalankan `flutter --no-version-check --suppress-analytics test test/features/auth/session_test.dart` → **PASS** (47/47 seluruh suite gabungan lulus bersama `smoke_test.dart`, `shell_test.dart`, `journal_test.dart`, `store_test.dart`, dan `mood_test.dart`).
  - [x] Perbaiki temuan review PR #4 (`failOnClear: true`): `SessionController.signOut()` & `clearAndReauthenticate()` melakukan *scrub* defensif saat hapus gagal, menampilkan `SessionStatus.storageError` (`Gagal menghapus sesi lokal` dengan `Coba lagi` / `Masuk ulang`), serta menambahkan uji buka ulang & pemulihan.
  - [x] Verifikasi tidak ada kredensial/token/isi jurnal yang dicetak ke log (`AuthSession.toString()` hanya menampilkan `userId`).
  - [ ] Uji manual `flutter run -t lib/main_mock.dart` di emulator/ponsel Android (termasuk simpan/baca `flutter_secure_storage` di perangkat asli).
  - [x] `flutter analyze`, `flutter clean`, commit, push, dan perbarui PR #4 `ridwan` → `main`.
- **Selesai bila:** Sesi simulasi dipulihkan saat buka ulang, batal keluar aman, tombol kembali tidak membuka layar privat pasca-logout, dan data privat tidak pernah berpindah akun.

---

### Tahap 3 · FE04 — Detail Jurnal dan Dialog Konfirmasi (4 jam · 8%)

- **Prasyarat:** FE01 dan **FE09b** (`JournalStore`, `JournalEntry`, `MutationResult` dari Radit) sudah masuk `main`. Dapat memakai callback sementara sampai Editor Radit terhubung.
- **Berkas:**
  - Buat: `lib/shared/dialogs/confirm_dialog.dart`, `lib/features/detail/journal_detail.dart`
  - Uji: `test/features/detail/detail_test.dart`
- **Antarmuka:**
  - **Mengonsumsi:** `JournalStore.byId(String id)`, `JournalStore.remove(String id)`, `MutationResult`, callback `openEditor(String date, {String? id})`.
  - **Menghasilkan:** `Future<bool> showConfirmDialog(...)` (menutup dialog di luar / Back wajib mengembalikan `false`), `JournalDetail` (Layar 06).
- **Naskah wajib PRD:**
  - Dialog hapus: *"Hapus jurnal 21 Desember 2026?"* (tombol `Batal` dan `Hapus`).
  - Hapus berhasil (`synced`): *"Jurnal dihapus. Tanggal ini bisa diisi kembali."*
  - Hapus terkonfirmasi namun GET gagal (`savedNeedsRefresh`): *"Jurnal dihapus"* + opsi muat ulang GET saja.
  - `rejected` / `unknown`: pesan kesalahan tanpa sukses palsu.
- **Langkah TDD:**
  - [x] Tulis uji gagal di `test/features/detail/detail_test.dart` (U05: seluruh 6 field tampil, tombol Ubah mengirim `id` & `date`; U06: batal / tutup dialog kembalikan `false` tanpa memanggil `remove`, konfirmasi memanggil `remove(id)` tepat sekali, ID hilang & error ditangani tanpa sukses palsu).
  - [x] Jalankan uji dan pastikan gagal.
  - [x] Implementasikan `confirm_dialog.dart` dan `journal_detail.dart`, serta sambungkan `JournalStore` & `JournalDetail` di `lib/main_mock.dart`.
  - [x] Jalankan `flutter --no-version-check --suppress-analytics test test/features/detail/detail_test.dart` → **PASS** (57/57 seluruh suite gabungan lulus).
  - [ ] Uji manual `flutter run -t lib/main_mock.dart` di emulator/ponsel Android.
  - [x] `flutter analyze`, `flutter clean`, commit, push, dan buka PR `ridwan` → `main`.
- **Selesai bila:** Hapus terakhir mengosongkan kalender & statistik, batal atau gagal tidak menampilkan sukses palsu.

---

## Sprint 2 · Alur Inti Jurnal (26–29 Des 2026 · 6 jam Ridwan)

### Tahap 4 · FE03 — Kalender Bulanan dan Tahunan (6 jam · 12%)

- **Prasyarat:** FE01, **FE09b**, dan **FE10** (`MoodStyle`, `MoodLegend`, `MonthPicker`, `StatePanel` dari Radit) sudah masuk `main`.
- **Berkas:**
  - Buat: `lib/features/calendar/calendar_math.dart`, `lib/features/calendar/day_pixel.dart`, `lib/features/calendar/month_grid.dart`, `lib/features/calendar/year_grid.dart`, `lib/features/calendar/calendar_page.dart`
  - Uji: `test/features/calendar/calendar_test.dart`
- **Antarmuka:**
  - **Mengonsumsi:** `JournalStore`, `PeriodController`, `MoodStyle`, `MoodLegend`, `MonthPicker`, `StatePanel`, callback `openEditor` & `openDetail`.
  - **Menghasilkan:** `calendar_math.dart` (offset Senin, jumlah hari per bulan, tahun kabisat, tanggal lokal murni `YYYY-MM-DD`), `DayPixel`, `MonthGrid` (Layar 03), `YearGrid` (Layar 04: 12 baris Jan–Des × 31 kolom, label bulan sticky saat scroll horizontal), `CalendarPage`.
- **Naskah & perilaku wajib PRD:**
  - Judul *"Bagaimana harimu?"*, tombol **Hari ini**, toggle **Bulan / Tahun**, aksi **Catat hari ini** (atau **Lihat hari ini** jika hari ini sudah tercatat).
  - Bulan kosong tetap menampilkan grid dengan pesan *"Belum ada cerita bulan ini. Pilih tanggal untuk mulai menulis."*
  - Hari kosong bertanda `–`, masa depan redup dan nonaktif, luar bulan kosong tanpa fokus/tombol, hari ini bergaris tepi tegas.
  - Label screen reader: contoh *"21 Desember 2026, Senang, buka jurnal"*.
  - Lebar sempit (`< 7 × 48 dp` + jarak): gulir horizontal dengan label hari ikut bergerak. Lebar `>= 600 dp`: kalender dan legenda dapat berdampingan.
- **Langkah TDD:**
  - [x] Tulis uji gagal di `test/features/calendar/calendar_test.dart` (U03: `1 Des 2026 = Selasa`, acuan `2026-12-21`, tanggal `22 Des` nonaktif, ketuk kosong → `openEditor`, ketuk terisi → `openDetail`; U07: `2024 = 366` hari, `2025 = 365`, tidak ada `31 April`, `29 Feb 2024` dapat dibuka, navigasi lintas tahun).
  - [x] Jalankan uji dan pastikan gagal.
  - [x] Implementasikan `calendar_math.dart`, `day_pixel.dart`, `month_grid.dart`, `year_grid.dart`, dan `calendar_page.dart`, serta sambungkan ke `lib/main_mock.dart`.
  - [x] Jalankan `flutter --no-version-check --suppress-analytics test test/features/calendar/calendar_test.dart` → **PASS** (67/67 seluruh suite gabungan lulus).
  - [ ] Uji manual `flutter run -t lib/main_mock.dart` di emulator/ponsel Android.
  - [x] `flutter analyze`, `flutter clean`, commit, push, dan buka PR `ridwan` → `main`.
- **Selesai bila:** Grid dan legenda benar, hari kosong bisa diisi, piksel berubah dari `JournalStore`, dan tidak ada tanggal fiktif yang dapat diketuk.

### Target Progres 2 · 29 Desember 2026

- [x] Hubungkan rute Kalender, Editor, Detail, Statistik, Profil, dan Tentang yang sudah tersedia di `lib/main_mock.dart`.
- [x] Peragakan alur otomatis via widget test (`test/app/integration_mock_test.dart`) pada tanggal acuan **`21 Desember 2026`** untuk akun `demo-a`: mulai dari **5 hari, Senang 2/5** → ketuk tanggal kosong **4 Desember** → tambah **Marah** (**6 hari**) → buka **Detail** → ubah menjadi **Senang** (**3/6 · 50%**) → hapus (**kembali 5 hari**).
- [x] Pastikan saat filter **2–5 Desember**, Statistik menampilkan **3 hari** sementara Kalender tetap **5**, dan akun `demo-b` dimulai kosong.

---

## Sprint 3 · Profil dan Integrasi UI (29–30 Des 2026 · 2 jam Ridwan)

### Tahap 5 · FE05 — Profil Anggota Tim (2 jam · 4%)

- **Prasyarat:** FE01, FE02, FE04 (`ConfirmDialog`), serta foto lokal, nama lengkap, NPM, dan peran asli Ridwan & Radit yang sudah diverifikasi.
- **Berkas:**
  - Buat: `lib/features/profile/team_data.dart`, `lib/features/profile/member_card.dart`, `lib/features/profile/profile_page.dart`, aset foto di `assets/team/`
  - Ubah: `pubspec.yaml` (daftarkan `assets/team/` hanya setelah foto asli tersedia)
  - Uji: `test/features/profile/profile_test.dart`
- **Antarmuka:**
  - **Mengonsumsi:** `ConfirmDialog` (FE04), `SessionController.signOut()` (FE02), callback `openAbout()` (FE01).
  - **Menghasilkan:** `teamMembers` di `team_data.dart` (dipasok ke `AboutPage` milik Radit lewat lapisan `app`), `MemberCard`, `ProfilePage` (Layar 08).
- **Langkah TDD:**
  - [x] Tulis uji gagal di `test/features/profile/profile_test.dart` (U02: batal/konfirmasi keluar; U10: 2 identitas lengkap terbaca pada lebar `320 dp` dengan skala teks `1,3×`, tombol Tentang memanggil `openAbout`).
  - [x] Jalankan uji dan pastikan gagal.
  - [x] Buat avatar sementara di `assets/team/`, daftarkan `assets/team/` di `pubspec.yaml`, lalu implementasikan `team_data.dart`, `member_card.dart`, dan `profile_page.dart`, serta sambungkan ke `routes.dart` & `main_mock.dart`.
  - [x] Jalankan `flutter --no-version-check --suppress-analytics test test/features/profile/profile_test.dart` → **PASS** (72/72 seluruh suite gabungan lulus).
  - [ ] Ganti avatar sementara `assets/team/{ridwan,radit}.png` dengan foto asli & lengkapi nama lengkap resmi Radit di `team_data.dart` sebelum build APK release.
  - [x] `flutter analyze`, `flutter clean`, commit, push, dan buka PR `ridwan` → `main`.
- **Selesai bila:** Dua identitas lengkap (tanpa data fiktif pada build rilis) terbaca jelas pada lebar `320 dp` dengan teks diperbesar.

---

### Tahap 6 · FE01 Lanjutan — Integrasi Akhir UI, Rute, dan Provider *(termasuk FE01)*

- **Prasyarat:** FE01–FE05 (Ridwan) dan FE07–FE11 (Radit) sudah masuk `main`.
- **Berkas:** `lib/main_mock.dart`, `lib/app/shell.dart`, `test/app/integration_mock_test.dart`, `test/app/shell_test.dart`, `test/features/profile/profile_test.dart`, `test/features/calendar/calendar_regression_test.dart`
- **Langkah:**
  - [x] Ganti seluruh halaman placeholder dengan layar nyata (`CalendarPage`, `StatsPage`, `ProfilePage`, `EditorPage`, `JournalDetail`, `AboutPage`).
  - [x] Sambungkan `SessionController.signOut()` → `JournalStore.clear()`, `PeriodController.resetForLogout()`, reset tab ke `AppTab.calendar`, dan pembersihan seluruh rute privat.
  - [x] Pasok daftar anggota dari `team_data.dart` ke `AboutPage` (FE11) dengan versi `1.0.0+1`.
  - [x] Pastikan simpan/hapus dari `EditorPage` maupun `JournalDetail` (termasuk bila dibuka dari tab Statistik) mengembalikan pengguna ke tab **Kalender** pada bulan hasil mutasi serta membersihkan filter kustom.
  - [x] Jalankan seluruh 5 langkah demo PRD secara otomatis di `test/app/integration_mock_test.dart` via `PixelDayMockApp` (tambah 4 Des Marah → ubah Senang 3/6 = 50% → filter 2–5 Des → hapus → Profil/Tentang → logout → `demo-b` kosong).
  - [x] Jalankan `flutter run -t lib/main_mock.dart` pada emulator `Pixel_5_Light` (Android 14 / API 34) — build debug, instalasi, login, dan navigasi berjalan lancar tanpa exception di log Flutter.
  - [x] Poles visual & redesign UI memakai prinsip **Taste Skill 2.6** di `lib/app/brand_mark.dart`, `lib/app/theme.dart`, `lib/app/shell.dart`, `auth/`, `calendar/`, `detail/`, `profile/`, dan `confirm_dialog.dart` (PR #10) tanpa mengubah warna inti PRD maupun berkas Radit.
  - [x] Implementasi redesign **Cozy Pixel** dari Figma `pixelday` (PR #11): font OFL `PixelifySans` & `PlusJakartaSans`, aset PNG `assets/{branding,illustrations,moods}/`, `lib/app/pixel_widgets.dart`, border `2px #27243B` + hard shadow `#D9D3EA`, panduan di `docs/figma-kit/`, serta pemasangan `PixelMoodIcon` di seluruh layar (`MoodLegend`, `JournalDetail`, `MoodPicker`, `MoodBars`, `StatsPage`, `AboutPage`).
  - [x] Sepakati baseline integrasi `main` bersama Radit (`7db6f82` → PR #9).
  - [x] Jalankan `flutter analyze` (`No issues found!`), `flutter test` (**107/107 PASS**), `flutter clean`, commit, dan buka PR #9 / #10 / #11 `ridwan` → `main`.

---

## Sprint 4 · Regresi Frontend (30 Des 2026–2 Jan 2027 · 5 jam Ridwan)

### Tahap 7 · FE06 — Regresi Kalender & Sesi (5 jam · 10%)

- **Prasyarat:** Tahap 6 sudah masuk `main`.
- **Berkas:** `test/features/calendar/calendar_regression_test.dart` dan tambahan uji regresi di `test/features/{auth,detail,profile}/`.
- **Langkah:**
  - [x] Uji pergantian hari saat aplikasi *resume* lewat tengah malam tanpa menggeser tanggal jurnal lama (`WidgetsBindingObserver` di `lib/main_mock.dart`).
  - [x] Uji `29 Februari 2024`, tanggal hari ini, dan perpindahan entri lintas tahun (`2026-12-05` → `2025-12-31`).
  - [x] Simulasikan `GET` lambat pada `demo-a` → logout → login `demo-b` → pastikan respons lama tidak masuk kalender `demo-b`.
  - [x] Jalankan `flutter --no-version-check --suppress-analytics test test/features/calendar/calendar_regression_test.dart` → **PASS** (79/79 seluruh suite gabungan lulus).
  - [x] Uji responsif N05 (`320`, `390`, `800 dp`, teks `1,3×`, dan *reduce motion*) lewat widget test `calendar_regression_test.dart` → **PASS**.
  - [ ] Uji keyboard aktif & bukti screenshot manual di emulator/ponsel Android (setelah `FE07`, `FE08`, `FE11` dari Radit masuk `main`).
  - [x] `flutter analyze`, `flutter clean`, commit, push, dan buka PR `ridwan` → `main`.

### Uji Gabungan FE06 + FE12 (dari commit `main` yang sama)

Jalankan `flutter run -t lib/main_mock.dart` di perangkat masing-masing dari seed awal. Tandai hasil sebagai **simulasi** (verifikasi jaringan nyata dilakukan pada Pascasprint). Keempat skenario sudah lulus secara **otomatis via widget test** (`test/app/integration_mock_test.dart`, total **107/107** test suite gabungan lulus):

- [x] **Skenario 1 — Tambah 4 Des (Marah) → ubah menjadi Senang (simulasi widget test):** Kalender membuka editor pada tanggal benar, piksel merah berubah menjadi hijau, detail menampilkan 6 field (ID tetap, total 6 hari, Senang 3/6 · 50%).
- [x] **Skenario 2 — Batal hapus, lalu konfirmasi + filter (simulasi widget test):** Batal mempertahankan detail & total 6; konfirmasi mengosongkan tanggal 4 & total kembali 5; filter 2–5 Des menghasilkan 3 di Statistik tanpa mengubah Kalender; edit/hapus dari Statistik menghapus filter dan kembali ke Kalender.
- [x] **Skenario 3 — Logout saat pemuatan tertunda → masuk `demo-b` (simulasi widget test):** Tombol kembali tidak membuka halaman privat, kalender & statistik `demo-b` kosong, store/draf/filter bersih, dan respons akun lama diabaikan.
- [x] **Skenario 4 — Profil → Tentang → kembali (simulasi widget test):** Nama, NPM, foto, dan navigasi profil benar; nama pembuat di Tentang cocok dengan Profil, versi `1.0.0+1` dan panduan membaca kalender terbaca.
- [ ] Ulangi verifikasi manual di emulator/ponsel Android + catat commit, akun, langkah, hasil aktual, dan bukti screenshot di issue masing-masing.

---

## Pascasprint · REST API Go, MongoDB, Tugas Pendukung & Rilis (31 Des–5 Jan)

- **Prasyarat:** Uji integrasi mock FE06 + FE12 lulus. Pembagian tugas REST API Go & MongoDB disepakati bersama Radit (estimasi REST berada di luar 25 jam frontend per orang).

### Integrasi REST API Go & MongoDB

- [ ] Siapkan koleksi MongoDB: `users` (email unik + hash sandi), `sessions` (bisa kedaluwarsa/dicabut), dan `journal_entries` dengan indeks unik gabungan `(user_id, entry_date)` serta 2 akun uji fiktif.
- [ ] Pastikan backend Go memvalidasi sesi pada setiap request jurnal, membatasi kueri berdasarkan `user_id` dari sesi, memakai filter `_id` + `user_id` saat ubah/hapus, dan menyimpan `entry_date` (`YYYY-MM-DD`) tanpa konversi UTC.
- [ ] Deploy REST API Go agar dapat diakses dan diuji dosen dari jaringan luar.
- [ ] Implementasikan `AuthGateway` & `JournalGateway` berbasis **Dio** sesuai [kontrak REST](PRD.md#kontrak-rest-dan-sesi) memakai `API_BASE_URL`, timeout koneksi/terima 15 detik, dan `Authorization: Bearer <access_token>`:
  - Auth: `POST /api/v1/auth/login` (`200`), `POST /api/v1/auth/refresh` (`200`), `POST /api/v1/auth/logout` (`204`)
  - Jurnal: `GET /api/v1/journal-entries?year=YYYY` (`200`), `POST /api/v1/journal-entries` (`201`), `PATCH /api/v1/journal-entries/{id}` (`200`), `DELETE /api/v1/journal-entries/{id}` (`200`)
  - Tangani status gagal stabil: `400` (input tidak valid), `401` (kredensial/sesi ditolak), `404` (tidak ditemukan / bukan milik akun aktif), `409` (konflik tanggal).
- [ ] Rakit `lib/main.dart` memakai implementasi REST (tanpa impor `lib/mock/`, konfigurasi `API_BASE_URL` via `--dart-define-from-file=config.local.json`).
- [ ] Uji ulang U01–U12 & N01–N05 pada APK release di perangkat Android menggunakan jaringan luar (data bertahan setelah aplikasi dibuka ulang, sesi pulih, akun kedua terisolasi, putus jaringan tertangani).

### Tugas Pendukung Ridwan (4,5 jam)

- [ ] **Progres mingguan (0,5 jam):** isi kontribusi sesi dan kalender.
- [ ] **Dokumentasi & README (2 jam):** kerjakan cover, tujuan, alur, tangkapan layar modul sendiri, dan `README.md`.
- [ ] **Video demo (1 jam):** rekam alur sesi dan kalender (total video tim maksimal 7 menit, unggah tautan saja).
- [ ] **Rilis & penyerahan (1 jam):**
  - Bangun APK: `flutter build apk --release --dart-define-from-file=config.local.json` dan **salin APK keluar folder `build/` sebelum menjalankan `flutter clean`**.
  - Sertakan **folder sumber backend Go tanpa `.env` atau kredensial MongoDB** dan folder Flutter yang sudah di-`flutter clean` dalam arsip `TB_PemrogramanIV_NPM1_NamaLengkap1_NPM2_NamaLengkap2.zip`.
  - Unggah ke Edlink pada **3 Januari 2027** (target **16.00 WIB**, batas resmi **20.00 WIB**).
  - Ikuti demo langsung dan tanya jawab individu pada **5 Januari 2027**.

---

## Perintah Kerja Harian Ridwan (Branch `ridwan`)

**1. Sinkronisasi dari `main` sebelum mulai tiket baru:**
```bash
git status --short --branch
git fetch origin
git switch ridwan
git merge --ff-only origin/ridwan
git merge origin/main
flutter --no-version-check --suppress-analytics pub get
```

**2. Verifikasi & bersih-bersih sebelum push PR:**
```bash
flutter --no-version-check --suppress-analytics analyze
flutter --no-version-check --suppress-analytics test
flutter --no-version-check --suppress-analytics clean
```

**3. Pengingat:**
- Tetap bekerja hanya di branch **`ridwan`** dan wilayah berkas milik Ridwan.
- Jangan menyunting `docs/SPRINT-TASK.md`, `docs/PRD.md`, `docs/PEMBAGIAN-TUGAS.md`, atau berkas di wilayah Radit.
- Centang progres `[x]` langsung di dokumen ini setiap selesai satu langkah atau tiket.
