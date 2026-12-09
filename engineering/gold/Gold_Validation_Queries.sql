-- Run after Gold_Load_Facts in the same connection; #Expected tables preserve full mapped rows.
-- DimCustomer:SurrogateUniqueness
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [CustomerKey] FROM dbo.[DimCustomer] GROUP BY [CustomerKey] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: DimCustomer:SurrogateUniqueness',1;
-- DimProduct:SurrogateUniqueness
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [ProductKey] FROM dbo.[DimProduct] GROUP BY [ProductKey] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: DimProduct:SurrogateUniqueness',1;
-- DimStore:SurrogateUniqueness
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [StoreKey] FROM dbo.[DimStore] GROUP BY [StoreKey] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: DimStore:SurrogateUniqueness',1;
-- DimPromotion:SurrogateUniqueness
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [PromotionKey] FROM dbo.[DimPromotion] GROUP BY [PromotionKey] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: DimPromotion:SurrogateUniqueness',1;
-- DimDate:SurrogateUniqueness
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [DateKey] FROM dbo.[DimDate] GROUP BY [DateKey] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: DimDate:SurrogateUniqueness',1;
-- FactSales:SurrogateUniqueness
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [SalesKey] FROM dbo.[FactSales] GROUP BY [SalesKey] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: FactSales:SurrogateUniqueness',1;
-- FactReturns:SurrogateUniqueness
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [ReturnKey] FROM dbo.[FactReturns] GROUP BY [ReturnKey] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: FactReturns:SurrogateUniqueness',1;
-- FactTargets:SurrogateUniqueness
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [TargetKey] FROM dbo.[FactTargets] GROUP BY [TargetKey] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: FactTargets:SurrogateUniqueness',1;
-- DimCustomer:CurrentBusinessKeys
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [CustomerID] FROM dbo.[DimCustomer] WHERE MemberType='BUSINESS' AND IsCurrent=1 GROUP BY [CustomerID] HAVING COUNT_BIG(*)<>1)q)<>0 THROW 51020,'Validation failed: DimCustomer:CurrentBusinessKeys',1;
-- DimCustomer:CurrentAttributes
IF (SELECT COUNT_BIG(*) AS Violations FROM [LH_Silver].[dbo].[silver_customers] s LEFT JOIN dbo.[DimCustomer] d ON s.[CustomerID]=d.[CustomerID] AND d.MemberType='BUSINESS' AND d.IsCurrent=1 WHERE d.[CustomerKey] IS NULL OR EXISTS (SELECT d.[CustomerName],d.[Gender],d.[Age],d.[City],d.[State],d.[Country],d.[SignupDate],d.[Segment] EXCEPT SELECT s.[CustomerName],s.[Gender],s.[Age],s.[City],s.[State],s.[Country],s.[SignupDate],s.[Segment]))<>0 THROW 51020,'Validation failed: DimCustomer:CurrentAttributes',1;
-- DimCustomer:PresentationDerivation
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[DimCustomer] d WHERE d.ValidToDisplay IS NULL OR d.ValidToSourceText IS NULL OR d.ValidToDisplay<>CASE WHEN d.ValidTo=CONVERT(datetime2(6),'9999-12-31T23:59:59.999999') THEN CONVERT(datetime2(6),'9999-12-31T00:00:00') ELSE d.ValidTo END OR CONVERT(varbinary(40),d.ValidToSourceText)<>CONVERT(varbinary(40),CONVERT(char(19),d.ValidTo,126)+'.'+RIGHT('000000'+CONVERT(varchar(6),DATEPART(microsecond,d.ValidTo)),6)))<>0 THROW 51020,'Validation failed: DimCustomer:PresentationDerivation',1;
-- DimCustomer:PresentationRange
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[DimCustomer] WHERE ValidToDisplay<CONVERT(datetime2(6),'1899-12-30') OR ValidToDisplay>CONVERT(datetime2(6),'9999-12-31T00:00:00'))<>0 THROW 51020,'Validation failed: DimCustomer:PresentationRange',1;
-- DimCustomer:Intervals
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[DimCustomer] a JOIN dbo.[DimCustomer] b ON a.[CustomerID]=b.[CustomerID] AND a.[CustomerKey]<b.[CustomerKey] AND a.ValidFrom<b.ValidTo AND b.ValidFrom<a.ValidTo WHERE a.MemberType='BUSINESS' AND b.MemberType='BUSINESS')<>0 THROW 51020,'Validation failed: DimCustomer:Intervals',1;
-- DimCustomer:IntervalOrder
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[DimCustomer] WHERE ValidFrom>=ValidTo)<>0 THROW 51020,'Validation failed: DimCustomer:IntervalOrder',1;
-- DimProduct:CurrentBusinessKeys
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [ProductID] FROM dbo.[DimProduct] WHERE MemberType='BUSINESS' AND IsCurrent=1 GROUP BY [ProductID] HAVING COUNT_BIG(*)<>1)q)<>0 THROW 51020,'Validation failed: DimProduct:CurrentBusinessKeys',1;
-- DimProduct:CurrentAttributes
IF (SELECT COUNT_BIG(*) AS Violations FROM [LH_Silver].[dbo].[silver_products] s LEFT JOIN dbo.[DimProduct] d ON s.[ProductID]=d.[ProductID] AND d.MemberType='BUSINESS' AND d.IsCurrent=1 WHERE d.[ProductKey] IS NULL OR EXISTS (SELECT d.[ProductName],d.[Category],d.[SubCategory],d.[Brand],d.[UnitCost],d.[UnitPrice] EXCEPT SELECT s.[ProductName],s.[Category],s.[SubCategory],s.[Brand],s.[UnitCost],s.[UnitPrice]))<>0 THROW 51020,'Validation failed: DimProduct:CurrentAttributes',1;
-- DimProduct:PresentationDerivation
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[DimProduct] d WHERE d.ValidToDisplay IS NULL OR d.ValidToSourceText IS NULL OR d.ValidToDisplay<>CASE WHEN d.ValidTo=CONVERT(datetime2(6),'9999-12-31T23:59:59.999999') THEN CONVERT(datetime2(6),'9999-12-31T00:00:00') ELSE d.ValidTo END OR CONVERT(varbinary(40),d.ValidToSourceText)<>CONVERT(varbinary(40),CONVERT(char(19),d.ValidTo,126)+'.'+RIGHT('000000'+CONVERT(varchar(6),DATEPART(microsecond,d.ValidTo)),6)))<>0 THROW 51020,'Validation failed: DimProduct:PresentationDerivation',1;
-- DimProduct:PresentationRange
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[DimProduct] WHERE ValidToDisplay<CONVERT(datetime2(6),'1899-12-30') OR ValidToDisplay>CONVERT(datetime2(6),'9999-12-31T00:00:00'))<>0 THROW 51020,'Validation failed: DimProduct:PresentationRange',1;
-- DimProduct:Intervals
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[DimProduct] a JOIN dbo.[DimProduct] b ON a.[ProductID]=b.[ProductID] AND a.[ProductKey]<b.[ProductKey] AND a.ValidFrom<b.ValidTo AND b.ValidFrom<a.ValidTo WHERE a.MemberType='BUSINESS' AND b.MemberType='BUSINESS')<>0 THROW 51020,'Validation failed: DimProduct:Intervals',1;
-- DimProduct:IntervalOrder
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[DimProduct] WHERE ValidFrom>=ValidTo)<>0 THROW 51020,'Validation failed: DimProduct:IntervalOrder',1;
-- DimStore:CurrentBusinessKeys
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [StoreID] FROM dbo.[DimStore] WHERE MemberType='BUSINESS' GROUP BY [StoreID] HAVING COUNT_BIG(*)<>1)q)<>0 THROW 51020,'Validation failed: DimStore:CurrentBusinessKeys',1;
-- DimStore:CurrentAttributes
IF (SELECT COUNT_BIG(*) AS Violations FROM [LH_Silver].[dbo].[silver_stores] s LEFT JOIN dbo.[DimStore] d ON s.[StoreID]=d.[StoreID] AND d.MemberType='BUSINESS' WHERE d.[StoreKey] IS NULL OR EXISTS (SELECT d.[StoreName],d.[City],d.[State],d.[Region],d.[StoreType],d.[OpeningDate] EXCEPT SELECT s.[StoreName],s.[City],s.[State],s.[Region],s.[StoreType],s.[OpeningDate]))<>0 THROW 51020,'Validation failed: DimStore:CurrentAttributes',1;
-- DimPromotion:CurrentBusinessKeys
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [PromotionID] FROM dbo.[DimPromotion] WHERE MemberType='BUSINESS' GROUP BY [PromotionID] HAVING COUNT_BIG(*)<>1)q)<>0 THROW 51020,'Validation failed: DimPromotion:CurrentBusinessKeys',1;
-- DimPromotion:CurrentAttributes
IF (SELECT COUNT_BIG(*) AS Violations FROM [LH_Silver].[dbo].[silver_promotions] s LEFT JOIN dbo.[DimPromotion] d ON s.[PromotionID]=d.[PromotionID] AND d.MemberType='BUSINESS' WHERE d.[PromotionKey] IS NULL OR EXISTS (SELECT d.[PromotionName],d.[PromotionType],d.[StartDate],d.[EndDate],d.[DiscountPercent] EXCEPT SELECT s.[PromotionName],s.[PromotionType],s.[StartDate],s.[EndDate],s.[DiscountPercent]))<>0 THROW 51020,'Validation failed: DimPromotion:CurrentAttributes',1;
-- FactSales:Count
IF (SELECT ABS((SELECT COUNT_BIG(*) FROM dbo.[FactSales])-(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_sales])) AS Violations)<>0 THROW 51020,'Validation failed: FactSales:Count',1;
-- FactSales:Grain
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [SalesID] FROM dbo.[FactSales] GROUP BY [SalesID] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: FactSales:Grain',1;
-- FactSales:ExactMappingMissing
IF (SELECT COUNT_BIG(*) AS Violations FROM #ExpectedSales e LEFT JOIN dbo.[FactSales] g ON e.[SalesID]=g.[SalesID] WHERE g.[SalesID] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:ExactMappingMissing',1;
-- FactSales:ExactMappingExtra
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] g LEFT JOIN #ExpectedSales e ON e.[SalesID]=g.[SalesID] WHERE e.[SalesID] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:ExactMappingExtra',1;
-- FactSales:ExactMappingColumnMismatch
IF (SELECT COUNT_BIG(*) AS Violations FROM #ExpectedSales e JOIN dbo.[FactSales] g ON e.[SalesID]=g.[SalesID] WHERE (CONVERT(varbinary(128),e.[SalesID])<>CONVERT(varbinary(128),g.[SalesID]) OR (CONVERT(varbinary(128),e.[SalesID]) IS NULL AND CONVERT(varbinary(128),g.[SalesID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[SalesID]) IS NOT NULL AND CONVERT(varbinary(128),g.[SalesID]) IS NULL)) OR (e.[Date]<>g.[Date] OR (e.[Date] IS NULL AND g.[Date] IS NOT NULL) OR (e.[Date] IS NOT NULL AND g.[Date] IS NULL)) OR (CONVERT(varbinary(128),e.[CustomerID])<>CONVERT(varbinary(128),g.[CustomerID]) OR (CONVERT(varbinary(128),e.[CustomerID]) IS NULL AND CONVERT(varbinary(128),g.[CustomerID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[CustomerID]) IS NOT NULL AND CONVERT(varbinary(128),g.[CustomerID]) IS NULL)) OR (CONVERT(varbinary(128),e.[ProductID])<>CONVERT(varbinary(128),g.[ProductID]) OR (CONVERT(varbinary(128),e.[ProductID]) IS NULL AND CONVERT(varbinary(128),g.[ProductID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[ProductID]) IS NOT NULL AND CONVERT(varbinary(128),g.[ProductID]) IS NULL)) OR (CONVERT(varbinary(128),e.[StoreID])<>CONVERT(varbinary(128),g.[StoreID]) OR (CONVERT(varbinary(128),e.[StoreID]) IS NULL AND CONVERT(varbinary(128),g.[StoreID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[StoreID]) IS NOT NULL AND CONVERT(varbinary(128),g.[StoreID]) IS NULL)) OR (CONVERT(varbinary(128),e.[PromotionID])<>CONVERT(varbinary(128),g.[PromotionID]) OR (CONVERT(varbinary(128),e.[PromotionID]) IS NULL AND CONVERT(varbinary(128),g.[PromotionID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[PromotionID]) IS NOT NULL AND CONVERT(varbinary(128),g.[PromotionID]) IS NULL)) OR (e.[Quantity]<>g.[Quantity] OR (e.[Quantity] IS NULL AND g.[Quantity] IS NOT NULL) OR (e.[Quantity] IS NOT NULL AND g.[Quantity] IS NULL)) OR (e.[UnitPrice]<>g.[UnitPrice] OR (e.[UnitPrice] IS NULL AND g.[UnitPrice] IS NOT NULL) OR (e.[UnitPrice] IS NOT NULL AND g.[UnitPrice] IS NULL)) OR (e.[Discount]<>g.[Discount] OR (e.[Discount] IS NULL AND g.[Discount] IS NOT NULL) OR (e.[Discount] IS NOT NULL AND g.[Discount] IS NULL)) OR (e.[SalesAmount]<>g.[SalesAmount] OR (e.[SalesAmount] IS NULL AND g.[SalesAmount] IS NOT NULL) OR (e.[SalesAmount] IS NOT NULL AND g.[SalesAmount] IS NULL)) OR (e.[CostAmount]<>g.[CostAmount] OR (e.[CostAmount] IS NULL AND g.[CostAmount] IS NOT NULL) OR (e.[CostAmount] IS NOT NULL AND g.[CostAmount] IS NULL)) OR (e.[CustomerKey]<>g.[CustomerKey] OR (e.[CustomerKey] IS NULL AND g.[CustomerKey] IS NOT NULL) OR (e.[CustomerKey] IS NOT NULL AND g.[CustomerKey] IS NULL)) OR (e.[ProductKey]<>g.[ProductKey] OR (e.[ProductKey] IS NULL AND g.[ProductKey] IS NOT NULL) OR (e.[ProductKey] IS NOT NULL AND g.[ProductKey] IS NULL)) OR (e.[StoreKey]<>g.[StoreKey] OR (e.[StoreKey] IS NULL AND g.[StoreKey] IS NOT NULL) OR (e.[StoreKey] IS NOT NULL AND g.[StoreKey] IS NULL)) OR (e.[PromotionKey]<>g.[PromotionKey] OR (e.[PromotionKey] IS NULL AND g.[PromotionKey] IS NOT NULL) OR (e.[PromotionKey] IS NOT NULL AND g.[PromotionKey] IS NULL)) OR (e.[DateKey]<>g.[DateKey] OR (e.[DateKey] IS NULL AND g.[DateKey] IS NOT NULL) OR (e.[DateKey] IS NOT NULL AND g.[DateKey] IS NULL)) OR (e.[CustomerBaselineAttributed]<>g.[CustomerBaselineAttributed] OR (e.[CustomerBaselineAttributed] IS NULL AND g.[CustomerBaselineAttributed] IS NOT NULL) OR (e.[CustomerBaselineAttributed] IS NOT NULL AND g.[CustomerBaselineAttributed] IS NULL)) OR (e.[ProductBaselineAttributed]<>g.[ProductBaselineAttributed] OR (e.[ProductBaselineAttributed] IS NULL AND g.[ProductBaselineAttributed] IS NOT NULL) OR (e.[ProductBaselineAttributed] IS NOT NULL AND g.[ProductBaselineAttributed] IS NULL)) OR (CONVERT(varbinary(2048),e.[SourceWarningCodesJson])<>CONVERT(varbinary(2048),g.[SourceWarningCodesJson]) OR (CONVERT(varbinary(2048),e.[SourceWarningCodesJson]) IS NULL AND CONVERT(varbinary(2048),g.[SourceWarningCodesJson]) IS NOT NULL) OR (CONVERT(varbinary(2048),e.[SourceWarningCodesJson]) IS NOT NULL AND CONVERT(varbinary(2048),g.[SourceWarningCodesJson]) IS NULL)) OR (CONVERT(varbinary(64),e.[SourceRecordID])<>CONVERT(varbinary(64),g.[SourceRecordID]) OR (CONVERT(varbinary(64),e.[SourceRecordID]) IS NULL AND CONVERT(varbinary(64),g.[SourceRecordID]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[SourceRecordID]) IS NOT NULL AND CONVERT(varbinary(64),g.[SourceRecordID]) IS NULL)) OR (CONVERT(varbinary(64),e.[SourceRecordHash])<>CONVERT(varbinary(64),g.[SourceRecordHash]) OR (CONVERT(varbinary(64),e.[SourceRecordHash]) IS NULL AND CONVERT(varbinary(64),g.[SourceRecordHash]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[SourceRecordHash]) IS NOT NULL AND CONVERT(varbinary(64),g.[SourceRecordHash]) IS NULL)) OR (CONVERT(varbinary(64),e.[SilverBatchID])<>CONVERT(varbinary(64),g.[SilverBatchID]) OR (CONVERT(varbinary(64),e.[SilverBatchID]) IS NULL AND CONVERT(varbinary(64),g.[SilverBatchID]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[SilverBatchID]) IS NOT NULL AND CONVERT(varbinary(64),g.[SilverBatchID]) IS NULL)) OR (e.[BronzeDeltaVersion]<>g.[BronzeDeltaVersion] OR (e.[BronzeDeltaVersion] IS NULL AND g.[BronzeDeltaVersion] IS NOT NULL) OR (e.[BronzeDeltaVersion] IS NOT NULL AND g.[BronzeDeltaVersion] IS NULL)) OR (e.[SilverDeltaVersion]<>g.[SilverDeltaVersion] OR (e.[SilverDeltaVersion] IS NULL AND g.[SilverDeltaVersion] IS NOT NULL) OR (e.[SilverDeltaVersion] IS NOT NULL AND g.[SilverDeltaVersion] IS NULL)) OR (CONVERT(varbinary(256),e.[SourceRuleVersion])<>CONVERT(varbinary(256),g.[SourceRuleVersion]) OR (CONVERT(varbinary(256),e.[SourceRuleVersion]) IS NULL AND CONVERT(varbinary(256),g.[SourceRuleVersion]) IS NOT NULL) OR (CONVERT(varbinary(256),e.[SourceRuleVersion]) IS NOT NULL AND CONVERT(varbinary(256),g.[SourceRuleVersion]) IS NULL)) OR (e.[SourceProcessedAtUTC]<>g.[SourceProcessedAtUTC] OR (e.[SourceProcessedAtUTC] IS NULL AND g.[SourceProcessedAtUTC] IS NOT NULL) OR (e.[SourceProcessedAtUTC] IS NOT NULL AND g.[SourceProcessedAtUTC] IS NULL)) OR (CONVERT(varbinary(64),e.[GoldBatchID])<>CONVERT(varbinary(64),g.[GoldBatchID]) OR (CONVERT(varbinary(64),e.[GoldBatchID]) IS NULL AND CONVERT(varbinary(64),g.[GoldBatchID]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[GoldBatchID]) IS NOT NULL AND CONVERT(varbinary(64),g.[GoldBatchID]) IS NULL)) OR (e.[PromotionPeriodWarning]<>g.[PromotionPeriodWarning] OR (e.[PromotionPeriodWarning] IS NULL AND g.[PromotionPeriodWarning] IS NOT NULL) OR (e.[PromotionPeriodWarning] IS NOT NULL AND g.[PromotionPeriodWarning] IS NULL)) OR (e.[PromotionDiscountWarning]<>g.[PromotionDiscountWarning] OR (e.[PromotionDiscountWarning] IS NULL AND g.[PromotionDiscountWarning] IS NOT NULL) OR (e.[PromotionDiscountWarning] IS NOT NULL AND g.[PromotionDiscountWarning] IS NULL)) OR (e.[OtherSourceWarning]<>g.[OtherSourceWarning] OR (e.[OtherSourceWarning] IS NULL AND g.[OtherSourceWarning] IS NOT NULL) OR (e.[OtherSourceWarning] IS NOT NULL AND g.[OtherSourceWarning] IS NULL)))<>0 THROW 51020,'Validation failed: FactSales:ExactMappingColumnMismatch',1;
-- FactSales:Required:SalesKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [SalesKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:SalesKey',1;
-- FactSales:Required:SalesID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [SalesID] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:SalesID',1;
-- FactSales:Required:Date
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [Date] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:Date',1;
-- FactSales:Required:CustomerID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [CustomerID] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:CustomerID',1;
-- FactSales:Required:ProductID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [ProductID] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:ProductID',1;
-- FactSales:Required:StoreID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [StoreID] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:StoreID',1;
-- FactSales:Required:Quantity
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [Quantity] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:Quantity',1;
-- FactSales:Required:UnitPrice
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [UnitPrice] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:UnitPrice',1;
-- FactSales:Required:Discount
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [Discount] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:Discount',1;
-- FactSales:Required:SalesAmount
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [SalesAmount] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:SalesAmount',1;
-- FactSales:Required:CostAmount
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [CostAmount] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:CostAmount',1;
-- FactSales:Required:CustomerKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [CustomerKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:CustomerKey',1;
-- FactSales:FK:CustomerKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] f LEFT JOIN dbo.[DimCustomer] d ON f.[CustomerKey]=d.[CustomerKey] WHERE d.[CustomerKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:FK:CustomerKey',1;
-- FactSales:Required:ProductKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [ProductKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:ProductKey',1;
-- FactSales:FK:ProductKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] f LEFT JOIN dbo.[DimProduct] d ON f.[ProductKey]=d.[ProductKey] WHERE d.[ProductKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:FK:ProductKey',1;
-- FactSales:Required:StoreKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [StoreKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:StoreKey',1;
-- FactSales:FK:StoreKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] f LEFT JOIN dbo.[DimStore] d ON f.[StoreKey]=d.[StoreKey] WHERE d.[StoreKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:FK:StoreKey',1;
-- FactSales:Required:PromotionKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [PromotionKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:PromotionKey',1;
-- FactSales:FK:PromotionKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] f LEFT JOIN dbo.[DimPromotion] d ON f.[PromotionKey]=d.[PromotionKey] WHERE d.[PromotionKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:FK:PromotionKey',1;
-- FactSales:Required:DateKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [DateKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:DateKey',1;
-- FactSales:FK:DateKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] f LEFT JOIN dbo.[DimDate] d ON f.[DateKey]=d.[DateKey] WHERE d.[DateKey] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:FK:DateKey',1;
-- FactSales:Required:CustomerBaselineAttributed
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [CustomerBaselineAttributed] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:CustomerBaselineAttributed',1;
-- FactSales:Required:ProductBaselineAttributed
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [ProductBaselineAttributed] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:ProductBaselineAttributed',1;
-- FactSales:Required:SourceWarningCodesJson
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [SourceWarningCodesJson] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:SourceWarningCodesJson',1;
-- FactSales:Required:SourceRecordID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [SourceRecordID] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:SourceRecordID',1;
-- FactSales:Required:SourceRecordHash
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [SourceRecordHash] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:SourceRecordHash',1;
-- FactSales:Required:SilverBatchID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [SilverBatchID] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:SilverBatchID',1;
-- FactSales:Required:BronzeDeltaVersion
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [BronzeDeltaVersion] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:BronzeDeltaVersion',1;
-- FactSales:Required:SilverDeltaVersion
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [SilverDeltaVersion] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:SilverDeltaVersion',1;
-- FactSales:Required:SourceRuleVersion
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [SourceRuleVersion] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:SourceRuleVersion',1;
-- FactSales:Required:SourceProcessedAtUTC
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [SourceProcessedAtUTC] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:SourceProcessedAtUTC',1;
-- FactSales:Required:GoldBatchID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [GoldBatchID] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:GoldBatchID',1;
-- FactSales:Required:PromotionPeriodWarning
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [PromotionPeriodWarning] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:PromotionPeriodWarning',1;
-- FactSales:Required:PromotionDiscountWarning
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [PromotionDiscountWarning] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:PromotionDiscountWarning',1;
-- FactSales:Required:OtherSourceWarning
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactSales] WHERE [OtherSourceWarning] IS NULL)<>0 THROW 51020,'Validation failed: FactSales:Required:OtherSourceWarning',1;
-- FactReturns:Count
IF (SELECT ABS((SELECT COUNT_BIG(*) FROM dbo.[FactReturns])-(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_returns])) AS Violations)<>0 THROW 51020,'Validation failed: FactReturns:Count',1;
-- FactReturns:Grain
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [ReturnID] FROM dbo.[FactReturns] GROUP BY [ReturnID] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: FactReturns:Grain',1;
-- FactReturns:ExactMappingMissing
IF (SELECT COUNT_BIG(*) AS Violations FROM #ExpectedReturns e LEFT JOIN dbo.[FactReturns] g ON e.[ReturnID]=g.[ReturnID] WHERE g.[ReturnID] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:ExactMappingMissing',1;
-- FactReturns:ExactMappingExtra
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] g LEFT JOIN #ExpectedReturns e ON e.[ReturnID]=g.[ReturnID] WHERE e.[ReturnID] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:ExactMappingExtra',1;
-- FactReturns:ExactMappingColumnMismatch
IF (SELECT COUNT_BIG(*) AS Violations FROM #ExpectedReturns e JOIN dbo.[FactReturns] g ON e.[ReturnID]=g.[ReturnID] WHERE (CONVERT(varbinary(128),e.[ReturnID])<>CONVERT(varbinary(128),g.[ReturnID]) OR (CONVERT(varbinary(128),e.[ReturnID]) IS NULL AND CONVERT(varbinary(128),g.[ReturnID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[ReturnID]) IS NOT NULL AND CONVERT(varbinary(128),g.[ReturnID]) IS NULL)) OR (CONVERT(varbinary(128),e.[SalesID])<>CONVERT(varbinary(128),g.[SalesID]) OR (CONVERT(varbinary(128),e.[SalesID]) IS NULL AND CONVERT(varbinary(128),g.[SalesID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[SalesID]) IS NOT NULL AND CONVERT(varbinary(128),g.[SalesID]) IS NULL)) OR (e.[ReturnDate]<>g.[ReturnDate] OR (e.[ReturnDate] IS NULL AND g.[ReturnDate] IS NOT NULL) OR (e.[ReturnDate] IS NOT NULL AND g.[ReturnDate] IS NULL)) OR (CONVERT(varbinary(128),e.[CustomerID])<>CONVERT(varbinary(128),g.[CustomerID]) OR (CONVERT(varbinary(128),e.[CustomerID]) IS NULL AND CONVERT(varbinary(128),g.[CustomerID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[CustomerID]) IS NOT NULL AND CONVERT(varbinary(128),g.[CustomerID]) IS NULL)) OR (CONVERT(varbinary(128),e.[ProductID])<>CONVERT(varbinary(128),g.[ProductID]) OR (CONVERT(varbinary(128),e.[ProductID]) IS NULL AND CONVERT(varbinary(128),g.[ProductID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[ProductID]) IS NOT NULL AND CONVERT(varbinary(128),g.[ProductID]) IS NULL)) OR (e.[ReturnQuantity]<>g.[ReturnQuantity] OR (e.[ReturnQuantity] IS NULL AND g.[ReturnQuantity] IS NOT NULL) OR (e.[ReturnQuantity] IS NOT NULL AND g.[ReturnQuantity] IS NULL)) OR (CONVERT(varbinary(512),e.[ReturnReason])<>CONVERT(varbinary(512),g.[ReturnReason]) OR (CONVERT(varbinary(512),e.[ReturnReason]) IS NULL AND CONVERT(varbinary(512),g.[ReturnReason]) IS NOT NULL) OR (CONVERT(varbinary(512),e.[ReturnReason]) IS NOT NULL AND CONVERT(varbinary(512),g.[ReturnReason]) IS NULL)) OR (e.[RefundAmount]<>g.[RefundAmount] OR (e.[RefundAmount] IS NULL AND g.[RefundAmount] IS NOT NULL) OR (e.[RefundAmount] IS NOT NULL AND g.[RefundAmount] IS NULL)) OR (CONVERT(varbinary(128),e.[StoreID])<>CONVERT(varbinary(128),g.[StoreID]) OR (CONVERT(varbinary(128),e.[StoreID]) IS NULL AND CONVERT(varbinary(128),g.[StoreID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[StoreID]) IS NOT NULL AND CONVERT(varbinary(128),g.[StoreID]) IS NULL)) OR (e.[CustomerKey]<>g.[CustomerKey] OR (e.[CustomerKey] IS NULL AND g.[CustomerKey] IS NOT NULL) OR (e.[CustomerKey] IS NOT NULL AND g.[CustomerKey] IS NULL)) OR (e.[ProductKey]<>g.[ProductKey] OR (e.[ProductKey] IS NULL AND g.[ProductKey] IS NOT NULL) OR (e.[ProductKey] IS NOT NULL AND g.[ProductKey] IS NULL)) OR (e.[StoreKey]<>g.[StoreKey] OR (e.[StoreKey] IS NULL AND g.[StoreKey] IS NOT NULL) OR (e.[StoreKey] IS NOT NULL AND g.[StoreKey] IS NULL)) OR (e.[ReturnDateKey]<>g.[ReturnDateKey] OR (e.[ReturnDateKey] IS NULL AND g.[ReturnDateKey] IS NOT NULL) OR (e.[ReturnDateKey] IS NOT NULL AND g.[ReturnDateKey] IS NULL)) OR (e.[CustomerBaselineAttributed]<>g.[CustomerBaselineAttributed] OR (e.[CustomerBaselineAttributed] IS NULL AND g.[CustomerBaselineAttributed] IS NOT NULL) OR (e.[CustomerBaselineAttributed] IS NOT NULL AND g.[CustomerBaselineAttributed] IS NULL)) OR (e.[ProductBaselineAttributed]<>g.[ProductBaselineAttributed] OR (e.[ProductBaselineAttributed] IS NULL AND g.[ProductBaselineAttributed] IS NOT NULL) OR (e.[ProductBaselineAttributed] IS NOT NULL AND g.[ProductBaselineAttributed] IS NULL)) OR (CONVERT(varbinary(2048),e.[SourceWarningCodesJson])<>CONVERT(varbinary(2048),g.[SourceWarningCodesJson]) OR (CONVERT(varbinary(2048),e.[SourceWarningCodesJson]) IS NULL AND CONVERT(varbinary(2048),g.[SourceWarningCodesJson]) IS NOT NULL) OR (CONVERT(varbinary(2048),e.[SourceWarningCodesJson]) IS NOT NULL AND CONVERT(varbinary(2048),g.[SourceWarningCodesJson]) IS NULL)) OR (CONVERT(varbinary(64),e.[SourceRecordID])<>CONVERT(varbinary(64),g.[SourceRecordID]) OR (CONVERT(varbinary(64),e.[SourceRecordID]) IS NULL AND CONVERT(varbinary(64),g.[SourceRecordID]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[SourceRecordID]) IS NOT NULL AND CONVERT(varbinary(64),g.[SourceRecordID]) IS NULL)) OR (CONVERT(varbinary(64),e.[SourceRecordHash])<>CONVERT(varbinary(64),g.[SourceRecordHash]) OR (CONVERT(varbinary(64),e.[SourceRecordHash]) IS NULL AND CONVERT(varbinary(64),g.[SourceRecordHash]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[SourceRecordHash]) IS NOT NULL AND CONVERT(varbinary(64),g.[SourceRecordHash]) IS NULL)) OR (CONVERT(varbinary(64),e.[SilverBatchID])<>CONVERT(varbinary(64),g.[SilverBatchID]) OR (CONVERT(varbinary(64),e.[SilverBatchID]) IS NULL AND CONVERT(varbinary(64),g.[SilverBatchID]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[SilverBatchID]) IS NOT NULL AND CONVERT(varbinary(64),g.[SilverBatchID]) IS NULL)) OR (e.[BronzeDeltaVersion]<>g.[BronzeDeltaVersion] OR (e.[BronzeDeltaVersion] IS NULL AND g.[BronzeDeltaVersion] IS NOT NULL) OR (e.[BronzeDeltaVersion] IS NOT NULL AND g.[BronzeDeltaVersion] IS NULL)) OR (e.[SilverDeltaVersion]<>g.[SilverDeltaVersion] OR (e.[SilverDeltaVersion] IS NULL AND g.[SilverDeltaVersion] IS NOT NULL) OR (e.[SilverDeltaVersion] IS NOT NULL AND g.[SilverDeltaVersion] IS NULL)) OR (CONVERT(varbinary(256),e.[SourceRuleVersion])<>CONVERT(varbinary(256),g.[SourceRuleVersion]) OR (CONVERT(varbinary(256),e.[SourceRuleVersion]) IS NULL AND CONVERT(varbinary(256),g.[SourceRuleVersion]) IS NOT NULL) OR (CONVERT(varbinary(256),e.[SourceRuleVersion]) IS NOT NULL AND CONVERT(varbinary(256),g.[SourceRuleVersion]) IS NULL)) OR (e.[SourceProcessedAtUTC]<>g.[SourceProcessedAtUTC] OR (e.[SourceProcessedAtUTC] IS NULL AND g.[SourceProcessedAtUTC] IS NOT NULL) OR (e.[SourceProcessedAtUTC] IS NOT NULL AND g.[SourceProcessedAtUTC] IS NULL)) OR (CONVERT(varbinary(64),e.[GoldBatchID])<>CONVERT(varbinary(64),g.[GoldBatchID]) OR (CONVERT(varbinary(64),e.[GoldBatchID]) IS NULL AND CONVERT(varbinary(64),g.[GoldBatchID]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[GoldBatchID]) IS NOT NULL AND CONVERT(varbinary(64),g.[GoldBatchID]) IS NULL)))<>0 THROW 51020,'Validation failed: FactReturns:ExactMappingColumnMismatch',1;
-- FactReturns:Required:ReturnKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [ReturnKey] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:ReturnKey',1;
-- FactReturns:Required:ReturnID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [ReturnID] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:ReturnID',1;
-- FactReturns:Required:SalesID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [SalesID] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:SalesID',1;
-- FactReturns:Required:ReturnDate
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [ReturnDate] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:ReturnDate',1;
-- FactReturns:Required:CustomerID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [CustomerID] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:CustomerID',1;
-- FactReturns:Required:ProductID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [ProductID] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:ProductID',1;
-- FactReturns:Required:ReturnQuantity
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [ReturnQuantity] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:ReturnQuantity',1;
-- FactReturns:Required:RefundAmount
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [RefundAmount] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:RefundAmount',1;
-- FactReturns:Required:StoreID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [StoreID] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:StoreID',1;
-- FactReturns:Required:CustomerKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [CustomerKey] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:CustomerKey',1;
-- FactReturns:FK:CustomerKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] f LEFT JOIN dbo.[DimCustomer] d ON f.[CustomerKey]=d.[CustomerKey] WHERE d.[CustomerKey] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:FK:CustomerKey',1;
-- FactReturns:Required:ProductKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [ProductKey] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:ProductKey',1;
-- FactReturns:FK:ProductKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] f LEFT JOIN dbo.[DimProduct] d ON f.[ProductKey]=d.[ProductKey] WHERE d.[ProductKey] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:FK:ProductKey',1;
-- FactReturns:Required:StoreKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [StoreKey] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:StoreKey',1;
-- FactReturns:FK:StoreKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] f LEFT JOIN dbo.[DimStore] d ON f.[StoreKey]=d.[StoreKey] WHERE d.[StoreKey] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:FK:StoreKey',1;
-- FactReturns:Required:ReturnDateKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [ReturnDateKey] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:ReturnDateKey',1;
-- FactReturns:FK:ReturnDateKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] f LEFT JOIN dbo.[DimDate] d ON f.[ReturnDateKey]=d.[DateKey] WHERE d.[DateKey] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:FK:ReturnDateKey',1;
-- FactReturns:Required:CustomerBaselineAttributed
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [CustomerBaselineAttributed] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:CustomerBaselineAttributed',1;
-- FactReturns:Required:ProductBaselineAttributed
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [ProductBaselineAttributed] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:ProductBaselineAttributed',1;
-- FactReturns:Required:SourceWarningCodesJson
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [SourceWarningCodesJson] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:SourceWarningCodesJson',1;
-- FactReturns:Required:SourceRecordID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [SourceRecordID] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:SourceRecordID',1;
-- FactReturns:Required:SourceRecordHash
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [SourceRecordHash] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:SourceRecordHash',1;
-- FactReturns:Required:SilverBatchID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [SilverBatchID] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:SilverBatchID',1;
-- FactReturns:Required:BronzeDeltaVersion
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [BronzeDeltaVersion] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:BronzeDeltaVersion',1;
-- FactReturns:Required:SilverDeltaVersion
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [SilverDeltaVersion] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:SilverDeltaVersion',1;
-- FactReturns:Required:SourceRuleVersion
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [SourceRuleVersion] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:SourceRuleVersion',1;
-- FactReturns:Required:SourceProcessedAtUTC
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [SourceProcessedAtUTC] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:SourceProcessedAtUTC',1;
-- FactReturns:Required:GoldBatchID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactReturns] WHERE [GoldBatchID] IS NULL)<>0 THROW 51020,'Validation failed: FactReturns:Required:GoldBatchID',1;
-- FactTargets:Count
IF (SELECT ABS((SELECT COUNT_BIG(*) FROM dbo.[FactTargets])-(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_targets])) AS Violations)<>0 THROW 51020,'Validation failed: FactTargets:Count',1;
-- FactTargets:Grain
IF (SELECT COUNT_BIG(*) AS Violations FROM (SELECT [Month],[StoreID] FROM dbo.[FactTargets] GROUP BY [Month],[StoreID] HAVING COUNT_BIG(*)>1)q)<>0 THROW 51020,'Validation failed: FactTargets:Grain',1;
-- FactTargets:ExactMappingMissing
IF (SELECT COUNT_BIG(*) AS Violations FROM #ExpectedTargets e LEFT JOIN dbo.[FactTargets] g ON e.[Month]=g.[Month] AND e.[StoreID]=g.[StoreID] WHERE g.[Month] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:ExactMappingMissing',1;
-- FactTargets:ExactMappingExtra
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] g LEFT JOIN #ExpectedTargets e ON e.[Month]=g.[Month] AND e.[StoreID]=g.[StoreID] WHERE e.[Month] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:ExactMappingExtra',1;
-- FactTargets:ExactMappingColumnMismatch
IF (SELECT COUNT_BIG(*) AS Violations FROM #ExpectedTargets e JOIN dbo.[FactTargets] g ON e.[Month]=g.[Month] AND e.[StoreID]=g.[StoreID] WHERE (e.[Month]<>g.[Month] OR (e.[Month] IS NULL AND g.[Month] IS NOT NULL) OR (e.[Month] IS NOT NULL AND g.[Month] IS NULL)) OR (CONVERT(varbinary(128),e.[StoreID])<>CONVERT(varbinary(128),g.[StoreID]) OR (CONVERT(varbinary(128),e.[StoreID]) IS NULL AND CONVERT(varbinary(128),g.[StoreID]) IS NOT NULL) OR (CONVERT(varbinary(128),e.[StoreID]) IS NOT NULL AND CONVERT(varbinary(128),g.[StoreID]) IS NULL)) OR (e.[SalesTarget]<>g.[SalesTarget] OR (e.[SalesTarget] IS NULL AND g.[SalesTarget] IS NOT NULL) OR (e.[SalesTarget] IS NOT NULL AND g.[SalesTarget] IS NULL)) OR (e.[ProfitTarget]<>g.[ProfitTarget] OR (e.[ProfitTarget] IS NULL AND g.[ProfitTarget] IS NOT NULL) OR (e.[ProfitTarget] IS NOT NULL AND g.[ProfitTarget] IS NULL)) OR (e.[CustomerTarget]<>g.[CustomerTarget] OR (e.[CustomerTarget] IS NULL AND g.[CustomerTarget] IS NOT NULL) OR (e.[CustomerTarget] IS NOT NULL AND g.[CustomerTarget] IS NULL)) OR (e.[StoreKey]<>g.[StoreKey] OR (e.[StoreKey] IS NULL AND g.[StoreKey] IS NOT NULL) OR (e.[StoreKey] IS NOT NULL AND g.[StoreKey] IS NULL)) OR (e.[MonthDateKey]<>g.[MonthDateKey] OR (e.[MonthDateKey] IS NULL AND g.[MonthDateKey] IS NOT NULL) OR (e.[MonthDateKey] IS NOT NULL AND g.[MonthDateKey] IS NULL)) OR (CONVERT(varbinary(2048),e.[SourceWarningCodesJson])<>CONVERT(varbinary(2048),g.[SourceWarningCodesJson]) OR (CONVERT(varbinary(2048),e.[SourceWarningCodesJson]) IS NULL AND CONVERT(varbinary(2048),g.[SourceWarningCodesJson]) IS NOT NULL) OR (CONVERT(varbinary(2048),e.[SourceWarningCodesJson]) IS NOT NULL AND CONVERT(varbinary(2048),g.[SourceWarningCodesJson]) IS NULL)) OR (CONVERT(varbinary(64),e.[SourceRecordID])<>CONVERT(varbinary(64),g.[SourceRecordID]) OR (CONVERT(varbinary(64),e.[SourceRecordID]) IS NULL AND CONVERT(varbinary(64),g.[SourceRecordID]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[SourceRecordID]) IS NOT NULL AND CONVERT(varbinary(64),g.[SourceRecordID]) IS NULL)) OR (CONVERT(varbinary(64),e.[SourceRecordHash])<>CONVERT(varbinary(64),g.[SourceRecordHash]) OR (CONVERT(varbinary(64),e.[SourceRecordHash]) IS NULL AND CONVERT(varbinary(64),g.[SourceRecordHash]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[SourceRecordHash]) IS NOT NULL AND CONVERT(varbinary(64),g.[SourceRecordHash]) IS NULL)) OR (CONVERT(varbinary(64),e.[SilverBatchID])<>CONVERT(varbinary(64),g.[SilverBatchID]) OR (CONVERT(varbinary(64),e.[SilverBatchID]) IS NULL AND CONVERT(varbinary(64),g.[SilverBatchID]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[SilverBatchID]) IS NOT NULL AND CONVERT(varbinary(64),g.[SilverBatchID]) IS NULL)) OR (e.[BronzeDeltaVersion]<>g.[BronzeDeltaVersion] OR (e.[BronzeDeltaVersion] IS NULL AND g.[BronzeDeltaVersion] IS NOT NULL) OR (e.[BronzeDeltaVersion] IS NOT NULL AND g.[BronzeDeltaVersion] IS NULL)) OR (e.[SilverDeltaVersion]<>g.[SilverDeltaVersion] OR (e.[SilverDeltaVersion] IS NULL AND g.[SilverDeltaVersion] IS NOT NULL) OR (e.[SilverDeltaVersion] IS NOT NULL AND g.[SilverDeltaVersion] IS NULL)) OR (CONVERT(varbinary(256),e.[SourceRuleVersion])<>CONVERT(varbinary(256),g.[SourceRuleVersion]) OR (CONVERT(varbinary(256),e.[SourceRuleVersion]) IS NULL AND CONVERT(varbinary(256),g.[SourceRuleVersion]) IS NOT NULL) OR (CONVERT(varbinary(256),e.[SourceRuleVersion]) IS NOT NULL AND CONVERT(varbinary(256),g.[SourceRuleVersion]) IS NULL)) OR (e.[SourceProcessedAtUTC]<>g.[SourceProcessedAtUTC] OR (e.[SourceProcessedAtUTC] IS NULL AND g.[SourceProcessedAtUTC] IS NOT NULL) OR (e.[SourceProcessedAtUTC] IS NOT NULL AND g.[SourceProcessedAtUTC] IS NULL)) OR (CONVERT(varbinary(64),e.[GoldBatchID])<>CONVERT(varbinary(64),g.[GoldBatchID]) OR (CONVERT(varbinary(64),e.[GoldBatchID]) IS NULL AND CONVERT(varbinary(64),g.[GoldBatchID]) IS NOT NULL) OR (CONVERT(varbinary(64),e.[GoldBatchID]) IS NOT NULL AND CONVERT(varbinary(64),g.[GoldBatchID]) IS NULL)))<>0 THROW 51020,'Validation failed: FactTargets:ExactMappingColumnMismatch',1;
-- FactTargets:Required:TargetKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [TargetKey] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:TargetKey',1;
-- FactTargets:Required:Month
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [Month] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:Month',1;
-- FactTargets:Required:StoreID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [StoreID] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:StoreID',1;
-- FactTargets:Required:SalesTarget
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [SalesTarget] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:SalesTarget',1;
-- FactTargets:Required:ProfitTarget
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [ProfitTarget] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:ProfitTarget',1;
-- FactTargets:Required:CustomerTarget
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [CustomerTarget] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:CustomerTarget',1;
-- FactTargets:Required:StoreKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [StoreKey] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:StoreKey',1;
-- FactTargets:FK:StoreKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] f LEFT JOIN dbo.[DimStore] d ON f.[StoreKey]=d.[StoreKey] WHERE d.[StoreKey] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:FK:StoreKey',1;
-- FactTargets:Required:MonthDateKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [MonthDateKey] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:MonthDateKey',1;
-- FactTargets:FK:MonthDateKey
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] f LEFT JOIN dbo.[DimDate] d ON f.[MonthDateKey]=d.[DateKey] WHERE d.[DateKey] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:FK:MonthDateKey',1;
-- FactTargets:Required:SourceWarningCodesJson
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [SourceWarningCodesJson] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:SourceWarningCodesJson',1;
-- FactTargets:Required:SourceRecordID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [SourceRecordID] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:SourceRecordID',1;
-- FactTargets:Required:SourceRecordHash
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [SourceRecordHash] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:SourceRecordHash',1;
-- FactTargets:Required:SilverBatchID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [SilverBatchID] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:SilverBatchID',1;
-- FactTargets:Required:BronzeDeltaVersion
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [BronzeDeltaVersion] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:BronzeDeltaVersion',1;
-- FactTargets:Required:SilverDeltaVersion
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [SilverDeltaVersion] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:SilverDeltaVersion',1;
-- FactTargets:Required:SourceRuleVersion
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [SourceRuleVersion] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:SourceRuleVersion',1;
-- FactTargets:Required:SourceProcessedAtUTC
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [SourceProcessedAtUTC] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:SourceProcessedAtUTC',1;
-- FactTargets:Required:GoldBatchID
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.[FactTargets] WHERE [GoldBatchID] IS NULL)<>0 THROW 51020,'Validation failed: FactTargets:Required:GoldBatchID',1;
-- FactTargets:MonthlyGrain
IF (SELECT COUNT_BIG(*) AS Violations FROM dbo.FactTargets WHERE DAY([Month])<>1)<>0 THROW 51020,'Validation failed: FactTargets:MonthlyGrain',1;
-- Sales:NativeWarnings
IF (SELECT ABS((SELECT COUNT_BIG(*) FROM dbo.FactSales WHERE SourceWarningCodesJson<>'[]')-@ExpectedSalesWarningRows) AS Violations)<>0 THROW 51020,'Validation failed: Sales:NativeWarnings',1;
-- FactTotal:1233000
IF (SELECT ABS((SELECT COUNT_BIG(*) FROM dbo.FactSales)+(SELECT COUNT_BIG(*) FROM dbo.FactReturns)+(SELECT COUNT_BIG(*) FROM dbo.FactTargets)-1233000) AS Violations)<>0 THROW 51020,'Validation failed: FactTotal:1233000',1;
-- DimDate:Contiguous
IF (SELECT DATEDIFF(day,MIN([Date]),MAX([Date]))+1-COUNT_BIG(*) AS Violations FROM dbo.DimDate WHERE DateKey<>0)<>0 THROW 51020,'Validation failed: DimDate:Contiguous',1;
SELECT TableName,InputRows,OutputRows,InsertedRows,UpdatedRows,ExpiredRows FROM #GoldMetrics ORDER BY TableName;
