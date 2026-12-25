# PixelDay · Implementation Plan Integrasi Frontend–Backend REST

**Status:** integrasi lokal tersedia, verifikasi publik menunggu. **Basis awal:** `main` `b93ff9a` (25 Desember 2026). [Hasil aktual](sprint/HASIL-REST.md) · [Sprint pelaksanaan](sprint/SPRINT-REST.md) · [PRD](PRD.md#kontrak-rest-dan-sesi) · [OpenAPI](sprint/radit/openapi.yaml).

> Bagian di bawah merekam rencana awal. Implementasi memilih modul `backend/`, token acak dengan hash di MongoDB, identitas di kedua respons sesi, PATCH parsial dan validasi grafem. Flutter menambahkan `/api/v1` satu kali. Lihat [cara menjalankan](../README.md#menjalankan-rest-lokal). Pemilik tiket adalah usulan pembagian, bukan bukti kontribusi pribadi.

## 1. Kondisi awal dan tujuan

| Sekarang | Tujuan integrasi |
|---|---|
| `lib/main.dart` hanya menampilkan kerangka placeholder; `lib/main_mock.dart` memasang `PixelDayMockApp` dengan `MockAuthGateway`, `MockJournalDatabase` dan `SecureMockSessionStorage`. | Entry point rilis `lib/main.dart` menyusun **layar yang sama** dengan `DioAuthGateway`, gateway jurnal REST yang terikat sesi dan penyimpanan token aman. `main_mock.dart` tetap dapat dijalankan untuk tes. |
| `SessionStorage` membaca/menulis satu `sessionId` yang saat ini berisi `demo-a`/`demo-b`. `SessionController.signIn` menyimpan `userId`; `restore` memanggil `AuthGateway.restoreSession(sessionId: ...)`. | Sesi nyata menyimpan token dan masa berlaku, dapat di-refresh saat cold start, ditolak dengan aman bila kedaluwarsa/dicabut. **Jangan memakai ID akun sebagai bearer token.** Pisahkan key mock dan REST; tentukan migrasi sesi yang sudah terpasang. |
| `JournalGateway` punya `listYear/create/update/remove`. `JournalStore` menyimpan cache per tahun, menandai mutasi terkonfirmasi, memeriksa hasil timeout sebelum mengulang, dan membuang hasil GET lama setelah sesi berganti. | Implementasi REST mengembalikan model yang sama dan menerjemahkan 400/401/404/409 serta error transport ke semantik store. Kalender dan Statistik tetap memakai satu store; draf tetap utuh saat gagal. |
| `dio` dan `flutter_secure_storage` sudah menjadi dependensi; manifest Android utama sudah berizin `INTERNET`; `.env.example` menyediakan `API_BASE_URL=` kosong. | HTTPS URL valid lewat `--dart-define-from-file=config.local.json`; konfigurasi contoh tidak berisi kredensial; rilis menolak URL kosong, tidak otomatis beralih ke mock. |
| Rancangan `docs/sprint/radit/openapi.yaml` mencakup tujuh operasi, tetapi respons sesi contoh hanya menyebut token dan kedaluwarsa. `AuthSession` juga memerlukan `userId` dan `email`. | **Bekukan kontrak sebelum implementasi:** tentukan asal identitas pada login/refresh dan apakah perlu endpoint profil/me; perbarui OpenAPI, klien dan tes bersama. |

**Definition of done:** `flutter run -t lib/main.dart --dart-define-from-file=config.local.json` masuk ke server HTTPS di Android, login dengan dua akun, CRUD dan refresh sesuai kontrak, data tetap ada setelah proses aplikasi dimatikan/dibuka kembali, akun B tidak membaca data A, error jaringan tidak jatuh ke mock, dan APK release yang terpasang lulus uji. Backend harus **ter-deploy** dan dapat diakses dosen, bukan hanya localhost.

## 2. Bekukan kontrak dan keputusan lintas tim (gerbang G0)

Catat keputusan di PR OpenAPI; jalankan validator spesifikasi sebelum menulis adaptor. Sepakati:

1. **URL dan JSON:** isi `API_BASE_URL` dengan origin `https://<host>`; adaptor menambahkan `/api/v1` sekali. Gunakan tujuh rute pada [PRD](PRD.md#kontrak-rest-dan-sesi). GET `?year=2026` mengembalikan array entri *langsung*, bukan `{"data": [...]}`; urut tanggal menaik; array kosong = tidak ada catatan, tidak sama dengan GET gagal. Entri memakai `id`, enam field (`entry_date`, `mood`, `title`, `body`, `activity`, `energy`) serta `created_at`/`updated_at` UTC. `entry_date` tanggal lokal `YYYY-MM-DD` tanpa konversi UTC. Rancangan OpenAPI menerima subset untuk PATCH; Flutter bisa mengirim draf lengkap. Konfirmasi perilaku ini dan uji kedua sisi.
2. **Sesi:** respons login dan refresh **harus cukup untuk membangun** `AuthSession(userId, email, accessToken, refreshToken, expiresAt)`; pilih respons `user_id`/`email` atau mekanisme aman lain dan perbarui OpenAPI. Sepakati rotasi refresh token, arti `expires_at` (UTC), TTL, penyimpanan dan revoke pada logout. Tentukan bentuk sesi tersimpan/migrasi terpisah dari key `pixelday_mock_session_id`.
3. **Error stabil:** sepakati JSON `{"code":"invalid_input|unauthorized|not_found|date_conflict"}` (nama akhir diputuskan tim), status 400/401/404/409 dan pemetaan ke `JournalRejection`/`AuthFailureKind`. Timeout/putus saat **write** bukan bukti penolakan: jangan otomatis retry POST/PATCH/DELETE.
4. **Kepemilikan:** server mengambil user dari token, bukan payload; satu indeks unik `(user_id, entry_date)`; query GET dibatasi user dan rentang `[01 Jan, 01 Jan tahun berikutnya)`. PATCH/DELETE memfilter `_id` **dan** `user_id` dalam operasi yang sama; milik orang lain = 404. Pastikan format ID dan validasi tanggal, batas Unicode setelah trim, energi 1–5, lima mood, dan tanggal mendatang mengikuti PRD. Tetapkan sumber "hari ini" server agar beda zona waktu tidak menolak catatan sah.
5. **Lingkungan:** sepakati lokasi sumber Go (modul `backend/` yang terpisah dari Flutter atau repo Go tersendiri), host deploy, database terkelola, pembatasan akun demo dan siapa pemegang rahasia. Pengujian lokal emulator boleh memakai `10.0.2.2`, tetapi **bukan** URL rilis; pakai HTTPS server nyata untuk gerbang akhir. `--dart-define` bukan penyimpanan rahasia: URL publik boleh ditanam, token, password dan URI MongoDB tidak boleh.

**Artefak G0:** OpenAPI diperbarui dengan contoh request/response login, refresh, daftar, CRUD, 400/401/404/409; kedua anggota menyetujui perubahan kontrak dan mengunci format sebelum PR gateway.

## 3. Urutan implementasi

### A. Backend Go + MongoDB (usulan pemilik: Ridwan, tinjauan Radit)

- Inisialisasi modul Go dan konfigurasi privat (`MONGODB_URI`, nama DB, port, TTL, dan kunci penandatanganan bila memakai JWT); `.env.example` hanya berisi nama kunci tanpa nilai. Gunakan pustaka standar atau library yang dirawat untuk hash sandi, penerbitan dan verifikasi token. Hubungkan DB dengan timeout dan health check tanpa mengungkap rahasia; gunakan driver Go resmi.
- Koleksi `users` (email unik, hash sandi), `sessions` (hash/ID refresh token, kedaluwarsa, revoke), `journal_entries` (indeks unik `user_id + entry_date`). Seed **akun demo fiktif** yang dapat diulang secara terkontrol; jangan kirim password plaintext dalam Git/log. Tambahkan migrasi/indeks idempoten saat deploy.
- Implementasikan login → refresh → logout, validasi dan middleware bearer. Hindari menyimpan refresh token plaintext bila memungkinkan; rotasi/revoke token pada refresh dan logout. Login salah dan server tidak tersedia harus bisa dibedakan oleh klien.
- Implementasikan GET tahunan dan POST/PATCH/DELETE; validasi keenam field, tanggal sah, mood, energi, konflik DB 409, dan kepemilikan 404. Simpan `entry_date` tanpa zona, timestamp UTC dari server. Kembalikan hanya field yang disepakati.
- Tes Go dengan DB pengujian terisolasi: dua akun pada tanggal sama, konflik akun sendiri, PATCH ID tetap, DELETE sekali, GET tahun kabisat, sesi kedaluwarsa/revoke, validasi buruk. Deploy HTTPS dan jalankan smoke test dari **luar laptop**; dokumentasikan host/commit tanpa rahasia.

### B. Adaptor Flutter Dio dan penyimpanan sesi (usulan: Radit gateway jurnal, Ridwan sesi/komposisi)

- Buat modul REST terpisah dari `lib/mock/` (mis. `lib/api/`). Satu konfigurasi Dio HTTPS/JSON dengan `connectTimeout` dan `receiveTimeout` **15 detik** sesuai PRD; tentukan kebijakan `sendTimeout` dan uji timeout di semua operasi. Jangan mencetak payload jurnal, Authorization, sandi atau token. Pemetaan transport (DNS/TLS/timeout) berbeda dari respons server 4xx.
- Buat `DioJournalGateway` per akun/sesi: GET mengubah array JSON menjadi `JournalEntry`; POST dan PATCH memakai `JournalDraft`, DELETE mengembalikan ID yang dihapus. Pastikan penulisan yang ambigu dilempar sebagai error transport (agar `MutationStatus.unknown` memicu verifikasi) sementara penolakan HTTP definitif diterjemahkan menjadi `JournalRejection`. **GET gagal sesudah write terkonfirmasi hanya mengulang GET** lewat `JournalStore.retry()`.
- Buat `DioAuthGateway` dan `SecureRestSessionStorage` dengan kontrak sesi yang disetujui. Adapter terhadap `SessionController` perlu ditelaah: saat ini storage menulis **hanya `userId`**, sehingga perubahan interface/semantik restore diperlukan. Simpan data untuk restore beserta masa berlaku di secure storage. Saat cold start, refresh sesi dan simpan token hasil rotasi sebelum menerbitkan sesi baru. Satukan refresh yang bersamaan per sesi; refresh berhasil tidak mengganti epoch akun. Ulangi GET maksimal sekali setelah refresh. Jangan otomatis mengulang write; jika penulisan ditolak dengan 401, pulihkan sesi dan biarkan pengguna mengirim ulang draf.
- Saat refresh ditolak dengan 401, bersihkan token, store, filter, draf dan rute privat; abaikan hasil refresh/GET usang dari akun lama. Gangguan jaringan saat refresh menawarkan coba lagi tanpa menghapus sesi yang belum terbukti ditolak. Logout membersihkan data lokal meski revoke HTTP gagal; bila penyimpanan lokal gagal dibersihkan, blokir restore sesi lama dan tampilkan pemulihan. Uji peralihan akun A → B dan tombol kembali.
- Susun `lib/main.dart` dari lapisan UI `main_mock.dart` tanpa mengimpor `mock/`, tanpa hardcoded `demoToday` atau versi uji. Provider `SessionController`, `PeriodController`, `JournalStore` tetap bersama untuk Kalender, Detail, Editor dan Statistik. Tetap sediakan `lib/main_mock.dart` dan seluruh tes mock agar tidak meregresi FE01–FE12. Hindari `bool.fromEnvironment` yang memungkinkan fallback diam-diam ke mock di APK rilis.

### C. Verifikasi kontrak → Android → rilis

- Unit adaptor HTTP dengan Dio mock server/fake adapter: cek URL, query `year`, bearer, JSON, kode 400/401/404/409, body rusak/timeout, dan hanya satu refresh simultan. Tes backend HTTP end-to-end terhadap database uji; jangan pakai fixture mock Flutter sebagai bukti REST.
- Jalankan skenario PRD: `demo-a` 5 → 6 → 6 (Senang 3/6) → 5, filter 2–5 = 3, tanggal bentrok tetap utuh, pindah entri lintas bulan/tahun, bulan kosong, akun B kosong, buka ulang app dan data tetap ada. Putus jaringan ketika GET awal, saat write (sebelum/sesudah commit bila dapat disimulasikan) dan setelah write sukses sebelum GET; pastikan tidak ada duplikasi, spinner macet atau sukses palsu.
- `flutter analyze`, `flutter test`, `go test ./...`, validasi OpenAPI, uji emulator serta **ponsel Android** lewat jaringan berbeda dari laptop. Catat log yang sudah disamarkan, URL host, commit frontend/backend, versi APK, hasil tiap skenario dan masalah tersisa. Target N02 <300 ms hanya dinyatakan bila terbukti di perangkat; uji N05 320/390/800 dp dan keyboard.
- Build APK **release** dari `lib/main.dart` dengan HTTPS URL terkonfigurasi; pasang dan ulangi alur pada APK tersebut. Salin APK ke luar `build/` sebelum `flutter clean`; periksa `INTERNET` di manifest, tak ada import/mock fallback dan tak ada rahasia di artefak. Sesuaikan README, laporan PDF dan video dari hasil **REST nyata**, bukan hanya rekaman mock. Ekstrak ZIP akhir ke direktori baru dan uji sebelum unggah.

## 4. Risiko, mitigasi dan batas keputusan

| Risiko | Mitigasi / gerbang |
|---|---|
| Hanya `userId` tersimpan, tetapi restore REST butuh token | Bekukan payload sesi dan rancang storage/migrasi sebelum wiring rilis; key mock dan REST terpisah. |
| 401 saat beberapa GET sekaligus, refresh ganda | Single-flight refresh; tiap request maksimal satu retry aman; 401 refresh = logout bersih. |
| Timeout POST sudah tersimpan tapi jawaban hilang | Jangan retry otomatis; verifikasi melalui GET tahun tujuan. Untuk DELETE, verifikasi bahwa ID tidak ada. Catat kebutuhan idempotency key bila endpoint ambigu tak bisa diverifikasi. |
| Backend lokal jalan, dosen tidak bisa mengakses | Deploy HTTPS lebih awal; uji dari ponsel/jaringan lain; jangan mengandalkan `10.0.2.2` atau sertifikat self-signed pada release. |
| Pergantian akun membocorkan cache/token/log | Hapus data privat sebelum membuka akun lain, ikat gateway dan request ke epoch sesi, hindari logging sensitive. |
| Jadwal pengumpulan ketat | Jadikan login + CRUD + deploy + APK release sebagai jalur kritis; grafik/filter tetap dari store yang sudah diuji. Jangan klaim rilis jika gerbang REST belum lulus. |

**Catatan penggunaan:** lihat [status sprint](sprint/SPRINT-REST.md) sebelum rilis. Lakukan push/merge setelah tes terkait lulus dan PR disetujui.
