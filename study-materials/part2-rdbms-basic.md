# sql: konsep relational database, tabel & pk vs fk | part 02

- Masalah:

Bayangkan kamu diminta menyimpan data penjualan sebuah toko *online* hanya menggunakan **satu lembar tabel besar** (seperti satu *sheet* Excel). Di tabel itu, setiap kali pelanggan bernama **Budi** belanja, kamu mencatat ulang nama lengkapnya, alamat emailnya, nomor HP-nya, kota tempat tinggalnya, nama barangnya, kategori barangnya, hingga harga barangnya.

Kalau Budi belanja 50 kali dalam setahun, masalah besar langsung muncul:
1. **Data berulang-ulang (Boros tempat):** Nama, email, dan alamat Budi ditulis ulang sebanyak 50 kali. Bayangkan kalau ada 1 juta pelanggan!
2. **Mimpi buruk saat mengubah data:** Suatu hari Budi pindah kota dari Jakarta ke Bandung. Kamu harus mencari ke-50 baris lama dan mengubahnya satu per satu. Kalau ada 1 baris saja yang terlewat, datamu langsung bentrok dan rusak (di satu baris Budi di Jakarta, di baris lain Budi di Bandung).
3. **Susah diolah untuk *Machine Learning*:** Data yang tercampur aduk seperti ini penuh dengan ketidakkonsistenan yang bakal mengacaukan proses analisis dan pelatihan model.

Solusi dari masalah ini adalah memecah satu tabel raksasa tadi menjadi **beberapa tabel kecil yang saling terhubung**. Konsep inilah yang disebut **Relational Database (Database Relasional)**.

---

## I. Gambaran Besar & Intuisi: Bagaimana Database Relasional Bekerja?

- Konsep:

Daripada mencatat semua informasi di satu buku besar yang berantakan, database relasional memisahkan catatan ke dalam beberapa buku khusus berdasarkan topiknya:
* **Buku 1 (`users`):** Khusus mencatat daftar pelanggan (cukup 1 baris per orang).
* **Buku 2 (`products`):** Khusus mencatat daftar barang yang dijual (cukup 1 baris per barang).
* **Buku 3 (`transactions`):** Khusus mencatat kejadian belanja. Di sini kita **tidak perlu** menulis ulang nama lengkap, email, atau kota Budi. Cukup tulis **Nomor ID Pelanggan** dan **Nomor ID Barang**-nya saja!

Kalau suatu hari Budi ganti email atau pindah kota, kita cukup ubah **1 baris saja** di tabel `users`. Semua catatan transaksinya otomatis tetap merujuk ke data Budi yang terbaru.

### Visualisasi Hubungan Antar Tabel

```mermaid
erDiagram
    USERS ||--o{ TRANSACTIONS : "melakukan"
    PRODUCTS ||--o{ TRANSACTIONS : "dibeli_dalam"

    USERS {
        int user_id PK "Nomor KTP Pelanggan (Unik)"
        text full_name "Nama Lengkap"
        text city "Kota"
    }

    PRODUCTS {
        int product_id PK "Kode Barang (Unik)"
        text product_name "Nama Produk"
        text category "Kategori"
    }

    TRANSACTIONS {
        int trx_id PK "Nomor Struk (Unik)"
        int user_id FK "Merujuk ke USERS.user_id"
        int product_id FK "Merujuk ke PRODUCTS.product_id"
        numeric total_amount "Total Bayar"
    }
```

-> Cara membaca gambar di atas:
* Garis `||--o{` artinya **Satu ke Banyak (*One-to-Many*)**: **Satu** orang di tabel `USERS` bisa punya **banyak** catatan belanja di tabel `TRANSACTIONS`. Begitu juga **satu** produk bisa muncul di **banyak** struk transaksi.

---

## II. Anatomi Sebuah Database (Dari Luar ke Dalam)

Supaya tidak bingung saat melihat panel kiri di DBeaver nanti, pahami hierarki susunan kotak di dalam PostgreSQL:

```text
PostgreSQL Server (Gedung Gudang)
└── Database: ml_sql_week1 (Ruangan Khusus Proyek)
    └── Schema: public (Rak Utama / Folder Bawaan di PostgreSQL)
        ├── Table: users (Laci Data Pelanggan)
        ├── Table: products (Laci Data Produk)
        └── Table: transactions (Laci Data Transaksi)
```

Di dalam setiap **Tabel**, hanya ada dua komponen utama (persis seperti tampilan tabel biasa):
1. **Kolom (*Column / Field*):** Menentukan **jenis informasi** apa yang disimpan (berjalan dari atas ke bawah). Setiap kolom hanya boleh diisi oleh **satu jenis tipe data** saja (misalnya kolom `harga` wajib angka, tidak boleh tiba-tiba diisi teks `"gratis"`).
2. **Baris (*Row / Record*):** Merupakan **satu entitas data nyata** (berjalan dari kiri ke kanan). Misalnya satu baris di tabel `users` mewakili satu orang pelanggan.

Contoh isi tabel `users`:

| user_id *(Kolom)* | full_name *(Kolom)* | city *(Kolom)* |
| :--- | :--- | :--- |
| `101` | Budi Santoso | Jakarta |
| `102` | Siti Aminah | Surabaya |

*(Setiap baris utuh seperti `101 | Budi Santoso | Jakarta` disebut 1 **Row**).*

---

## III. Primary Key (PK) vs Foreign Key (FK)

Ini adalah dua istilah paling penting di dunia database. Keduanya adalah "lem" yang menyatukan tabel-tabel yang terpisah tadi.

### 1. Primary Key (Kunci Utama)
Bayangkan **NIK pada KTP** atau **NIM mahasiswa**. Di sebuah kampus, mungkin ada tiga mahasiswa yang namanya sama-sama "Budi Santoso", tapi nomor NIM mereka pasti berbeda.

**Primary Key** adalah satu kolom (atau gabungan kolom) yang menjadi **identitas unik** untuk setiap baris di dalam sebuah tabel.

**Dua aturan mutlak Primary Key:**
1. **Wajib Unik (*Unique*):** Tidak boleh ada dua baris dengan nilai Primary Key yang sama.
2. **Tidak Boleh Kosong (`NOT NULL`):** Setiap baris wajib punya identitas.

### 2. Foreign Key (Kunci Tamu / Penghubung)
**Foreign Key** adalah kolom di sebuah tabel yang nilainya **merujuk ke Primary Key milik tabel lain**.

Lihat contoh tabel `transactions` di bawah ini:

| trx_id *(PK)* | user_id *(FK)* | total_amount |
| :--- | :--- | :--- |
| `9001` | `101` | 150000 |
| `9002` | `101` | 50000 |
| `9003` | `102` | 300000 |

**Perbedaan sifat Foreign Key dibanding Primary Key:**
* **Boleh berulang (duplikat):** Perhatikan `user_id = 101` muncul dua kali (`9001` dan `9002`), karena wajar jika Budi belanja berkali-kali.
* **Penjaga keutuhan data (*Referential Integrity*):** Jika kita memasang aturan Foreign Key di PostgreSQL, sistem akan **menolak** jika ada transaksi masuk dengan `user_id = 999` padahal di tabel `users` tidak pernah ada pelanggan bernomor `999`. Jadi tidak ada "transaksi hantu" tanpa pemilik.

### Ringkasan Perbandingan PK vs FK

| Aspek | Primary Key (PK) | Foreign Key (FK) |
| :--- | :--- | :--- |
| **Fungsi Utama** | Identitas unik tiap baris di tabel sendiri | Penghubung ke tabel lain |
| **Boleh Duplikat?** | Tidak boleh | Boleh |
| **Boleh Kosong (`NULL`)?** | Tidak boleh | Boleh (jika aturannya mengizinkan) |
| **Jumlah per Tabel** | Hanya 1 | Bisa lebih dari 1 (misal `user_id` & `product_id`) |

---

## IV. Bagaimana Ini Dipakai di Proyek Machine Learning Nyata?

Di dunia nyata, tim *Backend Engineer* yang membangun aplikasi (Gojek, Tokopedia, aplikasi perbankan) akan selalu menyimpan data secara terpisah-pisah di banyak tabel relasional agar aplikasi cepat dan datanya konsisten.

Sedangkan tugas kita sebagai **ML Engineer** justru kebalikannya:
Model *Machine Learning* (seperti `XGBoost`, `Scikit-Learn`, atau *Neural Network*) **tidak bisa membaca 5 tabel terpisah sekaligus**. Model ML butuh **satu tabel datar (*flat table*)** yang berisi semua fitur (*features*) dan target (*label*).

```text
[Database Aplikasi — Terpisah & Rapi]          [Data untuk ML — Digabung]
Tabel users       (PK: user_id)     \
Tabel products    (PK: product_id)   --> SQL --> 1 Tabel Fitur Siap Latih (Pandas)
Tabel transactions (FK: user & prod)/
```

Itulah kenapa kamu wajib paham PK dan FK sejak Day 1: nanti di Week 2, saat kamu menggabungkan tabel (`JOIN`), **PK dan FK inilah kunci yang akan kamu pakai untuk menyambungkan data tanpa bikin barisnya rusak atau berlipat ganda**.

---

## V. Catatan Tambahan

- **Kenapa di PostgreSQL selalu ada folder bernama `public`?**
  -> Di PostgreSQL, di dalam satu *Database* kita bisa punya beberapa *Schema* (bayangkan seperti folder penyekat ruangan). Secara bawaan, PostgreSQL langsung membuatkan satu *schema* bernama `public`. Selama belajar Week 1, semua tabel yang kita buat akan otomatis tersimpan di dalam `public`.

- **Kenapa sebaiknya memakai ID angka buatan (`user_id = 1, 2, 3`) sebagai Primary Key dibanding memakai `email` atau `nama`?**
  -> Nama orang jelas bisa sama. Email memang unik, tapi **email bisa diganti oleh pengguna** suatu hari nanti, dan mencocokkan teks panjang jauh lebih berat bagi komputer daripada mencocokkan angka bulat (*integer*). Angka ID buatan yang tidak pernah berubah disebut *Surrogate Key* dan merupakan standar paling aman di industri.

---

## Praktik
Sebelum menulis perintah SQL pembuatan tabel di Part 03, latih dulu cara berpikir relasional dengan memetakan struktur tabel di atas kertas atau catatan digitalmu.

## Latihan Mandiri

Bayangkan kamu sedang membangun database sederhana untuk aplikasi **Platform Kursus Online** yang mencatat:
* Data siswa (nama, email, tanggal daftar)
* Data kelas/kursus (judul kelas, harga, nama pengajar)
* Data pendaftaran siswa ke kelas (siswa mana mengambil kelas apa, tanggal mendaftar, status pembayaran)

Kerjakan tugas analisis berikut di catatan belajarmu (belum perlu menulis kode SQL):
1. Tentukan nama untuk **3 tabel** yang perlu dibuat.
2. Untuk setiap tabel, tuliskan daftar kolomnya dan tandai mana yang menjadi **Primary Key (PK)** dan mana yang menjadi **Foreign Key (FK)**.
3. Jelaskan dengan bahasamu sendiri: mengapa informasi *"judul kelas"* dan *"harga kelas"* sebaiknya tidak ditulis langsung di tabel siswa?
4. Apa yang akan terjadi jika kita mencoba mencatat pendaftaran untuk `student_id = 500`, padahal di tabel siswa hanya ada ID `1` sampai `100`?

***DIHARAPKAN KALIAN SELALU EXPLORE DAN SEARCHING SENDIRI KETIKA MENEMUKAN ERROR, KARENA PROGRAMMER SERING DITUNTUT MENYELESAIKAN MASALAHNYA SENDIRIAN***

## Other Source
- 📖 [PostgreSQL Tutorial — Relational Database Concepts](https://www.postgresql.org/docs/current/tutorial-concepts.html)
- 📖 [Khan Academy — Intro to Relational Databases](https://www.khanacademy.org/computing/computer-programming/sql)

Sebelumnya -> [setup environment & gambaran besar database](./part1-setup.md)

Selanjutnya -> [membuat tabel, constraints, dml & import csv](./part3-ddl-dml-import.md)