SELECT telat,
       COUNT(*) AS jumlah_order,
       ROUND(AVG(skor), 2) AS rata_review,
       ROUND(100.0 * AVG(CASE WHEN skor <= 2 THEN 1 ELSE 0 END), 1) AS persen_review_buruk
FROM fakta_order
WHERE skor IS NOT NULL
  AND telat BETWEEN -7 AND 14
GROUP BY telat
ORDER BY telat;
