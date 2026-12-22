# PixelDay · Hasil individu Radit setelah FE05 dan FE06

**22 Desember 2026 · branch `radit` · commit kode `958e2be` · 103/103 tes lulus.** Pengujian pada Flutter 3.50.1 dan Dart 3.14.0. Hasil ini melengkapi [Sprint 1](../SPRINT-1-RADIT.md) dan [Sprint 2–4](../SPRINT-2-4-RADIT.md).

## Materi siap ditinjau

- [Laporan individu, enam halaman A4](Laporan-Radit.pdf) dan [presentasi, delapan slide](Presentasi-Radit.pptx).
- [Progres mingguan, narasi demo dan latihan tanya jawab](PROGRES-DAN-DEMO.md).
- [Teknologi dan API](TEKNOLOGI-API.md), [rancangan OpenAPI 3.1](openapi.yaml) untuk tujuh operasi. `openapi-spec-validator` lulus. Belum ada panggilan HTTP ke layanan nyata.
- Berkas lokal di folder `../PixelDay-Radit/` relatif terhadap **root proyek**, di luar Git: `PixelDay-Demo-Radit.mp4` (01:53, teks penjelas), `PixelDay-Mock-Debug-958e2be.apk`, salinan PDF dan PPTX. Video dan APK debug tidak masuk ZIP sumber.

## Cara menjalankan peluncur mandiri

```bash
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=INTEGRATED=true -t test/features/journal/demo_radit.dart
```

Mode `INTEGRATED` membuka Kalender `demo-a` dengan tab Statistik dan Profil. [Peluncur](../../../test/features/journal/demo_radit.dart) memakai `SessionGate`, `AppShell`, rute FE01, Kalender, Detail, Profil, Editor, Statistik dan Tentang. Sesi dan basis data berada di memori, sehingga memulai ulang proses mengembalikan seed. Tanggal acuan 21 Desember 2026. Untuk simulasi GET gagal, jalankan tanpa `--dart-define`. Untuk pengukuran 366 hari gunakan `--dart-define=BENCHMARK=true` saja.

| Commit | Hasil |
|---|---|
| `d6c3e21`, `2e51331` | Sinkronisasi `origin/main` `4895072` dan uji Profil FE05 → Tentang FE11 → kembali. Nama memakai `teamMemberNames` dari FE05. Versi demo dibandingkan dengan `pubspec.yaml` serta `versionName` dan `versionCode` Android. |
| `4ebff71` | FE07: saat jam mundur, filter yang berubah menjadi tanggal mendatang sebelumnya memicu `ArgumentError`. [Uji regresi](../../../test/features/stats/summary_test.dart) memundurkan hari ke 4 Desember, lalu 30 November. Grafik pulih pada bulan yang sah. |
| `47b8039`, `f95f99d` | Dokumentasi kontrak API dan lima bukti Android dari rekaman alur terpadu. |
| `b8d1bbc`, `958e2be` | Sinkronisasi `origin/main` `e90a8b4` (FE06). [Regresi FE12](../../../test/features/journal/sync_regression_test.dart) memakai `journalGatewayBuilder` untuk GET lambat dan menelusuri piksel → tambah → edit → filter satu hari → batal hapus → hapus. Batal menjaga filter, konfirmasi menghapus filter dan mengembalikan grafik 5 hari. |
| `93cfa60` | PDF, PPTX, lembar progres, dan naskah penjelasan kode. |

## Bukti emulator Android 14 API 34 · Pixel 6a

Rekaman integrasi pada `2e51331` menggunakan `demo-a`. Simpan kosong menampilkan lima pesan karena tanggal sudah terisi. Tambah Marah dan energi 3 pada 4 Desember: piksel merah dan total 6 hari. Buka Detail lalu ubah menjadi Senang: piksel hijau dan Senang 3/6. Batal hapus mempertahankan cerita. Konfirmasi mengembalikan 5 hari, Senang 2/5. Filter 2–5 menghasilkan tiga mood seri. Profil → Tentang → kembali → batal logout mempertahankan akun.

| Validasi | Isian form | Edit menjadi Senang |
|---|---|---|
| ![Pesan per isian](../bukti/fe08-validasi.png) | ![Enam nilai](../bukti/fe08-form.png) | ![Senang 50 persen](../bukti/fe07-senang.png) |

| Filter 2–5 | Tentang dari Profil | Akun B sesudah logout |
|---|---|---|
| ![Tiga mood seri](../bukti/fe07-seri.png) | ![Versi dan nama FE05](../bukti/fe11-fe05.png) | ![Nol entri](../bukti/fe12-akun-kosong.png) |

## Pemeriksaan ZIP sumber dan APK debug

1. `flutter analyze --no-pub` bersih. Setelah `flutter clean`, buat ZIP dari `git archive --format=zip --prefix=PixelDay/ 958e2be`. CRC 111 berkas valid. Pemeriksaan nama berkas tidak menemukan `build/`, `.dart_tool/`, `.git/`, konfigurasi lokal, `.env` selain `.env.example`, keystore, atau video.
2. Ekstrak ke direktori baru. Jalankan `flutter pub get --offline` memakai cache lokal, lalu `flutter test --no-pub -r expanded`: **103 tes lulus**, termasuk FE06 dan FE12.
3. `flutter build apk --debug --no-pub --dart-define=INTEGRATED=true -t test/features/journal/demo_radit.dart` berhasil dari hasil ekstraksi. Salin APK dan periksa dengan `apksigner verify` serta `aapt dump badging`: paket `id.ac.ulbi.pixelday`, versi `1.0.0+1`, target SDK 36. SHA-256 APK salinan: `56f0781c4a6e294dfd56ea7b64a429073c3abe2edaedb08a5f09e6e1b8460837`.
4. Pasang APK salinan pada emulator baru. `demo-a` menunjukkan lima hari. Logout terkonfirmasi membuka Login. Masuk lewat form sebagai `demo-b`: Kalender kosong, Statistik nol pada seluruh batang tanpa pemenang, Profil menampilkan akun B. Bukti kanan bawah diambil dari APK ini. `flutter clean` dijalankan juga di folder ekstraksi.

## Sebelum pengumpulan

- Uji `lib/main_mock.dart` bersama pada commit `main` yang sudah memasang tiga modul Radit. Catat hasil FE06 + FE12 di issue tim. Peluncur mandiri di atas masih diperlukan pada basis `e90a8b4`.
- Lengkapi nama resmi dan foto pada FE05. Gunakan template resmi untuk menyatukan bagian tim, tangkapan layar rilis, contoh respons HTTP aktual, serta tautan video final.
- Pada 22 Desember, permintaan tanpa login ke [repositori](https://github.com/kuliahlog/PixelDay) menghasilkan **HTTP 404**, sedangkan `git fetch` dengan akses pengembang berhasil. Pastikan akun dosen diberi akses dan uji kembali tautan repo serta video.
- Lakukan verifikasi akhir setelah tersedia backend, APK release, README khusus Edlink, dan ZIP tim. Ekstrak ulang, uji akun demo dan persistensi di ponsel, lalu cocokkan isi dengan [syarat pengumpulan](../../PEMBAGIAN-TUGAS.md#dokumentasi-dan-pengumpulan). Batas resmi 3 Januari 2027 pukul 20.00 WIB.
