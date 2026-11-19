# sql: membuat tabel, constraints, dml & import csv | part 03

- Masalah:

Database `ml_sql_week1` yang kita buat di Part 01 saat ini masih kosong melompong. Sebelum kita bisa menganalisis data atau berlatih menyaring transaksi, kita butuh cara untuk:
1. Membangun "rak penyimpanan" (membuat tabel dan menentukan jenis data di tiap kolom).
2. Memasang "satpam" agar data ngawur (seperti harga minus atau ID kembar) otomatis ditolak oleh database.
3. Mengisi, mengubah, dan menghapus baris data.
4. **Yang paling penting untuk ML Engineer:** Memasukkan ratusan atau ribuan baris data dari file **CSV** ke dalam PostgreSQL dengan cepat, tanpa harus mengetik perintah `INSERT` satu per satu secara manual.

---

## I. Gambaran Besar: DDL vs DML

Perintah-perintah di SQL sebenarnya dikelompokkan berdasarkan tugasnya. Di tahap awal ini, cukup kenali dua kelompok besar yang akan langsung kita pakai:

* **DDL (*Data Definition Language*):** Perintah untuk mengatur **kerangka/wadahnya** (membuat tabel, mengubah kolom, menghapus tabel). Contoh: `CREATE TABLE`, `DROP TABLE`, `ALTER TABLE`.
* **DML (*Data Manipulation Language*):** Perintah untuk mengelola **isi di dalam wadahnya** (menambah baris, mengubah nilai, menghapus baris). Contoh: `INSERT`, `UPDATE`, `DELETE`.

Analogi gampangnya: **DDL** itu seperti tukang kayu yang merakit lemari dan sekat-sekatnya, sedangkan **DML** itu seperti kamu yang memasukkan, merapikan, atau membuang baju di dalam lemari tersebut.

---

## II. Mengenal Tipe Data Paling Penting di PostgreSQL

Saat membuat tabel, setiap kolom wajib diberi tipe data. Kamu tidak perlu menghafal puluhan tipe data—cukup kuasai **6 tipe data inti** yang mencakup 95% kebutuhan analisis dan ML:

| Tipe Data | Kegunaan | Contoh Isi | Catatan Praktis |
| :--- | :--- | :--- | :--- |
| `INT` / `BIGINT` | Angka bulat | `10`, `2026`, `500000` | Pakai `BIGINT` kalau angka ID atau nominal bisa tembus 2 miliar. |
| `SERIAL` | Angka bulat yang naik otomatis | `1, 2, 3, ...` | Sangat praktis untuk kolom Primary Key agar nomor urut terisi otomatis. |
| `NUMERIC(p, s)` | Angka desimal akurat | `15000.50`, `99.95` | **Wajib dipakai untuk uang/harga!** Jangan pakai `FLOAT` untuk uang karena bisa ada pembulatan aneh di koma belakang. |
| `TEXT` / `VARCHAR(n)` | Teks / huruf | `'Jakarta'`, `'Budi'` | Di PostgreSQL, performa `TEXT` sama cepatnya dengan `VARCHAR`. Pakai `VARCHAR(50)` hanya jika memang ingin membatasi panjang maksimal huruf. |
| `DATE` / `TIMESTAMP` | Tanggal / Tanggal + Jam | `'2026-11-19'`, `'2026-11-19 14:30:00'` | Format standar internasional selalu **Tahun-Bulan-Tanggal (`YYYY-MM-DD`)**. |
| `BOOLEAN` | Nilai benar/salah | `TRUE`, `FALSE` | Cocok untuk kolom status (misal `is_active`, `is_fraud`). |

---

## III. Membuat Tabel (`CREATE TABLE`) & Penjaga Aturan (*Constraints*)

**Constraints (Batasan/Aturan)** adalah "satpam" yang kita pasang pada kolom saat membuat tabel. Jika ada data masuk yang melanggar aturan ini, PostgreSQL akan langsung menolak dan menampilkan pesan error.

Jenis *constraints* yang wajib kamu tahu:
1. `PRIMARY KEY`: Penanda identitas unik baris (otomatis unik + tidak boleh kosong).
2. `FOREIGN KEY` (`REFERENCES`): Menghubungkan kolom ke Primary Key tabel lain.
3. `NOT NULL`: Kolom **wajib diisi**, tidak boleh dibiarkan kosong.
4. `UNIQUE`: Nilainya tidak boleh kembar antar baris (contoh: `email` pengguna).
5. `CHECK (...)`: Memvalidasi syarat tertentu (contoh: harga barang harus `>= 0`).
6. `DEFAULT`: Memberi nilai bawaan otomatis jika kolom tidak diisi saat input.

### Contoh Pembuatan Dua Tabel yang Saling Terhubung

```sql
-- 1. Buat tabel induk terlebih dahulu (users)
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    city TEXT DEFAULT 'Unknown',
    created_at DATE DEFAULT CURRENT_DATE
);

-- 2. Buat tabel anak yang merujuk ke tabel users (orders)
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(user_id), -- Ini adalah Foreign Key
    product_name TEXT NOT NULL,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

-> **Aturan urutan:** Saat membuat tabel yang saling terhubung, selalu buat **tabel induk (`users`) terlebih dahulu** sebelum tabel anak (`orders`), karena `orders` butuh menunjuk ke `users` yang sudah ada. Sebaliknya, jika ingin menghapus tabel (`DROP TABLE`), hapus tabel anak dulu baru tabel induk.

---

## IV. Mengelola Isi Data (Basic DML: `INSERT`, `UPDATE`, `DELETE`)

Setelah wadah tabel jadi, sekarang kita pelajari cara mengisi, mengubah, dan menghapus isinya.

### 1. Menambah Data (`INSERT INTO`)

Kamu bisa memasukkan satu baris atau langsung banyak baris sekaligus dalam satu perintah:

```sql
-- Memasukkan banyak baris sekaligus ke tabel users
-- Perhatikan: user_id tidak perlu ditulis karena bertipe SERIAL (otomatis 1, 2, 3)
INSERT INTO users (full_name, email, city)
VALUES
    ('Budi Santoso', 'budi@email.com', 'Jakarta'),
    ('Siti Aminah', 'siti@email.com', 'Surabaya'),
    ('Andi Wijaya', 'andi@email.com', DEFAULT);

-- Memasukkan transaksi untuk user_id = 1 (Budi)
INSERT INTO orders (user_id, product_name, amount)
VALUES
    (1, 'Keyboard Mechanical', 750000.00),
    (1, 'Mouse Wireless', 250000.00);
```

*(Kalau kamu mencoba memasukkan `user_id = 999` atau `amount = -5000`, PostgreSQL akan langsung menolak karena melanggar `FOREIGN KEY` dan `CHECK` yang kita pasang tadi).*

### 2. Mengubah Data (`UPDATE`)

Misalnya Budi pindah kota dari Jakarta ke Bandung:

```sql
UPDATE users
SET city = 'Bandung'
WHERE user_id = 1;
```

> **⚠️ PERINGATAN KERAS:**
> **JANGAN PERNAH** menjalankan `UPDATE` tanpa klausa **`WHERE`**! Jika kamu hanya menulis `UPDATE users SET city = 'Bandung';` tanpa `WHERE`, seluruh jutaan pelanggan di database akan berubah kotanya menjadi Bandung dalam sekejap!

### 3. Menghapus Baris Data (`DELETE`)

Misalnya kita ingin menghapus pesanan dengan nomor `order_id = 2`:

```sql
DELETE FROM orders
WHERE order_id = 2;
```

> **⚠️ PERINGATAN KERAS:**
> Sama seperti `UPDATE`, menjalankan `DELETE FROM orders;` tanpa `WHERE` akan **mengosongkan seluruh isi tabel**.
> **Kebiasaan baik di dunia kerja:** Sebelum menjalankan `UPDATE` atau `DELETE`, jalankan dulu `SELECT * FROM nama_tabel WHERE ...;` menggunakan kondisi `WHERE` yang sama untuk memastikan baris yang kena sasaran benar-benar tepat.

---

## V. Cara Realistis ML Engineer: Import File CSV ke PostgreSQL

Di dunia nyata, kita tidak mungkin mengetik `INSERT INTO` untuk 10.000 baris dataset. Biasanya data latihan atau data eksternal datang dalam bentuk file **`.csv`**. Ada dua cara memasukkan CSV ke PostgreSQL:

### Cara A: Lewat DBeaver (Paling Ramah untuk Pemula)
1. Buat dulu kerangka tabelnya menggunakan `CREATE TABLE` sesuai nama dan tipe kolom pada file CSV (atau biarkan DBeaver membuatkannya otomatis).
2. Di panel kiri DBeaver (*Database Navigator*), klik kanan pada folder **Tables** (di dalam `ml_sql_week1 -> Schemas -> public`) lalu pilih **Import Data**.
3. Pilih **CSV** -> klik **Next** -> pilih file `.csv` dari komputermu.
4. Periksa bagian pengaturan kolom (*Delimiter* biasanya koma `,` dan centang *Header* jika baris pertama CSV adalah nama kolom).
5. Pastikan pemetaan kolom CSV ke kolom tabel sudah cocok, klik **Next** -> **Proceed**. Selesai!

### Cara B: Lewat Terminal `psql` dengan `\copy` (Standar Cepat Skala Besar)
Jika file CSV kamu berukuran ratusan megabyte hingga gigabyte, import lewat klik GUI sering lambat. Insinyur data memakai perintah `\copy` di terminal `psql` (yang ikut terinstal bersama PostgreSQL di Part 01).

**Langkah-langkahnya:**
1. Buka terminal (PowerShell/CMD), masuk ke PostgreSQL:
   ```bash
   psql -U postgres -d ml_sql_week1
   ```
   *(Masukkan password `postgres` yang kamu buat saat instalasi).*

2. Jalankan perintah `\copy` (perhatikan tanda garis miring terbalik `\` di depan, dan **tanpa** titik koma di akhir):
   ```sql
   \copy nama_tabel(kolom1, kolom2, kolom3) FROM 'D:/belajar-sql/ml-sql-fundamentals/data/raw_transactions.csv' WITH (FORMAT csv, HEADER true, NULL '');
   ```

-> **Penjelasan opsi penting pada `\copy`:**
* `FORMAT csv`: Memberi tahu PostgreSQL bahwa filenya berformat CSV.
* `HEADER true`: Melewati baris pertama file CSV karena isinya nama kolom, bukan data.
* `NULL ''`: Mengubah sel teks kosong di CSV menjadi nilai **`NULL`** sungguhan di PostgreSQL (sangat penting untuk pembersihan data nanti!).

---

## VI. Fokus 80/20 di Real Project ML Engineer

Sebagai calon *Machine Learning Engineer*, jangan menghabiskan waktu berhari-hari hanya untuk merancang skema DDL dan *constraints* yang rumit. Di proyek nyata:
* Sekitar **85–90%** waktumu di SQL adalah **membaca, menyaring, menggabungkan, dan membentuk fitur (`SELECT`)** dari tabel yang sudah dibuat oleh tim *Backend* atau *Data Engineer*.
* Namun, kamu **wajib** menguasai materi Part 03 ini supaya:
  1. Paham membaca skema tabel orang lain (tahu mana PK, mana FK, mana kolom yang bisa `NULL`).
  2. Bisa membuat tabel penampungan sementara (*staging table*) dan mengimpor file CSV dataset sendiri untuk eksperimen lokal.

---

## VII. Catatan Tambahan & Jebakan Pemula

- **Bedakan tanda kutip tunggal (`'...'`) dan kutip ganda (`"..."`) di PostgreSQL!**
  -> Ini kesalahan paling sering dilakukan pemula yang pindah dari Python:
     * **Tanda kutip tunggal (`'Budi'`)** wajib dipakai untuk **nilai teks (*string*)**.
     * **Tanda kutip ganda (`"full_name"`)** di PostgreSQL dipakai untuk **nama tabel atau nama kolom** (dan biasanya tidak perlu ditulis kalau nama kolommu huruf kecil semua tanpa spasi).
     * Kalau kamu menulis `WHERE city = "Jakarta"`, PostgreSQL akan error karena mengira `"Jakarta"` adalah nama kolom! Selalu tulis `WHERE city = 'Jakarta'`.

- **Format penamaan (*Naming Convention*) di PostgreSQL:**
  -> Biasakan selalu memberi nama tabel dan kolom memakai **huruf kecil semua + garis bawah (*snake_case*)**, misalnya `user_id`, `order_date`, `raw_transactions`. Hindari huruf kapital campur atau spasi agar tidak repot memakai tanda kutip ganda setiap kali menulis query.

- **Cara menghapus tabel jika salah desain saat latihan:**
  -> Kamu bisa mereset tabel latihan kapan saja dengan perintah:
  ```sql
  DROP TABLE IF EXISTS orders;
  DROP TABLE IF EXISTS users;
  ```

---

## Praktik
Langsung praktikkan pembuatan skema, pengujian aturan *constraints*, DML dasar, dan import data lewat tantangan **Arcane Quest Part 1**.

## Latihan Mandiri

1. Buka SQL Editor di DBeaver pada database `ml_sql_week1`.
2. Jalankan perintah `CREATE TABLE` untuk membuat tabel `users` dan `orders` seperti pada contoh Bagian III.
3. Masukkan 3 data pengguna dan 3 data pesanan menggunakan `INSERT INTO`.
4. **Uji satpam (*Constraints*):** Cobalah jalankan perintah `INSERT` yang sengaja salah—misalnya memasukkan email yang sama persis dengan pengguna sebelumnya, atau memasukkan `amount = -10000`. Baca dan pahami pesan error yang muncul dari PostgreSQL!
5. Ubah kota salah satu pengguna menggunakan `UPDATE ... WHERE ...`, lalu hapus satu pesanan menggunakan `DELETE ... WHERE ...`.
6. Lanjutkan mengerjakan **[Arcane Quest Part 1](../quest/part1/README.md)** dan simpan skrip jawabanmu di `solutions/quest1.sql`.

***DIHARAPKAN KALIAN SELALU EXPLORE DAN SEARCHING SENDIRI KETIKA MENEMUKAN ERROR, KARENA PROGRAMMER SERING DITUNTUT MENYELESAIKAN MASALAHNYA SENDIRIAN***

## Other Source
- 📖 [PostgreSQL Official Documentation — Data Types](https://www.postgresql.org/docs/current/datatype.html)
- 📖 [PostgreSQL Official Documentation — Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html)

Sebelumnya -> [konsep relational database, tabel & pk vs fk](./part2-rdbms-basics.md)

Selanjutnya -> [core querying, formatting & sql order of execution](./part4-core-query-order.md)