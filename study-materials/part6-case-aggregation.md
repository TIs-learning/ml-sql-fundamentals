# sql: ekspresi kondisional (case when) & fungsi agregasi | part 06

- Masalah:

Sampai Part 05, kita baru bisa menampilkan dan menyaring baris data apa adanya. Namun di pekerjaan nyata *Machine Learning*, data mentah jarang langsung siap pakai:
1. Kamu sering perlu **membuat kolom kategori atau label baru** dari angka mentah—misalnya mengelompokkan nominal transaksi menjadi `'Kecil'`, `'Sedang'`, dan `'Besar'`, atau memberi label target `1` (transaksi bernilai tinggi) dan `0` (normal) untuk melatih model klasifikasi.
2. Kamu tidak mungkin membaca 500.000 baris transaksi satu per satu dengan mata. Kamu butuh **ringkasan angka**: berapa total pendapatan bulan ini, berapa rata-rata belanja, berapa transaksi termahal, dan berapa baris yang datanya kosong.

Masalahnya, di sinilah muncul jebakan sunyi kedua setelah `WHERE`: **cara fungsi agregasi seperti `COUNT` dan `AVG` memperlakukan nilai `NULL` bisa membuat rata-rata dan persentase metrikmu meleset jauh tanpa ada pesan error sedikit pun!**

---

## I. Ekspresi Kondisional (`CASE WHEN`) — `if / elif / else` Milik SQL

- Konsep:

Jika di Python kamu sudah akrab dengan `if`, `elif`, dan `else`, maka di SQL padanannya adalah **`CASE WHEN ... THEN ... ELSE ... END`**.

`CASE WHEN` mengecek setiap baris satu per satu dari atas ke bawah, lalu menghasilkan sebuah nilai baru berdasarkan syarat pertama yang terpenuhi.

### Struktur Dasar `CASE WHEN`

```sql
CASE
    WHEN syarat_1 THEN hasil_1
    WHEN syarat_2 THEN hasil_2
    ELSE hasil_cadangan
END AS nama_kolom_baru
```

### Contoh Praktis: Membuat Kelompok Harga (*Binning*) & Label Target

```sql
SELECT
    trx_id,
    total_amount,
    -- Contoh 1: Mengelompokkan transaksi ke dalam segmen (Feature Binning)
    CASE
        WHEN total_amount IS NULL THEN 'Data Hilang'
        WHEN total_amount >= 1000000 THEN 'High Value'
        WHEN total_amount >= 300000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS spending_tier,
    -- Contoh 2: Membuat kolom biner (1 / 0) untuk label atau indikator ML
    CASE
        WHEN status = 'completed' THEN 1
        ELSE 0
    END AS is_completed
FROM raw_transactions
LIMIT 10;
```

### 3 Aturan Penting Saat Menulis `CASE WHEN`

1. **Urutan sangat menentukan (*Short-Circuit*):** Begitu satu syarat `WHEN` bernilai benar, SQL **langsung berhenti** mengecek syarat di bawahnya.
   * *Kesalahan umum:* Menulis `WHEN total_amount >= 300000` di baris pertama, baru `WHEN total_amount >= 1000000` di baris kedua. Akibatnya, angka `1.500.000` akan langsung tertangkap di baris pertama (`Medium Value`) dan tidak pernah masuk ke `High Value`!
   * *Solusi:* Selalu urutkan syarat angka secara konsisten (dari batas terbesar ke terkecil, atau terkecil ke terbesar).
2. **Jangan lupa `ELSE`:** Jika kamu tidak menulis `ELSE` dan tidak ada syarat `WHEN` yang cocok, SQL otomatis mengisi hasilnya dengan **`NULL`**.
3. **Tipe data semua `THEN` dan `ELSE` wajib seragam:** Kamu tidak boleh menulis `THEN 'Mahal'` (teks) di satu baris, lalu `ELSE 0` (angka) di baris lain. PostgreSQL akan menolak karena satu kolom hanya boleh punya satu tipe data.

---

## II. Fungsi Agregasi: Meringkas Banyak Baris Menjadi Satu Angka

- Intuisi:

Fungsi agregasi mengambil **seluruh baris** yang lolos dari `WHERE`, lalu "memerasnya" menjadi **1 baris ringkasan**.

| Fungsi | Kegunaan | Catatan Penting |
| :--- | :--- | :--- |
| `COUNT(*)` | Menghitung **total seluruh baris** | **Ikut menghitung** baris yang berisi `NULL` |
| `COUNT(kolom)` | Menghitung jumlah baris yang **tidak `NULL`** di kolom tersebut | Mengabaikan nilai `NULL` |
| `COUNT(DISTINCT kolom)` | Menghitung jumlah **nilai unik** yang tidak `NULL` | Cocok untuk menghitung jumlah pelanggan unik |
| `SUM(kolom)` | Menjumlahkan seluruh angka | Mengabaikan `NULL` |
| `AVG(kolom)` | Menghitung rata-rata angka | **Hati-hati:** pembaginya mengabaikan `NULL`! |
| `MIN(kolom)` / `MAX(kolom)` | Mencari nilai terkecil / terbesar | Bisa dipakai untuk angka, tanggal, maupun teks |

### Contoh Penggunaan Dasar

```sql
SELECT
    COUNT(*) AS total_baris,
    COUNT(user_id) AS jumlah_user_tercatat,
    COUNT(DISTINCT user_id) AS jumlah_user_unik,
    SUM(total_amount) AS total_omzet,
    AVG(total_amount) AS rata_rata_transaksi,
    MIN(trx_date) AS tanggal_pertama,
    MAX(trx_date) AS tanggal_terakhir
FROM raw_transactions
WHERE status = 'completed';
```

---

## III. Jebakan Mematikan: Efek `NULL` pada `COUNT` dan `AVG`

Bagian ini wajib benar-benar kamu pahami karena sering membuat laporan analisis dan fitur *Machine Learning* menjadi bias.

Bayangkan ada **4 baris transaksi** dengan isi kolom `total_amount` sebagai berikut:

| trx_id | total_amount |
| :--- | :--- |
| 1 | `100` |
| 2 | `200` |
| 3 | `300` |
| 4 | `NULL` *(kosong)* |

Lihat perbedaan hasilnya saat dijalankan di SQL:

```text
COUNT(*)            = 4     (Semua 4 baris dihitung)
COUNT(total_amount) = 3     (Baris NULL dilewati!)
SUM(total_amount)   = 600   (100 + 200 + 300)
AVG(total_amount)   = 200   (600 dibagi 3, BUKAN dibagi 4!)
```

### Kapan Ini Menjadi Masalah?

Tergantung arti bisnis dari `NULL` tersebut:
* **Kasus A (`NULL` artinya data memang hilang / rusak):** Misalnya sistem gagal mencatat harga transaksi #4. Dalam hal ini `AVG(total_amount) = 200` (dibagi 3) memang benar, karena kita tidak tahu harga aslinya.
* **Kasus B (`NULL` artinya pelanggan memang belanja `0`):** Misalnya kamu menghitung rata-rata jumlah diskon yang dipakai seluruh pelanggan, dan transaksi tanpa diskon dicatat `NULL` di kolom `discount_amount`. Jika kamu langsung memakai `AVG(discount_amount)`, SQL **hanya membagi dengan orang yang memakai diskon saja**, sehingga rata-rata diskon terlihat jauh lebih besar dari kenyataan!

**Solusi untuk Kasus B (Ubah `NULL` menjadi `0` sebelum dirata-ratakan):**
```sql
SELECT
    -- Rata-rata hanya dari baris yang terisi (mengabaikan NULL)
    AVG(discount_amount) AS avg_hanya_yang_terisi,

    -- Rata-rata dari SELURUH baris (NULL dianggap 0)
    AVG(
        CASE
            WHEN discount_amount IS NULL THEN 0
            ELSE discount_amount
        END
    ) AS avg_semua_baris
FROM raw_transactions;
```
*(Di Week 2 nanti kita juga akan mengenal fungsi singkat `COALESCE(discount_amount, 0)` untuk melakukan hal persis sama secara lebih ringkas).*

---

## IV. Teknik Andalan ML & Analytics: Agregasi Kondisional

Bagaimana kalau dalam **satu kali query**, kamu ingin langsung mengetahui:
* Total seluruh transaksi,
* Berapa transaksi yang `'completed'`,
* Berapa transaksi yang `'cancelled'`, dan
* Berapa total omzet **khusus** yang `'completed'` saja?

Kamu bisa menggabungkan **`SUM` / `COUNT` dengan `CASE WHEN`**!

```sql
SELECT
    COUNT(*) AS total_transaksi,
    -- Cara 1: SUM + CASE WHEN (berjalan di SEMUA jenis database SQL)
    SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) AS jml_completed,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS jml_cancelled,
    SUM(CASE WHEN status = 'completed' THEN total_amount ELSE 0 END) AS omzet_completed,
    -- Menghitung jumlah data kosong (Missing Value Audit!)
    SUM(CASE WHEN customer_city IS NULL THEN 1 ELSE 0 END) AS city_kosong,
    SUM(CASE WHEN total_amount IS NULL THEN 1 ELSE 0 END) AS amount_kosong
FROM raw_transactions;
```

### Bonus Fitur Spesial PostgreSQL: `FILTER (WHERE ...)`

Khusus di **PostgreSQL**, ada cara penulisan yang jauh lebih bersih dan mudah dibaca untuk agregasi kondisional:

```sql
SELECT
    COUNT(*) AS total_transaksi,
    COUNT(*) FILTER (WHERE status = 'completed') AS jml_completed,
    COUNT(*) FILTER (WHERE status = 'cancelled') AS jml_cancelled,
    SUM(total_amount) FILTER (WHERE status = 'completed') AS omzet_completed
FROM raw_transactions;
```

-> *Saran praktik:* Hafalkan pola `SUM(CASE WHEN ... THEN 1 ELSE 0 END)` terlebih dahulu karena pola itu adalah bahasa universal yang berjalan di PostgreSQL, MySQL, SQLite, maupun BigQuery. Gunakan `FILTER (WHERE ...)` saat kamu tahu proyekmu khusus berjalan di PostgreSQL.

---

## V. Bagaimana Ini Dipakai di Proyek Machine Learning Nyata?

1. **Audit Persentase *Missing Value* Satu Tabel Sekaligus:**
   Sebelum menarik jutaan baris ke Pandas, kamu bisa langsung melihat kolom mana yang paling parah bolongnya dalam 1 detik:
   ```sql
   SELECT
       COUNT(*) AS total_rows,
       ROUND(100.0 * (COUNT(*) - COUNT(customer_city)) / COUNT(*), 2) AS pct_null_city,
       ROUND(100.0 * (COUNT(*) - COUNT(total_amount)) / COUNT(*), 2) AS pct_null_amount
   FROM raw_transactions;
   ```
   *(Perhatikan angka **`100.0`** dengan koma desimal! Di PostgreSQL, membagi angka bulat dengan angka bulat seperti `3 / 4` akan dibulatkan ke bawah menjadi `0`. Menulis `100.0` memaksa PostgreSQL menghitung memakai angka desimal).*
2. **Pembuatan Fitur Biner (*One-Hot / Flag Encoding*) Langsung di SQL:**
   Daripada mengimpor teks kotor lalu repot mengubahnya di Python, kamu bisa langsung membuat kolom fitur `is_weekend`, `is_high_value`, atau `is_ewallet` menggunakan `CASE WHEN` saat penarikan data.

---

## VI. Catatan Tambahan & Jebakan Pemula

- **Kenapa pembagian `1 / 2` di PostgreSQL hasilnya `0`, bukan `0.5`?**
  -> Ini disebut **pembagian bilangan bulat (*Integer Division*)**. Di PostgreSQL, `INT / INT` selalu menghasilkan `INT` (sisa komanya dibuang). Selalu kalikan salah satu sisi dengan `1.0` atau `100.0` (misal `1.0 * jumlah_sukses / total_transaksi`) agar hasilnya desimal yang akurat.
- **Jangan mencampur kolom biasa dengan fungsi agregasi tanpa `GROUP BY`!**
  -> Jika kamu menulis `SELECT customer_city, SUM(total_amount) FROM raw_transactions;` tanpa `GROUP BY`, PostgreSQL akan langsung error karena bingung: `SUM(total_amount)` cuma menghasilkan **1 baris**, sedangkan `customer_city` punya **ratusan baris**. Cara menggabungkan keduanya akan kita bedah tuntas di Part 07!

---

## Praktik
Uji logika `CASE WHEN` dan hitung audit missing value menggunakan fungsi agregasi pada dataset latihanmu.

## Latihan Mandiri

1. Tulis query untuk menampilkan `trx_id`, `total_amount`, dan satu kolom baru bernama `kelas_transaksi` menggunakan `CASE WHEN`:
   * Jika `total_amount IS NULL` -> `'Tidak Diketahui'`
   * Jika `total_amount >= 1000000` -> `'Besar'`
   * Jika `total_amount >= 300000` -> `'Menengah'`
   * Selain itu -> `'Kecil'`
2. Hitung sekaligus dalam **1 query**: total seluruh baris (`COUNT(*)`), jumlah baris yang `total_amount`-nya terisi (`COUNT(total_amount)`), jumlah pelanggan unik (`COUNT(DISTINCT user_id)`), total omzet, nilai transaksi terendah, dan tertinggi.
3. Bandingkan hasil `AVG(total_amount)` biasa dengan rata-rata saat `NULL` diubah menjadi `0` memakai `CASE WHEN`. Berapa selisih angkanya?
4. Gunakan teknik **Agregasi Kondisional** (`SUM(CASE WHEN ... END)`) untuk menghitung berapa banyak baris yang kolom `customer_city`-nya kosong (`NULL`) dan berapa persen dari total seluruh baris (`100.0 * ...`).

***DIHARAPKAN KALIAN SELALU EXPLORE DAN SEARCHING SENDIRI KETIKA MENEMUKAN ERROR, KARENA PROGRAMMER SERING DITUNTUT MENYELESAIKAN MASALAHNYA SENDIRIAN***

## Other Source
- 📖 [PostgreSQL Official Documentation — Conditional Expressions (`CASE`)](https://www.postgresql.org/docs/current/functions-conditional.html)
- 📖 [PostgreSQL Official Documentation — Aggregate Functions](https://www.postgresql.org/docs/current/functions-aggregate.html)

Sebelumnya -> [filtering, operator logika, ilike & three-valued logic (null)](./part5-filtering-null.md)

Selanjutnya -> [grouping data (group by, having & where vs having)](./part7-grouping.md)