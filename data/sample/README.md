# Representative synthetic fixture

Seven small CSVs with 24 total rows were created for this repository. They use synthetic labels, synthetic IDs and generic geography. Age and gender are empty. The files share the source column names used by the project.

| File | Rows | Business grain |
| --- | ---: | --- |
| Customers.csv | 3 | CustomerID |
| Products.csv | 3 | ProductID |
| Stores.csv | 2 | StoreID |
| Promotions.csv | 2 | PromotionID |
| Sales.csv | 8 | SalesID |
| Returns.csv | 2 | ReturnID, with original SalesID |
| Targets.csv | 4 | Month and StoreID |

Run **python data/sample/check_sample.py** from the repository root. It checks keys, sale references, return linkage and target coverage. Independent Python and SQLite calculations must agree on these outputs.

| June 2026 unless noted | Expected |
| --- | ---: |
| Recorded sales | 264 |
| Comparable June 2025 recorded sales | 240 |
| YoY recorded growth | 10% |
| Loaded target | 245 |
| Target misses | 1 |
| Promotion date flags / discount flags / warning union | 1 / 2 / 2 |
| July refunds | 16 |
| July sales-window refund ratio | BLANK |

The sample includes an overlapping warning, a signed adjustment, blank PromotionID, and July refunds after the sales cutoff. These rows support a local logic walkthrough. The report images and validation totals come from the full synthetic release. The fixture has no prior SCD versions. See the [Gold test SQL](../../engineering/gold/Gold_Synthetic_Tests.sql) for versioning cases.
