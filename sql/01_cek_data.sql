SELECT 'orders' AS tabel, COUNT(*) AS baris, COUNT(DISTINCT order_id) AS id_unik,
       COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS nilai_kosong,
       'order_delivered_customer_date' AS kolom_kosong,
       MIN(order_purchase_timestamp) AS tanggal_awal, MAX(order_purchase_timestamp) AS tanggal_akhir
FROM orders
UNION ALL
SELECT 'orders (delivered)', COUNT(*), COUNT(DISTINCT order_id),
       COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL),
       'order_delivered_customer_date',
       MIN(order_purchase_timestamp), MAX(order_purchase_timestamp)
FROM orders WHERE order_status = 'delivered'
UNION ALL
SELECT 'order_items', COUNT(*), COUNT(DISTINCT order_id),
       COUNT(*) FILTER (WHERE shipping_limit_date IS NULL),
       'shipping_limit_date',
       MIN(shipping_limit_date), MAX(shipping_limit_date)
FROM order_items
UNION ALL
SELECT 'order_reviews', COUNT(*), COUNT(DISTINCT order_id),
       COUNT(*) FILTER (WHERE review_score IS NULL),
       'review_score',
       MIN(review_creation_date), MAX(review_creation_date)
FROM order_reviews
UNION ALL
SELECT 'customers', COUNT(*), COUNT(DISTINCT customer_id),
       COUNT(*) FILTER (WHERE customer_state IS NULL), 'customer_state', NULL, NULL
FROM customers
UNION ALL
SELECT 'sellers', COUNT(*), COUNT(DISTINCT seller_id),
       COUNT(*) FILTER (WHERE seller_state IS NULL), 'seller_state', NULL, NULL
FROM sellers
UNION ALL
SELECT 'products', COUNT(*), COUNT(DISTINCT product_id),
       COUNT(*) FILTER (WHERE product_category_name IS NULL), 'product_category_name', NULL, NULL
FROM products;
