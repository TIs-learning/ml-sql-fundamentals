-- Soal 1 Poin 1
SELECT *
FROM raw_transactions
WHERE trx_date BETWEEN '2026-01-01' AND '2026-01-31';
-- 18 data

-- Soal 1 Poin 2
SELECT *
FROM raw_transactions
WHERE trx_date >= '2026-01-01'
	AND trx_date < '2026-02-01';
-- 21 data

-- Soal 1 Poin 3 Terpotong: Karena SQL menganggap hanya sampai pukul 00.00 tepat sehingga selebihnya tidak dianggap.
-- Data yang hilang adalah Index 19, 20, 21

-- Soal 2 
SELECT 
	trx_id,
	status,
	payment_method,
	total_amount
FROM raw_transactions
WHERE status = 'completed'
	AND (payment_method = 'ewallet' OR payment_method = 'qris')
-- Tidak menangkap QRIS atau Ewallet

-- Soal 3 Poin 1
SELECT 
	trx_id,
	product_name,
	product_category,
	total_amount
FROM raw_transactions
WHERE product_name ILIKE '%laptop%';

-- Soal 3 Poin 2
SELECT 
	trx_id,
	customer_city,
	total_amount
FROM raw_transactions
WHERE customer_city ILIKE '%jakarta%';

-- Soal 4 Cara Salah
SELECT COUNT(*) AS sisa_baris_salah
FROM raw_transactions
WHERE promo_code != 'PROMO_INTERNAL';
-- 56 Data

-- Soal 4 Cara benar
SELECT COUNT(*) AS sisa_baris_salah
FROM raw_transactions
WHERE promo_code != 'PROMO_INTERNAL'
	OR promo_code IS NULL;
-- 56 Data

-- Soal 4 Poin 3: Tidak ada yang terbung,
-- Kemungkinan salah soal atau jebakan

-- Soal No 5
SELECT * 
FROM raw_transactions
WHERE customer_city IS NULL
	OR customer_city = ''
	OR product_category IS NULL
	OR product_category = ''
	OR total_amount IS NULL
ORDER BY trx_id ASC;

