# ⚔️ Arcane Quest Part 4 — Segmentasi `CASE WHEN` & Rekap Metrik (`GROUP BY`/`HAVING`)

> **Prasyarat:** Sudah membaca [Part 06](../../study-materials/part6-case-aggregation.md) dan [Part 07](../../study-materials/part7-grouping.md).
> **Target File Jawaban:** `solutions/quest4.sql`
> **Tabel Utama:** `raw_transactions`

---

## 🎯 Misi Utama

Saatnya mengubah baris transaksi mentah menjadi angka ringkasan dan fitur siap pakai! Kamu akan melatih pembuatan segmen dengan `CASE WHEN`, membuktikan langsung bias nilai `NULL` pada `AVG`, menghitung persentase *missing value* dalam satu query, hingga membangun ringkasan per kelompok dengan `GROUP BY` dan `HAVING`.

---

## 📋 Daftar Tantangan

Tulis semua query di file `solutions/quest4.sql`:

### Soal 1: Segmentasi Nominal (`CASE WHEN` & Urutan Kondisi)
Tampilkan `trx_id`, `product_name`, `total_amount`, dan buat satu kolom baru bernama **`spending_tier`** dengan aturan berikut:
* Jika `total_amount IS NULL` -> `'Missing'`
* Jika `total_amount < 0` -> `'Anomaly (Negative)'`
* Jika `total_amount >= 2000000` -> `'High'`
* Jika `total_amount >= 500000` -> `'Medium'`
* Selain itu -> `'Low'`

Urutkan hasil berdasarkan `total_amount DESC NULLS LAST`.

### Soal 2: Membuktikan Bias `NULL` pada `AVG` (Kolom `discount_amount`)
Pada dataset kita, transaksi yang tidak memakai diskon dicatat sebagai `NULL` di kolom `discount_amount`.
Dalam **1 query**, khusus untuk transaksi berstatus `'completed'`, tampilkan:
1. `total_baris_completed` (`COUNT(*)`)
2. `baris_ada_diskon` (`COUNT(discount_amount)`)
3. `avg_diskon_abaikan_null` (`ROUND(AVG(discount_amount), 2)`)
4. `avg_diskon_anggap_nol` (`ROUND(AVG(CASE WHEN discount_amount IS NULL THEN 0 ELSE discount_amount END), 2)`)

*(Tulis komentar `--` singkat di bawahnya: kenapa angka nomor 3 dan nomor 4 berbeda jauh?)*

### Soal 3: Audit Kesehatan Dataset dalam 1 Query (Agregasi Kondisional)
Gunakan `COUNT(*)` dan `SUM(CASE WHEN ... THEN 1 ELSE 0 END)` untuk membuat 1 baris laporan ringkasan seluruh isi `raw_transactions` yang menampilkan:
* `total_rows`
* `jml_completed`, `jml_cancelled`, `jml_failed`, `jml_pending`
* `pct_null_city` (persentase baris yang `customer_city`-nya kosong, bulatkan 2 angka desimal — ingat pakai `100.0`!)
* `pct_null_category` (persentase baris yang `product_category`-nya kosong)
* `pct_null_amount` (persentase baris yang `total_amount`-nya kosong)

### Soal 4: Rekap Performa per Kategori (`WHERE` vs `HAVING`)
Hitung performa penjualan per `product_category` dengan syarat ketat berikut:
* **Filter baris awal (`WHERE`):** Hanya ambil transaksi yang `status = 'completed'`, `product_category IS NOT NULL`, dan `total_amount > 0` (buang harga minus & `NULL`).
* **Kelompokkan (`GROUP BY`):** Berdasarkan `product_category`.
* **Tampilkan:** `product_category`, `jumlah_transaksi`, `total_omzet`, dan `rata_rata_omzet` (dibulatkan 0 desimal).
* **Filter kelompok (`HAVING`):** Hanya tampilkan kategori yang punya **`jumlah_transaksi >= 5`** DAN **`total_omzet > 5000000`**.
* Urutkan dari `total_omzet` terbesar.

### Soal 5: Berburu Baris Duplikat (`GROUP BY` + `HAVING`)
Jalankan pengecekan integritas data untuk menemukan apakah ada **`trx_id`** yang muncul lebih dari 1 kali di tabel `raw_transactions`. Tampilkan `trx_id` dan jumlah kemunculannya (`jumlah_duplikat`).

---

## ✅ Kriteria Selesai (*Self-Check*)
- [ ] Pada Soal 1, transaksi `TRX027` (`-50000`) masuk ke kategori `'Anomaly (Negative)'` dan 5 baris kosong masuk ke `'Missing'`.
- [ ] Pada Soal 2, `avg_diskon_abaikan_null` jauh lebih besar daripada `avg_diskon_anggap_nol` (karena pembaginya menyusut hanya ke baris yang tidak `NULL`).
- [ ] Pada Soal 3, persentase *missing value* keluar dalam bentuk desimal akurat (tidak terbulatkan jadi `0` akibat *integer division*): `pct_null_city` sekitar `11.67%`, `pct_null_category` sekitar `6.67%`, `pct_null_amount` sekitar `8.33%`.
- [ ] Pada Soal 4, kamu meletakkan filter `status` dan `total_amount` di `WHERE`, sedangkan filter `COUNT(*)` dan `SUM(total_amount)` di `HAVING` (tanpa memakai alias di `HAVING`).
- [ ] Pada Soal 5, kamu berhasil menangkap tepat **2 ID transaksi duplikat**: **`TRX012`** (2x) dan **`TRX035`** (2x).
- [ ] Jawaban sudah dirapikan dan disimpan di `solutions/quest4.sql`.