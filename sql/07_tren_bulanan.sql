SELECT CAST(date_trunc('month', tanggal_beli) AS DATE) AS bulan,
       COUNT(*) AS jumlah_order,
       COUNT(*) FILTER (WHERE telat > 0) AS order_telat,
       ROUND(100.0 * AVG(CASE WHEN telat > 0 THEN 1 ELSE 0 END), 1) AS persen_telat,
       COUNT(*) FILTER (WHERE penyebab = 'kurir') AS karena_kurir,
       COUNT(*) FILTER (WHERE penyebab = 'seller') AS karena_seller
FROM fakta_order
GROUP BY 1
ORDER BY 1;
