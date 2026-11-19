# sql: filtering, operator logika, ilike & three-valued logic (null) | part 05

- Masalah:

Dalam proyek *Machine Learning*, kamu hampir tidak pernah memakai 100% baris data mentah dari database secara mentah-mentah. Kamu pasti perlu menyaring data: misalnya hanya mengambil transaksi yang statusnya `'completed'`, hanya mengambil data tahun 2026, mencari produk yang namanya mengandung kata `'laptop'`, atau membuang baris yang kolom pentingya kosong.

Kelihatannya sepele—tinggal pakai `WHERE`, kan?
Sayangnya, di bagian inilah terjadi **salah satu bug paling diam-diam dan mematikan di SQL**, terutama saat berhadapan dengan kombinasi `AND`/`OR` tanpa tanda kurung dan kehadiran nilai kosong (**`NULL`**). Query kamu tidak akan memunculkan pesan error merah, tapi ratusan baris datamu bisa hilang tanpa sadar!

---

## I. Operator Perbandingan & Rentang

Operator dasar di dalam klausa `WHERE` untuk membandingkan nilai angka, teks, atau tanggal:

| Operator | Arti | Contoh |
| :--- | :--- | :--- |
| `=` | Sama dengan | `WHERE status = 'completed'` |
| `!=` atau `<>` | Tidak sama dengan | `WHERE status != 'cancelled'` |
| `>`, `>=` | Lebih besar / Lebih besar sama dengan | `WHERE total_amount >= 500000` |
| `<`, `<=` | Lebih kecil / Lebih kecil sama dengan | `WHERE quantity < 5` |
| `BETWEEN a AND b` | Di antara `a` dan `b` (**inklusif**, batas `a` & `b` ikut masuk) | `WHERE total_amount BETWEEN 100000 AND 500000` |

-> **Jebakan `BETWEEN` pada kolom `TIMESTAMP` (Tanggal + Jam):**
Hati-hati! Jika kolom `trx_date` menyimpan tanggal sekaligus jam (`2026-01-31 15:40:00`), lalu kamu menulis:
```sql
WHERE trx_date BETWEEN '2026-01-01' AND '2026-01-31'
```
PostgreSQL mengartikan `'2026-01-31'` sebagai `'2026-01-31 00:00:00'` (tengah malam tepat). Akibatnya, semua transaksi pada tanggal 31 Januari siang dan malam **terbuang**!
**Cara paling aman di dunia kerja untuk rentang waktu:**
```sql
WHERE trx_date >= '2026-01-01'
  AND trx_date <  '2026-02-01' -- Ambil semua sebelum tanggal 1 bulan berikutnya
```

---

## II. Operator Logika (`AND`, `OR`, `NOT`) & Aturan Tanda Kurung

Kamu bisa menggabungkan beberapa syarat sekaligus:
* **`AND`**: Semua syarat wajib benar.
* **`OR`**: Cukup salah satu syarat benar.
* **`NOT`**: Membalikkan kondisi.

### Jebakan Prioritas `AND` vs `OR`

Di SQL, **`AND` selalu dikerjakan lebih dulu daripada `OR`** (persis seperti perkalian `×` dikerjakan lebih dulu daripada penjumlahan `+` di matematika).

Misalnya kamu ingin mengambil: **Transaksi yang sudah `'completed'` dari kota `'Jakarta'` ATAU `'Bandung'`**.

```sql
-- ❌ SALAH! SQL membacanya: (completed DAN Jakarta) ATAU (semua status dari Bandung!)
SELECT trx_id, status, customer_city
FROM raw_transactions
WHERE status = 'completed'
  AND customer_city = 'Jakarta'
   OR customer_city = 'Bandung';

-- ✅ BENAR! Selalu kurung kondisi OR jika digabung dengan AND
SELECT trx_id, status, customer_city
FROM raw_transactions
WHERE status = 'completed'
  AND (customer_city = 'Jakarta' OR customer_city = 'Bandung');
```

-> **Aturan emas:** Setiap kali `AND` dan `OR` muncul bersamaan dalam satu `WHERE`, **wajib pakai tanda kurung `(...)`** supaya tidak ada tebak-tebakan.

---

## III. Pencocokan Daftar (`IN` / `NOT IN`) & Pencarian Teks (`LIKE` / `ILIKE`)

### 1. `IN` dan `NOT IN` (Pengganti `OR` yang Berulang)

Daripada menulis `OR` panjang-panjang untuk kota yang banyak, gunakan `IN`:

```sql
-- Lebih bersih dan jauh lebih mudah dibaca
SELECT trx_id, customer_city, total_amount
FROM raw_transactions
WHERE status = 'completed'
  AND customer_city IN ('Jakarta', 'Bandung', 'Surabaya');

-- Mengambil semua status KECUALI yang dibatalkan atau gagal
SELECT trx_id, status
FROM raw_transactions
WHERE status NOT IN ('cancelled', 'failed');
```

### 2. Pencarian Pola Teks (`LIKE` vs `ILIKE`)

Bagaimana jika kamu ingin mencari semua produk yang namanya mengandung kata `"laptop"` atau semua email yang berakhiran `"@gmail.com"`? Gunakan `LIKE` bersama dua simbol karakter liar (*wildcard*):
* **`%` (Persen):** Mewakili **0, 1, atau banyak huruf apa saja**.
* **`_` (Garis bawah):** Mewakili **tepat 1 huruf apa saja**.

| Pola | Arti | Contoh yang Cocok |
| :--- | :--- | :--- |
| `'Lap%'` | Diawali kata `Lap` | `'Laptop'`, `'Lampu'`, `'Lap'` |
| `'%Pro'` | Diakhiri kata `Pro` | `'MacBook Pro'`, `'iPad Pro'` |
| `'%gaming%'` | Mengandung kata `gaming` di mana saja | `'Mouse Gaming'`, `'kursi gaming murah'` |
| `'TRX_01'` | Diawali `TRX`, 1 karakter bebas, diakhiri `01` | `'TRX-01'`, `'TRXA01'` |

**Perbedaan `LIKE` vs `ILIKE` di PostgreSQL:**
* **`LIKE`** bersifat **peka huruf besar/kecil (*case-sensitive*)**. `'Laptop'` tidak akan cocok dengan `'%laptop%'`.
* **`ILIKE`** (*Insensitive LIKE*) adalah fitur spesial andalan **PostgreSQL** yang **tidak peduli huruf besar/kecil**. `'Laptop'`, `'LAPTOP'`, dan `'laptop'` semuanya akan tertangkap!

```sql
-- Sangat ampuh untuk mencari data teks yang penulisannya masih kotor/campur-aduk
SELECT trx_id, product_name, customer_city
FROM raw_transactions
WHERE product_name ILIKE '%laptop%'
  AND customer_city ILIKE '%jakarta%';
```

---

## IV. Memahami `NULL` & *Three-Valued Logic* (Jebakan Terbesar SQL!)

- Intuisi:

Banyak pemula mengira `NULL` artinya sama dengan angka `0` atau teks kosong `''`. **Itu salah besar!**

**`NULL` artinya "TIDAK DIKETAHUI" (*Unknown / Missing*).**
Bayangkan ada dua amplop tertutup yang tidak kita tahu isinya (`NULL` dan `NULL`). Kalau seseorang bertanya: *"Apakah uang di Amplop A sama dengan uang di Amplop B?"*, jawabannya bukan "Ya" dan bukan "Tidak"—jawabannya adalah **"Tidak Tahu" (*UNKNOWN*)**!

Karena itulah di SQL tidak hanya ada 2 nilai kebenaran (`TRUE` dan `FALSE`), melainkan **3 nilai kebenaran (*Three-Valued Logic*)**: `TRUE`, `FALSE`, dan **`UNKNOWN`**.

### Aturan Penting Klausa `WHERE`
Klausa **`WHERE` hanya meloloskan baris yang hasilnya `TRUE`**. Baris yang hasilnya `FALSE` maupun **`UNKNOWN`** akan sama-sama **dibuang**!

```mermaid
graph LR
    Eval["Evaluasi Kondisi di WHERE"]
    T["TRUE ✅\n(Baris DITAMPILKAN)"]
    F["FALSE ❌\n(Baris DIBUANG)"]
    U["UNKNOWN ❓ (Akibat NULL)\n(Baris DIBUANG DIAM-DIAM!)"]

    Eval --> T
    Eval --> F
    Eval --> U

    style T fill:#d5e8d4,stroke:#82b366,stroke-width:2px
    style F fill:#f8cecc,stroke:#b85450,stroke-width:2px
    style U fill:#ffe6cc,stroke:#d79b00,stroke-width:2px
```

### 3 Jebakan Nyata Akibat `NULL` yang Wajib Kamu Hindari

#### Jebakan 1: Memakai `= NULL` atau `!= NULL`
```sql
-- ❌ SALAH! Akan selalu mengembalikan 0 baris (hasilnya UNKNOWN)
SELECT * FROM raw_transactions WHERE customer_city = NULL;

-- ✅ BENAR! Wajib gunakan IS NULL atau IS NOT NULL
SELECT * FROM raw_transactions WHERE customer_city IS NULL;
SELECT * FROM raw_transactions WHERE customer_city IS NOT NULL;
```

#### Jebakan 2: Baris `NULL` Ikut Hilang Saat Memakai `!=` atau `NOT IN`
Misalkan di tabel ada 100 baris:
* 40 baris `customer_city = 'Jakarta'`
* 50 baris `customer_city = 'Bandung'`
* 10 baris `customer_city` isinya `NULL` (belum diisi user)

Jika kamu menjalankan:
```sql
SELECT *
FROM raw_transactions
WHERE customer_city != 'Jakarta';
```
Berapa baris yang keluar? **Hanya 50 baris (Bandung saja), BUKAN 60 baris!**
Kenapa 10 baris `NULL` ikut terbuang? Karena evaluasi `NULL != 'Jakarta'` menghasilkan `UNKNOWN`, dan `WHERE` membuang semua hasil `UNKNOWN`.

**Cara memperbaikinya** jika kamu ingin baris `NULL` tetap ikut terbawa:
```sql
-- Cara standar SQL:
SELECT *
FROM raw_transactions
WHERE customer_city != 'Jakarta'
   OR customer_city IS NULL;

-- Cara lebih ringkas & modern di PostgreSQL (IS DISTINCT FROM):
SELECT *
FROM raw_transactions
WHERE customer_city IS DISTINCT FROM 'Jakarta';
```

#### Jebakan 3: `NOT IN` Jika Ada Nilai `NULL` di Dalamnya
Jika kamu menulis `WHERE status NOT IN ('cancelled', NULL)`, SQL menerjemahkannya menjadi `status != 'cancelled' AND status != NULL`. Karena `status != NULL` selalu bernilai `UNKNOWN`, maka `TRUE AND UNKNOWN` = `UNKNOWN`. Hasil akhirnya: **0 baris yang keluar!**
*(Kita akan membedah kasus ini lebih dalam lagi di Week 2 saat memakai subquery).*

---

## V. Bagaimana Ini Dipakai di Proyek Machine Learning Nyata?

1. **Audit Data Kosong (*Missing Value Audit*) Sebelum Modeling:**
   Sebelum menarik tabel ke Pandas, ML Engineer selalu mengecek seberapa parah baris yang bolong pada fitur penting maupun kolom target (*label*):
   ```sql
   -- Cek apakah ada transaksi yang nominal atau kategorinya kosong
   SELECT trx_id, user_id, product_category, total_amount
   FROM raw_transactions
   WHERE total_amount IS NULL
      OR product_category IS NULL;
   ```
2. **Menghindari Hilangnya Data Latih Secara Tidak Sengaja:**
   Bayangkan kamu membuat model pendeteksi penipuan (*fraud detection*) dan menyaring transaksi dengan `WHERE promo_code != 'PROMO_INTERNAL'`. Karena 80% transaksi normal tidak memakai kode promo (kolom `promo_code` berisi `NULL`), query itu bakal **membuang 80% data latihmu tanpa error sama sekali** jika kamu lupa menambahkan `OR promo_code IS NULL`!

---

## VI. Catatan Tambahan

- **Ringkasan logika `AND` / `OR` dengan `UNKNOWN`:**
  * `TRUE AND UNKNOWN` -> `UNKNOWN` (dibuang)
  * `FALSE AND UNKNOWN` -> `FALSE` (dibuang)
  * `TRUE OR UNKNOWN` -> **`TRUE`** (lolos! Itulah kenapa `customer_city != 'Jakarta' OR customer_city IS NULL` berhasil meloloskan baris `NULL`).
- **Teks kosong `''` berbeda dengan `NULL`:**
  * Kadang saat impor CSV yang kurang bersih, sel kosong masuk sebagai teks kosong `''` (panjang 0 huruf) atau spasi `'   '`, bukan `NULL`. Jika `IS NULL` mengembalikan 0 baris padahal kamu melihat kolom kosong di tabel, cek dengan `WHERE TRIM(kolom) = ''`!

---

## Praktik
Latih ketajamanmu menyaring data kotor dan menangkap jebakan `NULL` lewat **Arcane Quest Part 3**.

## Latihan Mandiri

1. Saring tabel `raw_transactions` untuk menampilkan semua transaksi yang `status`-nya `'completed'` dengan `total_amount` di antara `200000` dan `1000000`.
2. Cari semua transaksi yang nama produknya mengandung kata `'mouse'` atau `'keyboard'` tanpa peduli huruf besar/kecil (`ILIKE`).
3. Uji jebakan prioritas logika: tulis query untuk mengambil transaksi yang `status`-nya `'completed'` **dan** metode pembayarannya adalah `'ewallet'` atau `'qris'`. Pastikan menggunakan tanda kurung `(...)` yang benar, lalu bandingkan jumlah barisnya jika tanda kurung dihapus!
4. Uji jebakan `NULL`: hitung atau lihat berapa baris yang keluar dari `WHERE customer_city != 'Jakarta'` dibandingkan dengan `WHERE customer_city != 'Jakarta' OR customer_city IS NULL`.
5. Kerjakan **[Arcane Quest Part 3](../quest/part3/README.md)** dan simpan jawabanmu di `solutions/quest3.sql`.

***DIHARAPKAN KALIAN SELALU EXPLORE DAN SEARCHING SENDIRI KETIKA MENEMUKAN ERROR, KARENA PROGRAMMER SERING DITUNTUT MENYELESAIKAN MASALAHNYA SENDIRIAN***

## Other Source
- 📖 [PostgreSQL Official Documentation — Pattern Matching (`LIKE` & `ILIKE`)](https://www.postgresql.org/docs/current/functions-matching.html)
- 📖 [PostgreSQL Official Documentation — Comparison Functions & `IS DISTINCT FROM`](https://www.postgresql.org/docs/current/functions-comparison.html)

Sebelumnya -> [core querying, formatting & sql order of execution](./part4-core-query-order.md)

Selanjutnya -> [ekspresi kondisional (case when) & fungsi agregasi](./part6-case-aggregation.md)