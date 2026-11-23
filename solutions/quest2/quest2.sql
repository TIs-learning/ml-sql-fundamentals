-- Untuk Nomor 1
SELECT 
	trx_id AS kode_transaksi,
	trx_date AS waktu_transaksi,
	product_name AS nama_produk,
	customer_city AS kota,
	total_amount AS nominal_belanja
FROM raw_transactions
LIMIT 8;

-- Soal 2 Poin 1
SELECT DISTINCT customer_city
FROM raw_transactions
ORDER BY customer_city;
	
-- Soal 2 Poin 2
SELECT DISTINCT payment_method
FROM raw_transactions
ORDER BY payment_method;

-- Soal 2 Poin 3
SELECT DISTINCT
	product_category,
	status
FROM raw_transactions
ORDER BY
	product_category,
	status;
-- JAKARTA dan Jakarta
-- QRIS dan qris

-- Soal 3 Poin 1
SELECT 
	trx_id,
	product_name,
	total_amount,
	status
FROM raw_transactions
ORDER BY total_amount DESC NULLS LAST;

-- Soal 3 Poin 2
SELECT 
	trx_id,
	product_name,
	total_amount,
	status
FROM raw_transactions
ORDER BY total_amount NULLS LAST
LIMIT 5;

-- Soal 3 Poin 2
-- TRX027 dengan total_amount -50.000

-- Soal 4, Lupa foto
SELECT total_amount
FROM raw_transactions
ORDER BY total_amount DESC NULLS LAST
LIMIT 5
OFFSET 5;

-- Soal no 5 
SELECT
	trx_id,
	product_name,
	total_amount,
	total_amount * 0.05 AS biaya_platforms
FROM raw_transactions
WHERE (total_amount * 0.05) > 100000
ORDER BY biaya_platforms DESC;


