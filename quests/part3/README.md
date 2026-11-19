# ⚔️ Arcane Quest Part 3 — Pencarian Data Kotor, `ILIKE` & Audit `NULL`

> **Prasyarat:** Sudah membaca [Part 05](../../study-materials/part5-filtering-null.md).
> **Target File Jawaban:** `solutions/quest3.sql`
> **Tabel Utama:** `raw_transactions`

---

## 🎯 Misi Utama

Tim *Machine Learning* akan mulai menyaring data dari tabel `raw_transactions` untuk tahap pembersihan awal. Di tantangan ini, kamu akan menghadapi langsung empat jebakan paling sering terjadi di dunia nyata: rentang tanggal `TIMESTAMP`, prioritas `AND`/`OR`, variasi huruf kapital/spasi, dan **hilangnya data secara diam-diam akibat `NULL` (*Three-Valued Logic*)**.

---

## 📋 Daftar Tantangan

Tulis semua query dengan rapi beserta komentar nomor soal di file `solutions/quest3.sql`:

### Soal 1: Jebakan `BETWEEN` pada Tanggal + Jam (`TIMESTAMP`)
Kamu diminta mengambil seluruh transaksi yang terjadi selama **bulan Januari 2026**.
1. **Query 1A (Coba Jebakannya):** Tulis query memakai `WHERE trx_date BETWEEN '2026-01-01' AND '2026-01-31'`. Catat berapa baris yang keluar.
2. **Query 1B (Cara Aman Industri):** Tulis query memakai `WHERE trx_date >= '2026-01-01' AND trx_date < '2026-02-01'`. Catat berapa baris yang keluar.
3. *(Tulis komentar `--` singkat di bawahnya: transaksi tanggal berapa saja yang terpotong pada Query 1A, dan kenapa bisa begitu?)*

### Soal 2: Prioritas Logika `AND` vs `OR`
Ambil kolom `trx_id`, `status`, `payment_method`, dan `total_amount` untuk semua transaksi yang:
* Statusnya **`'completed'`**, **DAN**
* Metode pembayarannya **`'ewallet'`** ATAU **`'qris'`** (perhatikan tanda kurung `(...)` atau gunakan `IN`).

*(Catatan: Untuk soal ini, gunakan pencocokan persis dulu dengan `IN ('ewallet', 'qris')` lalu amati apakah `'QRIS'` dan `'Ewallet'` ikut terjaring atau tidak!)*

### Soal 3: Menangkap Data Kotor dengan `ILIKE`
1. Cari semua transaksi yang nama produknya (`product_name`) mengandung kata **`laptop`** tanpa peduli huruf besar/kecil. Tampilkan `trx_id`, `product_name`, `product_category`, dan `total_amount`.
2. Cari semua transaksi yang kotanya (`customer_city`) mengandung kata **`jakarta`** tanpa peduli huruf besar/kecil maupun spasi tersembunyi di belakangnya (gunakan `ILIKE '%jakarta%'`). Tampilkan `trx_id`, `customer_city`, dan `total_amount`.

### Soal 4: Jebakan Mematikan `NULL` pada Filter `!=`
Tim ML ingin **membuang** transaksi uji coba internal yang memakai kode promo **`'PROMO_INTERNAL'`** agar tidak merusak data latih model.
1. **Query 4A (Jebakan Pemula):** Jalankan:
   ```sql
   SELECT COUNT(*) AS sisa_baris_salah
   FROM raw_transactions
   WHERE promo_code != 'PROMO_INTERNAL';
   ```
2. **Query 4B (Cara Benar):** Perbaiki query di atas menggunakan `OR promo_code IS NULL` (atau `IS DISTINCT FROM`) agar transaksi normal yang **tidak memakai promo (`NULL`)** tidak ikut terbuang!
3. *(Tulis komentar `--` singkat: bandingkan hasil angka Query 4A dan 4B. Berapa banyak baris data normal yang hilang diam-diam pada Query 4A?)*

### Soal 5: Audit Baris Bolong (*Missing Value*)
Tampilkan seluruh kolom dari transaksi yang memiliki setidaknya **satu** kolom penting yang kosong (`NULL`), yaitu jika `customer_city` kosong **ATAU** `product_category` kosong **ATAU** `total_amount` kosong. Urutkan berdasarkan `trx_id` naik (`ASC`).

---

## ✅ Kriteria Selesai (*Self-Check*)
- [ ] Pada Soal 1, Query 1A menghasilkan **18 baris**, sedangkan Query 1B menghasilkan **21 baris** (3 transaksi tanggal 31 Januari ikut terselamatkan!).
- [ ] Pada Soal 3 nomor 1, muncul **8 baris** produk terkait laptop (termasuk `'LAPTOP Gaming Pro 15'` dan `'laptop kerja bisnis 13'`).
- [ ] Pada Soal 4, Query 4A hanya menyisakan **17 baris** (kehilangan 39 transaksi normal!), sedangkan Query 4B menyelamatkan seluruh **56 baris** non-internal.
- [ ] Pada Soal 5, kamu berhasil menampilkan semua baris yang bolong pada salah satu dari 3 kolom tersebut (total **16 baris**).
- [ ] Seluruh jawaban dan catatan komentarmu tersimpan rapi di `solutions/quest3.sql`.