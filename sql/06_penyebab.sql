SELECT penyebab,
       COUNT(*) AS order_telat,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS persen_order_telat,
       COUNT(*) FILTER (WHERE selisih_serah >= telat) AS telat_serah_menutup_semua_telat,
       MEDIAN(telat) AS median_hari_telat,
       ROUND(AVG(skor), 2) AS rata_review,
       ROUND(SUM(nilai_barang), 0) AS nilai_order_telat
FROM fakta_order
WHERE telat > 0
GROUP BY penyebab
ORDER BY order_telat DESC;
