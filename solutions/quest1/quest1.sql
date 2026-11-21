CREATE TABLE store_users (
	user_id SERIAL PRIMARY KEY,
	full_name VARCHAR(100) NOT NULL,
	email VARCHAR(100) UNIQUE NOT NULL,
	city TEXT DEFAULT 'Unknown',
	joined_date DATE DEFAULT CURRENT_DATE
);

CREATE TABLE store_orders (
	order_id SERIAL PRIMARY KEY,
	user_id INT NOT NULL REFERENCES store_users(user_id),
	item_name TEXT NOT NULL,
	price NUMERIC(12, 2) NOT NULL CHECK (price >= 0)
);

INSERT INTO store_users (full_name, email, city, joined_date)
VALUES
    ('Bagus', 'bagusraja@gmail.com', 'ambon', '2027-2-18'),
    ('Munzakir', 'rajamutakhir@gmail.com', 'ambon', '2027-2-18'),
    ('Gede', 'igedebagusa@gmail.com', 'ambon', DEFAULT);

INSERT INTO store_orders (user_id, item_name, price)
VALUES
    ('1', 'es milo 1 kepal', '12000'),
    ('2', 'mie ayam spesial', '14000'),
    ('1', 'sendal swallow', '5000');

SQL Error [23505]: ERROR: duplicate key value violates unique constraint "store_users_email_key"
  Detail: Key (email)=(bagusraja@gmail.com) already exists.

Error position:
-- ERROR: Kolom email dengan nilai bagusraja@gmail.com telah ada di tabel

SQL Error [23503]: ERROR: insert or update on table "store_orders" violates foreign key constraint "store_orders_user_id_fkey"
  Detail: Key (user_id)=(999) is not present in table "store_users".
-- Kolom user_id dengan nilai 999 tidak ada di tabel asal "store_users"

DELETE FROM store_orders
WHERE user_id = 2;

CREATE TABLE raw_transactions (
    trx_id TEXT,
    user_id INT,
    trx_date TIMESTAMP,
    product_name TEXT,
    product_category TEXT,
    customer_city TEXT,
    payment_method TEXT,
    quantity INT,
    total_amount NUMERIC(12, 2),
    discount_amount NUMERIC(12, 2),
    promo_code TEXT,
    status TEXT
);

