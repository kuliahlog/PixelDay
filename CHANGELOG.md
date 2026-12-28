# Changelog PixelDay

## 1.2.0 — 28 Desember 2026

- Ikon Android dan layar pembuka memakai logo kalender PixelDay.
- Halaman masuk dan daftar mendapat tampilan Cozy Pixel dengan langit pastel dan karakter mood.
- Pengantar interaktif menampilkan kalender berwarna dan animasi statistik. Ketuk atau geser tips di atas formulir.
- Animasi menghormati pengaturan pengurangan gerak.

Pilih APK ARM64 untuk sebagian besar HP Android modern, atau ARM 32-bit untuk perangkat armeabi-v7a. Pembaruan memakai sertifikat rilis yang sama dengan v1.1.0.


## 1.1.0 — 28 Desember 2026

**Kini kamu bisa membuat akun sendiri.** Buka PixelDay, pilih **Belum punya akun? Daftar**, lalu isi email, sandi minimal 8 karakter, dan konfirmasi sandi. Setelah berhasil, kamu langsung masuk ke kalender pribadi yang masih kosong. Sudah punya akun? Masuk dengan email dan sandi yang biasa kamu gunakan.

### Pilih satu APK

| Unduhan | Untuk perangkat |
| --- | --- |
| **[PixelDay v1.1.0 · ARM64](https://github.com/kuliahlog/PixelDay/releases/download/v1.1.0/PixelDay-v1.1.0-arm64-v8a.apk)** | Pilihan pertama untuk sebagian besar HP Android modern. |
| [PixelDay v1.1.0 · ARM 32-bit](https://github.com/kuliahlog/PixelDay/releases/download/v1.1.0/PixelDay-v1.1.0-armeabi-v7a.apk) | HP Android lama yang menggunakan `armeabi-v7a`. |

Unduh APK dari HP, buka file, lalu pilih **Instal**. Jika diminta, izinkan pemasangan dari aplikasi yang kamu pakai untuk membuka APK. Pilih file `.apk`, bukan arsip *Source code*. PixelDay memerlukan internet dan langsung terhubung ke server PixelDay.

**Pembaruan dari versi uji:** v1.1.0 memakai kunci rilis tetap. Jika Android menolak pembaruan, pastikan kamu tahu email dan sandi serta semua catatan sudah tersimpan di server. Copot APK uji, instal v1.1.0, lalu masuk kembali dengan akun yang sama. Mencopot aplikasi menghapus data lokal, termasuk sesi login.

### Perubahan sejak `v1.0.0-render-test.3`

- **Pendaftaran terbuka.** Buat akun tanpa kode undangan. Setiap akun baru memiliki jurnal terpisah.
- **Validasi formulir.** Aplikasi memberi tahu jika format email keliru, sandi terlalu pendek, konfirmasi berbeda, atau email sudah terdaftar.
- **Navigasi masuk dan daftar.** Saat kembali ke halaman masuk, alamat email dipertahankan dan kolom sandi dikosongkan.
- **Pembaruan Android.** Kedua APK kini memakai sertifikat rilis yang sama. File `SHA256SUMS.txt` tersedia untuk memeriksa integritas unduhan.

### Catatan penggunaan

Jika server lama tidak digunakan, proses masuk atau daftar pertama bisa memerlukan waktu hingga 90 detik saat server aktif kembali. Tunggu sampai proses selesai sebelum mencoba ulang.

[Lihat perubahan kode](https://github.com/kuliahlog/PixelDay/compare/v1.0.0-render-test.3...v1.1.0) · [Laporkan masalah](https://github.com/kuliahlog/PixelDay/issues)
