# Pendaftaran PixelDay (perluasan FE02)

Pengguna baru dapat membuat akun sendiri dari **Belum punya akun? Daftar**. Pilihan terbuka untuk semua menghilangkan pembagian kode undangan, dengan konsekuensi siapa pun dapat membuat akun. Tiap akun tetap hanya mengakses jurnalnya sendiri.

Halaman **Buat akun** mengikuti form Cozy Pixel yang ada: email, sandi, konfirmasi sandi, tombol **Daftar**, dan tautan **Sudah punya akun? Masuk**. Pertahankan email saat berpindah, kosongkan sandi, dan jangan kirim konfirmasi ke server. Tampilkan kesalahan di form dan cegah pengiriman ganda.

`POST /api/v1/auth/register` menerima email unik dan sandi minimal 8 karakter, maksimal 72 byte UTF-8. Backend menyimpan hash bcrypt dan mengembalikan sesi seperti login. Sesi tersimpan membuka jurnal kosong otomatis. Email duplikat tidak mengubah akun lama. Tidak ada OTP atau reset sandi pada alur ini.
