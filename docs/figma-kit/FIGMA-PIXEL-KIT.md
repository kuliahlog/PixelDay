# PixelDay · Kit Lengkap Redesign Pixel-Art untuk Figma

Panduan ini berisi **logo & aset pixel-art siap pakai**, **design token aman PRD**, **blueprint 9 layar**, **prompt gambar tambahan**, dan **cara menghubungkan Figma ke Antigravity lewat MCP** agar saat desainmu jadi, implementasi Flutter bisa langsung disesuaikan dengan presisi.

---

## 1. Logo & Aset Pixel-Art

### App Icon PixelDay (1:1)
![App Icon PixelDay (1:1)](assets/pixelday_logo_icon.jpg)

### Wordmark Logo PixelDay (16:9)
![Wordmark Logo PixelDay (16:9)](assets/pixelday_logo_wordmark.jpg)

### Sprite 5 Ikon Mood Pixel
![Sprite 5 Ikon Mood Pixel](assets/pixelday_mood_icons.png)

### Daftar Berkas Aset (siap drag ke Figma)

| Aset | Fungsi di Figma / App | File |
|---|---|---|
| **App Icon (1:1)** | Splash, Login, Launcher Android | [pixelday_logo_icon.jpg](assets/pixelday_logo_icon.jpg) |
| **Wordmark Horizontal** | Splash, Login Header, Layar Tentang, Cover Laporan | [pixelday_logo_wordmark.jpg](assets/pixelday_logo_wordmark.jpg) |
| **Sprite 5 Ikon Mood** | Pratinjau seluruh mood | [pixelday_mood_icons.png](assets/pixelday_mood_icons.png) |
| **Ikon Satuan (PNG Transparan)** | Tombol picker mood, badge Detail, legenda | [happy](assets/pixelday_mood_happy.png) · [normal](assets/pixelday_mood_normal.png) · [sad](assets/pixelday_mood_sad.png) · [angry](assets/pixelday_mood_angry.png) · [tired](assets/pixelday_mood_tired.png) |

---

## 2. Batas Wajib PRD & Test (Supaya 107/107 Test Tetap Lulus)

> [!IMPORTANT]
> Saat mendesain ulang ke gaya **Cozy Pixel**, **pertahankan warna inti dan teks wajib** berikut agar tidak melanggar PRD maupun test otomatis:

- **Warna inti wajib (jangan diubah hex-nya):**
  - Background: `#FAF9FD` · Card Surface: `#FFFFFF` · Text Primary: `#27243B`
  - Primary Accent: `#57409A` · On Primary: `#FFFFFF` · Empty Cell: `#ECEBF2` · Error: `#A52B37`
- **Warna & penanda 5 Mood (`MoodStyle`):**
  - `happy` → **Senang** · `#A8E5C1` · penanda **`S`**
  - `normal` → **Biasa** · `#FFE39B` · penanda **`N`**
  - `sad` → **Sedih** · `#ACD4FF` · penanda **`D`**
  - `angry` → **Marah** · `#FFAFAE` · penanda **`M`**
  - `tired` → **Lelah** · `#CDBBFA` · penanda **`L`**
  - Sel kosong lampau/hari ini tetap bertanda **`–`**, hari mendatang bertanda **`·`**.
- **Teks wajib kunci:** `Bagaimana harimu?`, `Bulan`, `Tahun`, `Catat hari ini` / `Lihat hari ini`, `Tambah jurnal`, `Ubah jurnal`, `Simpan`, `Ubah`, `Hapus`, `Batal`, `Detail Jurnal`, `Statistik`, `Profil Tim`, `Tentang PixelDay`, `Tentang`, `Keluar`, `Versi 1.0.0+1`, dan pesan kosong/error PRD.
- **Ukuran uji responsif:** siapkan frame utama **`390×844`**, plus cek cepat **`320×640`** (layar sempit) dan **`800×900`** (tablet dengan `NavigationRail`) pada skala teks **`1,3×`**.
- **Pembagian berkas tim:** layar milik **Ridwan** adalah Kerangka/Tema, Login/Splash, Kalender Bulan & Tahun, Detail, Profil, dan Dialog Konfirmasi. Jika kamu juga ikut mendesain **Editor (`FE08`), Statistik (`FE07`), dan Tentang (`FE11`)**, koordinasikan dulu dengan **Radit** sebelum kita menyunting berkas miliknya di repo.

---

## 3. Setup Design System "Cozy Pixel" di Figma

### Frame & Grid
- **Grid dasar:** `4px` / `8px` (`Auto Layout` wajib di setiap layar & kartu).
- **Padding luar layar:** `16px` (`390dp` / `320dp`), `24px` (`800dp` tablet & form Login).
- **Lebar maksimal konten:** Form `420–560px`, Kalender/Statistik `672–920px`.

### Figma Color Variables

| Token Variable | Hex | Kegunaan |
|---|---|---|
| `bg/canvas` | `#FAF9FD` | Latar belakang utama layar |
| `bg/surface` | `#FFFFFF` | Isi kartu, form, bottom nav, dialog |
| `bg/primary-soft` | `#F1EEFA` | State aktif segment, empty banner, badge lembut |
| `bg/empty-cell` | `#ECEBF2` | Piksel tanggal kosong yang bisa diisi |
| `bg/error-soft` | `#FDF2F3` | Latar banner error |
| `ink/primary` | `#27243B` | Judul, teks utama, **outline pixel tegas** |
| `ink/secondary` | `#5D5876` | Subjudul, label hari, metadata |
| `brand/primary` | `#57409A` | Tombol utama, ring hari ini, tab aktif |
| `brand/on-primary` | `#FFFFFF` | Teks di atas tombol utama |
| `state/error` | `#A52B37` | Hapus, Keluar, pesan validasi/error |
| `border/pixel` | `#27243B` | Border `2px` solid gaya pixel tegas |
| `border/soft` | `#E6E2F0` | Garis pemisah internal kartu |
| `shadow/pixel` | `#D9D3EA` | **Hard offset shadow** (`0 3 0`, blur `0`!) |

### Resep Gaya "Cozy Pixel" (Agar Keren & Tidak Norak)
1. **Hard Offset Shadow (tanpa blur!):** `Drop shadow` di Figma dengan `X: 0, Y: 3` (atau `X: 3, Y: 3`), **`Blur: 0`**, `Spread: 0`, warna `#D9D3EA` (atau `#27243B` di tombol utama).
2. **Border tegas:** `Stroke: 2px solid #27243B` untuk kartu utama, tombol, dan input; `1px #E6E2F0` untuk divider di dalam kartu.
3. **Sudut pixel tajam-lembut:** `Corner radius` **`6px–8px`** untuk kartu/tombol/input (bukan `24px` pill bulat besar) dan **`5px`** untuk piksel kalender.
4. **Efek tekan tombol:** saat ditekan (*pressed*), tombol turun `Y: +2px` dan shadow hard-offset hilang — terasa seperti tombol game cozy!
5. **Hindari:** gradien neon, glassmorphism, drop shadow blur kabur, atau background ramai yang bikin teks jurnal susah dibaca.

### Rekomendasi Font Pairing (Tersedia di Google Fonts & Flutter!)

| Peran | Font | Ukuran & Weight | Alasan |
|---|---|---|---|
| **Logo, Judul Layar, Angka Tanggal, Marker `S/N/D/M/L`, Badge** | **`Pixelify Sans`** *(rekomendasi utama)* | `26px` Bold (H1), `20px` SemiBold (H2), `14px` Bold (Marker) | Nuansa pixel sangat terasa tapi tetap super terbaca dalam bahasa Indonesia |
| **Alternatif kecil** | `Silkscreen` | `10–12px` Bold | Cocok hanya untuk label mini seperti `"A YEAR IN PIXELS"` / `"NPM"` |
| **Cerita jurnal, Form input, List Statistik** | **`Plus Jakarta Sans`** *(atau Roboto sistem)* | `16px` Regular (isi, line-height `1.5`), `14px` Medium (label) | Nyaman dibaca untuk cerita panjang hingga 2.000 karakter & skala `1,3×` |

---

## 4. Blueprint 9 Layar yang Perlu Dibuat di Figma

Buat satu **Page** di Figma bernama `Screens` dan beri nama frame persis seperti tabel di bawah agar mudah saya baca via MCP:

| Nama Frame | Ukuran | Elemen Wajib | Sentuhan Pixel yang Cocok |
|---|---|---|---|
| `01-Splash` | `390×844` | App Icon PixelDay, teks `PixelDay`, tagline, indikator loading, `Memeriksa sesi...` | Progress bar kotak-kotak pixel / logo 5 mood |
| `02-Login` | `390×844` | Wordmark/Logo, `Masuk ke jurnal suasana hatimu`, input `Email`, input `Sandi` + toggle mata, tombol `Masuk`, state banner error | Card berborder `2px #27243B` + hard shadow `#D9D3EA` |
| `03-Kalender-Bulan` | `390×844` | `Bagaimana harimu?`, toggle `Bulan / Tahun`, tombol `Catat hari ini`, pemilih bulan `< Desember 2026 >` + `Hari ini`, grid `Sen–Min` (7 kolom × min `48dp`), legenda mood, bottom nav `Kalender / Statistik / Profil` | Piksel kotak tegas dgn warna pastel + **ikon mood pixel** opsional / penanda `S N D M L`; ring `#57409A` `2px` pada hari ini |
| `04-Kalender-Tahun` | `390×844` | Pemilih tahun `< 2026 >`, label `Jan–Des` sticky di kiri, grid `12×31` scroll horizontal (celah kosong untuk tgl tak sah), legenda | Peta mozaik warna mini seperti *pixel quilt* tahunan |
| `05-Editor` *(koordinasi Radit)* | `390×844` | AppBar `Tambah jurnal` / `Ubah jurnal`, tanggal picker, 5 pilihan mood (ikon pixel!), field `Judul`, `Cerita`, `Aktivitas`, energi `1–5`, tombol `Simpan` | Tombol energi kotak pixel `1–5` & tile mood aktif dgn border `2px` + hard shadow |
| `06-Detail` | `390×844` | Pita header warna mood + tanggal + label mood + ikon/marker, `Judul`, `Cerita`, `Aktivitas`, `Energi X / 5`, tombol `Ubah` & `Hapus` | Kartu ala *pixel diary card* dengan header pita pastel + 5 kotak blok energi |
| `07-Statistik` *(koordinasi Radit)* | `390×844` | `Statistik`, pemilih bulan, filter rentang tanggal, total `5 hari tercatat`, 5 batang bar mood + `%`, `Paling sering`, daftar cerita harian | Batang progress segmented kotak-kotak pixel (*HP bar style*!) |
| `08-Profil-Tim` | `390×844` | `Profil Tim`, info akun demo aktif, 2 kartu anggota (foto, nama, NPM, peran, prodi), tombol `Tentang PixelDay` & `Keluar` | Bingkai foto kotak berborder pixel `2px` + hard shadow |
| `09-Tentang` *(koordinasi Radit)* | `390×844` | Wordmark/5 piksel, `PixelDay`, tagline, deskripsi, kartu `Membaca kalender` + legenda, `Versi 1.0.0+1`, daftar tim | Tampilan ala layar *Credits* game cozy yang rapi |
| `Components` | Bebas | `ConfirmDialog`, `StatePanel` (loading, kosong, error/offline), `DayPixel` (terisi/kosong/hari ini/masa depan), `NavBar` | Semua komponen pakai **Auto Layout** + Variants |

---

## 5. Urutan Prompt Desain Layar di Figma AI / Figma Make (Kirim Apa & Kapan)

Kalau kamu memakai **Figma Make / Figma AI** (atau chat AI desain), kirim prompt **satu per satu secara berurutan** sambil melampirkan file yang sesuai agar gaya tiap layar konsisten:

| Prompt | Lampiran yang Wajib / Boleh Dikirim | Output yang Dihasilkan |
|---|---|---|
| **Prompt 1 (Awal)** | **Wajib:** [pixelday_logo_icon.jpg](assets/pixelday_logo_icon.jpg) + [pixelday_logo_wordmark.jpg](assets/pixelday_logo_wordmark.jpg) | Design system Cozy Pixel + `01-Splash` & `02-Login` |
| **Prompt 2** | **Wajib:** [pixelday_mood_icons.png](assets/pixelday_mood_icons.png) | `03-Kalender-Bulan` & `04-Kalender-Tahun` |
| **Prompt 3** | *Tidak perlu lampiran* (bila lanjut di chat sama); bila sesi baru: [pixelday_mood_happy.png](assets/pixelday_mood_happy.png) | `06-Detail` & `ConfirmDialog` |
| **Prompt 4** | **Opsional:** foto asli Ridwan & Radit (kalau belum ada, kosongkan → pakai placeholder 60×60) | `08-Profil-Tim` |
| **Prompt 5** *(koordinasi Radit)* | **Jika sesi baru:** [pixelday_mood_icons.png](assets/pixelday_mood_icons.png) + [pixelday_logo_wordmark.jpg](assets/pixelday_logo_wordmark.jpg) | `05-Editor`, `07-Statistik`, & `09-Tentang` |
| **Prompt 6** *(opsional)* | *Tidak perlu lampiran* | Variasi responsif `320×640` & tablet `800×900` |

### Prompt 1 — Awal: Design System + `01-Splash` & `02-Login`
**Kirim sekarang:** `assets/pixelday_logo_icon.jpg` + `assets/pixelday_logo_wordmark.jpg`

> Buat desain aplikasi mobile Android **PixelDay** ("A Year in Pixels" — jurnal suasana hati pribadi berbahasa Indonesia) dengan gaya **Cozy Pixel** (rapi, modern, tenang, terinspirasi buku catatan pixel Jepang).
>
> Gunakan **dua logo terlampir** sebagai acuan identitas & warna. Terapkan sistem desain berikut pada frame **`390×844`** memakai **Auto Layout**:
> - **Warna wajib:** Background `#FAF9FD`, Surface kartu `#FFFFFF`, Teks & border pixel `#27243B`, Teks sekunder `#5D5876`, Aksen utama `#57409A`, Teks di atas aksen `#FFFFFF`, Sel kosong `#ECEBF2`, Error `#A52B37`, Primary soft `#F1EEFA`, Error soft `#FDF2F3`, Border halus `#E6E2F0`, Hard shadow `#D9D3EA`.
> - **Gaya Cozy Pixel:** Border `2px solid #27243B` pada kartu utama/tombol/input, **hard offset shadow** (`X: 0, Y: 3, Blur: 0`, warna `#D9D3EA`), corner radius `6–8px` (bukan pill bulat besar). Tanpa gradien neon atau blur shadow.
> - **Tipografi:** `Pixelify Sans` untuk judul/angka/penanda, `Plus Jakarta Sans` untuk teks isi/form.
>
> Buatkan dua layar pertama:
> 1. **`01-Splash`**: App Icon di tengah, tulisan `PixelDay`, tagline `"Satu hari, satu warna, satu cerita."`, indikator loading kotak pixel, teks `"Memeriksa sesi..."`.
> 2. **`02-Login`**: Wordmark logo di atas, subjudul `"Masuk ke jurnal suasana hatimu"`, kartu form berisi field `Email`, field `Sandi` (dengan ikon tampil/sembunyi), tombol penuh `"Masuk"`, dan satu contoh banner error (`"Email atau sandi salah"`).

### Prompt 2 — `03-Kalender-Bulan` & `04-Kalender-Tahun`
**Kirim sekarang:** `assets/pixelday_mood_icons.png` *(kalau mau juga boleh tempel ulang 5 PNG satuan transparan)*

> Lanjutkan desain **PixelDay** dengan gaya Cozy Pixel, warna, border, dan font yang sama persis. Gunakan **sprite 5 ikon mood terlampir** untuk referensi 5 suasana hati resmi:
> - `Senang` `#A8E5C1` (penanda **`S`**)
> - `Biasa` `#FFE39B` (penanda **`N`**)
> - `Sedih` `#ACD4FF` (penanda **`D`**)
> - `Marah` `#FFAFAE` (penanda **`M`**)
> - `Lelah` `#CDBBFA` (penanda **`L`**)
>
> Buatkan dua layar **`390×844`** lengkap dengan **Bottom Navigation Bar** 3 tab (`Kalender`, `Statistik`, `Profil`):
> 1. **`03-Kalender-Bulan`**: Judul `"Bagaimana harimu?"`, toggle segment `Bulan / Tahun`, tombol utama `"Catat hari ini"`, satu kartu gabungan berisi pemilih bulan `< Desember 2026 >` + tombol `"Hari ini"` dan grid 7 kolom `Sen–Min` (masing-masing sel min `48dp`, radius `5px`). Isi contoh data **Desember 2026** (acuan hari ini **21 Des**, beri ring tegas `#57409A` `2px`): `01 S`, `02 N`, `03 L`, `05 S`, `06 D`, tanggal lampau kosong bertanda `–`, tanggal `22–31` redup bertanda `·`. Tampilkan legenda 5 mood di bawahnya.
> 2. **`04-Kalender-Tahun`**: Pemilih tahun `< 2026 >`, grid `12 baris (Jan–Des) × 31 kolom` scroll horizontal dengan label bulan sticky di kiri, warna piksel sesuai mood, kosongkan tanggal yang tidak sah (seperti 31 Apr / 29 Feb non-kabisat), plus legenda.

### Prompt 3 — `06-Detail` & `ConfirmDialog`
**Kirim sekarang:** *tidak perlu lampiran baru* (jika di chat yang sama); atau lampirkan `assets/pixelday_mood_happy.png` jika membuka chat baru.

> Lanjutkan desain **PixelDay** dengan gaya Cozy Pixel yang sama pada frame **`390×844`**:
> 1. **`06-Detail`**: AppBar `"Detail Jurnal"` + tombol kembali. Satu kartu editorial bergaya *pixel diary*: bagian atas berupa **pita warna pastel mood `#A8E5C1`** berisi `"5 Desember 2026"`, label `"Senang"`, dan badge putih kecil dengan ikon mood + penanda `"S"`. Isi kartu menampilkan judul `"Bertemu teman"`, cerita `"Sempat mengobrol."`, garis pemisah tipis `#E6E2F0`, baris `"Aktivitas: Jalan kaki"`, dan baris `"Energi:"` dengan 5 kotak blok energi pixel (4 terisi `#57409A`, 1 kosong `#ECEBF2`) + teks `"4 / 5"`. Di bawah kartu ada tombol `Ubah` (outlined) dan `Hapus` (solid `#A52B37`).
> 2. **`ConfirmDialog`** (komponen popup): judul `"Hapus jurnal 5 Desember 2026?"`, pesan `"Cerita pada tanggal ini akan dihapus dari jurnalmu."`, tombol `"Batal"` dan `"Hapus"` (`#A52B37`).

### Prompt 4 — `08-Profil-Tim`
**Kirim sekarang:** foto asli Ridwan & Radit *(jika sudah siap)*; kalau belum ada, **tidak perlu lampiran** (pakai kotak avatar 60×60 placeholder).

> Lanjutkan desain **PixelDay** dengan gaya Cozy Pixel yang sama pada frame **`390×844`**:
> - **`08-Profil-Tim`**: Judul `"Profil Tim"`, teks kecil `"Akun demo aktif: demo-a@pixelday.app"`, dua kartu anggota (bingkai foto kotak `60×60` border `2px #27243B` + hard shadow `#D9D3EA`):
>   1. **Ridwan Hakim Ramadhan** · `NPM 714240050` · `Kerangka, Sesi, Kalender, Detail & Profil` · `D4 Teknik Informatika · ULBI`
>   2. **Radit** · `NPM 714240041` · `Kontrak, Store, Editor, Statistik & Tentang` · `D4 Teknik Informatika · ULBI`
> - Di bawah kedua kartu: tombol `"Tentang PixelDay"` (outlined) dan `"Keluar"` (solid `#A52B37`), plus Bottom Nav dengan tab `Profil` aktif.

### Prompt 5 — Layar Sisa *(Opsional — koordinasi Radit dulu sebelum diterapkan ke kode)*
**Kirim sekarang:** *tidak perlu lampiran baru* (jika di chat yang sama); jika chat baru, lampirkan `assets/pixelday_mood_icons.png` + `assets/pixelday_logo_wordmark.jpg`.

> Buatkan 3 layar terakhir **PixelDay** **`390×844`** dengan gaya Cozy Pixel yang sama:
> 1. **`05-Editor`**: AppBar `"Tambah jurnal"`, pemilih tanggal `"4 Desember 2026"`, 5 tile mood pixel (`Senang`, `Biasa`, `Sedih`, `Marah`, `Lelah`), input `Judul`, `Cerita` (multiline), `Aktivitas`, 5 tombol kotak energi `1–5`, dan tombol penuh `"Simpan"`.
> 2. **`07-Statistik`**: Judul `"Statistik"`, pemilih bulan `< Desember 2026 >`, filter rentang tanggal + tombol `Reset`, kartu `"5 hari tercatat"` dengan 5 **batang progress segmented kotak pixel** (`Senang 2 hari · 40%`, `Biasa 1 hari · 20%`, `Sedih 1 hari · 20%`, `Marah 0 hari · 0%`, `Lelah 1 hari · 20%`), `"Paling sering: Senang · 2 dari 5 hari"`, dan daftar `"Cerita harian"`.
> 3. **`09-Tentang`**: AppBar `"Tentang"`, wordmark logo PixelDay, tagline `"Satu hari, satu warna, satu cerita."`, deskripsi singkat, kartu `"Membaca kalender"` + legenda 5 mood, `"Versi 1.0.0+1"`, dan `"Dibuat oleh: Ridwan Hakim Ramadhan, Radit"`.

### Prompt 6 — Cek Responsif *(Opsional)*
**Kirim sekarang:** *tidak perlu lampiran*

> Adaptasikan layar **`03-Kalender-Bulan`** ke dua ukuran tambahan dengan gaya Cozy Pixel yang sama:
> 1. **`320×640`** (HP sempit, pastikan tombol `Bulan/Tahun` & `Catat hari ini` wrap rapi tanpa terpotong dan grid 7 kolom bisa digeser horizontal).
> 2. **`800×900`** (tablet, gunakan `NavigationRail` di kiri, grid kalender di tengah, dan kartu legenda 5 mood di sebelah kanan).

---

## 6. Koleksi Prompt Gambar Tambahan (Opsional — Nano Banana / Midjourney / Ideogram)

Jika kamu butuh ilustrasi pendukung di luar logo & ikon mood, kirim **satu prompt per generasi** beserta file acuan gayanya:

### Prompt A — Ilustrasi Bulan Kosong
- **Lampirkan sebagai acuan gaya:** `assets/pixelday_logo_icon.jpg`
- **Dipakai di layar:** `03-Kalender-Bulan` & `07-Statistik` saat belum ada jurnal
> Cozy minimalist 16-bit pixel art spot illustration of an open blank pastel notebook with a tiny lavender pencil and three small floating pastel mood stars (mint `#A8E5C1`, yellow `#FFE39B`, sky blue `#ACD4FF`), dark indigo `#27243B` crisp pixel outline, flat colors, solid `#F1EEFA` or transparent background, clean margins, no text, no gradients, Japanese stationery aesthetic.

### Prompt B — Ilustrasi Error / Server Tidak Terjangkau
- **Lampirkan sebagai acuan gaya:** `assets/pixelday_logo_icon.jpg`
- **Dipakai di layar:** `StatePanel` & error state di `01-Splash` / `03-Kalender-Bulan`
> Cozy minimalist 16-bit pixel art spot illustration of a small soft lavender-grey cloud with a tiny disconnected pixel lightning plug / sleepy sad face, accented with soft coral `#FFAFAE` and deep indigo `#27243B` crisp pixel outline, flat colors, solid white `#FFFFFF` background, no text, no scary visuals, no blur.

### Prompt C — Avatar Pixel Anggota Tim *(Opsional)*
- **Lampirkan sebagai acuan gaya:** foto wajah asli masing-masing anggota + `assets/pixelday_mood_icons.png`
- **Dipakai di layar:** `08-Profil-Tim` *(untuk pengumpulan akhir TUBES, tetap utamakan foto asli bila diminta dosen)*
> Cute minimal 16-bit pixel art portrait avatar of a friendly Indonesian university software engineering student wearing [kacamata / hoodie / kemeja rapi], simple warm background `[#A8E5C1 atau #ACD4FF]`, crisp `#27243B` pixel outline, flat cozy colors, centered head-and-shoulders framing, 1:1 square icon, no text.

### Prompt D — Sprite Indikator Energi 1–5 *(Opsional)*
- **Lampirkan sebagai acuan gaya:** `assets/pixelday_mood_icons.png`
- **Dipakai di layar:** `05-Editor` & `06-Detail`
> Clean horizontal pixel-art sprite sheet of 5 retro-cozy pastel battery / heart energy blocks showing levels 1 through 5 filling up from empty `#ECEBF2` to deep purple `#57409A` with crisp `#27243B` 1-pixel outline, solid `#FFFFFF` background, sharp pixel grid, evenly spaced, no text or numbers.

### Prompt E — Dekorasi Latar Halus *(Opsional)*
- **Lampirkan:** *tidak perlu lampiran*
- **Dipakai di layar:** latar belakang halus `01-Splash` & `02-Login`
> Seamless minimalist subtle pixel grid dot pattern background tile, warm off-white `#FAF9FD` base with extremely faint tiny `#E6E2F0` cross/square pixels spaced widely every 24px, ultra clean low contrast stationery journal paper feel, no text, no bold shapes.

---

## 7. Cara Menghubungkan Desain Figma ke Antigravity (MCP)

> [!CAUTION]
> **Jangan pernah menempelkan Personal Access Token Figma rahasia langsung di chat ini.**

Kirim link Figma ke saya **setelah Prompt 1–4** (atau sampai **Prompt 6** jika sekalian dengan layar Radit) selesai dan rapi di Figma. Workspace ini sudah memiliki server MCP **`figma`** bawaan dengan tool `get_figma_data` dan `download_figma_images`:

1. **Aktifkan / autentikasi MCP Figma** di pengaturan MCP / Plugins Manager Antigravity (masukkan token Figma milikmu **di sana**, bukan di chat).
2. **Rapikan file Figma** sebelum mengirim link:
   - Gunakan **Auto Layout** di semua frame & kartu.
   - Beri nama layer/frame yang jelas (`01-Splash` s/d `09-Tentang`, `DayPixel`, `ConfirmDialog`).
   - Simpan warna di **Figma Variables** / Local Styles.
   - Tandai ikon/ilustrasi pixel dengan export `PNG` (atau `SVG` jika vektor).
3. **Kirim link file Figma atau link frame-nya** di chat (contoh: `https://www.figma.com/design/.../PixelDay?node-id=...`).
4. Saya akan langsung membaca struktur, warna, radius, border, shadow, dan tipografi lewat `get_figma_data`, mengunduh aset yang perlu lewat `download_figma_images`, lalu menerapkannya ke kode Flutter (tetap menjaga **107/107 test lulus**!).
