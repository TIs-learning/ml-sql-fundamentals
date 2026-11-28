-- Query No 1
SELECT 
	trx_id,
	total_amount,
	CASE
		WHEN total_amount IS NULL THEN 'Tidak Diketahui'
		WHEN total_amount >= 1000000 THEN 'Besar'
		WHEN total_amount >= 300000 THEN 'Menengah'
		ELSE 'Kecil'
	END
FROM raw_transactions;

-- Query No 2
SELECT
    COUNT(*) AS total_seluruh_baris,
    COUNT(total_amount),
    COUNT(DISTINCT user_id),
    SUM(total_amount),
	MIN(total_amount),
	MAX(total_amount)
FROM raw_transactions;

-- Quest NO 3
SELECT AVG(total_amount)
FROM raw_transactions; -- 3.071.000

SELECT 
	AVG(CASE WHEN total_amount IS NULL THEN 0
		ELSE total_amount 
		END) AS average_null
FROM raw_transactions; -- 2.815.083;   Selisih Sekitar 200k (perhitungan kasar)

-- Quest No 4
SELECT
	SUM(CASE WHEN customer_city = '' THEN 1 ELSE 0 END) AS jmlh_kosong,
	ROUND(SUM(CASE WHEN customer_city = '' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS persentase_kosong
FROM raw_transactions; 