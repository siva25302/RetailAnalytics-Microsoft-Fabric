# Project case study

**RetailAnalytics · Microsoft Fabric and Power BI**  
An end-to-end BI implementation using synthetic portfolio data.

## Business problem

Retail reporting needed a consistent view of growth, store targets, customer and product performance, refunds, and promotion data quality. The data presented three common analytics risks. Targets were monthly, sales and refunds had different cutoffs, and promotion warnings could overlap. The solution needed to make those differences visible in both KPI logic and report design.

## Design and delivery

- **Senior Data Analyst.** Defined comparison windows, fact grains and business interpretations. Used actual findings to distinguish declining sales from missed targets and showed which performance gaps warranted investigation.
- **Senior Power BI Developer.** Built a 77-measure baseline, designed six report pages, scoped expensive product calculations, and validated 108 field binding occurrences across 134 visual objects.
- **BI Technical Lead.** Used staged release gates, independent SQL and DAX validation, append-only audit history and a controlled report acceptance process. Recorded warnings and deferred integration tests alongside verified outcomes.
- **Microsoft Fabric practitioner.** Implemented the path from Dataflows Gen2 through Bronze and Silver Delta Lakehouses, a Gold Warehouse star schema, and a Direct Lake semantic model with an imported calendar.

## A technical decision worth discussing

Direct Lake retrieval failed when it encountered the canonical end-of-time SCD timestamp. I retained the Warehouse timestamp and added a safe display timestamp and exact raw text. The model mapped the report-facing field to the safe projection. I used actual full-row retrieval and regression checks to confirm the fix and used a no-change ETL rerun to check that the projection remained stable.

## Results

The full synthetic build delivered 1.2 million sales records across 20,000 customers, 2,000 products and 100 stores. The KPI release passed **990 SQL/DAX comparisons, 18,549 extended comparisons and 55 foundation gates**. The report release recorded **407 passes**. These figures describe the original completed releases.

Recorded January–June 2026 sales were 220.21M, up 0.2189% YoY. Volume accounted for +576,795.14 and price/mix for −95,738.59. June had **55 stores in YoY decline and zero target misses**, making S068 a defensible corrective-action example and the target scale a separate calibration issue. July refunds continued beyond the loaded sales window, so ratios that require July sales correctly returned BLANK.

The report was published and rendered. The Power Apps binding and controlled notification test remain pending. [View report evidence](report/media/RetailAnalytics_BusinessIntelligence.pdf) · [Validation details](docs/Validation_Evidence.md)
