# RetailAnalytics · Microsoft Fabric

An end-to-end retail analytics portfolio project using **synthetic data**. It combines Microsoft Fabric data engineering, Warehouse dimensional modeling, a Direct Lake semantic model, independently reconciled business KPIs, and a six-page Power BI report. The full development release processed **1.2 million sales records, 20,000 customers, 2,000 products, and 100 stores**.

![Executive Overview from the published Power BI report](report/media/01-executive-overview.png)

[Project case study](Project_Case_Study.md) · [Three-minute demo](docs/Interview_Demonstration_Guide.md) · [Rendered report PDF](report/media/RetailAnalytics_BusinessIntelligence.pdf)

## Business objectives

- Compare actual sales with equivalent observed periods and explain movement through volume and price/mix.
- Assess store performance against monthly targets and identify corrective-action candidates.
- Analyze repeat purchasing, product concentration, and refund trends with explicit metric grains.
- Surface data quality issues and show where source coverage limits the conclusions.

## Architecture

```mermaid
flowchart LR
    A["Local SQL Server<br/>Customers and Sales"] --> D["Fabric Dataflows Gen2"]
    B["Azure SQL<br/>Products and Stores"] --> D
    C["CSV files<br/>Promotions, Returns and Targets"] --> D
    D --> E["Bronze Lakehouse<br/>Raw Delta + source reconciliation"]
    E --> F["Silver Lakehouse<br/>PySpark validation, quarantine and audit"]
    F --> G["Gold Fabric Warehouse<br/>Dimensions, facts and SCD processing"]
    G --> H["Power BI semantic model<br/>7 Direct Lake tables + 1 Import calendar"]
    H --> I["Six-page Power BI report"]
    G --> J["Independent Warehouse SQL"]
    H --> K["Persisted DAX query results"]
    J --> L["Validation by context"]
    K --> L
    I -. "Binding pending" .-> M["Existing Power Apps / Dataverse"]
    M -. "Controlled test pending" .-> N["Existing Power Automate flow"]
```

**Technology stack** · Microsoft Fabric Dataflows Gen2, OneLake and Delta Lake, Fabric notebooks, Python/PySpark, Fabric Warehouse and T-SQL, Power BI Direct Lake and DAX, PBIP/PBIR, JSON report themes, Dataverse, Power Apps, and Power Automate.

## Data engineering and dimensional model

| Layer | Implemented approach |
| --- | --- |
| Bronze | Preserve source records in Delta. Reconcile row counts, key integrity, relationships and full-record contents against mapped SQL and CSV sources. |
| Silver | Use pinned Delta inputs, typed contracts and dependency-aware checks. Separate accepted rows, warnings and quarantine. Keep batch and attempt evidence append-only. Retain signed adjustments and recorded financial values. |
| Gold | Load a Warehouse star schema with surrogate keys, explicit fact grains, dimension change handling and repeat-run validation. Resolve return store and historical attribution through the original sale lookup. |

| Fact | Grain | Date role |
| --- | --- | --- |
| FactSales | One SalesID record | Sales date |
| FactReturns | One ReturnID record | Return date |
| FactTargets | One store × calendar month | Month start |

**SCD Type 1** overwrites Store and Promotion attributes. **SCD Type 2** versions Customer and Product attributes using half-open effective intervals, a current flag, and surrogate keys. Initial historical attribution is flagged because the facts predate observed dimension history. The [technical notes](docs/Technical_Architecture.md) show all 11 relationships and the DateTime recovery.

## Direct Lake and business KPIs

The semantic model has eight business tables and 11 active single-direction relationships. Three facts and four business dimensions use Direct Lake. DimDate uses Import. The verified **77-measure** baseline includes nine foundation measures, 57 new public business measures, and 11 hidden helpers. Final report readback observed 78 live measures because it also found the pre-existing user-created SelectedStore selector.

The KPIs cover recorded sales, cost spread, comparable growth, volume and price/mix, full-month target attainment, customer retention and first-observed purchases, product rank and Pareto, refunds, warning coverage, and exploratory rolling baselines. [Measure definitions](semantic/Business_KPI_Measures.dax) · [SQL/DAX evidence](docs/Validation_Evidence.md)

| Validation | Verified result |
| --- | ---: |
| Public KPI SQL versus persisted DAX comparisons | 990 / 990 passed |
| Extended comparisons across selected stores, products and edge cases | 18,549 / 18,549 passed |
| Foundation regression gates | 55 / 55 passed |
| Final report release | 6 pages, 134 visual objects, 108 validated projection field bindings |
| Final report checks | 407 passed, 2 warnings, 6 not verified |

The KPI release used independently executed Warehouse SQL. Report-phase DAX was rerun against preserved SQL evidence after confirming the relevant Gold Delta versions were unchanged. [Validation methodology and scope](docs/Validation_Evidence.md)

## Business findings

- **Growth.** 2025 recorded sales were 443.57M, down 0.4364% YoY. January–June 2026 recorded sales were 220.21M, up 0.2189% over the same months in 2025. Volume contributed +576,795.14 while price/mix contributed −95,738.59.
- **Store performance.** June sales declined 0.4135% YoY and 3.3159% MoM. All 100 stores met the loaded June targets, while 55 declined YoY. S068 sold 350,198.57 against a 69,337.81 target, with a −106,412.05 YoY variance. June target attainment of 640.3193% warrants a calibration review.
- **Product concentration.** In June, 1,064 of 2,000 products accounted for 80.0378% of sales. Stable ProductID preserves the denominator across SCD versions.
- **Returns.** Sales end June 30 and returns continue to July 14, 2026. July recorded 263 returns and 196,030.56 in refunds. July sales-window ratios return BLANK.
- **Promotion quality.** 855,899 sales records (71.3249%) carried at least one warning. Date and discount flags overlap. The analysis shows recorded promotion association and preserves reported values.
- **Forecasting.** The three-month rolling baseline had 3.2300% holdout WAPE across six months. The six-month average performed better at 2.6743%.

All amounts use the recorded amount scale. The synthetic dataset does not establish a currency basis. [Business findings and interpretation](docs/Business_Findings.md)

## Power BI report pages

These images are from the final service-rendered export of the published report. [Open the six-page PDF](report/media/RetailAnalytics_BusinessIntelligence.pdf)

| Page | Screenshot |
| --- | --- |
| Executive Overview | [View screenshot](report/media/01-executive-overview.png) |
| Sales & Growth Drivers | [View screenshot](report/media/02-sales-growth-drivers.png) |
| Store & Target Performance | [View screenshot](report/media/03-store-target-performance.png) |
| Customer & Product Analytics | [View screenshot](report/media/04-customer-product-analytics.png) |
| Returns & Refunds | [View screenshot](report/media/05-returns-refunds.png) |
| Promotion & Data Quality | [View screenshot](report/media/06-promotion-data-quality.png) |

## Power Platform status

**Power Apps binding is pending.** The Store page contains a corrective-action placeholder. The existing Dataverse source was identified, but app discovery was blocked by delegated permissions. The app’s report context mapping and in-report behavior remain unverified.

**Power Automate configuration was verified read-only.** The existing enabled flow uses a Dataverse trigger, sends email to a fixed recipient, and updates status and date fields. Controlled notification testing is pending. No test row was submitted and no email was sent. [Integration status](docs/PowerApps_Integration_Guide.md)

## Technical challenges

- **DateTime retrieval failures.** Keep the canonical microsecond SCD sentinel in Gold. Expose a safe midnight timestamp to Direct Lake and retain exact ISO text separately. Verify behavior through full-row queries and regression gates.
- **Temporary SQL table scope.** Run dependent statements in a consistent command scope. Retain the failed attempt and verify the rerun independently.
- **DAX numerical precision.** Convert weighted-average inputs before division and align independent SQL arithmetic to remove early-rounding residuals in the growth bridge.
- **Different fact windows and grains.** Validate full-month target grain and unsupported slices. Use ReturnDate for comparable refunds and blank ratios where loaded sales are absent.
- **Report rendering.** Correct layout and labeling issues through successive service exports. Validate persisted definitions and inspect each final rendered page.

## Repository navigation and reproduction

| Path | Contents |
| --- | --- |
| [Engineering](engineering/README.md) | Bronze reconciliation SQL, Silver Python and notebooks, Gold DDL and load/validation SQL |
| [Semantic and KPI artifacts](semantic/README.md) | DAX definitions and validation queries, plus Warehouse SQL comparisons |
| [Report source and media](report/README.md) | Sanitized PBIP/PBIR, model template, themes, screenshots and PDF |
| [Synthetic sample](data/sample/README.md) | Seven small CSVs, edge cases and expected checks |
| [Reproduction guide](docs/Reproduction.md) | Local walkthrough and independent Fabric setup |
| [GitHub readiness report](GitHub_Readiness_Report.md) | Inventory, security review and publication status |

For a local check, use Python 3 and run **python data/sample/check_sample.py** from the repository root. To explore the original report output without Fabric access, start with the PDF and six screenshots. To recreate the pipeline in your own environment, follow the reproduction guide and configure your own Fabric items.

## Known limitations

The public sample is intentionally small and differs from the dataset behind the screenshots and validation totals. The source templates require independent Fabric configuration and binding. The historical sales window covers January 2024–June 2026 and source reconciliation occurred on different November dates. Historical Products precision loss and initial-baseline SCD attribution remain documented. Recorded cost spread has no audited accounting basis. First purchases are first observed events. Promotion analysis is descriptive, retention uses limited history, and the forecast is exploratory. Browser interactions, restricted-reader access, full accessibility and end-to-end Power Platform workflows are pending validation.
