-- READ-ONLY ACTUALLY EXECUTED SQL. Run selected queries in WH_RetailAnalytics.

-- Mutation batches remain separately preserved as exact executed evidence; not included for practice.

-- Identity
SELECT DB_NAME() DatabaseName,CONVERT(varchar(128),DATABASEPROPERTYEX(DB_NAME(),'Collation')) CollationName,@@VERSION EngineVersion;

-- Schema
SELECT TABLE_NAME,COLUMN_NAME,ORDINAL_POSITION,DATA_TYPE,CHARACTER_MAXIMUM_LENGTH,NUMERIC_PRECISION,NUMERIC_SCALE,DATETIME_PRECISION,IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' ORDER BY TABLE_NAME,ORDINAL_POSITION;

-- Counts
SELECT 'DimCustomer' TableName,COUNT_BIG(*) [RowCount] FROM dbo.[DimCustomer] UNION ALL SELECT 'DimProduct' TableName,COUNT_BIG(*) [RowCount] FROM dbo.[DimProduct] UNION ALL SELECT 'DimStore' TableName,COUNT_BIG(*) [RowCount] FROM dbo.[DimStore] UNION ALL SELECT 'DimPromotion' TableName,COUNT_BIG(*) [RowCount] FROM dbo.[DimPromotion] UNION ALL SELECT 'DimDate' TableName,COUNT_BIG(*) [RowCount] FROM dbo.[DimDate] UNION ALL SELECT 'FactSales' TableName,COUNT_BIG(*) [RowCount] FROM dbo.[FactSales] UNION ALL SELECT 'FactReturns' TableName,COUNT_BIG(*) [RowCount] FROM dbo.[FactReturns] UNION ALL SELECT 'FactTargets' TableName,COUNT_BIG(*) [RowCount] FROM dbo.[FactTargets];

-- Release
SELECT BatchID,AttemptID,EntityName,ExecutionStatus,StartUTC,EndUTC,InputRows,OutputRows,InsertedRows,UpdatedRows,ExpiredRows,SourceVersionsJson FROM dbo.Gold_Load_Audit WHERE ExecutionStatus IN ('COMPLETE_WITH_WARNINGS','COMMITTED') ORDER BY EndUTC DESC;

-- Date
SELECT COUNT_BIG(*) CalendarRows,COUNT_BIG(DISTINCT [Date]) DistinctDates,MIN([Date]) MinDate,MAX([Date]) MaxDate,DATEDIFF(day,MIN([Date]),MAX([Date]))+1 RequiredDays,SUM(CASE WHEN [Date] IS NULL THEN 1 ELSE 0 END) BlankDates FROM dbo.DimDate WHERE DateKey<>0;

-- UnknownDateReferences
SELECT 'FactSales' TableName,COUNT_BIG(*) Violations FROM dbo.FactSales WHERE DateKey=0 OR DateKey IS NULL UNION ALL SELECT 'FactReturns',COUNT_BIG(*) FROM dbo.FactReturns WHERE ReturnDateKey=0 OR ReturnDateKey IS NULL UNION ALL SELECT 'FactTargets',COUNT_BIG(*) FROM dbo.FactTargets WHERE MonthDateKey=0 OR MonthDateKey IS NULL;

-- Totals
SELECT CONVERT(varchar(100),SUM(SalesAmount)) RecordedSalesAmount,COUNT_BIG(*) SalesRecordCount,CONVERT(varchar(100),SUM(Quantity)) TotalQuantitySold,COUNT_BIG(DISTINCT CustomerID) DistinctPurchasingCustomers,SUM(CASE WHEN SourceWarningCodesJson<>'[]' THEN CONVERT(bigint,1) ELSE 0 END) SalesWarningRecordCount FROM dbo.FactSales;

-- ReturnTotals
SELECT COUNT_BIG(*) ReturnRecordCount,CONVERT(varchar(100),SUM(ReturnQuantity)) TotalReturnedQuantity,CONVERT(varchar(100),SUM(RefundAmount)) TotalRefundAmount FROM dbo.FactReturns;

-- NumericProfiles
SELECT 'DimProduct' TableName,'UnitCost' ColumnName,COUNT_BIG([UnitCost]) NonNullValues,CONVERT(varchar(100),MIN([UnitCost])) MinValue,CONVERT(varchar(100),MAX([UnitCost])) MaxValue,SUM(CASE WHEN [UnitCost]<>ROUND([UnitCost],4) THEN CONVERT(bigint,1) ELSE 0 END) ValuesBeyondScale4,SUM(CASE WHEN ABS([UnitCost])>CONVERT(decimal(38,10),922337203685477.5807) THEN CONVERT(bigint,1) ELSE 0 END) CurrencyRangeViolations FROM dbo.[DimProduct] UNION ALL SELECT 'DimProduct' TableName,'UnitPrice' ColumnName,COUNT_BIG([UnitPrice]) NonNullValues,CONVERT(varchar(100),MIN([UnitPrice])) MinValue,CONVERT(varchar(100),MAX([UnitPrice])) MaxValue,SUM(CASE WHEN [UnitPrice]<>ROUND([UnitPrice],4) THEN CONVERT(bigint,1) ELSE 0 END) ValuesBeyondScale4,SUM(CASE WHEN ABS([UnitPrice])>CONVERT(decimal(38,10),922337203685477.5807) THEN CONVERT(bigint,1) ELSE 0 END) CurrencyRangeViolations FROM dbo.[DimProduct] UNION ALL SELECT 'DimPromotion' TableName,'DiscountPercent' ColumnName,COUNT_BIG([DiscountPercent]) NonNullValues,CONVERT(varchar(100),MIN([DiscountPercent])) MinValue,CONVERT(varchar(100),MAX([DiscountPercent])) MaxValue,SUM(CASE WHEN [DiscountPercent]<>ROUND([DiscountPercent],4) THEN CONVERT(bigint,1) ELSE 0 END) ValuesBeyondScale4,SUM(CASE WHEN ABS([DiscountPercent])>CONVERT(decimal(38,10),922337203685477.5807) THEN CONVERT(bigint,1) ELSE 0 END) CurrencyRangeViolations FROM dbo.[DimPromotion] UNION ALL SELECT 'FactSales' TableName,'UnitPrice' ColumnName,COUNT_BIG([UnitPrice]) NonNullValues,CONVERT(varchar(100),MIN([UnitPrice])) MinValue,CONVERT(varchar(100),MAX([UnitPrice])) MaxValue,SUM(CASE WHEN [UnitPrice]<>ROUND([UnitPrice],4) THEN CONVERT(bigint,1) ELSE 0 END) ValuesBeyondScale4,SUM(CASE WHEN ABS([UnitPrice])>CONVERT(decimal(38,10),922337203685477.5807) THEN CONVERT(bigint,1) ELSE 0 END) CurrencyRangeViolations FROM dbo.[FactSales] UNION ALL SELECT 'FactSales' TableName,'Discount' ColumnName,COUNT_BIG([Discount]) NonNullValues,CONVERT(varchar(100),MIN([Discount])) MinValue,CONVERT(varchar(100),MAX([Discount])) MaxValue,SUM(CASE WHEN [Discount]<>ROUND([Discount],4) THEN CONVERT(bigint,1) ELSE 0 END) ValuesBeyondScale4,SUM(CASE WHEN ABS([Discount])>CONVERT(decimal(38,10),922337203685477.5807) THEN CONVERT(bigint,1) ELSE 0 END) CurrencyRangeViolations FROM dbo.[FactSales] UNION ALL SELECT 'FactSales' TableName,'SalesAmount' ColumnName,COUNT_BIG([SalesAmount]) NonNullValues,CONVERT(varchar(100),MIN([SalesAmount])) MinValue,CONVERT(varchar(100),MAX([SalesAmount])) MaxValue,SUM(CASE WHEN [SalesAmount]<>ROUND([SalesAmount],4) THEN CONVERT(bigint,1) ELSE 0 END) ValuesBeyondScale4,SUM(CASE WHEN ABS([SalesAmount])>CONVERT(decimal(38,10),922337203685477.5807) THEN CONVERT(bigint,1) ELSE 0 END) CurrencyRangeViolations FROM dbo.[FactSales] UNION ALL SELECT 'FactSales' TableName,'CostAmount' ColumnName,COUNT_BIG([CostAmount]) NonNullValues,CONVERT(varchar(100),MIN([CostAmount])) MinValue,CONVERT(varchar(100),MAX([CostAmount])) MaxValue,SUM(CASE WHEN [CostAmount]<>ROUND([CostAmount],4) THEN CONVERT(bigint,1) ELSE 0 END) ValuesBeyondScale4,SUM(CASE WHEN ABS([CostAmount])>CONVERT(decimal(38,10),922337203685477.5807) THEN CONVERT(bigint,1) ELSE 0 END) CurrencyRangeViolations FROM dbo.[FactSales] UNION ALL SELECT 'FactReturns' TableName,'RefundAmount' ColumnName,COUNT_BIG([RefundAmount]) NonNullValues,CONVERT(varchar(100),MIN([RefundAmount])) MinValue,CONVERT(varchar(100),MAX([RefundAmount])) MaxValue,SUM(CASE WHEN [RefundAmount]<>ROUND([RefundAmount],4) THEN CONVERT(bigint,1) ELSE 0 END) ValuesBeyondScale4,SUM(CASE WHEN ABS([RefundAmount])>CONVERT(decimal(38,10),922337203685477.5807) THEN CONVERT(bigint,1) ELSE 0 END) CurrencyRangeViolations FROM dbo.[FactReturns] UNION ALL SELECT 'FactTargets' TableName,'SalesTarget' ColumnName,COUNT_BIG([SalesTarget]) NonNullValues,CONVERT(varchar(100),MIN([SalesTarget])) MinValue,CONVERT(varchar(100),MAX([SalesTarget])) MaxValue,SUM(CASE WHEN [SalesTarget]<>ROUND([SalesTarget],4) THEN CONVERT(bigint,1) ELSE 0 END) ValuesBeyondScale4,SUM(CASE WHEN ABS([SalesTarget])>CONVERT(decimal(38,10),922337203685477.5807) THEN CONVERT(bigint,1) ELSE 0 END) CurrencyRangeViolations FROM dbo.[FactTargets] UNION ALL SELECT 'FactTargets' TableName,'ProfitTarget' ColumnName,COUNT_BIG([ProfitTarget]) NonNullValues,CONVERT(varchar(100),MIN([ProfitTarget])) MinValue,CONVERT(varchar(100),MAX([ProfitTarget])) MaxValue,SUM(CASE WHEN [ProfitTarget]<>ROUND([ProfitTarget],4) THEN CONVERT(bigint,1) ELSE 0 END) ValuesBeyondScale4,SUM(CASE WHEN ABS([ProfitTarget])>CONVERT(decimal(38,10),922337203685477.5807) THEN CONVERT(bigint,1) ELSE 0 END) CurrencyRangeViolations FROM dbo.[FactTargets];

-- ReleaseControl
SELECT ControlID,SequenceNumber,State,BatchID FROM dbo.Gold_ReleaseControl;

-- WarningFlags
SELECT COUNT_BIG(*) WarnedRows FROM dbo.FactSales WHERE PromotionPeriodWarning=1 OR PromotionDiscountWarning=1 OR OtherSourceWarning=1;

-- ProductCategory
SELECT d.[Category] AttributeValue,COUNT_BIG(*) SalesRows,CONVERT(varchar(100),SUM(f.SalesAmount)) RecordedSalesAmount FROM dbo.FactSales f JOIN dbo.DimProduct d ON f.ProductKey=d.ProductKey GROUP BY d.[Category];

-- CustomerSegment
SELECT d.[Segment] AttributeValue,COUNT_BIG(*) SalesRows,CONVERT(varchar(100),SUM(f.SalesAmount)) RecordedSalesAmount FROM dbo.FactSales f JOIN dbo.DimCustomer d ON f.CustomerKey=d.CustomerKey GROUP BY d.[Segment];

-- StoreRegion
SELECT d.[Region] AttributeValue,COUNT_BIG(*) SalesRows,CONVERT(varchar(100),SUM(f.SalesAmount)) RecordedSalesAmount FROM dbo.FactSales f JOIN dbo.DimStore d ON f.StoreKey=d.StoreKey GROUP BY d.[Region];

-- IndividualStore
SELECT d.[StoreID] AttributeValue,COUNT_BIG(*) SalesRows,CONVERT(varchar(100),SUM(f.SalesAmount)) RecordedSalesAmount FROM dbo.FactSales f JOIN dbo.DimStore d ON f.StoreKey=d.StoreKey GROUP BY d.[StoreID];

-- PromotionAttributes
SELECT d.[PromotionType] AttributeValue,COUNT_BIG(*) SalesRows,CONVERT(varchar(100),SUM(f.SalesAmount)) RecordedSalesAmount FROM dbo.FactSales f JOIN dbo.DimPromotion d ON f.PromotionKey=d.PromotionKey GROUP BY d.[PromotionType];

-- SharedCalendar
SELECT d.[Year],d.YearMonth,(SELECT COUNT_BIG(*) FROM dbo.FactSales s WHERE s.DateKey=d.DateKey) SalesRows,(SELECT COUNT_BIG(*) FROM dbo.FactReturns r WHERE r.ReturnDateKey=d.DateKey) ReturnRows,(SELECT COUNT_BIG(*) FROM dbo.FactTargets t WHERE t.MonthDateKey=d.DateKey) TargetRows FROM dbo.DimDate d WHERE d.DateKey<>0;

-- TargetsByMonth
SELECT d.YearMonth,COUNT_BIG(*) TargetRows,CONVERT(varchar(100),SUM(f.SalesTarget)) RawSalesTarget FROM dbo.FactTargets f JOIN dbo.DimDate d ON d.DateKey=f.MonthDateKey GROUP BY d.YearMonth;

-- FK:FactSales.CustomerKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactSales] f LEFT JOIN dbo.[DimCustomer] d ON f.[CustomerKey]=d.[CustomerKey] WHERE d.[CustomerKey] IS NULL;

-- FK:FactSales.ProductKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactSales] f LEFT JOIN dbo.[DimProduct] d ON f.[ProductKey]=d.[ProductKey] WHERE d.[ProductKey] IS NULL;

-- FK:FactSales.StoreKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactSales] f LEFT JOIN dbo.[DimStore] d ON f.[StoreKey]=d.[StoreKey] WHERE d.[StoreKey] IS NULL;

-- FK:FactSales.PromotionKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactSales] f LEFT JOIN dbo.[DimPromotion] d ON f.[PromotionKey]=d.[PromotionKey] WHERE d.[PromotionKey] IS NULL;

-- FK:FactSales.DateKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactSales] f LEFT JOIN dbo.[DimDate] d ON f.[DateKey]=d.[DateKey] WHERE d.[DateKey] IS NULL;

-- FK:FactReturns.CustomerKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactReturns] f LEFT JOIN dbo.[DimCustomer] d ON f.[CustomerKey]=d.[CustomerKey] WHERE d.[CustomerKey] IS NULL;

-- FK:FactReturns.ProductKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactReturns] f LEFT JOIN dbo.[DimProduct] d ON f.[ProductKey]=d.[ProductKey] WHERE d.[ProductKey] IS NULL;

-- FK:FactReturns.StoreKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactReturns] f LEFT JOIN dbo.[DimStore] d ON f.[StoreKey]=d.[StoreKey] WHERE d.[StoreKey] IS NULL;

-- FK:FactReturns.ReturnDateKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactReturns] f LEFT JOIN dbo.[DimDate] d ON f.[ReturnDateKey]=d.[DateKey] WHERE d.[DateKey] IS NULL;

-- FK:FactTargets.StoreKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactTargets] f LEFT JOIN dbo.[DimStore] d ON f.[StoreKey]=d.[StoreKey] WHERE d.[StoreKey] IS NULL;

-- FK:FactTargets.MonthDateKey
SELECT COUNT_BIG(*) Violations FROM dbo.[FactTargets] f LEFT JOIN dbo.[DimDate] d ON f.[MonthDateKey]=d.[DateKey] WHERE d.[DateKey] IS NULL;

-- Unique:DimCustomer
SELECT COUNT_BIG(*) Violations FROM (SELECT [CustomerKey] FROM dbo.[DimCustomer] GROUP BY [CustomerKey] HAVING COUNT_BIG(*)<>1)q;

-- Unique:DimDate
SELECT COUNT_BIG(*) Violations FROM (SELECT [DateKey] FROM dbo.[DimDate] GROUP BY [DateKey] HAVING COUNT_BIG(*)<>1)q;

-- Unique:DimProduct
SELECT COUNT_BIG(*) Violations FROM (SELECT [ProductKey] FROM dbo.[DimProduct] GROUP BY [ProductKey] HAVING COUNT_BIG(*)<>1)q;

-- Unique:DimPromotion
SELECT COUNT_BIG(*) Violations FROM (SELECT [PromotionKey] FROM dbo.[DimPromotion] GROUP BY [PromotionKey] HAVING COUNT_BIG(*)<>1)q;

-- Unique:DimStore
SELECT COUNT_BIG(*) Violations FROM (SELECT [StoreKey] FROM dbo.[DimStore] GROUP BY [StoreKey] HAVING COUNT_BIG(*)<>1)q;

-- VersionKeyFilters
SELECT 'DimCustomer' Dimension,d.CustomerKey VersionKey,(SELECT COUNT_BIG(*) FROM dbo.FactSales f WHERE f.CustomerKey=d.CustomerKey) SalesRows,(SELECT COUNT_BIG(*) FROM dbo.FactReturns f WHERE f.CustomerKey=d.CustomerKey) ReturnRows FROM dbo.DimCustomer d UNION ALL SELECT 'DimProduct',d.ProductKey,(SELECT COUNT_BIG(*) FROM dbo.FactSales f WHERE f.ProductKey=d.ProductKey),(SELECT COUNT_BIG(*) FROM dbo.FactReturns f WHERE f.ProductKey=d.ProductKey) FROM dbo.DimProduct d;

-- BaselineAttribution
SELECT (SELECT COUNT_BIG(*) FROM dbo.FactSales WHERE CustomerBaselineAttributed=1) SalesCustomerBaseline,(SELECT COUNT_BIG(*) FROM dbo.FactSales WHERE ProductBaselineAttributed=1) SalesProductBaseline,(SELECT COUNT_BIG(*) FROM dbo.FactReturns WHERE CustomerBaselineAttributed=1) ReturnsCustomerBaseline,(SELECT COUNT_BIG(*) FROM dbo.FactReturns WHERE ProductBaselineAttributed=1) ReturnsProductBaseline;

-- SharedStoreFilters
SELECT d.StoreKey,(SELECT COUNT_BIG(*) FROM dbo.FactSales s WHERE s.StoreKey=d.StoreKey) SalesRows,(SELECT COUNT_BIG(*) FROM dbo.FactReturns r WHERE r.StoreKey=d.StoreKey) ReturnRows,(SELECT COUNT_BIG(*) FROM dbo.FactTargets t WHERE t.StoreKey=d.StoreKey) TargetRows FROM dbo.DimStore d;

-- PromotionFilters
SELECT d.PromotionKey,(SELECT COUNT_BIG(*) FROM dbo.FactSales s WHERE s.PromotionKey=d.PromotionKey) SalesRows,(SELECT COUNT_BIG(*) FROM dbo.FactSales s WHERE s.PromotionKey=d.PromotionKey AND (s.PromotionPeriodWarning=1 OR s.PromotionDiscountWarning=1 OR s.OtherSourceWarning=1)) Warnings FROM dbo.DimPromotion d;

-- TargetsPartialMonth
SELECT (SELECT COUNT_BIG(*) FROM dbo.FactTargets WHERE MonthDateKey BETWEEN 20250102 AND 20250115) PartialMonthRows,(SELECT COUNT_BIG(*) FROM dbo.FactTargets WHERE MonthDateKey=20250101) MonthStartRows,(SELECT COUNT_BIG(*) FROM dbo.FactTargets WHERE MonthDateKey BETWEEN 20250101 AND 20250131) WholeMonthRows,(SELECT COUNT_BIG(*) FROM dbo.FactTargets WHERE MonthDateKey BETWEEN 20250101 AND 20250115) RowsDay1To15;

-- CalendarByDay
SELECT d.[Date],d.[Year],d.YearMonth,(SELECT COUNT_BIG(*) FROM dbo.FactSales s WHERE s.DateKey=d.DateKey) SalesRows,(SELECT COUNT_BIG(*) FROM dbo.FactReturns r WHERE r.ReturnDateKey=d.DateKey) ReturnRows,(SELECT COUNT_BIG(*) FROM dbo.FactTargets t WHERE t.MonthDateKey=d.DateKey) TargetRows FROM dbo.DimDate d WHERE d.DateKey<>0 AND d.[Date] IS NOT NULL;

-- LatestRelease
SELECT TOP(1) BatchID,AttemptID,ExecutionStatus,EndUTC FROM dbo.Gold_Load_Audit WHERE ExecutionStatus='COMPLETE_WITH_WARNINGS' ORDER BY EndUTC DESC;

-- ReleaseControl
SELECT ControlID,State,BatchID FROM dbo.Gold_ReleaseControl;

-- CanonicalIntervals
SELECT 'DimCustomer' TableName,CustomerKey SurrogateKey,CustomerID BusinessID,CONVERT(varchar(40),ValidFrom,126) ValidFromText,CONVERT(varchar(40),ValidTo,126) ValidToText,IsCurrent,IsInitialBaseline,MemberType FROM dbo.DimCustomer UNION ALL SELECT 'DimProduct',ProductKey,ProductID,CONVERT(varchar(40),ValidFrom,126),CONVERT(varchar(40),ValidTo,126),IsCurrent,IsInitialBaseline,MemberType FROM dbo.DimProduct;

-- GoldAuditHistory
SELECT * FROM dbo.Gold_Load_Audit;

-- Allocator
SELECT * FROM dbo.Gold_KeyAllocator;

-- UserStoreAccess
SELECT * FROM dbo.UserStoreAccess;

-- FinancialBaseline
SELECT CONVERT(varchar(100),SUM(SalesAmount)) RecordedSalesAmount,COUNT_BIG(*) SalesRecordCount,CONVERT(varchar(100),SUM(Quantity)) TotalQuantitySold,COUNT_BIG(DISTINCT CustomerID) DistinctPurchasingCustomers,SUM(CASE WHEN SourceWarningCodesJson<>'[]' THEN CONVERT(bigint,1) ELSE 0 END) SalesWarningRecordCount FROM dbo.FactSales;

-- RefundBaseline
SELECT COUNT_BIG(*) ReturnRecordCount,CONVERT(varchar(100),SUM(ReturnQuantity)) TotalReturnedQuantity,CONVERT(varchar(100),SUM(RefundAmount)) TotalRefundAmount FROM dbo.FactReturns;

-- ProjectionCounts
SELECT 'DimCustomer' TableName,COUNT_BIG(*) RowsPresent,SUM(CASE WHEN ValidToDisplay=CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) SafeOpenRows,SUM(CASE WHEN ValidTo=CONVERT(datetime2(6),'9999-12-31T23:59:59.999999') THEN CONVERT(bigint,1) ELSE 0 END) CanonicalOpenRows,SUM(CASE WHEN ValidToSourceText='9999-12-31T23:59:59.999999' THEN CONVERT(bigint,1) ELSE 0 END) ExactRawTextRows FROM dbo.DimCustomer UNION ALL SELECT 'DimProduct',COUNT_BIG(*),SUM(CASE WHEN ValidToDisplay=CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END),SUM(CASE WHEN ValidTo=CONVERT(datetime2(6),'9999-12-31T23:59:59.999999') THEN CONVERT(bigint,1) ELSE 0 END),SUM(CASE WHEN ValidToSourceText='9999-12-31T23:59:59.999999' THEN CONVERT(bigint,1) ELSE 0 END) FROM dbo.DimProduct;

-- ProjectionColumns
SELECT TABLE_NAME,COLUMN_NAME,DATA_TYPE,DATETIME_PRECISION,CHARACTER_MAXIMUM_LENGTH,IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND COLUMN_NAME IN ('ValidToDisplay','ValidToSourceText') ORDER BY TABLE_NAME,COLUMN_NAME;

-- Lease
SELECT State,OwnerAttemptID FROM dbo.Gold_ReleaseControl;

-- MigrationAudit
SELECT * FROM dbo.Gold_Load_Audit WHERE EntityName='DATETIME_DISPLAY_MIGRATION' ORDER BY StartUTC;

-- CurrentExpiredRows
SELECT 'DimCustomer' TableName,COUNT_BIG(*) ExpiredRows FROM dbo.DimCustomer WHERE IsCurrent=0 UNION ALL SELECT 'DimProduct',COUNT_BIG(*) FROM dbo.DimProduct WHERE IsCurrent=0;

-- ProtectedObjectIdentity
SELECT OBJECT_ID('dbo.UserStoreAccess','U') ObjectID;

-- AllExposedDateTimeProfiles
SELECT 'DimDate' TableName,'Date' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([Date]) NonNullValues,CONVERT(varchar(40),MIN([Date]),126) MinValue,CONVERT(varchar(40),MAX([Date]),126) MaxValue,SUM(CASE WHEN [Date]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [Date]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[DimDate] WHERE DateKey<>0 AND [Date] IS NOT NULL UNION ALL SELECT 'FactSales' TableName,'Date' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([Date]) NonNullValues,CONVERT(varchar(40),MIN([Date]),126) MinValue,CONVERT(varchar(40),MAX([Date]),126) MaxValue,SUM(CASE WHEN [Date]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [Date]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[FactSales] UNION ALL SELECT 'FactSales' TableName,'SourceProcessedAtUTC' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([SourceProcessedAtUTC]) NonNullValues,CONVERT(varchar(40),MIN([SourceProcessedAtUTC]),126) MinValue,CONVERT(varchar(40),MAX([SourceProcessedAtUTC]),126) MaxValue,SUM(CASE WHEN [SourceProcessedAtUTC]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [SourceProcessedAtUTC]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[FactSales] UNION ALL SELECT 'FactReturns' TableName,'ReturnDate' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([ReturnDate]) NonNullValues,CONVERT(varchar(40),MIN([ReturnDate]),126) MinValue,CONVERT(varchar(40),MAX([ReturnDate]),126) MaxValue,SUM(CASE WHEN [ReturnDate]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [ReturnDate]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[FactReturns] UNION ALL SELECT 'FactReturns' TableName,'SourceProcessedAtUTC' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([SourceProcessedAtUTC]) NonNullValues,CONVERT(varchar(40),MIN([SourceProcessedAtUTC]),126) MinValue,CONVERT(varchar(40),MAX([SourceProcessedAtUTC]),126) MaxValue,SUM(CASE WHEN [SourceProcessedAtUTC]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [SourceProcessedAtUTC]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[FactReturns] UNION ALL SELECT 'DimCustomer' TableName,'SignupDate' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([SignupDate]) NonNullValues,CONVERT(varchar(40),MIN([SignupDate]),126) MinValue,CONVERT(varchar(40),MAX([SignupDate]),126) MaxValue,SUM(CASE WHEN [SignupDate]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [SignupDate]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[DimCustomer] UNION ALL SELECT 'DimCustomer' TableName,'ValidFrom' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([ValidFrom]) NonNullValues,CONVERT(varchar(40),MIN([ValidFrom]),126) MinValue,CONVERT(varchar(40),MAX([ValidFrom]),126) MaxValue,SUM(CASE WHEN [ValidFrom]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [ValidFrom]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[DimCustomer] UNION ALL SELECT 'DimCustomer' TableName,'ValidTo' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([ValidToDisplay]) NonNullValues,CONVERT(varchar(40),MIN([ValidToDisplay]),126) MinValue,CONVERT(varchar(40),MAX([ValidToDisplay]),126) MaxValue,SUM(CASE WHEN [ValidToDisplay]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [ValidToDisplay]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[DimCustomer] UNION ALL SELECT 'DimProduct' TableName,'ValidFrom' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([ValidFrom]) NonNullValues,CONVERT(varchar(40),MIN([ValidFrom]),126) MinValue,CONVERT(varchar(40),MAX([ValidFrom]),126) MaxValue,SUM(CASE WHEN [ValidFrom]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [ValidFrom]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[DimProduct] UNION ALL SELECT 'DimProduct' TableName,'ValidTo' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([ValidToDisplay]) NonNullValues,CONVERT(varchar(40),MIN([ValidToDisplay]),126) MinValue,CONVERT(varchar(40),MAX([ValidToDisplay]),126) MaxValue,SUM(CASE WHEN [ValidToDisplay]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [ValidToDisplay]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[DimProduct] UNION ALL SELECT 'DimPromotion' TableName,'StartDate' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([StartDate]) NonNullValues,CONVERT(varchar(40),MIN([StartDate]),126) MinValue,CONVERT(varchar(40),MAX([StartDate]),126) MaxValue,SUM(CASE WHEN [StartDate]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [StartDate]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[DimPromotion] UNION ALL SELECT 'DimPromotion' TableName,'EndDate' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([EndDate]) NonNullValues,CONVERT(varchar(40),MIN([EndDate]),126) MinValue,CONVERT(varchar(40),MAX([EndDate]),126) MaxValue,SUM(CASE WHEN [EndDate]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [EndDate]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[DimPromotion] UNION ALL SELECT 'DimStore' TableName,'OpeningDate' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([OpeningDate]) NonNullValues,CONVERT(varchar(40),MIN([OpeningDate]),126) MinValue,CONVERT(varchar(40),MAX([OpeningDate]),126) MaxValue,SUM(CASE WHEN [OpeningDate]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [OpeningDate]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[DimStore] UNION ALL SELECT 'FactTargets' TableName,'Month' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([Month]) NonNullValues,CONVERT(varchar(40),MIN([Month]),126) MinValue,CONVERT(varchar(40),MAX([Month]),126) MaxValue,SUM(CASE WHEN [Month]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [Month]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[FactTargets] UNION ALL SELECT 'FactTargets' TableName,'SourceProcessedAtUTC' ColumnName,COUNT_BIG(*) TotalRows,COUNT_BIG([SourceProcessedAtUTC]) NonNullValues,CONVERT(varchar(40),MIN([SourceProcessedAtUTC]),126) MinValue,CONVERT(varchar(40),MAX([SourceProcessedAtUTC]),126) MaxValue,SUM(CASE WHEN [SourceProcessedAtUTC]<CONVERT(datetime2(6),'1899-12-30T00:00:00') OR [SourceProcessedAtUTC]>CONVERT(datetime2(6),'9999-12-31T00:00:00') THEN CONVERT(bigint,1) ELSE 0 END) RangeViolations FROM dbo.[FactTargets];
