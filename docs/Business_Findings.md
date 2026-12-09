# Business findings

Results describe the validated full synthetic development dataset. Amounts use the recorded value scale, with no established currency or audited accounting basis.

| Finding | Measured result | Business interpretation |
| --- | --- | --- |
| Recorded activity | 1,109,299,444.52 recorded sales from 1,200,000 SalesID records and 2,851,359 units | Show the observed cutoff. SalesID is the recorded row grain. |
| Sales trend | 2025 sales 443,572,487.22, down 0.4364% YoY. January–June 2026 sales 220,210,098.43, up 0.2189% on comparable months. | Compare partial periods with the same historical dates. |
| June performance | 36,261,297.53 sales, down 0.4135% YoY and 3.3159% MoM. | Drill from the aggregate into product and store contributions. |
| Driver bridge | January–June 2026 variance +481,056.55 equals volume +576,795.14 and price/mix −95,738.59. | The bridge decomposes change arithmetically. Changes in mix and recorded prices can both affect the price/mix term. |
| Store targets | June attainment 640.3193%. Zero June misses and 55 stores with negative YoY. Store S068 recorded 350,198.57 against 69,337.81 with −106,412.05 YoY variance. | Review target calibration and treat YoY deterioration as a separate action criterion. |
| Customer and product | 19,999 purchasing IDs in observed 2026 YTD. In June 1,064 of 2,000 products account for 80.0378% of selected sales. | First purchase is first observed. Stable IDs protect counts/rank from SCD versioning. |
| Recorded cost spread | 397,620,947.79, or 35.8443% of recorded sales. | Confirm the accounting basis before using financial labels operationally. |
| Refunds | Full-window refunds 20,899,875.51. July 1–14 logged 263 returns and 196,030.56 refunds after the sales cutoff. | July sales-window ratios return BLANK. Period ratios and original-sale cohorts answer different questions. |
| Promotion warnings | 839,039 date flags, 780,854 discount flags and a distinct union of 855,899 warned records (71.3249%). | Review promotion setup, preserve recorded values and avoid causal uplift claims. |
| Exploratory baseline | Three-month rolling holdout WAPE 3.2300% versus 2.6743% for the six-month average, over six holdout months. | Use the comparison to explain backtesting. The July prediction is historical as of June 2026. |

Driver math at a given evaluation grain uses prior weighted unit value for the volume effect and current units for the price/mix effect. Summing subgroup effects can differ from recomputing at the overall grain because the weights change.
