"""Check the representative fixture with Python and independent SQLite aggregations."""

import csv
from pathlib import Path
import sqlite3

HERE = Path(__file__).resolve().parent
TABLE_KEYS = {
    "Customers": ("CustomerID",),
    "Products": ("ProductID",),
    "Stores": ("StoreID",),
    "Promotions": ("PromotionID",),
    "Sales": ("SalesID",),
    "Returns": ("ReturnID",),
    "Targets": ("Month", "StoreID"),
}


def read_fixture(database):
    fixture = {}
    for table, keys in TABLE_KEYS.items():
        with (HERE / f"{table}.csv").open(newline="", encoding="utf-8") as source:
            reader = csv.DictReader(source)
            columns = reader.fieldnames
            rows = list(reader)
        fixture[table] = rows
        unique_keys = {tuple(row[key] for key in keys) for row in rows}
        if len(unique_keys) != len(rows) or any(not all(key) for key in unique_keys):
            raise ValueError(f"Invalid key in {table}")
        # Names are the trusted fixture headers. Quote identifiers and bind every value.
        definitions = ", ".join('"' + column.replace('"', '""') + '" TEXT' for column in columns)
        database.execute(f"CREATE TABLE {table} ({definitions})")
        placeholders = ", ".join("?" for _ in columns)
        database.executemany(
            f"INSERT INTO {table} VALUES ({placeholders})",
            ([row[column] for column in columns] for row in rows),
        )
    return fixture


def python_metrics(fixture):
    customer_ids = {row["CustomerID"] for row in fixture["Customers"]}
    product_ids = {row["ProductID"] for row in fixture["Products"]}
    store_ids = {row["StoreID"] for row in fixture["Stores"]}
    promotions = {row["PromotionID"]: row for row in fixture["Promotions"]}
    sales = {row["SalesID"]: row for row in fixture["Sales"]}
    actuals = dict.fromkeys(store_ids, 0)
    prior = date_flags = discount_flags = warned = july_sales = 0
    for sale in sales.values():
        if (sale["CustomerID"] not in customer_ids or sale["ProductID"] not in product_ids
                or sale["StoreID"] not in store_ids):
            raise ValueError("Unresolved sale dimension")
        promotion = promotions[sale["PromotionID"]] if sale["PromotionID"] else None
        amount = int(sale["SalesAmount"])
        month = sale["Date"][:7]
        if month == "2025-06":
            prior += amount
        if month == "2026-07":
            july_sales += amount
        if month == "2026-06":
            actuals[sale["StoreID"]] += amount
            if promotion:
                flag_date = not promotion["StartDate"] <= sale["Date"][:10] <= promotion["EndDate"]
                flag_discount = float(sale["Discount"]) != float(promotion["DiscountPercent"])
                date_flags += flag_date
                discount_flags += flag_discount
                warned += flag_date or flag_discount
    targets = {
        row["StoreID"]: int(row["SalesTarget"])
        for row in fixture["Targets"] if row["Month"] == "2026-06-01"
    }
    if targets.keys() != store_ids:
        raise ValueError("Incomplete target coverage")
    july_refunds = 0
    for row in fixture["Returns"]:
        original = sales[row["SalesID"]]
        if any(row[key] != original[key] for key in ("CustomerID", "ProductID")):
            raise ValueError("Return identity differs from the original sale")
        if row["ReturnDate"].startswith("2026-07"):
            july_refunds += int(row["RefundAmount"])
    return (
        sum(actuals.values()), prior, sum(targets.values()),
        sum(actuals[store] < target for store, target in targets.items()),
        date_flags, discount_flags, warned, july_refunds,
        july_refunds / july_sales if july_sales else None,
    )


SQL = """
WITH june AS (
    SELECT s.StoreID, CAST(s.SalesAmount AS INTEGER) AS amount,
           p.PromotionID IS NOT NULL AND
               substr(s.Date, 1, 10) NOT BETWEEN p.StartDate AND p.EndDate AS date_flag,
           p.PromotionID IS NOT NULL AND
               CAST(s.Discount AS REAL) <> CAST(p.DiscountPercent AS REAL) AS discount_flag
    FROM Sales s LEFT JOIN Promotions p ON s.PromotionID = p.PromotionID
    WHERE substr(s.Date, 1, 7) = '2026-06'
), store_actuals AS (
    SELECT StoreID, SUM(amount) AS actual FROM june GROUP BY StoreID
), refunds AS (
    SELECT SUM(CAST(RefundAmount AS INTEGER)) AS amount
    FROM Returns WHERE substr(ReturnDate, 1, 7) = '2026-07'
)
SELECT SUM(amount),
       (SELECT SUM(CAST(SalesAmount AS INTEGER)) FROM Sales WHERE Date LIKE '2025-06%'),
       (SELECT SUM(CAST(SalesTarget AS INTEGER)) FROM Targets WHERE Month = '2026-06-01'),
       (SELECT COUNT(*) FROM Targets t LEFT JOIN store_actuals a USING (StoreID)
        WHERE t.Month = '2026-06-01' AND COALESCE(a.actual, 0) < CAST(t.SalesTarget AS INTEGER)),
       SUM(date_flag), SUM(discount_flag), SUM(date_flag OR discount_flag),
       (SELECT amount FROM refunds),
       (SELECT amount * 1.0 FROM refunds) /
           NULLIF((SELECT SUM(CAST(SalesAmount AS INTEGER)) FROM Sales WHERE Date LIKE '2026-07%'), 0)
FROM june
"""


def main():
    expected = (264, 240, 245, 1, 1, 2, 2, 16, None)
    with sqlite3.connect(":memory:") as database:
        fixture = read_fixture(database)
        computed = python_metrics(fixture)
        independent = database.execute(SQL).fetchone()
    if computed != expected or independent != expected:
        raise AssertionError(f"Expected {expected}, got Python {computed}, SQL {independent}")
    print("PASS: June sales 264 vs 240 (+10.0%), targets 245, one miss")
    print("PASS: warning union 2, July refunds 16, July sales-window refund ratio BLANK")


if __name__ == "__main__":
    main()
