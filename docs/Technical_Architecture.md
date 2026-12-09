# Technical architecture

## Source to Silver

Customers and Sales came from local SQL Server, Products and Stores from Azure SQL, and Promotions, Returns and Targets from CSV. Dataflows Gen2 landed the mapped inputs in the Bronze Lakehouse. Bronze validation compared keys, counts and canonical full records. Products and Stores were reconciled on November 24, 2026. The other five source checks were from November 14.

Silver PySpark pins Delta versions, normalizes source types, validates required fields and relationships, and tracks accepted, rejected and warned rows. All seven accepted datasets published with empty quarantine tables in the recorded release. Warning rows stayed in the accepted output. Customers recovered via an audit-only append after a case-sensitive path issue. Six later append-only attempts recorded accurately bounded post-write validation after a timing defect. Delta commits are per table. Original source comparisons and Silver post-write validation cover different boundaries.

## Gold Warehouse and star schema

```mermaid
erDiagram
    DimCustomer ||--o{ FactSales : CustomerKey
    DimProduct ||--o{ FactSales : ProductKey
    DimStore ||--o{ FactSales : StoreKey
    DimPromotion ||--o{ FactSales : PromotionKey
    DimDate ||--o{ FactSales : DateKey
    DimCustomer ||--o{ FactReturns : CustomerKey
    DimProduct ||--o{ FactReturns : ProductKey
    DimStore ||--o{ FactReturns : StoreKey
    DimDate ||--o{ FactReturns : ReturnDateKey
    DimStore ||--o{ FactTargets : StoreKey
    DimDate ||--o{ FactTargets : MonthDateKey
```

- **Customer and Product, Type 2.** Close a changed current row at the observed UTC instant and insert a new surrogate-keyed version. Match later facts with a half-open interval. Flag initial baseline attribution when historical facts precede the first observed versions.
- **Store and Promotion, Type 1.** Overwrite attributes in place. Current attributes can appear on historical activity. A distinct nonpromotional member represents legitimate blank PromotionID values. Required unresolved references fail validation.
- **Facts.** Preserve SalesID and ReturnID grains and resolve Return store by lookup to the original sale. Targets are store-month grain. Facts relate through dimensions, with no semantic fact-to-fact relationship.
- **Validation.** Validate expected mappings, row counts, uniqueness, temporal overlap, fact references, append-only audit and repeat-run behavior. The initial SQL temporary-table scope problem rolled back its transaction. The corrected command scope validated with a new attempt.

## Direct Lake recovery

Warehouse Customer and Product ValidTo uses a canonical open-ended timestamp of 9999-12-31 23:59:59.999999. The recovered model could read many focused queries while full-row retrieval involving that value failed. Additive columns provided a 9999-12-31 midnight display value and exact ISO timestamp text. The existing semantic ValidTo field now reads the display projection and exact source text is hidden. The migration backfilled 22,002 rows, including technical members, and passed 19 runtime retrieval cases. The unchanged-source ETL run and backfill replay confirmed idempotent behavior.

Compatibility level 1606, seven Direct Lake partitions, the imported calendar and 11 active single-direction relationships were preserved. Foundational measures and projections were rechecked after the KPI deployment. The model and report templates in this repository contain no live binding.
