WITH seller AS (
  SELECT k.seller_id,
         k.asal,
         COUNT(*) AS jumlah_order,
         COUNT(*) FILTER (WHERE o.telat > 0) AS order_telat,
         COUNT(*) FILTER (WHERE o.penyebab = 'seller') AS telat_karena_seller,
         ROUND(100.0 * AVG(o.seller_lewat_batas), 1) AS persen_lewat_batas_kirim,
         COALESCE(SUM(k.nilai_barang) FILTER (WHERE o.telat > 0), 0) AS nilai_telat,
         COALESCE(SUM(k.nilai_barang) FILTER (WHERE o.penyebab = 'seller'), 0) AS nilai_telat_karena_seller
  FROM fakta_kiriman k
  JOIN fakta_order o USING (order_key)
  GROUP BY k.seller_id, k.asal
  HAVING COUNT(*) >= 30
)
SELECT RANK() OVER (ORDER BY nilai_telat_karena_seller DESC) AS prioritas,
       RANK() OVER (ORDER BY nilai_telat DESC) AS peringkat_nilai_telat,
       seller_id,
       asal,
       jumlah_order,
       order_telat,
       ROUND(100.0 * order_telat / jumlah_order, 1) AS persen_telat,
       telat_karena_seller,
       persen_lewat_batas_kirim,
       ROUND(nilai_telat, 2) AS nilai_telat,
       ROUND(nilai_telat_karena_seller, 2) AS nilai_telat_karena_seller
FROM seller
ORDER BY prioritas, seller_id;
