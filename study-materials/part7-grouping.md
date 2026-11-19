# sql: grouping data (group by, having & where vs having) | part 07

- Masalah:

Di Part 06, kita sudah bisa menghitung total seluruh omzet perusahaan menjadi **satu angka raksasa**. Itu bagus untuk gambaran umum, tapi hampir semua pertanyaan bisnis dan *Machine Learning* butuh rincian **per kelompok**, misalnya:
* *"Berapa total belanja dan jumlah transaksi untuk **masing-masing pelanggan**?"* (Ini adalah cikal bakal fitur ML seperti `total_spend` dan `order_count` per user!).
* *"Kategori produk mana saja yang total omzetnya **di atas 2 juta rupiah**?"*
* *"Kota mana yang paling banyak mengalami pembatalan transaksi?"*

Untuk menjawab pertanyaan "per kelompok" seperti itu, kita menggunakan **`GROUP BY`** dan **`HAVING`**. Dan di akhir materi ini, kita akan menyempurnakan peta **SQL Order of Execution** secara utuh untuk seluruh Week 1.

---

## I. Gambaran Besar & Intuisi: Cara Kerja `GROUP BY`

- Konsep:

Bayangkan kamu punya setumpuk struk belanja yang masih tercampur aduk di atas meja. Cara kerja **`GROUP BY`** terdiri dari 3 langkah sederhana (*Split – Apply – Combine*):

1. **Pisahkan (*Split*):** Kelompokkan struk ke dalam ember-ember terpisah berdasarkan nama kategorinya (Ember Elektronik, Ember Fashion, Ember Aksesoris).
2. **Hitung (*Apply*):** Jalankan fungsi agregasi (`COUNT`, `SUM`, `AVG`) di dalam masing-masing ember secara terpisah.
3. **Gabungkan (*Combine*):** Susun hasil ringkasan tiap ember menjadi satu tabel baru (1 baris mewakili 1 ember).

```mermaid
graph LR
    Raw["📄 Tabel Mentah\n(Banyak Baris Campur)"]
    G1["🪣 Ember: Elektronik\n(3 baris) -> SUM = 3.5jt"]
    G2["🪣 Ember: Aksesoris\n(4 baris) -> SUM = 800rb"]
    G3["🪣 Ember: Furniture\n(2 baris) -> SUM = 2.1jt"]
    Res["📊 Tabel Hasil GROUP BY\n(3 Baris Ringkasan)"]

    Raw --> G1 & G2 & G3
    G1 & G2 & G3 --> Res

    style Raw fill:#e1d5e7,stroke:#9673a6,stroke-width:2px
    style Res fill:#d5e8d4,stroke:#82b366,stroke-width:2px
```

### Contoh Dasar `GROUP BY` (1 Kolom & Banyak Kolom)

```sql
-- 1. Ringkasan per 1 kolom (per kategori produk)
SELECT
    product_category,
    COUNT(*) AS jumlah_transaksi,
    SUM(total_amount) AS total_omzet,
    ROUND(AVG(total_amount), 0) AS rata_rata_transaksi
FROM raw_transactions
WHERE status = 'completed'
GROUP BY product_category
ORDER BY total_omzet DESC;

-- 2. Ringkasan per kombinasi 2 kolom (per kategori DAN metode pembayaran)
SELECT
    product_category,
    payment_method,
    COUNT(*) AS jumlah_transaksi,
    SUM(total_amount) AS total_omzet
FROM raw_transactions
WHERE status = 'completed'
GROUP BY product_category, payment_method
ORDER BY product_category ASC, total_omzet DESC;
```

### Aturan Emas `GROUP BY` (Penyebab Error Paling Sering!)

> **Aturan Mutlak:** Setiap kolom yang kamu tulis di bagian **`SELECT`** (yang **bukan** berada di dalam fungsi agregasi seperti `SUM`/`COUNT`/`AVG`), **WAJIB ikut dituliskan di dalam `GROUP BY`**!

**❌ Contoh yang PASTI ERROR:**
```sql
SELECT
    product_category,
    payment_method,        -- Kolom ini ada di SELECT tapi tidak ada di GROUP BY!
    SUM(total_amount)
FROM raw_transactions
GROUP BY product_category; -- ERROR: column "payment_method" must appear in the GROUP BY clause
```
**Kenapa PostgreSQL menolak?** Karena di dalam 1 ember `'Elektronik'`, ada banyak metode pembayaran yang berbeda (`qris`, `transfer`, `ewallet`). PostgreSQL bingung metode pembayaran mana yang harus ditampilkan dalam 1 baris ringkasan tersebut!
**Solusinya:** Entah hapus `payment_method` dari `SELECT`, atau masukkan `payment_method` ke dalam `GROUP BY`.

---

## II. Menyaring Kelompok dengan `HAVING`

Sekarang muncul pertanyaan lanjutan:
*"Aku hanya ingin menampilkan **pelanggan yang sudah belanja minimal 3 kali** atau **total belanjanya di atas 1.500.000**."*

Kalau kamu nekat menulis syarat itu di `WHERE`:
```sql
-- ❌ PASTI ERROR! Aggregate functions are not allowed in WHERE
SELECT
    user_id,
    COUNT(*) AS jumlah_order,
    SUM(total_amount) AS total_belanja
FROM raw_transactions
WHERE COUNT(*) >= 3
GROUP BY user_id;
```
**Kenapa error?** Ingat urutan eksekusi SQL! `WHERE` berjalan **SEBELUM** `GROUP BY`, jadi saat `WHERE` bekerja, ember-ember kelompok belum dibentuk dan angka `COUNT(*)` belum pernah dihitung!

Untuk menyaring hasil **setelah** pengelompokan dan agregasi selesai, SQL menyediakan klausa **`HAVING`**:

```sql
-- ✅ BENAR! Gunakan HAVING untuk menyaring hasil agregasi
SELECT
    user_id,
    COUNT(*) AS jumlah_order,
    SUM(total_amount) AS total_belanja
FROM raw_transactions
WHERE status = 'completed'
GROUP BY user_id
HAVING COUNT(*) >= 3
   AND SUM(total_amount) > 1500000
ORDER BY total_belanja DESC;
```

---

## III. Perbedaan `WHERE` vs `HAVING` (Wajib Hafal di Luar Kepala!)

Ini adalah pertanyaan wawancara kerja (*interview*) paling klasik untuk posisi *Data* dan *ML Engineer*. Pahami bedanya lewat tabel perbandingan berikut:

| Aspek | `WHERE` | `HAVING` |
| :--- | :--- | :--- |
| **Yang Disaring** | **Baris mentah** satu per satu | **Kelompok / Ember** hasil `GROUP BY` |
| **Kapan Dijalankan?** | **SEBELUM** `GROUP BY` | **SESUDAH** `GROUP BY` |
| **Boleh Pakai `SUM`/`COUNT`/`AVG`?** | **Tidak boleh** | **Boleh** (memang fungsinya di sini) |
| **Efek ke Performa** | Sangat cepat (membuang data yang tidak perlu *lebih awal* sebelum dikelompokkan) | Lebih berat jika dipakai menyaring kolom biasa karena semua baris terlanjur dikelompokkan dulu |

### Peta Lengkap SQL Order of Execution (Versi Penuh Week 1)

Sekarang seluruh potongan puzzle Week 1 sudah lengkap. Hafalkan urutan eksekusi asli mesin PostgreSQL berikut:

```mermaid
graph TD
    S1["1. FROM\n(Ambil tabel sumber)"]
    S2["2. WHERE\n(Saring BARIS mentah yang tidak cocok)"]
    S3["3. GROUP BY\n(Bagi sisa baris ke ember-ember kelompok)"]
    S4["4. HAVING\n(Saring EMBER kelompok berdasarkan hasil agregasi)"]
    S5["5. SELECT\n(Pilih kolom, hitung agregasi, & buat Alias AS)"]
    S6["6. DISTINCT\n(Buang baris hasil yang kembar)"]
    S7["7. ORDER BY\n(Urutkan tabel akhir — Alias sudah bisa dipakai!)"]
    S8["8. LIMIT / OFFSET\n(Potong jumlah baris yang ditampilkan)"]

    S1 --> S2 --> S3 --> S4 --> S5 --> S6 --> S7 --> S8

    style S2 fill:#ffe6cc,stroke:#d79b00,stroke-width:2px
    style S3 fill:#dae8fc,stroke:#6c8ebf,stroke-width:2px
    style S4 fill:#ffe6cc,stroke:#d79b00,stroke-width:2px
    style S5 fill:#d5e8d4,stroke:#82b366,stroke-width:2px
```

-> **Perhatikan langkah 4 dan 5!**
Karena **`HAVING` (langkah 4)** dieksekusi **sebelum `SELECT` (langkah 5)**, maka di PostgreSQL kamu **tidak boleh** memakai nama alias dari `SELECT` di dalam `HAVING`:
* ❌ `HAVING total_belanja > 1500000` -> **ERROR** di PostgreSQL!
* ✅ `HAVING SUM(total_amount) > 1500000` -> **BENAR!**

### Memakai `WHERE` dan `HAVING` Bersamaan (Pola Paling Efisien)

Tugas: *"Cari kategori produk (selain kategori kosong) yang khusus dari transaksi **`completed`**, punya total omzet di atas `2.000.000`."*

```sql
SELECT
    product_category,
    COUNT(*) AS jml_trx_sukses,
    SUM(total_amount) AS omzet_sukses
FROM raw_transactions
WHERE status = 'completed'            -- 1. Buang dulu transaksi gagal/batal (Filter Early!)
  AND product_category IS NOT NULL    -- 2. Buang kategori kosong sebelum dikelompokkan
GROUP BY product_category             -- 3. Kelompokkan sisa baris per kategori
HAVING SUM(total_amount) > 2000000    -- 4. Ambil hanya kelompok yang omzetnya > 2 juta
ORDER BY omzet_sukses DESC;           -- 5. Urutkan dari omzet terbesar
```

---

## IV. Bagaimana Ini Dipakai di Proyek Machine Learning Nyata?

1. **Membangun Tabel Fitur Berbasis Perilaku User (*User-Level Feature Engineering*):**
   Data transaksi mentah memiliki *banyak baris per pengguna*. Untuk melatih model prediksi *churn* (pelanggan kabur) atau rekomendasi, kamu harus mengubahnya menjadi **1 baris = 1 pengguna** menggunakan `GROUP BY user_id`:
   ```sql
   SELECT
       user_id,
       COUNT(*) AS total_orders,
       SUM(total_amount) AS lifetime_spend,
       ROUND(AVG(total_amount), 2) AS avg_order_value,
       MIN(trx_date) AS first_order_date,
       MAX(trx_date) AS last_order_date
   FROM raw_transactions
   WHERE status = 'completed'
   GROUP BY user_id;
   ```
   Tabel hasil query di atas sudah berbentuk tabel fitur siap olah untuk *Machine Learning*!
2. **Mendeteksi Baris Duplikat pada Primary Key / ID Transaksi:**
   Salah satu pengecekan paling wajib sebelum data masuk ke model ML adalah memastikan tidak ada ID transaksi yang tercatat ganda (*duplicate rows*). Trik standar seluruh insinyur data di dunia adalah kombinasi `GROUP BY` + `HAVING COUNT(*) > 1`:
   ```sql
   SELECT
       trx_id,
       COUNT(*) AS kemunculan
   FROM raw_transactions
   GROUP BY trx_id
   HAVING COUNT(*) > 1;
   ```
   *(Jika query ini mengembalikan 0 baris, artinya `trx_id` kamu bersih dari duplikat!)*

---

## V. Catatan Tambahan & Jebakan Pemula

- **Bagaimana `GROUP BY` memperlakukan nilai `NULL`?**
  -> Berbeda dengan `WHERE` yang menganggap `NULL != NULL`, di dalam **`GROUP BY`** semua baris yang nilainya `NULL` akan **dikumpulkan bersama ke dalam satu ember khusus bernama `NULL`**. Ini sangat berguna saat EDA untuk melihat berapa banyak transaksi yang kotanya atau kategorinya kosong dibanding kategori lainnya.
- **Jangan menaruh filter kolom biasa di `HAVING`:**
  -> Secara teknis, `GROUP BY product_category HAVING product_category = 'Electronics'` memang bisa jalan di SQL. Tapi itu adalah **kebiasaan buruk**! Memfilter `product_category = 'Electronics'` di `WHERE` jauh lebih cepat karena PostgreSQL membuang kategori lain *sebelum* bersusah payah mengelompokkan dan menjumlahkan datanya.

---

## Praktik
Gabungkan seluruh ilmu dari Part 06 (`CASE WHEN`, Agregasi) dan Part 07 (`GROUP BY`, `HAVING`) dengan mengerjakan **Arcane Quest Part 4**, lalu uji seluruh kemampuan Week 1 kamu di **Ujian Week 1**.

## Latihan Mandiri

1. Kelompokkan tabel `raw_transactions` berdasarkan `product_category` untuk melihat jumlah transaksi dan total `total_amount`-nya. Perhatikan apakah muncul satu baris kelompok bernama `NULL`!
2. Buat ringkasan perilaku pelanggan (**1 baris = 1 `user_id`**) khusus untuk transaksi berstatus `'completed'`: tampilkan `user_id`, jumlah transaksi, total belanja, dan rata-rata belanja. Urutkan dari total belanja terbesar.
3. Saring query nomor 2 dengan menambahkan `HAVING` agar hanya menampilkan pelanggan "Loyal" yang punya **minimal 2 transaksi `completed`** dan **total belanja di atas 1.000.000**.
4. Jalankan trik pengecekan duplikat (`GROUP BY ... HAVING COUNT(*) > 1`) pada kolom `trx_id` untuk mengecek apakah dataset latihan kita memiliki ID transaksi yang kembar!
5. Kerjakan **[Arcane Quest Part 4](../quest/part4/README.md)** (simpan di `solutions/quest4.sql`), lalu taklukkan **[Ujian Week 1](../quest/ujian/README.md)** (simpan di `solutions/ujian_week1.sql`).

***DIHARAPKAN KALIAN SELALU EXPLORE DAN SEARCHING SENDIRI KETIKA MENEMUKAN ERROR, KARENA PROGRAMMER SERING DITUNTUT MENYELESAIKAN MASALAHNYA SENDIRIAN***

## Other Source
- 📖 [PostgreSQL Official Documentation — `GROUP BY` and `HAVING` Clauses](https://www.postgresql.org/docs/current/queries-table-expressions.html#QUERIES-GROUP)
- 📖 [Mode SQL Tutorial — SQL `GROUP BY` & `HAVING`](https://mode.com/sql-tutorial/sql-group-by)

Sebelumnya -> [ekspresi kondisional (case when) & fungsi agregasi](./part6-case-aggregation.md)

Selanjutnya -> [ujian week 1 — mini eda transaksi mentah](../quest/ujian/README.md)