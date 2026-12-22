# PixelDay · Instruksi proyek

Gunakan [PRD.md](PRD.md) sebagai acuan produk dan [PEMBAGIAN-TUGAS.md](PEMBAGIAN-TUGAS.md) untuk tiket, pemilik, dependensi, uji dan kewajiban tugas besar. Simpan tiga Markdown ini berdampingan di root repo Flutter PixelDay. Gabungkan dengan instruksi repo yang sudah ada bila diperlukan.

1. Kenali maksud pengguna, area repo dan ID tugas. Jangan memulai implementasi dari permintaan tinjauan atau dokumentasi. Pastikan perubahan tema telah disetujui dosen sebelum implementasi sesuai PDF A, hlm. 1. Ikuti konfirmasi yang sudah diberikan tim.
2. Ridwan menangani FE01–FE06 dan Radit FE07–FE12. Baca kartu terkait dan PRD terlebih dahulu. Periksa status Git serta perubahan lokal. Bekerja hanya di area tiket. Sepakati perubahan kontrak dengan pemiliknya. Jangan menimpa pekerjaan pasangan atau mengubah proyek praktikum.
3. Gunakan Flutter, Dart, Provider dan Dio untuk Android. Backend Go menyediakan REST API untuk autentikasi dan CRUD jurnal, serta mengakses MongoDB melalui driver Go resmi. Pisahkan pekerjaan frontend dari perubahan layanan dan database.
4. Pertahankan enam field, satu entri per akun per tanggal lokal, lima mood dan warna tunggal per kode. Kalender serta statistik harus berasal dari JournalStore yang sama. Jangan menggunakan hari kosong sebagai mood. Pastikan filter tidak memengaruhi kalender.
5. Jaga cerita pribadi, sandi, token, kunci dan konfigurasi lokal di luar Git dan log. Gunakan data fiktif untuk pengujian. Jangan menggunakan fixture sebagai layanan aplikasi rilis.
6. Jalankan pemeriksaan yang relevan dan laporkan hasil aktual, bagian yang belum diuji, berkas yang diubah serta penjelasan sederhana agar anggota memahami implementasi. Gunakan identitas Git yang benar. Lakukan push hanya bila diminta dan jalankan flutter clean sebelumnya.

Contoh permintaan untuk memulai diskusi adalah “Saya Radit. Jelaskan FE07 dan cara menguji statistik seri menggunakan data PRD.”
