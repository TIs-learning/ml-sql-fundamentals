![Membuat table](membuat_table.png)

CREATE TABLE users (
	user_id SERIAL PRIMARY KEY,
	full_name VARCHAR(100) NOT NULL,
	email VARCHAR(100) UNIQUE NOT NULL,
	city TEXT default 'Unknown',
	created_at DATE default CURRENT_DATE
);

CREATE TABLE orders (
	order_id SERIAL PRIMARY KEY,
	user_id INT NOT NULL REFERENCES users(user_id),
	product_name TEXT NOT NULL,
	amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
	order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (full_name, email, city)
VALUES 
	('Budi Santoso', 'budisantoso@gmail.com', 'Surakarta'),
	('Siti muhaimin', 'sitimmhmin8@gmail.com', 'Bandung'),
	('Agus suparman', 'agusnurulherlambang17@gmail.com', 'Yogyakarta');

INSERT INTO orders (user_id, product_name, amount)
VALUES 
	('2', 'mie goreng sapi', '12000'),
	('1', 'rendang ayam', '17000'),
	('3', 'jus buah sirsak', '8000');

===== Versi salah ====

![alt text](amount_check.png)

![alt text](email_check.png)

===== Melakukan Update & Hapus ====

UPDATE users
SET city = 'Probolinggo'
WHERE user_id = '2';

![alt text](update_data.png)

![menghapus data yang digunakan](delete-data-orders.png)

![alt text](delete-data-users.png)

Seharusnya jangan hapus 2 di table lain lalu hapus probolinggo di asal tapi lanjut ke hapus 2 



