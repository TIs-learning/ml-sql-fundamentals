-- Subquest No 1
SELECT *
FROM raw_transactions
WHERE status = 'completed' 
	AND total_amount >= 200000
	AND total_amount <= 1000000;

-- Nomor 2
SELECT *
FROM raw_transactions
WHERE product_name ILIKE '%mouse%' 
	OR product_name ILIKE '%keyboard%'; 

-- Nomor 3

SELECT *
FROM raw_transactions
WHERE customer_city != 'Jakarta';
-- Keluar 46 data

SELECT *
FROM raw_transactions
WHERE customer_city != 'Jakarta'
	OR customer_city IS NULL;
-- Keluar 46 data Juga 