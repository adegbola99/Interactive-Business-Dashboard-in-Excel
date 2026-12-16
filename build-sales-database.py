"""Build the supplied analytical database from the prepared CSV files.

Run with Python 3: python build-sales-database.py
Uses only the Python standard library. The Excel workbook is never modified.
"""
from pathlib import Path
from datetime import date
import csv
import sqlite3

ROOT = Path(__file__).resolve().parent
DATABASE = ROOT / "Sales_Analysis_SQL_Evidence.sqlite"


def read_csv(name):
    with (ROOT / name).open(encoding="utf-8-sig", newline="") as source:
        return list(csv.DictReader(source))


def main():
    source_rows = read_csv("sales-prepared.csv")
    cost_rows = read_csv("product-costs.csv")
    sales = []
    for row in source_rows:
        for key in ("OrderDate", "DeliveredDate"):
            date.fromisoformat(row[key])
        sales.append((
            row["TransactionId"], int(row["SourceRow"]),
            row["ProductCategory"], row["ProductName"],
            row["OrderDate"], row["DeliveredDate"], int(row["Quantity"]),
            float(row["UnitPriceUsd"]), row["Status"], row["CountryLabel"],
            row["PaymentMethod"], int(row["DeliveryDays"]),
            float(row["RevenueUsd"]), float(row["EstimatedCostUsd"]),
            float(row["EstimatedProfitUsd"]),
        ))
    assert len(sales) == 560, "Unexpected transaction count."
    assert len({row[0] for row in sales}) == 560, "Transaction IDs must be unique."
    assert len(cost_rows) == 25, "Unexpected product-cost lookup count."

    with sqlite3.connect(DATABASE) as db:
        db.execute("PRAGMA foreign_keys = ON")
        db.executescript("""
            DROP TABLE IF EXISTS sales_orders;
            DROP TABLE IF EXISTS product_costs;
            CREATE TABLE product_costs (
                product_name TEXT PRIMARY KEY,
                cost_percentage REAL NOT NULL CHECK(cost_percentage BETWEEN 0 AND 1)
            );
            CREATE TABLE sales_orders (
                transaction_id TEXT PRIMARY KEY,
                source_excel_row INTEGER NOT NULL UNIQUE,
                product_category TEXT NOT NULL,
                product_name TEXT NOT NULL REFERENCES product_costs(product_name),
                order_date TEXT NOT NULL,
                delivered_date TEXT NOT NULL,
                quantity INTEGER NOT NULL,
                unit_price REAL NOT NULL,
                status TEXT NOT NULL CHECK(status IN ('Completed','Returned')),
                country TEXT NOT NULL,
                payment_method TEXT NOT NULL,
                delivery_days INTEGER NOT NULL,
                sales_revenue REAL NOT NULL,
                total_cost REAL NOT NULL,
                net_profit REAL NOT NULL
            );
        """)
        db.executemany("INSERT INTO product_costs VALUES (?, ?)",
                       [(r["ProductName"], float(r["CostPercentage"])) for r in cost_rows])
        db.executemany("INSERT INTO sales_orders VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)", sales)
        kpis = db.execute("""
            SELECT COUNT(*), SUM(sales_revenue), SUM(total_cost), SUM(net_profit)
            FROM sales_orders WHERE status = 'Completed'
        """).fetchone()
        assert kpis == (291, 777888, 505551, 272337), f"Unexpected financial totals: {kpis}"
        assert db.execute("SELECT COUNT(*) FROM sales_orders WHERE status = 'Returned'").fetchone()[0] == 269
        assert db.execute("PRAGMA integrity_check").fetchone()[0] == "ok"
    print(f"Built {DATABASE.name}")
    print("560 transactions | 291 completed | 269 returned")
    print("Completed revenue: $777,888 | Estimated profit: $272,337")


if __name__ == "__main__":
    main()
