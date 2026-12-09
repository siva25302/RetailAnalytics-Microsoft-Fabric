# Validation evidence

The figures below come from completed local release records and query result files. The portfolio preparation recounted the recorded statuses and checked the full source CSV row counts for Sales, Customers, Products and Stores. [Machine-readable summary](evidence/validation-summary.json)

| Evidence | Result and scope |
| --- | --- |
| KPI SQL versus DAX | 990 PASS. Independently executed Warehouse SQL versus persisted model outputs for 66 public measures across 15 contexts. |
| Extended suite | 18,549 PASS. Store and product populations, contribution, rank, cumulative and Pareto, target guards, edge fixtures and forecast holdouts. |
| Foundation suite | 55 PASS. Thirty-five original DAX queries replayed with unchanged query text, with model and retrieval regression gates. |
| Final report | 407 PASS, 2 WARNING, 6 NOT VERIFIED. Evidence includes 153 local and 153 persisted structural checks, 78 report-context data checks and other release checks. |
| Report inventory | Six pages, 134 visual objects and 108 validated projection role-field occurrences. The original report validation also checked 178 field expressions in filters, sorts and formatting. |

The 77-measure KPI baseline is nine original measures plus 57 new public business measures and 11 hidden helpers. Report readback saw the same baseline plus one pre-existing SelectedStore measure. The public semantic template represents the 77-measure baseline.

SQL and DAX were compared at equivalent dates, grains, and filters with explicit numeric tolerances and BLANK handling. Casting to double before weighted division eliminated excess price/mix residuals. ReturnDate-specific logic supported July refund comparisons when the observed sales window ended in June. Target measures guard unsupported dimensions and partial bucket selections.

The report phase ran 20 current read-only DAX queries and reused independently executed SQL evidence from the KPI release. All 12 Gold Delta heads matched the validated release. Report-phase rolling/forecast differences up to roughly 0.000034 were within the documented 0.0001 tolerance for those three measures. The original service checks apply to the original definitions and environment. The sanitized copy received local package checks.

The original export took 45.49 seconds including rendering, polling and download. Six reported client-observed DAX timings ranged from 0.723 to 3.934 seconds. These are scoped observations. A browser performance baseline, click and hover behavior, accessibility and restricted-reader tests are pending.
