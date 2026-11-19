# ⚔️ Arcane Quest Part 2 — Eksplorasi Katalog, Pagination & Order of Execution

> **Prasyarat:** Sudah menyelesaikan [Quest Part 1](../part1/README.md) dan membaca [Part 04](../../study-materials/part4-core-query-order.md).
> **Target File Jawaban:** `solutions/quest2.sql`
> **Tabel Utama:** `raw_transactions`

---

## 🎯 Misi Utama

Dataset mentah `raw_transactions` sudah masuk ke PostgreSQL. Sebelum mulai melakukan filter rumit atau perhitungan bisnis, tugas pertamamu adalah melakukan **inspeksi cepat** terhadap isi tabel: mengecek variasi data kotor, menemukan nilai anomali (*outliers*), membuat halaman data (*pagination*), dan memastikan kamu tidak terjebak error urutan eksekusi SQL.

---

## 📋 Daftar Tantangan

Tulis query yang rapi (huruf kapital untuk kata kunci SQL, indentasi jelas, dan beri komentar nomor soal di atas tiap query) di file `solutions/quest2.sql`:

### Soal 1: Mengintip Data Secara Aman
Tampilkan **8 baris pertama** dari `raw_transactions` tanpa memakai `SELECT *`. Cukup ambil 5 kolom berikut dengan nama panggilan (*alias*) bahasa Indonesia:
* `trx_id` -> `kode_transaksi`
* `trx_date` -> `waktu_transaksi`
* `product_name` -> `nama_produk`
* `customer_city` -> `kota`
* `total_amount` -> `nominal_belanja`

### Soal 2: Audit Kotornya Data Kategorikal (`DISTINCT`)
Jalankan 3 query `SELECT DISTINCT` terpisah untuk mengecek nilai unik pada:
1. Kolom `customer_city` (urutkan `A-Z`).
2. Kolom `payment_method` (urutkan `A-Z`).
3. Kombinasi 2 kolom sekaligus: `product_category` dan `status` (urutkan berdasarkan kategori `A-Z`, lalu status `A-Z`).

*(Di bawah query Soal 2, tulis komentar `--` singkat: sebutkan minimal **2 ketidakrapian/keanehan** penulisan yang berhasil kamu temukan dari hasil `DISTINCT` tersebut!)*

### Soal 3: Berburu Anomali Nominal (*Outliers* & `NULLS LAST`)
1. Tampilkan **5 transaksi dengan `total_amount` terbesar** (kolom: `trx_id`, `product_name`, `total_amount`, `status`). Pastikan baris yang `NULL` **tidak** muncul di urutan paling atas!
2. Tampilkan **5 transaksi dengan `total_amount` terkecil** (kolom yang sama, tetap pakai `NULLS LAST`).
3. *(Tulis komentar `--` singkat: angka transaksi mana yang menurutmu mencurigakan sebagai bug sistem?)*

### Soal 4: Simulasi Halaman Aplikasi (*Pagination*)
Tim produk ingin menampilkan daftar transaksi termahal di halaman ke-2 aplikasi (5 item per halaman).
Tampilkan transaksi dengan `total_amount` terbesar **peringkat ke-6 sampai ke-10** (tetap gunakan `NULLS LAST`).

### Soal 5: Ujian *SQL Order of Execution*
Kamu diminta menghitung estimasi biaya layanan platform sebesar **5%** dari nilai belanja (`total_amount * 0.05`) dengan nama kolom alias **`biaya_platform`**.
* Tampilkan kolom: `trx_id`, `product_name`, `total_amount`, dan `biaya_platform`.
* **Syarat:** Hanya tampilkan transaksi yang `biaya_platform`-nya **lebih besar dari `100000`** (`> 100000`).
* Urutkan hasil akhirnya dari `biaya_platform` terbesar ke terkecil!
* *(Ingat aturan Order of Execution: di mana alias `biaya_platform` boleh dipakai, dan di mana kamu harus menulis ulang rumusnya?)*

---

## ✅ Kriteria Selesai (*Self-Check*)
- [ ] Semua 5 soal berjalan lancar di DBeaver tanpa pesan error.
- [ ] Pada Soal 2, kamu menyadari adanya huruf besar-kecil campur (seperti `'Jakarta'` vs `'jakarta'` vs `'JAKARTA'`) dan variasi metode bayar (`'qris'` vs `'QRIS'`).
- [ ] Pada Soal 3, baris `NULL` tidak ikut naik ke peringkat 1, dan kamu berhasil menangkap anomali harga minus (`-50000`) serta angka ekstrem (`85000000`).
- [ ] Pada Soal 5, query berhasil lolos filter tanpa error `column "biaya_platform" does not exist`.
- [ ] Jawaban sudah disimpan rapi di `solutions/quest2.sql`.