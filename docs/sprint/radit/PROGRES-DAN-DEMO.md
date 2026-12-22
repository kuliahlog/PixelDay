# PixelDay · Lembar progres dan latihan demo Radit

**Radit · 714240041 · FE07–FE12** — Bahan untuk dipindah ke Lembar Progress TB. Tanggal di bawah adalah jadwal presentasi. Hasil teknis dicatat **22 Desember 2026**, memakai data fiktif.

## Pertemuan 14 · 22 Desember

| Bagian | Isi untuk lembar progres |
|---|---|
| Progres | Tema disetujui menurut konfirmasi tim. Selesai model enam field, kontrak gateway, seed dua akun, CRUD lokal, komponen bersama dan pemetaan lima mood. Editor dan Statistik sudah dapat didemokan di branch `radit`. |
| Kendala | Jika penyimpanan berhasil tetapi GET berikutnya gagal, pengiriman ulang bisa membuat duplikasi. |
| Solusi | Bedakan hasil tulis dan hasil muat ulang. Setelah konfirmasi, tombol pemulihan hanya mengulang GET. Jika hasil belum pasti, periksa data terlebih dahulu. |
| Rencana | Ulangi simulasi 4 Desember, tunjukkan perubahan grafik, lalu verifikasi bersama setelah rute utama dipasang. |
| Bukti | `6ac7e7e`, `fd532fa`, `41c61e2`, `71a0eed`, `6fe5237` · [Sprint 1](../SPRINT-1-RADIT.md) · [grafik](../bukti/fe07-senang.png) |

## Pertemuan 15 · 29 Desember — bahan awal

| Bagian | Hasil yang sudah dapat ditunjukkan |
|---|---|
| Progres | Dari Kalender, tambah jurnal Marah → 6 hari. Ubah menjadi Senang → 3/6 atau 50%. Hapus → 5 hari. Filter 2–5 → 3 hari, sedangkan Kalender tetap berisi 5 piksel. Profil → Tentang → kembali mempertahankan sesi. |
| Kendala | Setelah menjelajahi tahun berbeda, Statistik sempat menunggu data tahun yang salah. Perubahan tanggal perangkat ke belakang juga dapat membuat filter lama tidak valid. |
| Solusi | Saat Statistik aktif, pulihkan tahun yang sesuai dari cache dan kembalikan rentang yang menjadi mendatang ke periode hari ini. |
| Rencana | Cantumkan commit gabungan dan tanggapan dosen setelah pertemuan. Sesudah regresi bersama, uji HTTP nyata, akses dua akun dan persistensi saat aplikasi dibuka kembali. |
| Bukti | `94d28e9`, `2e51331`, `4ebff71`, `958e2be` · [regresi](../../../test/features/journal/sync_regression_test.dart) · [laporan](Laporan-Radit.pdf) · [slide](Presentasi-Radit.pptx) |

## Naskah praktik individu

Rekaman lokal `PixelDay-Demo-Radit.mp4` berdurasi **01:53**, H.264 1920 × 1080, 24 fps, dengan keterangan di layar. Rekaman ini menggunakan peluncur integrasi mandiri. Berikut contoh narasi untuk demo langsung.

| Waktu | Aksi dan penjelasan |
|---|---|
| 00:00–00:14 | “Ada lima hari tercatat. Dua di antaranya Senang, jadi 40%. Saya buka 4 Desember dan tekan Simpan dengan form kosong. Pesan muncul di bawah isian yang salah.” |
| 00:14–00:33 | “Saya pilih Marah, energi 3 dan mengisi tiga kolom teks. Energi berdiri sendiri. Form tetap bisa digulir dan tombol Simpan tersedia saat keyboard terbuka.” |
| 00:33–00:56 | “Tanggal 4 menjadi merah. Grafik kini mencatat enam hari. Saya buka Detail dari piksel tersebut dan ubah mood menjadi Senang.” |
| 00:56–01:18 | “Senang menjadi tiga dari enam atau 50%. Saya batalkan hapus dulu untuk memastikan entri masih ada, lalu konfirmasi. Total kembali lima.” |
| 01:18–01:36 | “Saya pilih tanggal 2 sampai 5. Tanggal 4 sudah kosong. Tiga mood masing-masing satu hari. Kalender tetap memuat kelima entri karena filter hanya dipakai saat menghitung ringkasan.” |
| 01:36–01:53 | “Nama di Tentang mengikuti data Profil. Setelah kembali dan membatalkan logout, akun yang sama masih aktif.” |

**Tambahan wajib untuk Progres 2:** jalankan mode Statistik lewat `flutter run -t test/features/journal/demo_radit.dart` dari proses baru. Ketuk awan dicoret sebelum **+**, isi enam field kemudian Simpan. Tunjukkan [peringatan GET gagal](../bukti/fe12-retry.png). Tekan **Muat ulang**. Grafik harus berisi enam hari. Bagian kegagalan ini diperagakan terpisah dari video integrasi.

## Pertanyaan individu

- **Mengapa jumlah label 33% + 33% + 33% hanya 99%?** Tiap label dibulatkan sendiri. Panjang batang dihitung dari pecahan asli, dan pengecekan total memakai jumlah hari.
- **Mengapa tidak membuat jurnal baru saat pindah tanggal?** ID adalah identitas entri. Tanggal hanya salah satu field. Mempertahankan ID menghindari duplikasi dan menjaga rute Detail.
- **Mengapa satu GET tahunan?** Maksimum 366 entri per akun. Daftar yang sama bisa dibaca Kalender dan Statistik. Memilih bulan lain pada tahun yang sudah dimuat cukup membaca cache.
- **Apa yang terjadi ketika pengguna lain masuk?** Store dan periode dibersihkan. Nomor permintaan dan penanda sesi membuat jawaban lambat dari akun lama diabaikan.
- **Bagaimana melacak dari UI ke data?** Mulai dari `JournalForm._submit` → `EditorPage._save` → `JournalStore._mutate` → gateway → `_read` → `StatsPage` → `summarize` → `MoodBars`. Demo memakai gateway memori. Kontrak layanan mendatang ada di [Teknologi dan API](TEKNOLOGI-API.md).

## Penyusunan akhir tim

Sediakan maksimal 7 menit. Rencana 6:30: login dan pemulihan sesi (0:00–1:00), validasi dan tambah (1:00–3:00), detail dan kalender tahunan (3:00–4:00), perubahan grafik dan filter (4:00–5:00), hapus dan Profil (5:00–6:00), Tentang serta logout (6:00–6:30). Rekam ulang terhadap layanan aktif sebelum pengumpulan. Taruh video di YouTube atau Drive, di luar ZIP. Uji tautan dari akun yang bukan pemilik.
