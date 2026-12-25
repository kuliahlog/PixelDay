# PixelDay · Hasil integrasi REST

**25 Desember 2026 · Draf laporan teknis untuk Radit dan Ridwan.** Basis `main` `b93ff9a`, perubahan lokal `feat/integrasi-rest`, aplikasi `1.0.0+1`. Pengujian memakai akun dan cerita fiktif. Paket ini belum memenuhi gerbang pengumpulan Edlink.

## Tujuan dan alur

Kalender dan Statistik perlu menampilkan cerita yang sama setelah pengguna menutup aplikasi, tanpa membuka cerita akun lain. Saat pengguna memilih tanggal, aplikasi membaca entri dari `JournalStore`. Editor mengirim enam field melalui Dio. Go menentukan pemilik dari sesi, memvalidasi data, lalu menulis ke MongoDB. Store memuat ulang tahun yang berubah dan kedua layar membaca hasil itu.

Ridwan Hakim Ramadhan (714240050) dan Radit (714240041) dapat memakai pembagian berikut untuk tinjauan dan presentasi. Pembagian mengikuti tiket, bukan catatan siapa yang membuat commit.

| Area | Implementasi dan bukti | Status |
|---|---|---|
| REST01 · bersama | [OpenAPI 3.1](radit/openapi.yaml) valid. Login dan refresh menyertakan `user_id` serta `email`. | Perlu persetujuan kedua anggota. |
| REST02, REST04 · Ridwan | [Go](../../backend/main.go), autentikasi, indeks, seed, GET dan mutasi. [Tes MongoDB](../../backend/api_test.go) pada database acak. | Lulus lokal. |
| REST03, REST06 · Radit | [Dio](../../lib/api/rest.dart), penyimpanan aman dan peluncur REST. Uji rotasi, timeout, respons usang dan logout. | Lulus lokal; tinjauan modul sesi oleh Ridwan belum dicatat. |
| REST05 · Ridwan | Docker Compose menjalankan API di balik Caddy. `/health` menghasilkan 204. | HTTPS lokal; butuh domain dan server publik. |
| REST07 · Radit | [Tes klien ke server](../../test/api/live.dart) dan uji antarmuka Android. | HTTPS dari mesin pengembang, HTTP debug di emulator. |
| REST08–09 · bersama | APK release dibangun dan dipasang. Uji CRUD antarlayar menggunakan APK debug. | Ulangi dengan APK release dan ponsel di jaringan lain. |
| REST10–11 · bersama | README, draf laporan, bukti layar, rekaman lokal dan contoh paket. | Template resmi, nama lengkap/foto tim, video publik, akun dosen dan unggahan perlu diverifikasi. |

## Lingkungan dan kontrak

Flutter 3.50.1, Dart 3.14.0, Provider 6.1.6, Dio 5.11.1, flutter_secure_storage 11.2.0, shared_preferences 2.5.6. Go lokal 1.27.5 (modul 1.26), driver MongoDB v2.11.0, MongoDB 8.0.40. Android 14 pada emulator Pixel 6a. Petunjuk: [README](../../README.md#pengujian).

Alamat pengujian klien HTTPS: `https://localhost:18443/api/v1` dengan CA privat yang diberikan khusus ke proses tes. Android debug menggunakan `http://127.0.0.1:18080/api/v1` melalui `adb reverse`. APK release uji memakai `https://localhost:18443`; instalasi dan halaman login diperiksa, bukan koneksi ke layanan publik. Jangan mendistribusikan APK tersebut sebagai rilis akhir.

| Operasi | Masukan | Hasil |
|---|---|---|
| POST `/auth/login` | Email dan sandi | 200 identitas, token akses 15 menit, refresh 30 hari, `expires_at` UTC. Kredensial salah: 401. |
| POST `/auth/refresh` | `refresh_token` | 200 pasangan token baru. Pemakaian ulang token lama: 401. |
| POST `/auth/logout` | Bearer dan refresh yang cocok | 204 tanpa isi. Pencabutan masih bisa dilakukan saat akses kedaluwarsa. |
| GET `/journal-entries?year=2026` | Bearer | 200 daftar tanggal menaik. Pada seed baru A memiliki 8 entri setahun, B menerima `[]`. |
| POST `/journal-entries` | Enam field | 201 entri dengan ID dan waktu server. Duplikat per akun: 409. |
| PATCH `/journal-entries/{id}` | Satu atau lebih field, `If-Match` saat menyunting dari aplikasi | 200 ID tetap. Versi lama: 412. Kepemilikan salah: 404. |
| DELETE `/journal-entries/{id}` | ID dan bearer | 200 `{"id":"…"}`; ID terhapus atau milik akun lain: 404. |

Contoh JSON disamarkan tersedia di [dokumentasi API](radit/TEKNOLOGI-API.md). Sandi di-hash dengan bcrypt, token dibuat acak dan disimpan dalam bentuk hash di server. Flutter menyimpan refresh token serta waktu kedaluwarsa akses di penyimpanan aman per origin. Preferensi biasa hanya memuat penanda izin pemulihan. Logout menghapus izin ini sebelum membersihkan token.

## Hasil pengujian

- `flutter analyze`: bersih. `flutter test`: 120 lulus, termasuk regresi mock, HTTP lokal, verifikasi sebelum menulis ulang, konflik, logout, pergantian tahun dan perubahan tanggal saat aplikasi tetap terbuka.
- `go vet ./...` dan `go test -race -count=1 -v ./...` dengan `TEST_MONGODB_URI`: lulus. Dua pengujian utama memeriksa input dan API dengan MongoDB nyata. Indeks dan seed dijalankan dua kali. Dua akun boleh mengisi tanggal yang sama; PATCH dan DELETE akun lain ditolak.
- `flutter test test/api/live.dart`: lulus terpisah melalui HTTPS lokal. Pengujian memakai server Go dan database nyata, serta pengganti penyimpanan perangkat untuk proses tes. Versi jurnal lama ditolak tanpa mengubah hasil suntingan baru.
- Android debug: login A, putuskan jalur jaringan sebelum menyimpan 4 Desember, periksa bahwa belum ada dokumen, sambungkan lagi, pilih **Periksa jurnal**, lalu kirim manual. Ada tepat satu dokumen pada tanggal itu. Ubah Marah menjadi Senang: 3 dari 6 hari (50%). Setelah penghentian paksa dan buka ulang, entri tetap Senang. Batal hapus mempertahankan entri. Konfirmasi mengembalikan statistik ke 2 dari 5 (40%).
- Profil → Tentang → kembali, logout A, login B: kalender kosong dan statistik 0 hari. Setelah perbaikan sesi, login, pemulihan setelah penghentian paksa dan logout diuji ulang. Buka ulang setelah logout menampilkan login, jumlah sesi server 0.

## Bukti emulator Android

| Kalender awal | Koneksi terputus | Detail setelah simpan | Statistik setelah ubah |
|---|---|---|---|
| ![Kalender](bukti/rest-calendar.png) | ![Draf dan tombol verifikasi](bukti/rest-recovery.png) | ![Detail enam field](bukti/rest-detail.png) | ![Senang 3 dari 6](bukti/rest-stats.png) |

## Kendala dan tindak lanjut

Driver Go menambahkan nama indeks ke objek konfigurasi. Pemakaian ulang objek itu membuat indeks sesi berbenturan. Setiap indeks kini memiliki konfigurasi sendiri. Pada jaringan terputus, aplikasi tidak bisa langsung mengetahui apakah server telah menyimpan cerita. Karena itu, aplikasi memeriksa daftar tahun tujuan sebelum membuka kembali tombol simpan. Jika perangkat lain mengubah entri, server memeriksa versi secara atomik dan editor mempertahankan draf yang ditolak.

| Cakupan PRD | Status bukti |
|---|---|
| U01–U06, U08–U09 | Alur utama diuji di emulator dan tes otomatis. Ulangi skenario lengkap pada APK final. |
| U07, U11–U12 | Ada regresi Flutter untuk kalender, filter dan emoji. Filter 2–5 Desember serta tampilan tahunan masih perlu rekaman di APK final. |
| U10 | Navigasi berfungsi; konfirmasi nama lengkap Radit dan foto kedua anggota. |
| N01–N02 | Belum ada uji ponsel fisik dari jaringan lain atau pengukuran 366 entri di bawah 300 ms. |
| N03–N04 | Ada uji pemulihan dan isolasi akun. Ulangi pemutusan saat dan setelah commit pada server tujuan. |
| N05 | Regresi widget beberapa ukuran tersedia; periksa keyboard, kontras dan pengurangan gerak pada perangkat akhir. |

Sebelum **3 Januari 2027 pukul 20.00 WIB**, jalankan [langkah deploy dan build](../../README.md#deploy-https-dan-apk), lalu lengkapi [paket Edlink](../PEMBAGIAN-TUGAS.md#paket-edlink--pdf-h-hlm-34). Masukkan sandi akun demo terbatas hanya di salinan privat untuk dosen. [Repositori](https://github.com/kuliahlog/PixelDay) dan tautan video akhir perlu diuji dari akun lain.
