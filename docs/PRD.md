# PixelDay

A Year in Pixels

**Satu hari, satu warna, satu cerita.**

Jurnal suasana hati pribadi untuk Android. Pilih emoji, tulis cerita singkat, lalu lihat hari itu menjadi satu piksel di kalender.

Product Requirements Document · 21 Desember 2026 · Rancangan versi 1.0

---

## Ringkasan produk

> **Usulan judul tugas besar**  
> PixelDay — Aplikasi Jurnal Suasana Hati Harian dengan Kalender Piksel Interaktif dan Visualisasi Statistik Bulanan Berbasis Flutter dan REST API.

### Masalah yang ingin diselesaikan

Catatan harian sering tersimpan sebagai daftar panjang. Untuk mengingat kapan terakhir kali merasa senang atau lelah, pengguna harus membaca banyak entri. PixelDay memberi setiap tanggal satu warna dan satu penanda suasana hati. Ketuk tanggal untuk menemukan kembali ceritanya.

| Persona ilustratif | Kebutuhan | Jawaban produk |
|---|---|---|
| Nara, 22 tahun | Ingin menulis singkat sebelum tidur, tanpa form yang panjang. | Tanggal hari ini terisi otomatis. Pilih emoji dan energi, isi judul, cerita dan aktivitas, lalu simpan. |
| Bayu, 26 tahun | Ingin mengingat apa yang terjadi pada minggu tertentu. | Lihat pola setahun, buka bulan, saring rentang tanggal, lalu baca detail dari salah satu piksel. |

### Contoh satu perjalanan

Pada 21 Desember, Nara memilih **Senang**, memasukkan judul “Sore di taman”, cerita “Akhirnya sempat berjalan bersama teman”, aktivitas “Jalan kaki” dan energi 4 dari 5. Setelah tersimpan, tanggal 21 berwarna hijau. Saat Nara mengubah mood ke Lelah, piksel menjadi ungu dan grafik langsung menghitung ulang. Bila entri dihapus, tanggal itu kembali kosong.

### Tujuan dan cara mengukurnya

- **Cepat mencatat.** Target internal, dua dari tiga pengguna uji dapat membuat entri pertama dalam 60 detik setelah login tanpa bantuan.
- **Mudah ditemukan.** Dua dari tiga pengguna dapat membuka kembali cerita pada tanggal yang diminta dalam 20 detik.
- **Konsisten.** Satu tanggal milik satu akun mempunyai paling banyak satu entri. Jumlah piksel terisi dalam bulan yang sama persis dengan jumlah hari tercatat di statistik.

**Cara memakai dokumen.** Bagian produk menjelaskan alur dan tampilan. Bagian teknik mengatur data, layanan dan kontrak Dart. Bagian akhir berisi uji U01–U12 dan target N01–N05. Pembagian kerja ada di [PEMBAGIAN-TUGAS.md](PEMBAGIAN-TUGAS.md).

**Status.** Spesifikasi ini belum merupakan hasil implementasi. Jadwal pengajuan 15–18 Desember telah lewat. Konfirmasikan perubahan tema dengan dosen sebelum implementasi sesuai *Syarat Tugas Besar - 2026.pdf*, A dan K, hlm. 1 dan 5.

---

## Lingkup versi pertama

**Must Have** meliputi kewajiban akademik dan fungsi yang menjadi identitas PixelDay. **Should Have** termasuk target tim yang dapat disederhanakan jika waktunya terbatas. **Could Have** disimpan untuk versi lanjutan. Teknologi dan batas produk merupakan keputusan rancangan kecuali disebut sebagai aturan PDF.

| ID | Prioritas | Hasil yang harus terlihat | Dasar |
|---|---|---|---|
| F01 | Must | Daftar akun, login, pulihkan sesi, logout dengan konfirmasi. | PDF B2–B3, hlm. 2 |
| F02 | Must | Kalender bulanan interaktif dan ringkasan piksel setahun. Buka cerita dari tanggal. | Produk |
| F03 | Must | Tambah, baca, ubah dan hapus jurnal lewat REST. Semua enam field tampil dan dapat diedit. Refresh sesudah setiap perubahan. | PDF B1, hlm. 1 |
| F04 | Must | Grafik lima batang per bulan, total hari tercatat, mood terbanyak termasuk seri. | Produk |
| F05 | Must | Validasi, loading, error, kosong, sukses dan tampilan adaptif. | PDF B3–B5, hlm. 2 |
| F06 | Must | Profil dua anggota dan halaman Tentang yang terpisah. | PDF B6–B7, hlm. 2 |
| F07 | Should | Filter tanggal mulai dan akhir pada statistik serta daftar tanggal yang cocok. | Produk dan nilai tambah PDF C, hlm. 2 |
| F08 | Should | Animasi pemilihan emoji yang tetap jelas saat gerakan dikurangi. | Produk dan nilai tambah PDF C, hlm. 2 |
| F09 | Could | Pengingat menulis dengan jadwal lokal yang dapat dimatikan. | Di luar rilis pertama |

### Pilihan untuk menjaga cakupan

- **Satu akun, satu jurnal pribadi.** Pendaftaran terbuka untuk semua. Setiap akun baru mulai dengan jurnal kosong. Reset sandi, berbagi publik, lampiran dan penulisan luring ditunda.
- **Satu entitas, enam field.** Kalender dan grafik dihitung di ponsel dari entri akun aktif. Tidak perlu tabel statistik, layanan AI atau layanan grafik eksternal.
- **Bahasa Indonesia.** Mood tetap memakai lima pilihan yang disepakati. Grafik hanya merangkum catatan pengguna. Jangan memberi diagnosis, skor kesehatan atau penilaian atas hari yang kosong.
- **Jika terlambat.** Tunda F09, sederhanakan animasi menjadi transisi warna lalu utamakan penyaring satu tanggal jika rentang belum siap. Laporkan perubahan lingkup dan sesuaikan uji serta dokumentasi.

---

## Kalender dan interaksi piksel

**Beranda bulanan.** Buka bulan yang memuat hari ini. Tampilkan pemilih bulan dan tahun, tombol Hari ini, tombol Bulan/Tahun, legenda serta aksi Catat hari ini. Bila hari ini sudah tercatat, tombol berubah menjadi Lihat hari ini.

```text
Desember 2026                         Bulan  /  Tahun
Sen     Sel     Rab     Kam     Jum     Sab     Min
        01 S    02 S    03 N    04 D    05 L    06 M
07 S    08 L    09 N    10 S    11 D    12 S    13 N
14 M    15 S    16 L    17 D    18 S    19 N    20 -
21 S    22 .    23 .    24 .    25 .    26 .    27 .
28 .    29 .    30 .    31 .
```

Contoh data fiktif per 21 Desember 2026. Tanda “–” berarti belum dicatat, titik berarti hari mendatang. Bagian sebelum tanggal 1 dan sesudah tanggal terakhir bukan tanggal aktif. Contoh visual ini terpisah dari data uji statistik.

| Keadaan tanggal | Tampilan dan aksi pengguna |
|---|---|
| Sudah dicatat | Tampilkan angka hari, warna dan kode mood. Ketuk untuk melihat detail enam field. |
| Hari ini atau masa lalu, kosong | Permukaan netral dan tanda “–”. Ketuk untuk menulis dengan tanggal terpilih. |
| Hari ini | Tambahkan garis tepi tegas pada sel, apa pun status isinya. |
| Masa depan | Tampilan redup, tidak bisa membuat entri. Tanggal tetap memiliki label pembaca layar. |
| Di luar bulan | Sisakan ruang kosong tanpa tombol atau fokus. Minggu dimulai hari Senin. |

### Tampilan A Year in Pixels

Gunakan 12 baris berlabel Jan–Des dan 31 kolom tanggal. Setiap piksel mengikuti warna bulan. Kosongkan posisi yang tidak ada, misalnya 31 April atau 29 Februari 2025. Tahun kabisat memiliki 366 tanggal yang sah. Ketuk **baris bulan** untuk membuka kalender bulan tersebut, kemudian pilih hari di sana. Sediakan gulir mendatar untuk grid lebar, dengan label bulan tetap terlihat.

**Konteks waktu.** Gunakan tanggal kalender lokal perangkat. Saat aplikasi aktif kembali atau melewati tengah malam, hitung ulang hari ini tanpa menggeser tanggal jurnal lama. Tombol sebelumnya dan berikutnya mendukung lintas tahun. Jangan maju melewati bulan atau tahun saat ini.

---

## Alur pengguna dan navigasi

```mermaid
flowchart TD
    A["Buka PixelDay"] --> B{"Sesi valid?"}
    B -->|Belum| C["Login"]
    C -->|Berhasil| D["Kalender bulan"]
    B -->|Ya| D
    D --> E["Tahun"]
    E -->|Pilih bulan| D
    D -->|Tanggal kosong| F["Tambah jurnal"]
    D -->|Tanggal terisi| G["Detail"]
    G -->|Ubah| H["Edit jurnal"]
    G -->|Hapus| I{"Konfirmasi?"}
    I -->|Batal| G
    I -->|Ya| J["Simpan perubahan dan muat ulang"]
    F -->|Simpan| J
    H -->|Simpan| J
    J --> D
    D --> K["Statistik dan filter tanggal"]
    K -->|Pilih tanggal terisi| G
    D --> L["Profil tim"]
    L --> M["Tentang"]
    L -->|Keluar dan konfirmasi| C
```

### Perilaku navigasi

1. **Tiga tab utama** terdiri dari Kalender, Statistik dan Profil. Bulan aktif dipakai bersama Kalender dan Statistik. Pindah tab tidak menghapus bulan. Tampilan Tahun menyimpan tahun jelajah sendiri sampai pengguna memilih bulan.
2. **Tanggal kosong** membuka Tambah. Tanggal berisi membuka Detail. Tanggal di masa depan tidak memiliki aksi tulis. Jika data belum siap, tunggu sampai status entri dapat dipastikan.
3. **Simpan** mengarahkan pengguna ke Kalender pada tanggal tersimpan. Jika tanggal dipindah, piksel asal hilang, piksel tujuan terisi dan statistik kedua bulan diperbarui. Hapus mengarah ke Kalender bulan asal. Batal kembali ke pemanggil.
4. **Detail dari Statistik** mempertahankan filter saat kembali tanpa perubahan. Setelah mutasi berhasil, hapus filter, aktifkan bulan hasil dan beri pesan sukses. Jika penyegaran gagal, tampilkan peringatan sinkronisasi.
5. **Keluar** membuang seluruh rute pribadi, isi jurnal di memori, filter dan draf. Tombol kembali Android tidak boleh membuka sesi sebelumnya.
---

## Spesifikasi setiap halaman

| Layar | Konten dan aksi | Penanganan khusus |
|---|---|---|
| 01 · Pembuka | Logo piksel dan indikator pemeriksaan sesi. | Tanpa jeda buatan. Jika penyimpanan gagal, beri pilihan coba lagi atau masuk ulang. |
| 02 · Login | Alamat email, sandi, tombol tampilkan sandi dan Masuk. | Validasi sebelum mengirim. Bedakan sukses, sandi salah dan server tidak terjangkau. |
| 02a · Buat akun | Email, sandi, konfirmasi sandi dan Daftar. | Periksa kecocokan sandi di perangkat. Setelah berhasil, langsung masuk ke kalender. |
| 03 · Kalender | Pertanyaan “Bagaimana harimu?”, bulan aktif, grid, legenda, tombol Hari ini dan aksi utama. | Tetap tampilkan grid pada bulan yang kosong. Tawarkan menulis pada tanggal yang sah. |
| 04 · Tahun | Tahun aktif, navigasi tahun, peta warna setahun dan legenda yang sama. | Buka bulan dengan mengetuk baris. Tampilkan tanggal tidak sah sebagai celah. |
| 05 · Tambah / Ubah | Pemilih tanggal, lima emoji, judul, isi, aktivitas, energi 1–5 dan tombol Simpan. | Mode edit mengisi semua nilai dari salinan entri. Tanyakan sebelum membuang draf yang berubah. |
| 06 · Detail | Tanggal, label mood, judul, cerita lengkap, aktivitas, energi, Ubah dan Hapus. | Dialog “Hapus jurnal 21 Desember 2026?” dengan Batal dan Hapus. Hapus hanya berdasarkan ID. |
| 07 · Statistik | Bulan, total hari, lima batang berlabel, mood terbanyak, filter rentang, daftar tanggal dan judul. | Ketuk baris untuk membaca detail. Tombol Reset memulihkan seluruh bulan. Saat kosong, jangan tampilkan pemenang. |
| 08 · Profil | Foto lokal, nama lengkap, NPM dan peran Ridwan serta Radit. Tombol Tentang dan Keluar. | Gunakan data anggota yang diverifikasi, terpisah dari akun demo. Konfirmasi sebelum logout. |
| 09 · Tentang | Nama PixelDay, tagline, tujuan, cara memakai kalender, versi dan tim pembuat. | Kembali ke Profil. Pastikan versi sesuai build dan teks tidak terpotong. |

### Naskah antarmuka

- **Bulan kosong** — “Belum ada cerita bulan ini. Pilih tanggal untuk mulai menulis.”
- **Tanggal ganda** — “Sudah ada jurnal di tanggal ini. Pilih tanggal lain atau buka jurnal yang ada.” Buka entri yang ada hanya setelah pengguna menyetujui pelepasan draf.
- **Hapus dibatalkan** — tetap di Detail tanpa request. **Hapus berhasil** — “Jurnal dihapus. Tanggal ini bisa diisi kembali.”
- **Filter kosong** — “Belum ada jurnal di rentang ini.” Tawarkan Reset rentang.

---

## Enam field dan aturan validasi

**F03 dan F05 · PDF B1, hlm. 1, B3, hlm. 2.** Keenam field di bawah wajib diisi saat tambah, dapat diubah dan tampil di Detail. ID, pemilik serta waktu otomatis tidak dihitung sebagai data form.

| Field REST | Kontrol dan batas | Contoh | Kesalahan yang ditampilkan |
|---|---|---|---|
| `entry_date` | Date picker, satu tanggal lokal sah sampai hari ini. Kirim YYYY-MM-DD. | 2026-12-21 | Pilih tanggal hari ini atau sebelumnya. |
| `mood` | Pilih satu dari lima emoji dengan nama mood. | happy | Pilih suasana hatimu. |
| `title` | Teks satu baris, trim, 1–80 karakter. | Sore di taman | Isi judul sepanjang 1–80 karakter. |
| `body` | Multibaris, trim, 1–2.000 karakter. | Sempat jalan bersama teman. | Tulis cerita hingga 2.000 karakter. |
| `activity` | Teks singkat, trim, 1–100 karakter. Tidak perlu tabel kegiatan terpisah. | Jalan kaki | Tulis aktivitas hingga 100 karakter. |
| `energy` | Lima tombol angka, pilih satu bilangan bulat dari 1 (sangat rendah) sampai 5 (sangat tinggi). | 4 | Pilih tingkat energi 1–5. |

### Keputusan saat menyimpan

1. Mood dan energi dimulai tanpa pilihan pada entri baru. Energi tidak disimpulkan dari mood. Pengguna boleh merasa senang sambil berenergi rendah.
2. Validasi setelah interaksi dan saat Simpan. Tolak teks yang hanya berisi spasi. Pertahankan nilai lain dan fokus ke kesalahan pertama. Nonaktifkan pengiriman kedua sampai hasil pertama diketahui.
3. Bila tanggal sudah dipakai ID lain, jangan menimpa entri. Saat mengedit, tanggal milik ID sendiri tetap sah. Periksa kembali keunikan di database untuk menangani dua perangkat.
4. Bila pengguna mengubah tanggal lintas bulan, kirim PATCH untuk ID yang sama. Jika tanggal tujuan bentrok, pertahankan kedua entri asli dan draf edit agar pengguna bisa memilih tanggal lain.
5. Simpan tanggal sebagai nilai kalender tanpa konversi UTC. Gunakan timestamp hanya untuk metadata. Perubahan zona perangkat tidak mengubah tanggal entri yang telah tersimpan.

### Validasi login dan pendaftaran

Untuk pendaftaran, email harus unik tanpa membedakan kapitalisasi. Sandi minimal 8 karakter, maksimal 72 byte UTF-8 dan tidak boleh hanya berisi spasi. Konfirmasi sandi hanya diperiksa di aplikasi.

Trim email dan periksa format. Sandi wajib diisi dan dikirim apa adanya. Jangan menyimpan sandi. Tampilkan “Berhasil masuk” setelah sesi sah, “Email atau sandi salah” untuk penolakan kredensial, dan “Server tidak dapat dihubungi” jika permintaan gagal karena koneksi.

---

## Statistik dan filter tanggal

**F04 dan F07.** Satu entri sah mewakili satu hari tercatat. Energi dan panjang cerita tidak memengaruhi frekuensi mood. Statistik dan kalender menggunakan daftar yang sama dari akun aktif.

### Contoh penghitungan untuk demo

| Tanggal | Mood | Judul | Aktivitas | Energi | Cerita singkat |
|---|---|---|---|---:|---|
| 01 Des 2026 | happy | Pagi cerah | Bersepeda | 4 | Menyusuri taman. |
| 02 Des 2026 | normal | Hari biasa | Membaca | 3 | Menamatkan satu bab. |
| 03 Des 2026 | tired | Hari panjang | Beres-beres | 1 | Istirahat lebih awal. |
| 05 Des 2026 | happy | Bertemu teman | Jalan kaki | 4 | Sempat mengobrol. |
| 06 Des 2026 | sad | Hujan | Menulis | 2 | Rindu rumah. |

```text
Desember 2026        5 hari tercatat
Senang    ████████████████    2 hari   40%
Biasa     ████████            1 hari   20%
Sedih     ████████            1 hari   20%
Marah                         0 hari    0%
Lelah     ████████            1 hari   20%
Paling sering   Senang · 2 dari 5 hari
```

### Aturan yang dapat diuji

- **Rentang bawaan** mencakup awal hingga akhir bulan aktif, dibatasi hari ini untuk bulan berjalan. Tanggal awal dan akhir bersifat inklusif. Batas awal sama dengan akhir sah. Tolak rentang terbalik, lintas bulan, dan tanggal mendatang.
- **Filter** memengaruhi grafik, jumlah, mood terbanyak dan daftar di tab Statistik. Kalender tetap menampilkan seluruh bulan. Pindah bulan atau Reset menghapus batas khusus.
- **Persentase** = jumlah entri mood dibagi seluruh entri dalam rentang, dikali 100. Hari kosong tidak dihitung. Bulatkan ke persen terdekat hanya saat menampilkan. Jumlah mentah menjadi acuan.
- **Seri.** Tampilkan semua mood dengan frekuensi maksimum positif dalam urutan legenda. Filter 2–5 Desember menghasilkan tiga hari, dengan Senang, Biasa dan Lelah masing-masing satu. Tanpa filter, uji seri memakai bulan November berisi hanya tiga entri pada tanggal 1, 2, 3 dengan mood happy, normal dan tired.
- **Nol entri.** Filter 4 Desember saja menghasilkan nol hari. Jangan membagi dengan nol atau menampilkan mood dominan. Tawarkan ubah filter atau tambah jurnal.

---

## Desain visual dan aksesibilitas

**Konsep pastel minimalis.** Kalender menjadi pusat halaman. Gunakan latar putih hangat, judul ringkas dan ruang yang cukup antarsel. Warna piksel selalu menunjukkan mood yang sama, termasuk pada grafik, pilihan emoji dan detail.

| Kode API | Emoji dan label | Penanda | Warna pastel |
|---|---|---|---|
| `happy` | 😄 Senang | S | `#A8E5C1` hijau |
| `normal` | 🙂 Biasa | N | `#FFE39B` kuning |
| `sad` | 😢 Sedih | D | `#ACD4FF` biru |
| `angry` | 😡 Marah | M | `#FFAFAE` merah |
| `tired` | 😴 Lelah | L | `#CDBBFA` ungu |

### Aturan tampilan bersama

- **Tema.** Latar `#FAF9FD`, kartu putih, teks `#27243B`, aksi utama `#57409A` dengan teks putih, sel kosong `#ECEBF2` dan error `#A52B37`. Gunakan warna dengan teks atau bentuk. Contoh label pembaca layar “21 Desember 2026, Senang, buka jurnal”.
- **Tipografi.** Font sistem Android, judul 26 sp tebal, subjudul 20 sp, isi 16 sp, label 14 sp. Spasi 4, 8, 12, 16 dan 24 dp. Radius kartu 18 dp dan piksel 5 dp.
- **Emoji.** Saat dipilih, emoji membesar singkat lalu kembali, sekitar 160 ms. Berikan garis tepi, centang, dan nama. Saat perangkat meminta pengurangan gerak, ubah status tanpa animasi.
- **Layar sempit.** Pertahankan tujuh kolom pada bulan. Bila ruang kurang dari 7 × 48 dp ditambah jarak, sediakan gulir horizontal dengan label hari ikut bergerak serta alternatif pilih tanggal melalui date picker. Pastikan editor dapat digulir saat keyboard terbuka.
- **Mulai 600 dp.** Batasi form menjadi 560 dp. Kalender dan legenda dapat berdampingan. Batang grafik memiliki label dan jumlah yang dapat dibaca tanpa menebak warna.

### Komponen yang digunakan ulang

| Komponen | Masukan dan tanggung jawab |
|---|---|
| MoodStyle, MoodLegend | Satu pemetaan kode, warna, emoji dan label. Jangan menduplikasi pemetaan di grafik. |
| DayPixel, MonthPicker | Tanggal, status, mood dan aksi buka. Pemilih bulan dipakai kedua tab. |
| MoodPicker, EnergyPicker | Nilai terpilih, callback perubahan dan pesan validasi. |
| StatePanel, AsyncButton, ConfirmDialog | Pesan, aksi pemulihan, penguncian saat sibuk dan konfirmasi tindakan. |
---

## Bahasa, alat dan arsitektur aplikasi

**Tahap pengembangan.** Frontend dibangun lebih dahulu dengan [seed dan mock bersama](PEMBAGIAN-TUGAS.md). `SessionController` dan `JournalStore` memakai antarmuka `AuthGateway` dan `JournalGateway` agar layar yang sama dapat diuji tanpa jaringan. Pada tahap rilis, implementasi gateway memakai REST API Go yang menyimpan data di MongoDB.

| Lapisan | Teknologi dan aplikasi kerja | Fungsi pada PixelDay |
|---|---|---|
| Frontend | Dart, Flutter, Material 3. VS Code atau Android Studio. | Kalender, pemilih emoji, editor, grafik batang dari widget Flutter, profil dan navigasi. |
| State | Provider dan ChangeNotifier | SessionController mengelola akun. JournalStore mengelola entri. PeriodController memegang bulan aktif. |
| HTTP | Dio melalui HTTPS dan JSON | Mengirim login, refresh sesi, logout dan CRUD jurnal. Terapkan batas koneksi dan penerimaan masing-masing 15 detik. |
| Backend | Go, REST API | Menangani login, refresh sesi, logout, validasi dan hak baca/tulis jurnal. |
| Database | MongoDB dengan driver Go resmi | Menyimpan pengguna, sesi dan jurnal, serta menegakkan keunikan entri per pengguna per tanggal. |
| Perangkat | flutter_secure_storage | Simpan token serta masa berlaku. Jurnal dan draf hanya di memori selama sesi aktif. |
| Validasi rilis | flutter_test, emulator, ponsel Android, Git dan GitHub | Uji tanggal, widget, isolasi akun, pemasangan APK release dan kontribusi masing-masing anggota. |

```mermaid
flowchart LR
    A["Flutter"] --> B["SessionController"]
    A --> C["JournalStore"]
    B --> D["Dio"]
    C --> D
    D --> E["Go REST API: sesi dan jurnal"]
    E --> F["MongoDB"]
    C --> H["Kalender dan statistik lokal"]
```

### Alur data

1. Setelah masuk, JournalStore memuat daftar tahun aktif. Kalender dan Statistik membaca data yang sama. Mengganti bulan dalam tahun yang sudah termuat tidak mengirim request tambahan.
2. Jika pengguna memilih tahun lain, muat tahun itu terlebih dahulu. Saat GET gagal, jangan mengecat data tahun sebelumnya di tahun baru.
3. Setelah simpan atau hapus, server mengonfirmasi entri yang berubah. Store memperbarui memori, membatalkan data tahun yang terdampak dan mengambil ulang tahun tampilan. Grafik dihitung ulang dari data terbaru.

**Kewajiban teknologi.** PDF A–B1, hlm. 1 mewajibkan Android Flutter dan CRUD REST. Flutter memakai Dio untuk login, sesi dan CRUD. Hanya backend Go yang terhubung ke MongoDB. Catat versi dependensi aktual pada laporan.

---

## MongoDB dan privasi akun

**Koleksi.** `users` menyimpan akun dengan email unik dan hash sandi; `sessions` menyimpan sesi yang bisa kedaluwarsa atau dicabut; `journal_entries` menyimpan entri milik satu pengguna. Akun berbeda boleh mencatat hari yang sama. Nama dan foto tim di Profil bersumber dari aset aplikasi.

| Field `journal_entries` | Tipe dan aturan |
|---|---|
| `_id` | `ObjectId` yang diterbitkan server. API menyajikannya sebagai `id` bertipe string. |
| `user_id` | `ObjectId` pengguna. Server mengambilnya dari sesi yang valid. |
| `entry_date` | String tanggal kalender lokal `YYYY-MM-DD`. Indeks unik gabungan `(user_id, entry_date)` mencegah dua entri pada tanggal yang sama untuk satu akun. |
| `mood` | String wajib: `happy`, `normal`, `sad`, `angry` atau `tired`. |
| `title`, `body`, `activity` | String wajib. Cek panjang setelah trim sesuai aturan validasi. |
| `energy` | Bilangan bulat dari 1 sampai 5. |
| `created_at`, `updated_at` | Timestamp UTC yang diisi server. Perbarui `updated_at` saat entri diubah. |

### Hak akses yang harus diterapkan

- Validasi sesi di Go pada setiap permintaan jurnal. Batasi semua kueri jurnal berdasarkan `user_id` dari sesi; untuk ubah dan hapus, gunakan `_id` dan `user_id` dalam filter operasi yang sama.
- Saat menulis, terima hanya enam field jurnal. Jangan terima ID pemilik dari klien. Laporkan bentrok indeks unik sebagai konflik tanggal tanpa menimpa entri sebelumnya.
- Terapkan batas hari ini menurut tanggal kalender perangkat di UI. Server memvalidasi tanggal kalender dan menyimpannya tanpa konversi UTC agar tanggal lokal yang sah tidak bergeser.
- Uji dua akun biasa. Keduanya dapat mencatat 21 Desember secara mandiri. Akun lain tidak dapat membaca, mengubah atau menghapus entri pertama. Verifikasi melalui REST, lalu baca kembali dari akun asli.

### Perlindungan cerita pribadi

Gunakan data fiktif untuk screenshot, fixture, video dan akun dosen. Jangan mencetak isi cerita, sandi, refresh token atau header autentikasi di log dan laporan. Kunci administratif tidak boleh disertakan dalam aplikasi. Keluar dari akun harus menghapus sesi tersimpan dan membuang seluruh data pribadi dari memori.

**Rujukan teknis.** [Driver MongoDB untuk Go](https://www.mongodb.com/docs/drivers/go/current/) dan [indeks unik MongoDB](https://www.mongodb.com/docs/manual/core/index-unique/). Skema ini adalah rancangan tahap REST.

---

## Kontrak REST dan sesi

Gunakan URL dasar HTTPS API Go dari `API_BASE_URL`. Kirim JSON dan tambahkan `Authorization: Bearer <access_token>` pada permintaan jurnal dan logout. URI MongoDB disimpan di konfigurasi privat server.

| Method dan rute relatif | Input | Respons yang digunakan |
|---|---|---|
| POST `/api/v1/auth/register` | `email`, `password` | `201`, sesi seperti login. `409 email_taken` bila email sudah terpakai. |
| POST `/api/v1/auth/login` | `email`, `password` | `200`, sesi berisi `access_token`, `refresh_token` dan `expires_at`. |
| POST `/api/v1/auth/refresh` | `refresh_token` | `200`, pasangan token baru dan `expires_at` untuk menggantikan sesi tersimpan. |
| POST `/api/v1/auth/logout` | Sesi aktif | `204`, sesi dicabut di server dan aplikasi membersihkan sesi perangkat. |
| GET `/api/v1/journal-entries?year=2026` | Tahun aktif | `200`, array entri akun aktif yang diurutkan menurut tanggal, atau array kosong. Detail dibuka dari ID pada daftar aktif. |
| POST `/api/v1/journal-entries` | Enam field form | `201`, objek entri baru beserta ID. |
| PATCH `/api/v1/journal-entries/{id}` | ID dan field yang diedit | `200`, objek entri terbaru dengan ID yang sama. |
| DELETE `/api/v1/journal-entries/{id}` | ID setelah konfirmasi | `200`, objek berisi `id` yang dihapus. |

**Filter GET tahunan.** Untuk `year=2026`, API mengambil entri milik akun aktif dengan `entry_date >= 2026-01-01` dan `entry_date < 2027-01-01`. Kembalikan seluruh entri tahun tersebut, maksimal 366.

**Contoh POST.** Untuk PATCH, contoh perubahan satu field adalah `{"mood":"tired"}`. Balasan tambah atau ubah memuat enam field, ID, dan timestamp. Berikut payload tambah untuk data demonstrasi.

```json
{
  "entry_date": "2026-12-21",
  "mood": "happy",
  "title": "Sore di taman",
  "body": "Sempat jalan bersama teman.",
  "activity": "Jalan kaki",
  "energy": 4
}
```

**Respons gagal.** Gunakan `400` untuk input tidak valid, `401` untuk kredensial atau sesi yang ditolak, `404` untuk entri yang tidak ada atau bukan milik akun aktif, dan `409` untuk bentrok tanggal. Sertakan kode kesalahan JSON yang stabil agar aplikasi dapat memilih pesan yang sesuai. Dokumentasikan URL dan respons aktual yang sudah disamarkan pada laporan akhir.

---

## Kontrak modul dan sinkronisasi

**Model bersama.** JournalDraft berisi `String entryDate, mood, title, body, activity` serta `int energy`. Pemetaan JSON menggunakan entry_date. JournalEntry menambahkan ID string dan timestamp. Gunakan tanggal ISO terverifikasi untuk kunci kalender. Summary memuat jumlah per kode, total hari dan daftar kode teratas.

```text
SessionController
  Future<void> restore()
  Future<void> signIn(String email, String password)
  Future<void> signOut()

JournalStore
  Future<void> loadYear(int year)
  List<JournalEntry> get entries
  JournalEntry? byDate(String date)
  JournalEntry? byId(String id)
  Future<MutationResult> create(JournalDraft draft)
  Future<MutationResult> update(String id, JournalDraft draft)
  Future<MutationResult> remove(String id)
  void clear()

PeriodController
  void selectMonth(int year, int month)
  void resetRange()

Summary summarize(List<JournalEntry> entries, String start, String end)
Future<void> openEditor(String date, {String? id})
Future<void> openDetail(String id)
```

| Kondisi | Perilaku yang harus dibuktikan |
|---|---|
| Pemeriksaan sesi | Tanpa token, buka Login. Token valid membuka Kalender. Satukan permintaan refresh bersamaan. Bila sesi ditolak, kembali ke Login. Gangguan jaringan menawarkan coba lagi. |
| Menunggu data | Indikator awal dan pesan memuat tahun. Jangan memperlakukan kegagalan GET sebagai tahun kosong. Saat refresh, tandai data lama jika ada. |
| `synced` | Mutasi dan GET sukses. Pilih bulan hasil, tampilkan pesan sukses dan hitung ulang semua tampilan. |
| `savedNeedsRefresh` | Mutasi terkonfirmasi, GET gagal. Tampilkan “Jurnal tersimpan. Muat ulang kalender.” Untuk hapus, sebut “Jurnal dihapus”. Ulangi GET saja. |
| `rejected` | Validasi gagal, akses ditolak, tanggal ganda atau entri tidak ditemukan. Pertahankan draf dan jelaskan masalah. Untuk data yang hilang, muat ulang. |
| `unknown` | Koneksi putus saat mutasi. Jangan mengulang otomatis. Periksa entri pada server sebelum menawarkan kirim ulang manual. |
| Respons tertunda | Cocokkan identitas sesi, tahun dan nomor request. Abaikan hasil usang. Jangan membiarkan layar yang sudah ditutup melakukan navigasi atau setState. |

**Perpindahan tahun.** Edit lintas tahun mempertahankan ID. Tandai tahun asal tidak berlaku, muat tahun tujuan dan ambil ulang tahun asal ketika dikunjungi. Cegah penyimpanan ganda saat sibuk. Tanggal ganda yang ditolak server tidak pernah diubah otomatis menjadi permintaan edit.

---

## User stories dan kriteria penerimaan

Setiap uji menggunakan data fiktif. Siapkan satu akun kosong dan satu akun dengan lima entri contoh Desember 2026. Gunakan tanggal acuan 21 Desember 2026 untuk uji yang memerlukan batas “hari ini”.

| ID | Sebagai pengguna, saya ingin… | Uji dan hasil yang dapat diamati |
|---|---|---|
| U01 · F01 | Masuk dan memahami alasan kegagalan. | Email cacat atau sandi kosong tidak mengirim request. Kredensial salah dan koneksi putus memunculkan pesan berbeda. Login sah membuka Kalender. |
| U02 · F01 | Tetap masuk hingga memilih keluar. | Tutup paksa lalu buka ulang. Sesi sah dipulihkan. Batal keluar menjaga data. Setuju keluar membersihkan rute, token dan draf. Respons lama tidak muncul di akun kedua. |
| U03 · F02 | Memilih hari yang benar. | 1 Desember 2026 adalah Selasa. Ketuk tanggal kosong untuk tambah, tanggal terisi untuk detail. Pada tanggal acuan, 22 Desember nonaktif. Hari ini ditandai. |
| U04 · F03 | Menulis satu cerita per hari. | Isi enam field. Ketuk Simpan dua kali, hanya satu POST. Periksa tanggal, warna, cerita dan energi. Buka ulang aplikasi dan pastikan data bertahan. |
| U05 · F03 | Memperbaiki tanggal atau suasana hati. | Ubah 5 Desember dari Senang ke Lelah. Total tetap 5, Lelah menjadi 2. Pindah ke 30 November. Piksel asal hilang, tujuan terisi dan total Desember menjadi 4. |
| U06 · F03 | Menghapus dengan sengaja. | Batal tidak mengirim DELETE. Konfirmasi hanya menghapus ID tersebut. Setelah menghapus entri terakhir, kalender kosong dan grafik tanpa pemenang. |
| U07 · F02 | Menjelajah satu tahun. | 2024 memiliki 366 tanggal, 2025 memiliki 365. Tidak ada 31 April. Pilih baris Februari 2024 dan buka tanggal 29. |
| U08 · F04 | Memahami grafik. | Lima entri contoh menghasilkan Senang 2/5 atau 40%. Periksa seri tiga mood dan bulan kosong. Jumlah lima batang sama dengan hari tercatat. |
| U09 · F05 | Mengoreksi masukan tanpa kehilangan tulisan. | Tolak teks spasi, energi 0 atau 6 dan tanggal bentrok. Pertahankan draf ketika koneksi gagal. Uji keyboard dan tampilan sempit. |
| U10 · F06 | Mengenali pembuat dan versi. | Profil menunjukkan dua foto, nama lengkap, NPM dan peran. Tentang memuat tujuan, deskripsi, versi dan pembuat. Kembali menuju Profil. |
| U11 · F07 | Melihat periode tertentu. | Filter 2–5 Desember mencakup 3 entri. Tanggal 4 saja kosong. Tolak rentang terbalik, lalu reset ke 5 entri. |
| U12 · F08 | Melihat pilihan emoji yang jelas. | Pilih dua mood bergantian. Hanya satu yang aktif. Saat gerak dikurangi, penanda dan label tetap terlihat tanpa animasi. |
---

## Kualitas dan verifikasi rilis

**Target nonfungsional internal.** Nilai berikut membantu menilai hasil secara konsisten. PDF penugasan tidak menentukan ambang waktu atau ukuran layar ini.

| ID | Tujuan | Pemeriksaan |
|---|---|---|
| N01 | Android release dapat dipakai dosen. | Pastikan manifest utama memiliki izin INTERNET. Pasang APK pada ponsel dan gunakan jaringan berbeda dari laptop pengembang. |
| N02 | Navigasi cepat. | Pada data 366 hari yang sudah termuat, target perpindahan bulan dan perhitungan grafik di bawah 300 ms pada ponsel uji. Catat pengukuran. |
| N03 | Pemulihan jaringan tidak merusak data. | Putuskan saat GET awal, saat menyimpan dan sesudah mutasi terkonfirmasi. Tidak ada spinner tanpa akhir atau penulisan berulang. |
| N04 | Data privat terpisah. | Uji dua akun, respons lama, logout, log aplikasi dan screenshot. Tidak ada cerita akun lain, sandi, token atau kunci di bukti. |
| N05 | Antarmuka adaptif. | Uji pada lebar 320, 390 dan 800 dp, teks 1,3×, keyboard aktif dan pengurangan gerak. Periksa label tanggal dan kontras teks gelap pada lima warna. |

### Satu demo yang membuktikan seluruh hubungan data

1. Login ke akun berisi lima entri. Tampilkan 5 Desember berwarna hijau dan grafik Senang sebanyak 2 hari.
2. Tambahkan jurnal 4 Desember dengan mood Marah. Cek warna merah serta total 6 hari. Buka detail dan tunjukkan seluruh field.
3. Ubah mood 4 Desember menjadi Senang. Jumlah hari tetap 6. Batang Senang menjadi 3 dari 6 hari atau 50%.
4. Jika filter tersedia, saring 4 Desember saja lalu reset. Buka tampilan tahunan, ketuk Desember dan hapus catatan percobaan. Total kembali 5 hari.
5. Buka Profil serta Tentang, batalkan logout lalu konfirmasi. Masuk dengan akun kosong dan pastikan cerita tadi tidak muncul.

### Gerbang rilis

- [ ] U01–U10 dan N01–N05 memiliki bukti. U11–U12 mengikuti fitur yang dirilis.
- [ ] Catat versi SDK, paket, model ponsel, build, hasil aktual dan masalah tersisa.
- [ ] Ulangi demo di APK release dengan akun fiktif. Tidak ada jalur produksi yang memakai data tiruan lokal.
- [ ] Kedua anggota dapat menjelaskan satu alur dari ketukan pengguna sampai hasil di kalender dan database.

**Status awal.** Kotak di atas merupakan rencana uji. Keberhasilan aplikasi hanya boleh dinyatakan berdasarkan hasil pengujian aktual.
