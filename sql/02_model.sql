CREATE OR REPLACE TABLE fakta_order AS
WITH item AS (
  SELECT order_id,
         SUM(price) AS nilai_barang,
         MAX(shipping_limit_date) AS batas_kirim,
         ARG_MAX(product_id, (price, -order_item_id)) AS produk_utama
  FROM order_items
  GROUP BY order_id
), review AS (
  SELECT order_id,
         AVG(review_score) AS skor,
         MIN(review_creation_date) AS survei_dikirim,
         MIN(review_answer_timestamp) AS review_dijawab
  FROM order_reviews
  GROUP BY order_id
), dasar AS (
  SELECT o.*,
         date_diff('day', CAST(order_estimated_delivery_date AS DATE),
                          CAST(order_delivered_customer_date AS DATE)) AS telat
  FROM orders o
  WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
)
SELECT ROW_NUMBER() OVER (ORDER BY d.order_purchase_timestamp, d.order_id) AS order_key,
       d.order_id,
       CAST(d.order_purchase_timestamp AS DATE) AS tanggal_beli,
       c.customer_state AS negara_bagian,
       COALESCE(k.product_category_name_english, p.product_category_name, 'tanpa kategori') AS kategori,
       d.telat,
       CASE WHEN d.telat <= 0 THEN '0. tepat waktu'
            WHEN d.telat <= 3 THEN '1. telat 1-3 hari'
            WHEN d.telat <= 7 THEN '2. telat 4-7 hari'
            ELSE '3. telat > 7 hari' END AS kelompok,
       CASE WHEN d.telat <= 0 THEN 'tepat waktu'
            WHEN d.order_delivered_carrier_date IS NULL THEN 'tidak diketahui'
            WHEN d.order_delivered_carrier_date > i.batas_kirim THEN 'seller'
            ELSE 'kurir' END AS penyebab,
       date_diff('day', CAST(i.batas_kirim AS DATE),
                        CAST(d.order_delivered_carrier_date AS DATE)) AS selisih_serah,
       CAST(d.order_delivered_carrier_date > i.batas_kirim AS INTEGER) AS seller_lewat_batas,
       r.skor,
       date_diff('day', CAST(d.order_estimated_delivery_date AS DATE),
                        CAST(r.survei_dikirim AS DATE)) AS survei_vs_estimasi,
       CAST(r.review_dijawab < d.order_delivered_customer_date AS INTEGER) AS review_sebelum_sampai,
       ROUND(i.nilai_barang, 2) AS nilai_barang
FROM dasar d
JOIN customers c USING (customer_id)
LEFT JOIN item i USING (order_id)
LEFT JOIN review r USING (order_id)
LEFT JOIN products p ON p.product_id = i.produk_utama
LEFT JOIN kategori k ON k.product_category_name = p.product_category_name;

CREATE OR REPLACE TABLE fakta_kiriman AS
SELECT o.order_key,
       i.seller_id,
       s.seller_state AS asal,
       s.seller_state || ' → ' || o.negara_bagian AS rute,
       ROUND(SUM(i.price), 2) AS nilai_barang
FROM order_items i
JOIN fakta_order o USING (order_id)
JOIN sellers s USING (seller_id)
GROUP BY o.order_key, i.seller_id, s.seller_state, o.negara_bagian;
