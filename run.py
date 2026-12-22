from pathlib import Path
from urllib.request import urlretrieve

import duckdb

ROOT = Path(__file__).parent
RAW = ROOT / "data" / "raw"
MART = ROOT / "data" / "mart"
OUTPUT = ROOT / "output"
SUMBER = "https://raw.githubusercontent.com/olist/work-at-olist-data/master/datasets/"

TABEL = {
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "customers": "olist_customers_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "products": "olist_products_dataset.csv",
    "kategori": "product_category_name_translation.csv",
}


def unduh():
    RAW.mkdir(parents=True, exist_ok=True)
    for nama_file in TABEL.values():
        tujuan = RAW / nama_file
        if not tujuan.exists():
            print("unduh", nama_file)
            sementara = tujuan.with_suffix(".part")
            urlretrieve(SUMBER + nama_file, sementara)
            sementara.rename(tujuan)


def muat(con):
    for tabel, nama_file in TABEL.items():
        con.execute(
            f"CREATE OR REPLACE TABLE {tabel} AS "
            "SELECT * FROM read_csv(?, header = true, quote = '\"', escape = '\"', sample_size = -1)",
            [str(RAW / nama_file)],
        ).fetchall()


def simpan(con, query, tujuan):
    con.execute(f"COPY ({query}) TO '{tujuan.as_posix()}' (HEADER, DELIMITER ',')").fetchall()


def main():
    unduh()
    MART.mkdir(parents=True, exist_ok=True)
    OUTPUT.mkdir(exist_ok=True)

    con = duckdb.connect(str(ROOT / "olist.duckdb"))
    muat(con)
    con.execute((ROOT / "sql" / "02_model.sql").read_text(encoding="utf-8")).fetchall()

    for file_sql in sorted((ROOT / "sql").glob("*.sql")):
        if file_sql.name == "02_model.sql":
            continue
        query = file_sql.read_text(encoding="utf-8").strip().rstrip(";")
        simpan(con, query, OUTPUT / f"{file_sql.stem}.csv")
        print("selesai", file_sql.name)

    simpan(con, "SELECT * EXCLUDE (order_id) FROM fakta_order ORDER BY order_key", MART / "order.csv")
    simpan(con, "SELECT * FROM fakta_kiriman ORDER BY order_key, seller_id", MART / "kiriman.csv")

    selisih = con.execute(
        f"SELECT pemeriksaan, hasil_model, hasil_manual FROM read_csv('{(OUTPUT / '10_rekonsiliasi.csv').as_posix()}') "
        "WHERE abs(hasil_model - hasil_manual) > 0.01"
    ).fetchall()
    con.close()
    if selisih:
        raise SystemExit(f"Rekonsiliasi tidak cocok: {selisih}")
    print("rekonsiliasi cocok")


if __name__ == "__main__":
    main()
