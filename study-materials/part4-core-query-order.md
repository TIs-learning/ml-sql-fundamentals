# sql: core querying, formatting & sql order of execution | part 04

- Masalah:

Sekarang kita anggap gudang data sudah terisi ribuan bahkan jutaan baris transaksi. Sebagai *Machine Learning Engineer*, pekerjaan pertamamu hampir selalu sama: **mengintip dan mengambil sebagian data** untuk mengecek kondisinya—misalnya melihat daftar kategori produk yang ada, mengecek 10 transaksi termahal, atau hanya mengambil 3 kolom tertentu saja agar memori laptop tidak penuh.

Masalahnya, banyak pemula yang langsung mengetik perintah SQL asal jalan tanpa paham **bagaimana cara mesin database membaca tulisan kita**. Akibatnya, mereka sering kebingungan saat muncul error aneh seperti: *"Lah, padahal aku sudah kasih nama panggilan (`AS`) di baris paling atas, kok di bagian `WHERE` malah dibilang kolom tidak ditemukan?!"*

Di materi ini, kita akan membedah perintah inti untuk mengambil data sekaligus membongkar **urutan kerja asli di balik layar mesin SQL**.

---

## I. Gambaran Besar & Intuisi: Anatomi Perintah `SELECT`

- Konsep:

Menulis perintah pengambilan data (*query*) di SQL sebenarnya persis seperti menyuruh asisten gudang menggunakan kalimat bahasa manusia yang terstruktur:

1. **`FROM`** — *"Pergi ke rak (tabel) mana?"*
2. **`WHERE`** — *"Saring barang yang memenuhi syarat apa?"*
3. **`SELECT`** — *"Ambil catatan kolom apa saja?"*
4. **`DISTINCT`** — *"Buang daftar yang kembar."*
5. **`ORDER BY`** — *"Urutkan dari yang terbesar/terkecil."*
6. **`LIMIT / OFFSET`** — *"Cukup bawa 10 lembar pertama saja ke mejaku."*

### Format Penulisan yang Rapi (*SQL Formatting*)

SQL sebenarnya tidak peduli huruf besar/kecil pada kata perintahnya (`select` dan `SELECT` sama-sama jalan), dan tidak peduli apakah kamu menulis semuanya dalam 1 baris panjang.

Namun di proyek nyata, query bisa mencapai puluhan hingga ratusan baris. Biasakan standar kerapian ini sejak hari pertama:
* **Kata kunci SQL pakai HURUF KAPITAL:** `SELECT`, `FROM`, `WHERE`, `ORDER BY`, `LIMIT`.
* **Nama tabel & kolom pakai huruf kecil:** `transactions`, `user_id`, `total_amount`.
* **Satu klausa utama di satu baris baru**, dan beri indentasi (spasi/tab) untuk daftar kolom.
* **Akhiri setiap query dengan titik koma (`;`)**.
* **Gunakan komentar** untuk menjelaskan maksud query yang rumit:
  * `-- Ini komentar satu baris`
  * `/* Ini komentar untuk beberapa baris sekaligus */`

---

## II. Mengenal Setiap Perintah Inti (*Core Querying*)

### 1. `SELECT` dan `FROM` (Mengambil Kolom)

```sql
-- Mengambil SEMUA kolom (Hanya boleh dipakai saat intip cepat + wajib pakai LIMIT!)
SELECT *
FROM raw_transactions
LIMIT 5;

-- Cara yang BENAR & profesional: sebutkan kolom yang memang dibutuhkan saja
SELECT
    trx_id,
    customer_city,
    total_amount
FROM raw_transactions;
```

### 2. Aliases (`AS`) — Memberi Nama Panggilan

`AS` dipakai untuk mengganti nama kolom di hasil tampilan agar lebih mudah dibaca, atau untuk memberi nama pada kolom hasil hitungan matematika.

```sql
SELECT
    trx_id AS nomor_transaksi,
    total_amount AS harga_asli,
    total_amount * 0.11 AS pajak_ppn -- Kolom baru hasil perhitungan
FROM raw_transactions;
```

-> *Catatan:* Nama alias ini **tidak mengubah** nama kolom asli di dalam tabel database. Ia hanya mengubah label pada tabel hasil yang ditampilkan kepadamu.

### 3. `DISTINCT` (Melihat Nilai Unik)

Sangat sering dipakai di tahap awal *Exploratory Data Analysis* (EDA) untuk mengecek ada kategori apa saja di dalam satu kolom, atau apakah ada penulisan yang berantakan (misal `'Jakarta'`, `'jakarta'`, `'JKT'`).

```sql
-- Melihat daftar kota unik tanpa pengulangan
SELECT DISTINCT customer_city
FROM raw_transactions;

-- Kombinasi unik dari 2 kolom sekaligus (kota + metode pembayaran)
SELECT DISTINCT
    customer_city,
    payment_method
FROM raw_transactions;
```

### 4. `ORDER BY` (Mengurutkan Hasil)

Secara bawaan, database tidak menjamin urutan baris yang keluar. Kalau ingin hasil selalu terurut, wajib pakai `ORDER BY`:
* `ASC` (*Ascending*): Urut dari kecil ke besar / A ke Z (**bawaan jika tidak ditulis**).
* `DESC` (*Descending*): Urut dari besar ke kecil / Z ke A.

```sql
-- Urutkan berdasarkan kota (A-Z), lalu jika kotanya sama, urutkan dari nominal terbesar
SELECT
    trx_id,
    customer_city,
    total_amount
FROM raw_transactions
ORDER BY
    customer_city ASC,
    total_amount DESC;
```

-> **Detail penting di PostgreSQL tentang `NULL` saat diurutkan:**
Saat kamu memakai `ORDER BY total_amount DESC`, di PostgreSQL nilai yang kosong (`NULL`) secara bawaan dianggap "paling besar" sehingga muncul **paling atas**! Ini sering mengagetkan pemula saat mencari 10 transaksi termahal tapi yang keluar malah baris kosong semua.

Solusinya, tambahkan **`NULLS LAST`** (atau `NULLS FIRST`):
```sql
SELECT trx_id, total_amount
FROM raw_transactions
ORDER BY total_amount DESC NULLS LAST
LIMIT 10;
```

### 5. `LIMIT` dan `OFFSET` (Membatasi Jumlah & Halaman)

* `LIMIT n`: Mengambil maksimal `n` baris pertama.
* `OFFSET m`: Melompati `m` baris pertama sebelum mulai mengambil data (dipakai untuk fitur halaman / *pagination*).

```sql
-- Ambil 5 transaksi termahal peringkat ke-6 sampai ke-10
-- (Lompati 5 baris teratas, lalu ambil 5 baris berikutnya)
SELECT trx_id, total_amount
FROM raw_transactions
ORDER BY total_amount DESC NULLS LAST
LIMIT 5
OFFSET 5;
```

---

## III. Rahasia di Balik Layar: SQL Order of Execution

Ini adalah konsep paling krusial di Part 04. **Urutan kita menulis query SQL TIDAK SAMA dengan urutan mesin PostgreSQL mengeksekusinya.**

Lihat perbandingannya pada diagram alur di bawah ini:

```mermaid
graph TD
    subgraph Written["✍️ Urutan Kita Menulis (Syntax Order)"]
        W1["1. SELECT & DISTINCT"]
        W2["2. FROM"]
        W3["3. WHERE"]
        W4["4. ORDER BY"]
        W5["5. LIMIT / OFFSET"]
        W1 --> W2 --> W3 --> W4 --> W5
    end

    subgraph Executed["⚙️ Urutan Mesin SQL Bekerja (Execution Order)"]
        E1["1. FROM (Buka tabel sumber)"]
        E2["2. WHERE (Buang baris yang tidak cocok)"]
        E3["3. SELECT (Pilih kolom & buat Alias AS)"]
        E4["4. DISTINCT (Hapus baris kembar)"]
        E5["5. ORDER BY (Urutkan hasil)"]
        E6["6. LIMIT / OFFSET (Potong jumlah baris)"]
        E1 --> E2 --> E3 --> E4 --> E5 --> E6
    end

    style Written fill:#e1d5e7,stroke:#9673a6,stroke-width:2px
    style Executed fill:#d5e8d4,stroke:#82b366,stroke-width:2px
```

*(Catatan: Nanti di Part 07 kita akan menambahkan `GROUP BY` dan `HAVING` yang posisinya dieksekusi di antara `WHERE` dan `SELECT`).*

### Kenapa Kamu Wajib Hafal Urutan Ini?

Karena urutan ini langsung menjelaskan error paling terkenal yang dialami semua pemula:

**❌ Contoh Query yang PASTI ERROR:**
```sql
SELECT
    trx_id,
    total_amount * 0.11 AS pajak
FROM raw_transactions
WHERE pajak > 50000; -- ERROR! column "pajak" does not exist
```
**Kenapa error?** Lihat diagram kanan di atas! Mesin SQL menjalankan **`WHERE` (langkah 2)** *lebih dulu* daripada **`SELECT` (langkah 3)**. Jadi saat `WHERE` dijalankan, alias `pajak` belum pernah lahir!

**✅ Cara Memperbaikinya:**
* Di dalam **`WHERE`**, ulangi rumus aslinya (karena `SELECT` belum jalan).
* Di dalam **`ORDER BY`**, kamu **BOLEH** memakai alias `pajak` (karena `ORDER BY` dijalankan di langkah 5, *setelah* `SELECT`).

```sql
SELECT
    trx_id,
    total_amount * 0.11 AS pajak
FROM raw_transactions
WHERE (total_amount * 0.11) > 50000 -- Pakai rumus asli
ORDER BY pajak DESC;                -- Di sini alias 'pajak' sudah dikenali!
```

---

## IV. Bagaimana Ini Dipakai di Proyek Machine Learning Nyata?

1. **Jangan pernah menjalankan `SELECT *` tanpa `LIMIT` di database kantor:**
   Jika tabel berisi 50 juta baris dan kamu menjalankan `SELECT * FROM events;`, database bisa melambat parah dan laptop/DBeaver kamu bisa langsung macet kehabisan RAM. Biasakan refleks tangan: setiap kali mengintip tabel baru, selalu tulis `SELECT * FROM nama_tabel LIMIT 10;`.
2. **Audit kategori kotor dengan `SELECT DISTINCT`:**
   Sebelum melatih model ML dengan fitur kategorikal (seperti `city` atau `payment_method`), jalankan `SELECT DISTINCT` di SQL terlebih dahulu. Kalau ternyata muncul `'jakarta'`, `'Jakarta '`, dan `'DKI Jakarta'`, kamu langsung tahu data tersebut wajib dibersihkan dulu agar model ML tidak menganggap ketiganya sebagai tiga kota berbeda.
3. **Mencari nilai anomali (*Outliers*) dengan `ORDER BY`:**
   Jalankan `ORDER BY amount DESC NULLS LAST LIMIT 10` dan `ORDER BY amount ASC NULLS LAST LIMIT 10` untuk langsung menemukan apakah ada harga transaksi yang tidak masuk akal (misalnya harga minus atau angka 999 miliar akibat bug aplikasi).

---

## V. Catatan Tambahan

- **Apakah boleh memakai `ORDER BY 2 DESC` (pakai nomor urut kolom)?**
  -> PostgreSQL memang membolehkannya (angka `2` artinya kolom kedua di daftar `SELECT`). Ini praktis untuk eksplorasi cepat sendirian, tapi **hindari memakainya di skrip proyek final**. Kalau suatu hari kamu menyisipkan kolom baru di urutan ke-2 pada `SELECT`, hasil urutan query-mu akan diam-diam berubah tanpa pesan error!
- **`LIMIT` tanpa `ORDER BY` itu acak:**
  -> Jangan pernah menganggap `SELECT * FROM tabel LIMIT 5;` selalu mengambil "5 data terbaru". Kalau ingin 5 data terbaru, kamu **wajib** menuliskan `ORDER BY tanggal DESC LIMIT 5;`.

---

## Praktik
Terapkan seluruh perintah inti dan pahami urutan eksekusi logis SQL dengan mengerjakan tantangan eksplorasi katalog pada **Arcane Quest Part 2**.

## Latihan Mandiri

1. Pastikan kamu sudah mengimpor dataset latihan Week 1 (`raw_transactions.csv`) sesuai panduan Part 03 / Quest Part 1.
2. Tulis query untuk mengintip **5 baris pertama** tabel tanpa memanggil semua kolom—cukup tampilkan `trx_id`, `trx_date`, `product_category`, dan `total_amount`.
3. Gunakan `SELECT DISTINCT` untuk mengecek ada berapa variasi penulisan pada kolom `customer_city` dan `payment_method`. Perhatikan apakah ada huruf besar/kecil atau spasi yang tidak konsisten!
4. Tampilkan **5 transaksi dengan nilai terbesar**, pastikan baris `NULL` tidak ikut naik ke paling atas (`NULLS LAST`).
5. Uji pemahaman *Order of Execution*: buat satu kolom alias baru bernama `estimasi_pajak` (`total_amount * 0.1`), lalu coba tampilkan hanya transaksi yang `estimasi_pajak`-nya di atas `100000` dan urutkan dari yang terbesar.
6. Kerjakan **[Arcane Quest Part 2](../quest/part2/README.md)** dan simpan jawabanmu di `solutions/quest2.sql`.

***DIHARAPKAN KALIAN SELALU EXPLORE DAN SEARCHING SENDIRI KETIKA MENEMUKAN ERROR, KARENA PROGRAMMER SERING DITUNTUT MENYELESAIKAN MASALAHNYA SENDIRIAN***

## Other Source
- 📖 [PostgreSQL Official Documentation — Queries (`SELECT`)](https://www.postgresql.org/docs/current/queries.html)
- 📖 [SQLBolt — Lesson 1 to 4 (SELECT, Constraints, Filtering, Sorting)](https://sqlbolt.com/)

Sebelumnya -> [membuat tabel, constraints, dml & import csv](./part3-ddl-dml-import.md)

Selanjutnya -> [filtering, operator logika, ilike & three-valued logic (null)](./part5-filtering-null.md)