SELECT k.asal,
       o.negara_bagian AS tujuan,
       COUNT(*) AS jumlah_kiriman,
       COUNT(*) FILTER (WHERE o.telat > 0) AS kiriman_telat,
       ROUND(100.0 * COUNT(*) FILTER (WHERE o.telat > 0) / COUNT(*), 1) AS persen_telat,
       COUNT(*) FILTER (WHERE o.penyebab = 'kurir') AS karena_kurir,
       ROUND(SUM(k.nilai_barang) FILTER (WHERE o.telat > 0), 2) AS nilai_telat
FROM fakta_kiriman k
JOIN fakta_order o USING (order_key)
GROUP BY k.asal, o.negara_bagian
HAVING COUNT(*) >= 200
ORDER BY kiriman_telat DESC, k.asal, tujuan;
