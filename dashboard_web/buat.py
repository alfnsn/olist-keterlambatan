import base64
import gzip
import json
from array import array
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
PENYEBAB = {"tepat waktu": 0, "kurir": 1, "seller": 2, "tidak diketahui": 3}


def kode(nilai):
    daftar = sorted(set(nilai))
    posisi = {v: i for i, v in enumerate(daftar)}
    return daftar, [posisi[v] for v in nilai]


def main():
    con = duckdb.connect(str(ROOT / "olist.duckdb"), read_only=True)
    order = con.execute("""
        SELECT strftime(tanggal_beli, '%Y-%m'), negara_bagian, kategori, telat, penyebab,
               COALESCE(skor, 0), COALESCE(review_sebelum_sampai, 0), nilai_barang
        FROM fakta_order ORDER BY order_key
    """).fetchall()
    kiriman = con.execute("""
        SELECT order_key - 1, seller_id, asal, nilai_barang
        FROM fakta_kiriman ORDER BY order_key, seller_id
    """).fetchall()
    con.close()

    bulan, kode_bulan = kode([r[0] for r in order])
    negara, kode_negara = kode([r[1] for r in order])
    kategori, kode_kategori = kode([r[2] for r in order])
    asal_seller = {r[1]: r[2] for r in kiriman}
    seller, kode_seller = kode([r[1] for r in kiriman])

    kolom = {
        "skor": array("f", [r[5] for r in order]),
        "nilai": array("f", [r[7] for r in order]),
        "kOrder": array("I", [r[0] for r in kiriman]),
        "kNilai": array("f", [r[3] for r in kiriman]),
        "kSeller": array("H", kode_seller),
        "bulan": array("B", kode_bulan),
        "negara": array("B", kode_negara),
        "kategori": array("B", kode_kategori),
        "telat": array("b", [max(-127, min(127, r[3])) for r in order]),
        "penyebab": array("B", [PENYEBAB[r[4]] for r in order]),
        "sebelum": array("B", [r[6] for r in order]),
    }
    isi = b"".join(a.tobytes() for a in kolom.values())
    data = {
        "bulan": bulan,
        "negara": negara,
        "kategori": kategori,
        "seller": seller,
        "asal": [asal_seller[s] for s in seller],
        "kolom": [[nama, a.typecode, len(a)] for nama, a in kolom.items()],
        "isi": base64.b64encode(gzip.compress(isi, 9, mtime=0)).decode(),
    }
    template = (ROOT / "dashboard_web" / "template.html").read_text(encoding="utf-8")
    tujuan = ROOT / "docs" / "index.html"
    tujuan.parent.mkdir(exist_ok=True)
    tujuan.write_text(template.replace("__DATA__", json.dumps(data, ensure_ascii=False)), encoding="utf-8")
    print("tersimpan", tujuan.relative_to(ROOT))


if __name__ == "__main__":
    main()
