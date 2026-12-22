SELECT 'order terkirim' AS pemeriksaan,
       (SELECT COUNT(*) FROM fakta_order) AS hasil_model,
       (SELECT COUNT(*) FROM orders
        WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL) AS hasil_manual
UNION ALL
SELECT 'order telat',
       (SELECT COUNT(*) FROM fakta_order WHERE telat > 0),
       (SELECT COUNT(*) FROM orders
        WHERE order_status = 'delivered'
          AND CAST(order_delivered_customer_date AS DATE) > CAST(order_estimated_delivery_date AS DATE))
UNION ALL
SELECT 'order dengan review',
       (SELECT COUNT(*) FROM fakta_order WHERE skor IS NOT NULL),
       (SELECT COUNT(*) FROM orders o
        WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
          AND EXISTS (SELECT 1 FROM order_reviews r WHERE r.order_id = o.order_id))
UNION ALL
SELECT 'nilai barang (order)',
       (SELECT ROUND(SUM(nilai_barang), 2) FROM fakta_order),
       (SELECT ROUND(SUM(price), 2) FROM order_items JOIN orders USING (order_id)
        WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL)
UNION ALL
SELECT 'nilai barang (kiriman)',
       (SELECT ROUND(SUM(nilai_barang), 2) FROM fakta_kiriman),
       (SELECT ROUND(SUM(price), 2) FROM order_items JOIN orders USING (order_id)
        WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL);
