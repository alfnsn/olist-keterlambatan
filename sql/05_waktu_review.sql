SELECT kelompok,
       COUNT(*) AS order_dengan_review,
       MEDIAN(survei_vs_estimasi) AS median_hari_survei_setelah_estimasi,
       ROUND(100.0 * AVG(review_sebelum_sampai), 1) AS persen_review_sebelum_sampai,
       COUNT(*) FILTER (WHERE skor <= 2) AS review_buruk,
       COUNT(*) FILTER (WHERE skor <= 2 AND review_sebelum_sampai = 1) AS review_buruk_sebelum_sampai,
       ROUND(AVG(skor) FILTER (WHERE review_sebelum_sampai = 1), 2) AS skor_sebelum_sampai,
       ROUND(AVG(skor) FILTER (WHERE review_sebelum_sampai = 0), 2) AS skor_setelah_sampai,
       COUNT(*) FILTER (WHERE review_sebelum_sampai = 0) AS n_setelah_sampai
FROM fakta_order
WHERE skor IS NOT NULL
GROUP BY kelompok
ORDER BY kelompok;
