WITH seller_prioritas AS (
  SELECT k.seller_id
  FROM fakta_kiriman k
  JOIN fakta_order o USING (order_key)
  GROUP BY k.seller_id
  HAVING COUNT(*) >= 30
  ORDER BY SUM(CASE WHEN o.penyebab = 'seller' THEN k.nilai_barang ELSE 0 END) DESC, k.seller_id
  LIMIT 20
), order_seller AS (
  SELECT COUNT(DISTINCT o.order_key) FILTER (WHERE o.penyebab = 'seller') AS karena_seller,
         COUNT(DISTINCT o.order_key) FILTER (WHERE o.telat > 0) AS telat
  FROM fakta_kiriman k
  JOIN fakta_order o USING (order_key)
  JOIN seller_prioritas USING (seller_id)
), sp_rj AS (
  SELECT COUNT(*) FILTER (WHERE musim) AS n_musim,
         COUNT(*) FILTER (WHERE musim AND telat > 0) AS telat_musim,
         COUNT(*) FILTER (WHERE NOT musim) AS n_luar,
         COUNT(*) FILTER (WHERE NOT musim AND telat > 0) AS telat_luar
  FROM (
    SELECT DISTINCT o.order_key, o.telat,
           o.tanggal_beli BETWEEN DATE '2017-11-01' AND DATE '2018-03-31' AS musim
    FROM fakta_kiriman k
    JOIN fakta_order o USING (order_key)
    WHERE k.rute = 'SP → RJ'
  )
), umum AS (
  SELECT COUNT(*) FILTER (WHERE telat > 0) AS telat,
         COUNT(*) FILTER (WHERE penyebab = 'seller') AS karena_seller,
         COUNT(*) FILTER (WHERE skor <= 2) AS buruk,
         COUNT(*) FILTER (WHERE skor <= 2 AND telat > 0) AS buruk_telat,
         COUNT(*) FILTER (WHERE skor <= 2 AND telat > 0 AND review_sebelum_sampai = 1) AS buruk_sebelum_sampai
  FROM fakta_order
)
SELECT 'review buruk yang ditulis sebelum barang telat sampai' AS ukuran,
       buruk_sebelum_sampai AS jumlah, buruk AS dari, ROUND(100.0 * buruk_sebelum_sampai / buruk, 1) AS persen
FROM umum
UNION ALL
SELECT 'review buruk dari order telat', buruk_telat, buruk, ROUND(100.0 * buruk_telat / buruk, 1) FROM umum
UNION ALL
SELECT 'order SP ke RJ yang telat, Nov 2017 - Mar 2018', telat_musim, n_musim, ROUND(100.0 * telat_musim / n_musim, 1) FROM sp_rj
UNION ALL
SELECT 'order SP ke RJ yang telat, bulan lain', telat_luar, n_luar, ROUND(100.0 * telat_luar / n_luar, 1) FROM sp_rj
UNION ALL
SELECT 'order telat dari rute SP ke RJ', telat_musim + telat_luar, telat, ROUND(100.0 * (telat_musim + telat_luar) / telat, 1) FROM sp_rj, umum
UNION ALL
SELECT 'order telat yang hilang kalau SP ke RJ di musim ramai sama dengan bulan lain',
       CAST(ROUND(telat_musim - n_musim * telat_luar / n_luar) AS BIGINT), telat,
       ROUND(100.0 * (telat_musim - n_musim * telat_luar / n_luar) / telat, 1) FROM sp_rj, umum
UNION ALL
SELECT 'telat karena seller yang berasal dari 20 seller prioritas', s.karena_seller, u.karena_seller, ROUND(100.0 * s.karena_seller / u.karena_seller, 1) FROM order_seller s, umum u
UNION ALL
SELECT 'semua order telat yang berasal dari 20 seller prioritas karena seller', s.karena_seller, u.telat, ROUND(100.0 * s.karena_seller / u.telat, 1) FROM order_seller s, umum u;
