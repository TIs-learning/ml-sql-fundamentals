# sql: setup environment & gambaran besar database | part 01

- Masalah:

Saat baru mulai belajar mengolah data untuk *Machine Learning*, kita biasanya terbiasa memakai file tunggal seperti CSV atau Excel yang dibuka lewat Python (`pandas`). Cara itu memang praktis kalau datanya cuma ribuan baris dan dikerjakan sendirian di satu laptop.

Namun, begitu masuk ke dunia kerja atau proyek nyata, masalah besar mulai muncul:
1. **Ukuran data membengkak:** Data transaksi pengguna bisa mencapai jutaan hingga puluhan juta baris. Membuka file CSV sebesar itu langsung ke RAM laptop akan membuat Python *crash* atau *hang*.
2. **Data tersebar di banyak tempat:** Data profil pengguna ada di satu tempat, riwayat belanja di tempat lain, dan log klik aplikasi di tempat berbeda lagi.
3. **Data terus berubah setiap detik:** Aplikasi terus mencatat transaksi baru secara bersamaan (*real-time*). File CSV biasa tidak dirancang untuk menangani ribuan orang yang menulis dan membaca data di detik yang sama tanpa merusak file.

Di sinilah **Database (Basis Data)** dan **SQL** hadir sebagai fondasi utama sebelum data tersebut ditarik ke Python untuk dilatih menjadi model *Machine Learning*.

---

## I. Gambaran Besar & Intuisi: Apa yang Sebenarnya Kita Bangun?

- Konsep:

Banyak pemula mengira SQL adalah sebuah aplikasi yang harus diinstal. **Itu keliru.**
**SQL (*Structured Query Language*)** hanyalah **bahasa** (perintah teks) yang kita pakai untuk berbicara dengan mesin penyimpan data.

Supaya gampang dibayangkan, anggap saja kamu sedang mengelola sebuah **Gudang Logistik Raksasa**:
* **Database (PostgreSQL):** Adalah **gedung gudang beserta sistem rak penyimpanannya** yang bekerja 24 jam di latar belakang komputer.
* **Data (Tabel):** Adalah **barang-barang** yang tersusun rapi di dalam rak berdasarkan kategori.
* **SQL:** Adalah **bahasa komunikasi** yang kamu pakai untuk menyuruh kepala gudang (misalnya: *"Tolong ambilkan semua barang yang keluar bulan lalu dan jumlahkan harganya"*).
* **SQL Client (DBeaver):** Adalah **meja kerja atau *walkie-talkie*** di tanganmu. Kamu duduk di depan DBeaver, mengetik perintah SQL, lalu DBeaver mengirim perintah itu ke gedung gudang (PostgreSQL) dan menampilkan hasilnya di layarmu.

### Cara Kerja di Balik Layar (Arsitektur Client–Server)

Saat kamu menjalankan perintah SQL nanti, komputer kita sebenarnya menjalankan dua program berbeda yang saling mengobrol lewat jalur jaringan lokal (`localhost`):

```mermaid
graph LR
    User["🧑‍💻 Kamu (ML Engineer)"]
    Client["🖥️ DBeaver / Python\n(SQL Client - Meja Kerja)"]
    Server["🗄️ PostgreSQL Server\n(Berjalan di Background\nPort: 5432)"]
    Storage["💾 Hardisk / SSD\n(Penyimpanan Permanen Data)"]

    User -- "1. Menulis perintah SQL" --> Client
    Client -- "2. Mengirim query lewat localhost:5432" --> Server
    Server -- "3. Mencari & menghitung data" --> Storage
    Storage -- "4. Mengembalikan data mentah" --> Server
    Server -- "5. Mengirim hasil tabel" --> Client
    Client -- "6. Menampilkan tabel rapi" --> User

    style Client fill:#d5e8d4,stroke:#82b366,stroke-width:2px
    style Server fill:#ffe6cc,stroke:#d79b00,stroke-width:2px
    style Storage fill:#e1d5e7,stroke:#9673a6,stroke-width:2px
```

-> **Poin penting untuk dipahami:**
PostgreSQL berjalan diam-diam di latar belakang komputer (*background service*) tanpa tampilan jendela aplikasi. Jadi kalau kamu mencari ikon PostgreSQL untuk diklik dan berharap muncul tabel seperti Excel, kamu tidak akan menemukannya. Untuk melihat isi tabel secara visual, kita membutuhkan aplikasi perantara bernama **DBeaver**.

---

## II. Mengenal Alat-Alat yang Akan Kita Gunakan

Ada banyak jenis mesin database di dunia (PostgreSQL, MySQL, SQLite, SQL Server). Dalam modul ini, kita memilih kombinasi alat yang paling dekat dengan standar industri *Data & Machine Learning*:

### 1. PostgreSQL (Mesin Database Utama)
PostgreSQL adalah sistem database relasional yang gratis, *open-source*, sangat tangguh untuk data skala besar, dan mendukung banyak fitur analisis canggih (seperti *Window Functions*, pengolahan tipe data JSON, hingga ekstensi vektor untuk AI seperti `pgvector`).

### 2. DBeaver Community Edition (Aplikasi Meja Kerja / GUI)
DBeaver adalah aplikasi tampilan visual (*Graphical User Interface*) gratis yang bisa terhubung ke hampir semua jenis database. Lewat DBeaver, kita bisa melihat daftar tabel, melihat diagram hubungan antartabel, mengimpor file CSV dengan klik kanan, dan mengetes perintah SQL dengan nyaman.

### 3. VS Code + Git & GitHub (Catatan & Mesin Waktu Kode)
Semua catatan belajar (`.md`) dan skrip perintah SQL (`.sql`) yang sudah teruji akan kita simpan rapi di folder lokal menggunakan VS Code, lalu di-*push* ke GitHub sebagai dokumentasi portofolio belajar.

---

## III. Panduan Instalasi Langkah demi Langkah (Dari Nol)

Ikuti urutan instalasi ini secara berurutan agar tidak ada konfigurasi yang terlewat.

### A. Menginstal PostgreSQL (Mesin Gudang Data)

**1. Unduh Installer:**
* Buka browser dan kunjungi situs resmi: `https://www.postgresql.org/download/`
* Pilih sistem operasi laptopmu (misalnya **Windows**), lalu klik **Download the installer** (versi stabil terbaru, misalnya PostgreSQL 16 atau 17).

**2. Jalankan Proses Instalasi:**
* Buka file `.exe` yang sudah diunduh, klik **Next** pada lokasi folder instalasi default.
* Pada bagian **Select Components**, pastikan 4 komponen ini tercentang:
  * `PostgreSQL Server` (mesin utamanya)
  * `pgAdmin 4` (alat bawaan web-based, biarkan saja terinstal sebagai cadangan)
  * `Command Line Tools` (penting agar kita bisa memakai perintah terminal `psql` dan `\copy` nanti)
  * `Stack Builder` (boleh dicentang, tapi nanti di akhir tidak perlu dijalankan)
* Klik **Next** pada pilihan direktori penyimpanan data (*Data Directory*).

**3. Membuat Password Superuser (SANGAT PENTING!):**
* Kamu akan diminta membuat password untuk akun admin utama bernama **`postgres`**.
* Buat password yang mudah kamu ingat untuk belajar lokal (misalnya: `admin123` atau `postgres123`) dan **catat di tempat aman**. Password ini akan selalu diminta setiap kali DBeaver atau Python ingin masuk ke database.

**4. Mengatur Port:**
* Biarkan angka port pada pengaturan bawaan yaitu **`5432`**. Angka ini adalah "nomor pintu" standar internasional untuk PostgreSQL.
* Klik **Next** terus hingga proses instalasi berjalan dan selesai.
* Pada layar terakhir, **hilangkan centang** pada tulisan *"Launch Stack Builder at exit"*, lalu klik **Finish**.

### B. Menginstal DBeaver (Meja Kerja Visual)

**1. Unduh & Instal:**
* Kunjungi situs resmi: `https://dbeaver.io/download/`
* Pilih bagian **DBeaver Community Edition** (versi gratis) sesuai sistem operasimu.
* Jalankan installer-nya (klik Next -> I Agree -> Install -> Finish).

**2. Menghubungkan DBeaver ke PostgreSQL:**
Sekarang kita akan menyambungkan meja kerja (DBeaver) ke mesin gudang (PostgreSQL):
1. Buka aplikasi **DBeaver**. Jika muncul tawaran *"Do you want to create a sample database?"*, klik **No**.
2. Klik ikon **Steker Listrik dengan tanda tambah (+)** di pojok kiri atas (*New Database Connection*).
3. Pilih ikon gajah biru **PostgreSQL**, lalu klik **Next**.
4. Isi formulir koneksi berikut:
   * **Host:** `localhost` *(artinya database berada di laptop kita sendiri)*
   * **Port:** `5432`
   * **Database:** `postgres` *(database bawaan pertama)*
   * **Username:** `postgres`
   * **Password:** *(masukkan password yang tadi kamu buat saat instalasi PostgreSQL)*
   * Centang kotak **Save password** agar tidak perlu mengetik ulang terus-menerus.
5. Klik tombol **Test Connection...** di pojok kiri bawah.
   * *Catatan:* Jika muncul jendela pop-up meminta mengunduh file *driver* (`PostgreSQL JDBC Driver`), langsung klik **Download** dan tunggu beberapa detik.
   * Jika muncul pesan **"Connected"** dengan centang hijau, klik **OK**, lalu klik **Finish**.

### C. Membuat Database Khusus Latihan (Jangan Pakai Database Bawaan!)

Di panel kiri DBeaver (*Database Navigator*), kamu sekarang bisa melihat koneksi `postgres`. Di dalamnya ada database bawaan bernama `postgres`.

-> **Aturan praktik baik:** Jangan pernah menaruh tabel latihan atau tabel proyek di dalam database sistem bawaan (`postgres`). Selalu buat database terpisah untuk setiap proyek atau modul belajar.

**Cara membuat database baru di DBeaver:**
1. Klik tanda panah kecil di sebelah koneksi `postgres` untuk membukanya.
2. Klik kanan pada tulisan **Databases** -> pilih **Create** -> pilih **Database**.
3. Pada kolom **Database name**, ketik: `ml_sql_week1`
4. Klik **OK**. Sekarang kamu sudah punya ruang database bersih khusus untuk seluruh latihan Week 1!

---

## IV. Alur Lengkap Praktek di Real Project (Workflow Harian)

Supaya tidak bingung bagaimana menghubungkan semua alat ini saat belajar sehari-hari maupun saat mengerjakan proyek ML sungguhan, pahami alur kerja standar berikut:

```text
[1. DBeaver]                [2. VS Code]                  [3. Git & GitHub]
Tulis, tes, & rapikan  -->  Simpan query final ke    -->  Commit & push catatan +
query di SQL Editor         file .sql / catatan .md       skrip .sql ke repositori
```

### Skenario A: Alur Belajar Harian di Modul Ini
1. **Buka DBeaver:** Pastikan koneksi ke database `ml_sql_week1` menyala (ada tanda centang hijau kecil di ikon gajah).
2. **Buka SQL Editor:** Klik kanan pada database `ml_sql_week1` -> **SQL Editor** -> **New SQL Script** (atau tekan `Ctrl + ]`).
3. **Eksperimen Query:** Tulis dan jalankan perintah SQL baris demi baris di DBeaver untuk melihat hasil tabelnya secara langsung.
4. **Simpan ke Folder Proyek (`solutions/`):** Setelah query jawabanmu benar dan rapi, salin kode tersebut ke file `.sql` di dalam folder proyek VS Code kamu (misalnya `solutions/quest1.sql`).
5. **Push ke GitHub:** Lakukan `git add`, `git commit`, dan `git push` agar progres harianmu tercatat aman di GitHub.

### Skenario B: Alur di Proyek Machine Learning Sungguhan
Di proyek ML nyata, kamu tidak akan mengklik tombol *Export CSV* secara manual dari DBeaver setiap hari:
1. Kamu menggunakan **DBeaver** di awal untuk mengeksplorasi struktur tabel, mengecek data kotor, dan merancang query penarikan fitur (*feature extraction*).
2. Query SQL yang sudah jadi disimpan sebagai file teks terpisah (misalnya `sql_queries/extract_features.sql`) di dalam repositori proyek Python kamu.
3. Skrip Python (`train.py` atau notebook) akan membaca file `.sql` tersebut, mengirimkannya ke PostgreSQL lewat kode Python, dan langsung mengubah hasilnya menjadi `DataFrame` Pandas untuk dilatih oleh model ML.

---

## V. Catatan Tambahan & Jebakan Pemula

- **Mungkin banyak yang bingung: kalau laptop dimatikan dan dinyalakan ulang besok, apakah PostgreSQL harus diinstal ulang?**
  -> **Tidak perlu.** PostgreSQL otomatis berjalan setiap kali laptop menyala. Kamu cukup langsung membuka DBeaver dan mulai bekerja.

- **Jebakan #1: Error `Connection refused` saat membuka DBeaver.**
  -> Penyebabnya biasanya layanan (*service*) PostgreSQL di latar belakang sedang mati atau terhenti. Di Windows, tekan tombol Windows -> ketik **`Services`** -> cari nama **`postgresql-x64-...`** -> klik kanan -> pilih **Start** (atau **Restart**).

- **Jebakan #2: Lupa password akun `postgres`.**
  -> Password ini tidak bisa dilihat lewat menu "Forgot Password" seperti akun media sosial. Itulah kenapa mencatatnya di langkah instalasi tadi sangat krusial. Jika terlanjur lupa di tahap awal ini, cara tercepat adalah meng-uninstall PostgreSQL, menghapus folder datanya, lalu menginstal ulang dalam 3 menit.

- **Jebakan #3: Meng-upload file data besar atau password database ke GitHub.**
  -> Sama seperti aturan `.venv` dan `.env` di Python:
     * **Jangan pernah** menuliskan password database di dalam file `.sql` atau file Python yang akan di-upload ke GitHub publik.
     * Jika nanti kamu berlatih dengan dataset CSV berukuran puluhan megabyte (di atas 25–50 MB), masukkan nama file data tersebut ke dalam file **`.gitignore`** agar GitHub kamu tetap ringan dan tidak ditolak saat `git push`.

---

## Praktik
Pastikan seluruh lingkungan belajarmu sudah terpasang dan terhubung dengan melakukan pengecekan mandiri berikut.

## Latihan Mandiri

1. Pastikan **PostgreSQL** sudah terinstal di laptopmu dan layanan (*service*) utamanya dalam keadaan aktif.
2. Buka **DBeaver**, buat koneksi baru ke `localhost` port `5432`, dan pastikan status **Test Connection** berhasil (*Connected*).
3. Buat sebuah database baru bernama **`ml_sql_week1`** di dalam koneksi PostgreSQL tersebut.
4. Buka **SQL Editor** pada database `ml_sql_week1`, ketik perintah pengujian paling dasar berikut, lalu tekan `Ctrl + Enter` untuk menjalankannya:
   ```sql
   SELECT version();
   ```
   *(Jika berhasil, di panel bawah DBeaver akan muncul 1 baris teks yang menampilkan versi PostgreSQL yang terpasang di laptopmu).*
5. Buka folder proyek lokalmu di **VS Code**, simpan catatan belajar `part1-setup.md` ini ke dalam folder `study-materials/`, lalu lakukan `git status`, `git add .`, `git commit`, dan `git push` ke repositori GitHub kamu.

***DIHARAPKAN KALIAN SELALU EXPLORE DAN SEARCHING SENDIRI KETIKA MENEMUKAN ERROR, KARENA PROGRAMMER SERING DITUNTUT MENYELESAIKAN MASALAHNYA SENDIRIAN***

## Other Source
- 📖 [PostgreSQL Official Documentation — Getting Started](https://www.postgresql.org/docs/current/tutorial-start.html)
- 📖 [DBeaver Documentation — Create Connection](https://dbeaver.com/docs/dbeaver/Create-Connection/)

Sebelumnya -> [README.md](../README.md)

Selanjutnya -> [konsep relational database, tabel & pk vs fk](./part2-rdbms-basics.md)