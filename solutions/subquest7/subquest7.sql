-- Query No 1
SELECT 
	Count(*) AS Jumlah_transaksi,
	total_amount 
FROM raw_transactions
GROUP BY product_category, total_amount;

-- Query No 2
SELECT 
	user_id,
	Count(*) AS Jumlah_transaksi,
	total_amount AS total_belanja,
	AVG(total_amount) AS rata_rata_belanja -- Saya kurang paham maksud rata rata belanja
FROM raw_transactions
GROUP BY 
	user_id,
	total_belanja,
	status
WHERE status = 'completed'
ORDER BY total_belanja DESC;

-- Query No 3
SELECT 
	user_id,
	Count(*) AS Jumlah_transaksi,
	total_amount AS total_belanja,
	AVG(total_amount) AS rata_rata_belanja -- Saya kurang paham maksud rata rata belanja
FROM raw_transactions
GROUP BY 
	user_id,
	total_belanja,
	status,
	quantity
HAVING quantity >= 2
	AND status = 'completed'
	AND total_amount > 1000000
ORDER BY total_belanja DESC; -- Saya belum cek apakah benar hanya 1 orang

-- Query No 4
SELECT 
	trx_id,
	COUNT(*) AS KEMUNCULAN
FROM raw_transactions
-- Tambahin kemunculan biar keliatan dari contoh
GROUP BY 
	trx_id
HAVING Count(*) > 1; -- Ada 2 data yang duplikat