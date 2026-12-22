# Keterlambatan pengiriman dan review di Olist

Keterlambatan mana yang paling merusak review, dan siapa yang harus dibenahi dulu?

Analisis ini ditujukan untuk manajer operasional marketplace yang hanya punya waktu membenahi beberapa seller dan rute. Datanya 96.470 order Olist (Brasil) yang sudah diterima pembeli, September 2016 sampai Agustus 2018.

**Jawaban singkat**

- Review jatuh setelah telat lebih dari 3 hari. Review buruk naik dari 9,2% (tepat waktu) menjadi 67,6% (telat 4–7 hari) dan 79,2% (lebih dari 7 hari).
- 72% order telat sudah diserahkan seller sebelum batas kirim. Masalah terbesarnya di pengiriman, bukan di seller.
- Yang dibenahi dulu: rute São Paulo → Rio de Janeiro pada November–Maret, lalu 20 seller dengan nilai order telat terbesar akibat lewat batas kirim.

![Halaman ringkasan](images/powerbi-ringkasan.png)

![Halaman prioritas](images/powerbi-prioritas.png)

Dashboard Power BI ada di folder `powerbi/`. Versi web dengan isi yang hampir sama ada di `docs/index.html`.

## Definisi

| Istilah | Definisi |
| --- | --- |
| Order terkirim | `order_status = 'delivered'` dan ada tanggal terima |
| Telat | Tanggal terima dikurangi tanggal estimasi, dalam hari. Lebih dari 0 berarti telat |
| Review buruk | Skor 1 atau 2 (rata-rata, kalau satu order punya beberapa review) |
| Telat karena seller | Barang diserahkan ke kurir setelah `shipping_limit_date` |
| Telat karena kurir | Seller menyerahkan tepat waktu, tapi barang tetap telat sampai |

Tabel item dan review diagregasi per order sebelum di-join, supaya nilai order tidak terhitung berulang.

## Temuan

### 1. Batasnya ada di sekitar hari ketiga

| Kelompok | Order | Rata-rata review | Review buruk |
| --- | ---: | ---: | ---: |
| Tepat waktu | 89.443 | 4,29 | 9,2% |
| Telat 1–3 hari | 1.852 | 3,29 | 32,2% |
| Telat 4–7 hari | 1.748 | 2,11 | 67,6% |
| Telat > 7 hari | 2.781 | 1,70 | 79,2% |

Kalau dilihat per hari, telat 1 hari masih 19,8% review buruk dan telat 3 hari sudah 50,4%. Setelah hari keenam angkanya mendatar di kisaran 73–83%.

### 2. Banyak review ditulis sebelum barangnya sampai

Untuk order telat, survei biasanya terkirim 2 hari setelah tanggal estimasi, walaupun barang belum datang. Akibatnya 77% review order telat 4–7 hari dan 97% review order telat lebih dari 7 hari ditulis sebelum barang diterima. Jadi sebagian besar skor itu diberikan saat pembeli masih menunggu.

Dari 12.236 review buruk, 3.609 (29,5%) ditulis saat barangnya masih telat di jalan.

### 3. Sebagian besar terjadi setelah barang keluar dari seller

| Penyebab | Order telat | Porsi | Nilai barang |
| --- | ---: | ---: | ---: |
| Kurir | 4.719 | 72,2% | R$ 661.391 |
| Seller | 1.814 | 27,8% | R$ 324.355 |

Satu order tidak punya tanggal serah ke kurir, jadi penyebabnya tidak diketahui.

Hampir separuh order telat (3.158 dari 6.534) berasal dari tiga bulan: November 2017, Februari 2018, dan Maret 2018.

### 4. Peringkat berdasarkan nilai telat saja bisa salah sasaran

Seller dengan nilai order telat terbesar (`4869f7a5`) punya 118 order telat, tapi hanya 7 yang terjadi karena ia lewat batas kirim. Menegur seller ini tidak akan banyak mengubah hasil. Karena itu daftar prioritas diurutkan dari nilai telat yang memang karena seller. Kedua peringkat ada di `output/08_peringkat_seller.csv`.

## Rekomendasi

1. **Benahi rute SP → RJ sebelum November.** Rute ini menyumbang 1.152 order telat, 17,6% dari total. Di luar musim ramai hanya 4,5% yang telat, tapi pada November 2017–Maret 2018 naik menjadi 31,2%. Kalau musim ramai bisa dijaga seperti bulan lain, sekitar 784 order telat (12,0%) hilang.
2. **Hubungi 20 seller prioritas.** Mereka 3% dari 627 seller yang punya minimal 30 order, tapi menyumbang 440 dari 1.814 order telat karena seller (24,3%). Dari semua order telat porsinya 6,7%, jadi langkah ini melengkapi nomor 1, bukan menggantikannya.
3. **Tahan survei sampai barang diterima.** Kirim pemberitahuan telat pada tanggal estimasi, lalu survei setelah barang sampai. Yang tersentuh adalah 3.609 review buruk tadi. Belum tentu semuanya membaik, jadi sebaiknya diuji dulu ke sebagian pembeli.

Angka di bagian ini dihitung di `sql/11_dasar_rekomendasi.sql`.

## Batasan

- Ini korelasi, bukan bukti sebab-akibat. Order telat bisa berbeda dari order tepat waktu dalam hal lain, misalnya jarak dan jenis barang.
- Datanya dari Brasil tahun 2016–2018, jadi jangan disimpulkan untuk Indonesia.
- "Karena kurir" berarti seller sudah menyerahkan tepat waktu. Cuaca, alamat salah, atau estimasi yang terlalu ketat ikut masuk ke sini, dan data ini tidak menyebut nama kurirnya.
- Lewat batas kirim belum tentu satu-satunya sebab. Dari 1.814 order telat karena seller, hanya pada 825 order keterlambatan seller cukup besar untuk menjelaskan seluruh hari telatnya.
- Order yang belum sampai atau dibatalkan tidak dihitung. Ada 646 order terkirim tanpa review.
- Pada order dengan beberapa seller (1,3%), tanggal serah hanya dicatat per order, jadi semua sellernya mendapat status yang sama.

## Menjalankan

```bash
pip install -r requirements.txt
python run.py
python dashboard_web/buat.py
```

`run.py` mengunduh CSV dari [repo resmi Olist](https://github.com/olist/work-at-olist-data) (sekitar 60 MB, tanpa akun), memuatnya ke DuckDB, menjalankan semua SQL, lalu mencocokkan jumlah dan nilai order dengan hitungan langsung dari tabel mentah. Kalau ada yang tidak cocok, prosesnya berhenti.

Untuk dashboard web, buka `docs/index.html`.

Untuk Power BI (butuh versi Desktop di Windows):

1. Buka `powerbi/Olist Keterlambatan.pbip`.
2. Pilih Transform data → Edit parameters, lalu isi `FolderMart` dengan lokasi folder `data/mart` di komputermu, diakhiri `\`.
3. Klik Refresh.

## Isi repo

```
run.py               unduh data, jalankan SQL, rekonsiliasi
sql/                 cek data, model, dan query analisis
output/              hasil tiap query
data/mart/           tabel siap pakai untuk Power BI
powerbi/             proyek Power BI
dashboard_web/       pembuat dashboard web
docs/index.html      dashboard web
```

## Data

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), lisensi CC BY-NC-SA 4.0. Tabel di `data/mart/` dan `output/` adalah turunannya, jadi mengikuti lisensi yang sama dan hanya untuk keperluan nonkomersial.
