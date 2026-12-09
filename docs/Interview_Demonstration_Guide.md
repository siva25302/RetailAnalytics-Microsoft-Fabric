# Three-minute interview demonstration

Open the [rendered report PDF](../report/media/RetailAnalytics_BusinessIntelligence.pdf) and the [architecture diagram](../README.md#architecture) before the call. Use the page captures for a reliable offline demonstration.

| Time | Show | Say |
| --- | --- | --- |
| 0:00–0:30 | Architecture and page 1 | “I built this synthetic retail project from SQL and CSV ingestion through Fabric Lakehouses and Warehouse to a Direct Lake model. The release processed 1.2 million sales records, 20,000 customers, 2,000 products and 100 stores.” |
| 0:30–1:00 | Page 2, growth bridge | “Comparable January–June 2026 sales grew 0.2189%. Volume added 576,795.14 and price/mix offset 95,738.59. I reconciled the bridge to the recorded sales variance and corrected early numeric rounding.” |
| 1:00–1:30 | Page 3, store targets | “June had zero target misses and 55 stores in YoY decline. S068 exceeded its target and was down 106,412.05 YoY. That gives a specific action scenario while the target scale itself needs calibration.” |
| 1:30–2:05 | Pages 4–6 | “Stable business IDs protect customer and product metrics across SCD versions. July returns continue beyond the sales cutoff, so sales-window rates return BLANK. Promotion warning categories overlap, so I report the distinct union.” |
| 2:05–2:40 | Technical and validation evidence | “I preserved the canonical SCD sentinel in Gold and corrected its Direct Lake presentation through a safe projection. I validated 77 baseline measures through 990 SQL/DAX comparisons, 18,549 extended checks and 55 foundation gates. The published report recorded 407 passes.” |
| 2:40–3:00 | Store workflow and close | “The six pages are published and rendered. The corrective-action app still needs binding. The existing flow configuration was reviewed read-only and awaits controlled notification testing.” |

For technical follow-ups, use the [star schema and recovery notes](Technical_Architecture.md), [KPI source](../semantic/Business_KPI_Measures.dax), and [validation scope](Validation_Evidence.md). Describe rendered screenshots as static evidence. Interactive report acceptance is still pending.
