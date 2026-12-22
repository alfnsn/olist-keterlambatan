WITH item AS (
  SELECT order_id, SUM(price) AS nilai_barang
  FROM order_items GROUP BY order_id
), review AS (
  SELECT order_id, AVG(review_score) AS skor
  FROM order_reviews GROUP BY order_id
), kirim AS (
  SELECT order_id,
         date_diff('day', CAST(order_estimated_delivery_date AS DATE),
                          CAST(order_delivered_customer_date AS DATE)) AS telat
  FROM orders
  WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN telat <= 0 THEN '0. tepat waktu'
            WHEN telat <= 3 THEN '1. telat 1-3 hari'
            WHEN telat <= 7 THEN '2. telat 4-7 hari'
            ELSE '3. telat > 7 hari' END AS kelompok,
       COUNT(*) AS jumlah_order,
       ROUND(AVG(skor), 2) AS rata_review,
       ROUND(100.0 * AVG(CASE WHEN skor <= 2 THEN 1 ELSE 0 END), 1) AS persen_review_buruk,
       ROUND(SUM(nilai_barang), 0) AS nilai_barang
FROM kirim
JOIN review USING (order_id)
JOIN item USING (order_id)
GROUP BY 1 ORDER BY 1;
