# PixelDay — A Year in Pixels

**Satu hari, satu warna, satu cerita.**

PixelDay adalah rancangan aplikasi jurnal suasana hati pribadi untuk Android. Pengguna memilih satu dari lima emoji dan menulis cerita singkat. Setiap hari yang tercatat menjadi satu piksel berwarna di kalender. Ketuk piksel untuk membaca kembali cerita hari itu.

**Status:** Kerangka Flutter Android tersedia. Demo mock dan backend masih dalam rencana pengerjaan.

## Fitur yang direncanakan

- **Jurnal harian:** Setiap akun dapat menyimpan satu entri per tanggal, berisi tanggal, suasana hati, judul, cerita, aktivitas, dan tingkat energi. Entri dapat diubah atau dihapus.
- **Kalender piksel:** Jelajahi catatan per bulan atau lihat pola suasana hati selama setahun.
- **Statistik bulanan:** Lihat jumlah hari yang tercatat, grafik frekuensi setiap suasana hati, dan suasana hati yang paling sering muncul. Hari tanpa catatan tidak ikut dihitung.

## Rancangan teknologi

Frontend menggunakan Flutter, Dart, dan Provider. Tahap pertama memakai data fiktif bersama dan simulasi login serta CRUD di memori. Setelah alur frontend teruji, Flutter akan memakai Dio untuk mengakses REST API Go. Backend Go menangani login, sesi, logout, dan CRUD jurnal dengan MongoDB.

## Kolaborasi frontend

| Anggota | Fokus | Branch pribadi |
|---|---|---|
| Ridwan · FE01–FE06 | Kerangka Flutter, sesi, kalender, detail, hapus, profil, dan pengujian | `ridwan` |
| Radit · FE07–FE12 | Kontrak dan data mock, editor, statistik, komponen bersama, Tentang, dan pengujian | `radit` |

Gunakan [tiga branch permanen](docs/PEMBAGIAN-TUGAS.md#skema-branch). Uji fitur di branch pribadi dengan mock, lalu minta pasangan meninjau pull request ke `main`. Setelah merge, sinkronkan kedua branch pribadi dari `main` dan [uji alur lintas fitur](docs/PEMBAGIAN-TUGAS.md#pengujian-frontend). Lihat [struktur folder](docs/PEMBAGIAN-TUGAS.md#struktur-proyek-flutter) dan [contoh perintah Git](docs/PEMBAGIAN-TUGAS.md#github-dan-serah-terima).

## Dokumentasi proyek

- [Spesifikasi produk](docs/PRD.md) — alur pengguna, rancangan teknis, dan skenario pengujian.
- [Pembagian tugas](docs/PEMBAGIAN-TUGAS.md) — tanggung jawab Ridwan dan Radit serta urutan integrasi.
- [Panduan kerja](docs/AGENTS.md) — aturan pengembangan dan perlindungan data pribadi.
