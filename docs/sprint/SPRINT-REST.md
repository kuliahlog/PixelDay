# PixelDay · Sprint Plan Integrasi REST dan Rilis Android

**25 Desember 2026–3 Januari 2027 · Integrasi lokal diuji.** Kelanjutan [Sprint 1–4 frontend](../SPRINT-TASK.md). Acuan teknis: [Implementation Plan REST](../IMPLEMENTATION-PLAN-REST.md), [PRD](../PRD.md) dan [OpenAPI 3.1](radit/openapi.yaml). Basis awal: `main` `b93ff9a`, 107 tes.

**Pembaruan 25 Desember:** [bukti per tiket dan batas verifikasi](HASIL-REST.md). REST01 menunggu tinjauan tim. REST02–04 tersedia dan diuji. REST05–07 berjalan lokal, termasuk HTTPS di Docker dan debug Android melalui USB. REST08–11 memerlukan URL publik, ponsel, template serta akses pengumpulan. Kotak kosong berarti masih ada syarat yang belum terpenuhi.

**Target internal:** uji kandidat APK pada 2 Januari; unggah Edlink **3 Januari pukul 16.00 WIB**, sebelum batas resmi **20.00 WIB**. Demo dan tanya jawab individu pada **5 Januari 2027**. Pembagian di bawah adalah **usulan**. Estimasi adalah jam kerja per orang, di luar jam Sprint 1–4 dan waktu menunggu review/deploy.

## Ringkasan

| Sprint | Tanggal | Hasil yang harus tersedia | Ridwan | Radit |
|---|---|---|---:|---:|
| 5 · Kontrak dan layanan pertama | 25–27 Des | OpenAPI disepakati; login, refresh, logout dan GET tahunan dapat dicoba dari Flutter | 9 jam | 6 jam |
| 6 · CRUD nyata dan integrasi layar | 28–31 Des | Go CRUD + MongoDB di HTTPS; `main.dart` berjalan di Android dengan sesi dan data nyata | 8 jam | 10 jam |
| 7 · Rilis dan pengumpulan | 1–3 Jan | APK release lulus uji di ponsel, dokumentasi dan arsip siap Edlink | 5 jam | 6 jam |
| **Total usulan** | | | **22 jam** | **22 jam** |

**Jalur kritis:** REST01 → login/GET dan adaptor (REST02/REST03) → CRUD/deploy dan integrasi (REST04–REST07) → regresi APK (REST08/REST09) → pengumpulan (REST10/REST11). Adaptor Flutter bisa dikerjakan dengan respons contoh setelah kontrak disepakati sambil backend dibuat. Status lulus integrasi baru dicatat setelah endpoint nyata diuji.

## Sprint 5 · 25–27 Desember — Kontrak dan layanan pertama

| Tiket | Pemilik / estimasi | Dependensi | Deliverable dan syarat selesai |
|---|---|---|---|
| [ ] **REST01 · Bekukan kontrak** | Bersama, 1 jam/orang | PRD dan draft OpenAPI | Sepakati prefix URL, identitas akun pada login/refresh, bentuk sesi tersimpan, request PATCH dan kode error. Tambahkan contoh JSON dan validasi OpenAPI. **G0:** kedua anggota menyetujui versi kontrak yang sama. |
| [x] **REST02 · Fondasi Go, sesi dan GET tahunan** | Ridwan, 8 jam | REST01 | Modul Go terpisah, MongoDB dan indeks siap; dua akun fiktif bisa dibuat ulang; POST login/refresh/logout dan GET `?year=` diuji dari klien HTTP. Akun A berisi seed, B menerima `[]`, sesi tidak sah menerima 401. |
| [x] **REST03 · Klien Dio dan adaptor jurnal** | Radit, 5 jam | REST01 | Base URL dan timeout di satu konfigurasi; `DioJournalGateway` memetakan daftar dan operasi tulis ke kontrak store. Tes contoh JSON, query, bearer, 400/401/404/409 dan timeout. Cocokkan GET terhadap server REST02 begitu tersedia. |

**Gerbang akhir sprint:** jalankan login → GET tahunan terhadap Go/MongoDB dengan akun A dan B. Bila belum bisa, catat tahap yang gagal (kontrak, layanan, DB atau adaptor) dan lanjutkan hanya pekerjaan yang tidak bergantung padanya.

## Sprint 6 · 28–31 Desember — CRUD nyata dan integrasi layar

| Tiket | Pemilik / estimasi | Dependensi | Deliverable dan syarat selesai |
|---|---|---|---|
| [x] **REST04 · CRUD jurnal Go** | Ridwan, 4 jam | REST02 | POST 201, PATCH 200, DELETE 200 dengan ID; tanggal bentrok 409, entri akun lain 404, ID dan metadata sesuai kontrak. Uji kueri per pemilik dan perubahan tanggal lintas tahun. |
| [ ] **REST05 · Deploy HTTPS** | Ridwan, 4 jam | REST02; release backend perlu REST04 | Buat lingkungan uji eksternal sedini mungkin. Deploy versi yang memenuhi kontrak, atur konfigurasi privat, dan ulangi smoke login/CRUD dari jaringan lain. Catat host, revisi dan cara seed akun demo tanpa memublikasikan sandi. |
| [ ] **REST06 · Sesi Android dan peluncur rilis** | Radit, 6 jam | REST01, REST03; uji nyata setelah REST02 | Implementasikan adaptor autentikasi dan penyimpanan REST mengikuti kontrak, gunakan komponen UI/Provider yang ada, pindahkan `main.dart` dari placeholder ke komposisi REST. Verifikasi login, restore, rotasi, logout lokal saat server gagal, dan rute privat hilang. Ridwan meninjau bagian FE01/FE02. |
| [ ] **REST07 · Integrasi jurnal di Android** | Radit, 4 jam | REST03–REST06 | `main.dart` dengan URL HTTPS menyelesaikan tambah, ubah, hapus dan filter. Data bertahan setelah force stop dan buka ulang. Cek cache per tahun, draf konflik, serta refresh gagal sesudah mutasi tanpa write kedua. |

**Gerbang akhir sprint:** dua akun di Android dan backend yang sama; satu catatan per tanggal per akun; akun B tidak dapat membaca/mengubah/menghapus milik A. Uji batas 31 Desember → 1 Januari dengan data fiktif dan tanggal perangkat yang sah. [Progres 29 Desember](../SPRINT-TASK.md) memakai hasil yang sudah teruji pada saat presentasi; bila demo masih memakai mock, sebutkan apa yang belum terhubung.

## Sprint 7 · 1–3 Januari — Rilis, regresi dan pengumpulan

| Tiket | Pemilik / estimasi | Dependensi | Deliverable dan syarat selesai |
|---|---|---|---|
| [ ] **REST08 · Kandidat APK dan uji sesi/kalender** | Ridwan, 3 jam | REST05–REST07 | Build APK **release** dari `lib/main.dart`; pasang di ponsel pada jaringan di luar laptop; cek N01, login/restore/logout, tombol kembali, Kalender, Profil → Tentang, serta pergantian hari dan tahun. |
| [ ] **REST09 · Regresi jurnal dan pemulihan** | Radit, 3 jam | REST08 | Pada APK yang sama, ulangi 5 → 6 → 5, Senang 3/6, filter 2–5 = 3, konflik tanpa kehilangan draf, persistensi, kosong, dan putus jaringan sebelum/sesudah mutasi. Catat N02–N05 pada perangkat yang dipakai. |
| [ ] **REST10 · Dokumentasi dan verifikasi paket** | Radit, 3 jam | REST08–REST09 | Satukan PDF sesuai template; cantumkan endpoint aktual, versi, bukti Android dan hasil tes. Susun video maksimal 7 menit, uji akses tautan dan ekstraksi ZIP. README publik tanpa sandi; berikan akun demo terbatas lewat README pengumpulan privat. |
| [ ] **REST11 · Finalisasi dan unggah** | Ridwan, 2 jam | REST08–REST10 | Cocokkan identitas/foto tim; siapkan sumber Flutter dan Go, README, APK release dan PDF. Video tetap di luar ZIP. Salin APK sebelum `flutter clean`; unggah Edlink dan simpan bukti. Kedua anggota periksa ulang paket sebelum tenggat. |

**Urutan tanggal:** 1 Jan siapkan build kandidat; 2 Jan selesaikan uji ponsel dan perbaikan blocker; 3 Jan verifikasi salinan akhir, ekstrak ZIP dan unggah. Jika deploy terlambat, prioritaskan login, CRUD, pemisahan akun, HTTPS dan APK release. Tunda perubahan kosmetik atau fitur baru. Build mock tetap berguna untuk demo progres, tapi tidak memenuhi gerbang rilis REST.

## Cara menutup tiket dan gerbang rilis

- [ ] Sumber Go dan Flutter dipisah per PR/tiket. Catat commit, host, perangkat, skenario, hasil aktual dan tautan bukti. Tinjau silang bila kontrak atau alur modul pasangan berubah.
- [ ] Dari root masing-masing proyek: `go test ./...`, `flutter analyze`, `flutter test`, dan validasi OpenAPI. Uji mock tetap lulus, lalu cek Android REST lewat `flutter run -t lib/main.dart --dart-define-from-file=config.local.json`.
- [ ] `flutter build apk --release -t lib/main.dart --dart-define-from-file=config.local.json` lulus. Ulangi login, CRUD, reopen, ganti akun dan putus jaringan pada **APK yang akan dikumpulkan**, bukan APK debug.
- [ ] [U01–U12 dan N01–N05](../PRD.md#user-stories-dan-kriteria-penerimaan) memiliki status dan bukti sesuai fitur yang dikirim. Gagal uji pada login, CRUD, isolasi akun, persistensi atau akses APK memblokir rilis.
- [ ] ZIP berisi sumber Flutter, sumber backend, README, APK release dan PDF; tanpa `.env`, kunci, konfigurasi privat, build atau video. Pastikan URL API aktif dan akses repo/video dapat dibuka dosen. Ikuti [format nama ZIP Edlink](../PEMBAGIAN-TUGAS.md#paket-edlink--pdf-h-hlm-34).
