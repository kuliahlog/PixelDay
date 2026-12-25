# PixelDay · Teknologi dan kontrak API

Bahan bagian 4 dan 6 laporan tugas besar, diperbarui 25 Desember 2026. Sumber: [PRD](../../PRD.md#kontrak-rest-dan-sesi), [paket terkunci](../../../pubspec.lock), [OpenAPI 3.1](openapi.yaml). Contoh memakai nilai fiktif; lihat [hasil pengujian lokal](../HASIL-REST.md).

## Teknologi

| Komponen | Versi | Peran |
|---|---|---|
| Flutter / Dart | 3.50.1 stable / 3.14.0 | Aplikasi Android, widget dan model data. Uji debug pada Pixel 6a virtual, Android 14 API 34. |
| `material_ui` / `cupertino_icons` | 1.14.0 / 1.0.9 | Widget antarmuka dan paket ikon bawaan proyek. |
| `provider` | 6.1.6 | Menyediakan `SessionController`, `PeriodController` dan `JournalStore` bersama. |
| `flutter_secure_storage` / `shared_preferences` | 11.2.0 / 2.5.6 | Refresh token dan masa berlaku akses di penyimpanan aman. Hanya penanda izin pemulihan di preferensi. |
| `flutter_test` / `flutter_lints` | SDK / 6.0.0 | Uji unit, widget, alur lintas layar, dan aturan analisis statis. |
| `dio` | 5.11.1 | HTTP JSON, batas koneksi/kirim/terima 15 detik. |
| Go, driver Go resmi, MongoDB | 1.27.5 / 2.11.0 / 8.0.40 | Layanan autentikasi, sesi dan penyimpanan jurnal. |

## Aliran data dan nilai tambah

1. `JournalForm` memvalidasi sebelum membuat `JournalDraft`. Judul satu baris 1–80 karakter, cerita 1–2.000, aktivitas 1–100 setelah trim. Tanggal harus sah paling lambat hari ini. Energi 1–5 terpisah dari mood. Pilihan emoji tetap bertanda centang saat animasi dinonaktifkan.
2. `EditorPage` memanggil `JournalStore.create` atau `update`. `JournalGateway` mengisolasi layanan dari widget. `main.dart` menggunakan Dio dan `main_mock.dart` menyimpan data fiktif di memori.
3. Setelah mutasi terkonfirmasi, store memuat ulang satu tahun. Provider memperbarui Kalender dan Statistik dari daftar yang sama. Tahun yang telah dimuat dapat digunakan kembali. Pindah tahun saat mengedit membatalkan cache asal.
4. `summarize` menghitung salinan terfilter. Batas awal dan akhir termasuk dalam hitungan. Persentase = jumlah entri mood / jumlah hari tercatat × 100. Tanpa entri, semua batang nol. Semua pemimpin seri muncul mengikuti urutan `happy`, `normal`, `sad`, `angry`, `tired`. Pembulatan label dapat membuat total persen 99 atau 101; panjang batang memakai proporsi asli.

## Tujuh operasi REST

Awalan URL: `${API_BASE_URL}/api/v1`, HTTPS. Gunakan JSON. Permintaan jurnal dan logout memerlukan bearer token akses. `I` adalah contoh ID `676000000000000000000004`. `D`, `E`, `S` didefinisikan tepat di bawah tabel. URL deployment dan respons aktual perlu ditambahkan sesudah regresi tim.

| Metode | URL relatif | Contoh permintaan | Contoh respons |
|---|---|---|---|
| POST | `/auth/login` | `{"email":"demo@example.invalid","password":"<disamarkan>"}` | `200` S |
| POST | `/auth/refresh` | `{"refresh_token":"<lama>"}` | `200` S dengan dua token baru |
| POST | `/auth/logout` | Bearer dan `{"refresh_token":"<baru>"}` | `204` tanpa badan |
| GET | `/journal-entries?year=2026` | Tahun di query | `200` `[E]` atau `[]` |
| POST | `/journal-entries` | D | `201` E |
| PATCH | `/journal-entries/{id}` | I di path, `{"mood":"happy"}` | `200` E dengan `mood` menjadi `happy`, `updated_at` baru, ID sama |
| DELETE | `/journal-entries/{id}` | I di path, tanpa badan | `200` `{"id":"676000000000000000000004"}` |

**D · data form fiktif**

```json
{"entry_date":"2026-12-04","mood":"angry","title":"Jalan sore","body":"Hujan turun saat pulang","activity":"Jalan kaki","energy":3}
```

**E · data setelah dibuat**

```json
{
  "id":"676000000000000000000004",
  "entry_date":"2026-12-04","mood":"angry","title":"Jalan sore",
  "body":"Hujan turun saat pulang","activity":"Jalan kaki","energy":3,
  "created_at":"2026-12-04T09:00:00Z","updated_at":"2026-12-04T09:00:00Z"
}
```

**S · bentuk sesi disamarkan**

```json
{"user_id":"676000000000000000000001","email":"demo-a@pixelday.app","access_token":"<akses>","refresh_token":"<baru>","expires_at":"2026-12-04T11:00:00Z"}
```

## Keputusan untuk tahap REST

- **Kepemilikan:** Go mengambil pemilik dari sesi. `journal_entries` memiliki indeks unik `(user_id, entry_date)`. Query tahunan dibatasi pemilik dan interval `[2026-01-01, 2027-01-01)`, urut menaik, maksimum 366. PATCH dan DELETE memfilter `_id` serta `user_id` bersamaan. Detail membaca dari daftar berdasarkan ID.
- **Galat:** `400` input tidak valid, `401` kredensial/sesi ditolak, `404` tidak ada atau milik akun lain, `409` tanggal bentrok (`{"code":"date_conflict"}`), `412` versi berubah, `503` layanan tidak tersedia. Editor mengirim `If-Match` berisi `updated_at` awal dalam tanda kutip saat PATCH. Penolakan mempertahankan draf.
- **Pemulihan:** jika penulisan sukses tetapi GET gagal, ulangi GET saja. Bila hasil penulisan belum pasti, periksa tahun tujuan lebih dahulu. Setelah logout abaikan respons sesi lama. Jangan beralih ke seed ketika jaringan gagal.
- **Sesi:** login dan refresh menyertakan identitas serta dua token acak. Keduanya dirotasi secara atomik, hanya hash token disimpan di MongoDB. Akses berlaku 15 menit, refresh 30 hari setelah rotasi. Kedua sisi menghitung panjang teks berdasarkan grafem. Rahasia database hanya di layanan.

## Verifikasi rancangan

Jalankan `openapi-spec-validator docs/sprint/radit/openapi.yaml` dari root memakai validator yang mendukung OpenAPI 3.1. [README](../../../README.md#pengujian) menjelaskan pengujian negatif input Go, HTTP, persistensi dan isolasi dua akun.
