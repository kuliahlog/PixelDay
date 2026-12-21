# PixelDay — A Year in Pixels

**Satu hari, satu warna, satu cerita.**

PixelDay adalah rancangan aplikasi jurnal suasana hati pribadi untuk Android. Pengguna memilih satu dari lima emoji dan menulis cerita singkat. Setiap hari yang tercatat menjadi satu piksel berwarna di kalender. Ketuk piksel untuk membaca kembali cerita hari itu.

**Status:** Proyek masih dalam tahap perancangan. Kode aplikasi Flutter belum tersedia.

## Fitur yang direncanakan

- **Jurnal harian:** Setiap akun dapat menyimpan satu entri per tanggal, berisi tanggal, suasana hati, judul, cerita, aktivitas, dan tingkat energi. Entri dapat diubah atau dihapus.
- **Kalender piksel:** Jelajahi catatan per bulan atau lihat pola suasana hati selama setahun.
- **Statistik bulanan:** Lihat jumlah hari yang tercatat, grafik frekuensi setiap suasana hati, dan suasana hati yang paling sering muncul. Hari tanpa catatan tidak ikut dihitung.

## Rancangan teknologi

Aplikasi menggunakan Flutter dan Dart, dengan Provider untuk mengelola data antarlayar. Dio menangani permintaan HTTP ke Supabase Auth untuk autentikasi dan Supabase REST API untuk mengakses jurnal di PostgreSQL.

## Dokumentasi proyek

- [Spesifikasi produk](docs/PRD.md) — alur pengguna, rancangan teknis, dan skenario pengujian.
- [Pembagian tugas](docs/PEMBAGIAN-TUGAS.md) — tanggung jawab Ridwan dan Radit serta urutan integrasi.
- [Panduan kerja](docs/AGENTS.md) — aturan pengembangan dan perlindungan data pribadi.
