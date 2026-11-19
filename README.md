
## 🎯 Learning Outcomes

Capaian Pembelajaran untuk week 1 SQL:

- ✅ Menginstal dan mengonfigurasi PostgreSQL beserta GUI client (DBeaver) dari nol.
- ✅ Memahami konsep relational database (tabel, baris, kolom, Primary Key vs Foreign Key).
- ✅ Membuat skema tabel lengkap dengan constraints (PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, CHECK) dan melakukan operasi DML dasar (INSERT, UPDATE, DELETE).
- ✅ Mengambil, menyaring, dan mengurutkan data menggunakan SELECT, WHERE, operator logika/perbandingan, LIKE/ILIKE, IS NULL, dan CASE WHEN.
- ✅ Meringkas data mentah menggunakan fungsi agregasi (COUNT, SUM, AVG, MIN, MAX), GROUP BY, dan HAVING.
- ✅ Melakukan push catatan dan skrip .sql harian ke GitHub.

---

## 🛠️ Tech Stack

|Tool|Kegunaan|
|----|--------|
| PostgreSQL | Sistem database relasional utama (RDBMS) |
| DBeaver (Community) | Aplikasi GUI untuk menulis & menjalankan query SQL |
| VS Code | Editor untuk menulis catatan Markdown dan merapikan file .sql |
| Git & GitHub | Version control dan penyimpanan progres belajar |

---

## 📅 Daily Activity (2 Hour/Day)
| Hari | Topik | Materi & Tugas |
|------|-------|----------------| 
| Day 1 | Instalasi Environment & Konsep Relational DB | Study Material 01–02 |
| Day 2 | Schema Basics (CREATE TABLE, Constraints) & DML | Study Material 03 + Arcane Quest Part 1 |
| Day 3 | Core Querying (SELECT, ORDER BY, LIMIT, AS) | Study Material 04 + Arcane Quest Part 2 |
| Day 4 | Filtering & Conditions (IN, BETWEEN, ILIKE, NULL) | Study Material 05 + Arcane Quest Part 3 |
| Day 5 | Conditional Logic (CASE WHEN) & Fungsi Agregasi | Study Material 06 |
| Day 6 | Grouping (GROUP BY, HAVING, WHERE vs HAVING) | Study Material 07 + Arcane Quest Part 4 |
| Day 7 | Ujian Week 1 (Mini EDA Data Transaksi) | Arcane Quest Ujian |

---

## 📚 Study Materials
| # | Topic | File |
|---|-------|------|
| 01 | Setup PostgreSQL, DBeaver & GitHub dari Nol | study-materials/part1-setup.md |
| 02 | Konsep Relational Database, Tabel & PK/FK | study-materials/part2-rdbms-basics.md | 
| 03 | Membuat Tabel, Constraints & Basic DML | study-materials/part3-ddl-dml.md | 
| 04 | Core Querying & Formatting Dasar SQL | study-materials/part4-core-query.md | 
| 05 | Filtering, Operator Logika, Pattern Matching & NULL | study-materials/part5-filtering.md |
| 06 | Ekspresi Kondisional (CASE WHEN) & Agregasi | study-materials/part6-case-aggregation.md |
| 07 | Grouping Data (GROUP BY & HAVING) | study-materials/part7-grouping.md |

---

## ⚔️ Arcane Quests

| # | Quest | File | 
|---|-------|------|
| 01 | Quest Part 1 — Bangun Skema Tabel, Constraints, DML & Import CSV | quests/part1/README.md |
| 02 | Quest Part 2 — Eksplorasi Katalog, Pagination & Order of Execution | quests/part2/README.md |
| 03 | Quest Part 3 — Pencarian Data Kotor, ILIKE & Audit NULL |quests/part3/README.md |
| 04 | Quest Part 4 — Segmentasi CASE WHEN & Rekap Metrik (GROUP BY/HAVING) | quests/part4/README.md |
| 05 | Ujian Week 1 — Mini EDA Transaksi Mentah | quests/ujian/README.md |

---

## 📁 Folder Structure

```plaintext
ml-sql-week1-fundamentals/
├── README.md                  <- Peta belajar Week 1
├── data/
│   └── seed_transactions.sql  <- Dataset latihan untuk di-import ke Postgres
├── study-materials/
│   ├── part1-setup.md
│   └── ... (part2 s/d part7)
├── quests/
│   ├── part1/README.md
│   ├── ...
│   └── ujian/README.md
└── solutions/                 <- Tempat menyimpan jawaban .sql milikmu
    ├── quest1.sql
    └── ujian_week1.sql
```