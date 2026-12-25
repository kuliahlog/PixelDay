# PixelDay — A Year in Pixels

**Satu hari, satu warna, satu cerita.**

PixelDay adalah aplikasi jurnal suasana hati pribadi untuk Android. Pengguna memilih satu dari lima emoji dan menulis cerita singkat. Setiap hari yang tercatat menjadi satu piksel berwarna di kalender. Ketuk piksel untuk membaca kembali cerita hari itu.

**Status:** integrasi Flutter → Dio → Go → MongoDB diuji lokal. [Bukti dan batas pengujian Android](docs/sprint/HASIL-REST.md). Host publik dan akun untuk dosen belum tersedia.

## Fitur

- **Jurnal harian:** Setiap akun dapat menyimpan satu entri per tanggal, berisi tanggal, suasana hati, judul, cerita, aktivitas, dan tingkat energi. Entri dapat diubah atau dihapus.
- **Kalender piksel:** Jelajahi catatan per bulan atau lihat pola suasana hati selama setahun.
- **Statistik bulanan:** Lihat jumlah hari yang tercatat, grafik frekuensi setiap suasana hati, dan suasana hati yang paling sering muncul. Hari tanpa catatan tidak ikut dihitung.

## Menjalankan REST lokal

Gunakan Flutter 3.50.1, Go ≥1.26, Docker dan satu Android yang terhubung ke `adb`. Jalankan dari root dengan Bash. Bila memakai MongoDB yang sudah ada, isi `MONGODB_URI` sendiri. Gunakan database khusus demo.

```bash
docker run -d --name pixelday-mongo -p 127.0.0.1:27017:27017 -v pixelday-data:/data/db mongo:8.0
export MONGODB_URI=mongodb://127.0.0.1:27017 MONGODB_DATABASE=pixelday_demo
read -rsp 'Sandi demo A: ' DEMO_PASSWORD_A
read -rsp 'Sandi demo B: ' DEMO_PASSWORD_B
export DEMO_PASSWORD_A DEMO_PASSWORD_B
go -C backend run . seed
unset DEMO_PASSWORD_A DEMO_PASSWORD_B
HOST=127.0.0.1 go -C backend run .
```

Pilih dua sandi berbeda, masing-masing 12–72 byte. Perintah `seed` membuat `demo-a@pixelday.app` (tiga entri November dan lima Desember 2026) serta `demo-b@pixelday.app` (kosong). Jalankan sekali pada database baru. Mengulang dengan sandi sama menambahkan kembali tanggal contoh yang kosong tanpa mengganti isian yang ada. Server biasa tidak menjalankan seed.

Terminal kedua:

```bash
curl -i http://127.0.0.1:8080/health
flutter pub get
adb reverse tcp:8080 tcp:8080
flutter run -t lib/main.dart --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

`/health` mengembalikan 204 jika MongoDB dapat dijangkau. HTTP hanya diizinkan untuk `127.0.0.1` pada debug. Setelah selesai, `adb reverse --remove tcp:8080`. Untuk demo tanpa server, `flutter run -t lib/main_mock.dart` memakai data terpisah di memori.

## Deploy HTTPS dan APK

1. Pada server dengan Docker Compose, arahkan DNS ke server dan buka TCP 80/443 untuk Caddy. Siapkan MongoDB privat yang dapat dijangkau dari kontainer API, dengan akun khusus database aplikasi. Untuk koneksi jarak jauh gunakan TLS.
2. Salin `backend/.env.example` menjadi `backend/.env` di **server**. Isi `API_DOMAIN` dengan nama domain saja, `MONGODB_URI` dan `MONGODB_DATABASE`. Kosongkan `DEMO_PASSWORD_A/B` setelah seed. `HOST` dan `PORT` digunakan untuk proses Go langsung, bukan Compose.
3. Di `backend/`, jalankan `docker compose build api`, lalu `docker compose run --rm -e DEMO_PASSWORD_A -e DEMO_PASSWORD_B api seed` dengan dua sandi yang diekspor di shell seperti langkah lokal. Hapus variabel sandi dari shell. Jalankan `docker compose up -d` dan periksa `curl -i https://<domain>/health` dari jaringan lain. Hanya Caddy yang menerbitkan port; simpan volume sertifikat selama pembaruan.
4. Di root Flutter buat `config.local.json` berisi `{"API_BASE_URL":"https://<domain>"}`. Ganti `<domain>` dengan host aktif; tanpa `/api/v1`, sandi atau URI database. Jalankan:

```bash
flutter run -t lib/main.dart --dart-define-from-file=config.local.json
flutter build apk --release -t lib/main.dart --dart-define-from-file=config.local.json
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Konfigurasi Android saat ini menandatangani build release dengan kunci debug untuk uji kelas. Ulangi [gerbang rilis](docs/PRD.md#gerbang-rilis) di ponsel yang memakai jaringan lain. Salin APK yang sudah diuji keluar `build/` sebelum `flutter clean`.

## Pengujian

```bash
flutter analyze
flutter test
go -C backend vet ./...
TEST_MONGODB_URI=mongodb://127.0.0.1:27017 go -C backend test -race -count=1 -v ./...
uvx --from openapi-spec-validator openapi-spec-validator docs/sprint/radit/openapi.yaml
```

Tanpa `TEST_MONGODB_URI`, tes MongoDB dilewati. Dengan variabel tersebut, tes membuat dan menghapus database acak `pixelday_test_*`. Untuk menguji **seluruh rantai** dengan server berjalan dan database demo baru, ekspor kembali `DEMO_PASSWORD_A` dan `DEMO_PASSWORD_B`, lalu jalankan `API_BASE_URL=http://127.0.0.1:8080 flutter test test/api/live.dart`. Tes menulis, mengubah, dan menghapus catatan fiktif 4 Desember. Untuk HTTPS uji dengan CA privat, berikan `TEST_CA_FILE` berupa jalur sertifikat CA publik saat tes. Bersihkan variabel sandi setelahnya.

## Kolaborasi frontend

| Anggota | Fokus | Branch pribadi |
|---|---|---|
| Ridwan Hakim Ramadhan · 714240050 · FE01–FE06 | Kerangka Flutter, sesi, kalender, detail, hapus, profil, dan pengujian | `ridwan` |
| Radit · 714240041 · FE07–FE12 | Kontrak dan data mock, editor, statistik, komponen bersama, Tentang, dan pengujian | `radit` |

Gunakan [tiga branch permanen](docs/PEMBAGIAN-TUGAS.md#skema-branch). Uji fitur di branch pribadi dengan mock, lalu minta pasangan meninjau pull request ke `main`. Setelah merge, sinkronkan kedua branch pribadi dari `main` dan [uji alur lintas fitur](docs/PEMBAGIAN-TUGAS.md#pengujian-frontend). Lihat [struktur folder](docs/PEMBAGIAN-TUGAS.md#struktur-proyek-flutter) dan [contoh perintah Git](docs/PEMBAGIAN-TUGAS.md#github-dan-serah-terima).

## Dokumentasi proyek

- [REST OpenAPI 3.1](docs/sprint/radit/openapi.yaml) · [Implementasi](docs/IMPLEMENTATION-PLAN-REST.md) · [Sprint](docs/sprint/SPRINT-REST.md) · [Hasil uji](docs/sprint/HASIL-REST.md).

- [Spesifikasi produk](docs/PRD.md) — alur pengguna, rancangan teknis, dan skenario pengujian.
- [Pembagian tugas](docs/PEMBAGIAN-TUGAS.md) — tanggung jawab Ridwan dan Radit serta urutan integrasi.
- [Panduan kerja](docs/AGENTS.md) — aturan pengembangan dan perlindungan data pribadi.
