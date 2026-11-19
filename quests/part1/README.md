# ⚔️ Arcane Quest Part 1 — Bangun Skema Tabel, Constraints, DML & Import CSV

> **Prasyarat:** Sudah membaca [Part 01](../../study-materials/part1-setup.md), [Part 02](../../study-materials/part2-rdbms-basics.md), dan [Part 03](../../study-materials/part3-ddl-dml-import.md).
> **Target File Jawaban:** `solutions/quest1.sql`
> **Database:** `ml_sql_week1`

---

## 🎯 Misi Utama

Kamu baru bergabung sebagai *Junior ML Engineer* di sebuah startup e-commerce. Sebelum bisa menganalisis data transaksi, kamu diberi dua tugas awal:
1. Membuat kerangka dua tabel relasional kecil lengkap dengan "satpam" aturan (*constraints*) untuk menguji keutuhan data.
2. Membuat tabel penampungan (*staging table*) dan mengimpor file dataset kotor **`data/raw_transactions.csv`** ke dalam PostgreSQL agar siap dipakai untuk seluruh latihan Week 1.

---

## 📋 Daftar Tantangan

### Tantangan 1: Bangun 2 Tabel Relasional + Constraints
Buat dua tabel berikut di dalam database `ml_sql_week1`:

1. Tabel **`store_users`** dengan kolom:
   * `user_id`: angka naik otomatis (`SERIAL`), jadikan **Primary Key**.
   * `full_name`: teks maksimal 100 karakter, **wajib diisi** (`NOT NULL`).
   * `email`: teks maksimal 100 karakter, **unik** (`UNIQUE`) dan **wajib diisi** (`NOT NULL`).
   * `city`: teks (`TEXT`), nilai bawaan (`DEFAULT`) adalah `'Unknown'`.
   * `joined_date`: tanggal (`DATE`), nilai bawaan hari ini (`CURRENT_DATE`).

2. Tabel **`store_orders`** dengan kolom:
   * `order_id`: angka naik otomatis (`SERIAL`), jadikan **Primary Key**.
   * `user_id`: angka bulat (`INT`), **wajib diisi**, dan menjadi **Foreign Key** yang merujuk ke `store_users(user_id)`.
   * `item_name`: teks (`TEXT`), **wajib diisi**.
   * `price`: angka desimal presisi uang (`NUMERIC(12, 2)`), **wajib diisi**, dan pasang aturan **`CHECK`** agar harganya tidak boleh minus (`>= 0`).

### Tantangan 2: Operasi DML & Uji Satpam (*Constraints*)
1. Masukkan **3 pengguna** ke `store_users` (biarkan 1 pengguna memakai nilai `DEFAULT` untuk kolom `city`) dan **3 pesanan** ke `store_orders`.
2. **Uji Error (Wajib Coba!):** Jalankan 2 query `INSERT` yang sengaja melanggar aturan:
   * Mencoba memasukkan email yang kembar di `store_users`.
   * Mencoba memasukkan `price = -25000` atau `user_id = 999` di `store_orders`.
   * *Simpan kedua query percobaan error tersebut di file `solutions/quest1.sql` dalam bentuk **komentar (`--`)**, lalu tulis 1 baris penjelasan singkat pesan error apa yang keluar dari PostgreSQL!*
3. Ubah (`UPDATE`) kota salah satu pengguna di `store_users` memakai klausa `WHERE`.
4. Hapus (`DELETE`) tepat 1 pesanan dari `store_orders` memakai klausa `WHERE`.

### Tantangan 3: Buat Tabel `raw_transactions` & Import File CSV
Sekarang kita siapkan dataset utama untuk seluruh Week 1 (`data/raw_transactions.csv`).

1. Buat tabel bernama **`raw_transactions`** dengan 12 kolom yang cocok persis dengan header file CSV:
   * `trx_id` (`TEXT`)
   * `user_id` (`INT`)
   * `trx_date` (`TIMESTAMP`)
   * `product_name` (`TEXT`)
   * `product_category` (`TEXT`)
   * `customer_city` (`TEXT`)
   * `payment_method` (`TEXT`)
   * `quantity` (`INT`)
   * `total_amount` (`NUMERIC(12, 2)`)
   * `discount_amount` (`NUMERIC(12, 2)`)
   * `promo_code` (`TEXT`)
   * `status` (`TEXT`)

   > **💡 Catatan Penting:** Sengaja **JANGAN** memasang `PRIMARY KEY`, `NOT NULL`, atau `CHECK` pada tabel `raw_transactions` ini! Kenapa? Di dunia nyata, tabel penampungan mentah (*raw staging table*) memang dibuat longgar agar file CSV yang kotor (ada `NULL`, duplikat, harga minus) bisa masuk dulu ke database baru kemudian kita audit dan bersihkan menggunakan SQL.

2. Impor file **`data/raw_transactions.csv`** ke tabel `raw_transactions` menggunakan **DBeaver (Import Data)** ATAU terminal **`psql` (`\copy`)**.
   * *Wajib pastikan:* Sel yang kosong pada file CSV masuk sebagai **`NULL`**, bukan teks kosong `''`.

3. Jalankan query verifikasi berikut di akhir skripmu:
   ```sql
   SELECT COUNT(*) AS total_baris_terimpor FROM raw_transactions;
   SELECT * FROM raw_transactions LIMIT 5;
   ```

---

## ✅ Kriteria Selesai (*Self-Check*)
- [ ] Tabel `store_users` dan `store_orders` berhasil dibuat beserta semua *constraints*-nya.
- [ ] Sudah mengalami langsung pesan error dari PostgreSQL saat menguji pelanggaran `UNIQUE` / `CHECK` / `FOREIGN KEY`.
- [ ] `SELECT COUNT(*) FROM raw_transactions;` menghasilkan tepat **60 baris**.
- [ ] Saat mengintip baris seperti `TRX005` atau `TRX008`, kolom yang kosong terbaca sebagai **`[NULL]`** di DBeaver (bukan kosong putih tanpa tulisan `NULL`).
- [ ] Seluruh query sudah dirapikan dan disimpan di `solutions/quest1.sql`.