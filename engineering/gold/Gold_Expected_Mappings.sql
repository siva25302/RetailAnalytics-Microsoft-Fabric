CREATE TABLE #ExpectedSales (
 [SalesID] varchar(128) NOT NULL,
 [Date] datetime2(6) NOT NULL,
 [CustomerID] varchar(128) NOT NULL,
 [ProductID] varchar(128) NOT NULL,
 [StoreID] varchar(128) NOT NULL,
 [PromotionID] varchar(128) NULL,
 [Quantity] bigint NOT NULL,
 [UnitPrice] decimal(34,6) NOT NULL,
 [Discount] decimal(34,6) NOT NULL,
 [SalesAmount] decimal(34,6) NOT NULL,
 [CostAmount] decimal(34,6) NOT NULL,
 [CustomerKey] bigint NOT NULL,
 [ProductKey] bigint NOT NULL,
 [StoreKey] bigint NOT NULL,
 [PromotionKey] bigint NOT NULL,
 [DateKey] int NOT NULL,
 [CustomerBaselineAttributed] bit NOT NULL,
 [ProductBaselineAttributed] bit NOT NULL,
 [SourceWarningCodesJson] varchar(2048) NOT NULL,
 [SourceRecordID] varchar(64) NOT NULL,
 [SourceRecordHash] varchar(64) NOT NULL,
 [SilverBatchID] varchar(64) NOT NULL,
 [BronzeDeltaVersion] bigint NOT NULL,
 [SilverDeltaVersion] bigint NOT NULL,
 [SourceRuleVersion] varchar(256) NOT NULL,
 [SourceProcessedAtUTC] datetime2(6) NOT NULL,
 [GoldBatchID] varchar(64) NOT NULL,
 [PromotionPeriodWarning] bit NOT NULL,
 [PromotionDiscountWarning] bit NOT NULL,
 [OtherSourceWarning] bit NOT NULL
) WITH (DISTRIBUTION=ROUND_ROBIN);
INSERT #ExpectedSales ([SalesID],[Date],[CustomerID],[ProductID],[StoreID],[PromotionID],[Quantity],[UnitPrice],[Discount],[SalesAmount],[CostAmount],[CustomerKey],[ProductKey],[StoreKey],[PromotionKey],[DateKey],[CustomerBaselineAttributed],[ProductBaselineAttributed],[SourceWarningCodesJson],[SourceRecordID],[SourceRecordHash],[SilverBatchID],[BronzeDeltaVersion],[SilverDeltaVersion],[SourceRuleVersion],[SourceProcessedAtUTC],[GoldBatchID],[PromotionPeriodWarning],[PromotionDiscountWarning],[OtherSourceWarning])
SELECT s.[SalesID],s.[Date],s.[CustomerID],s.[ProductID],s.[StoreID],s.[PromotionID],s.[Quantity],s.[UnitPrice],s.[Discount],s.[SalesAmount],s.[CostAmount],dc.CustomerKey,dp.ProductKey,ds.StoreKey,dm.PromotionKey,dd.DateKey,CONVERT(bit,CASE WHEN s.[Date]<dc.ValidFrom AND dc.IsInitialBaseline=1 THEN 1 ELSE 0 END),CONVERT(bit,CASE WHEN s.[Date]<dp.ValidFrom AND dp.IsInitialBaseline=1 THEN 1 ELSE 0 END),COALESCE(w.WarningCodesJson,'[]'),s._source_record_id,s._source_record_hash,s._batch_id,s._source_delta_version,0,s._rule_version,s._processed_at_utc,@BatchID,COALESCE(w.PromotionPeriodWarning,CONVERT(bit,0)),COALESCE(w.PromotionDiscountWarning,CONVERT(bit,0)),COALESCE(w.OtherSourceWarning,CONVERT(bit,0))
FROM [LH_Silver].[dbo].[silver_sales] s
LEFT JOIN dbo.DimCustomer dc ON dc.CustomerID=s.CustomerID AND dc.MemberType='BUSINESS' AND ((s.[Date]>=dc.ValidFrom AND s.[Date]<dc.ValidTo) OR (dc.IsInitialBaseline=1 AND s.[Date]<dc.ValidFrom))
LEFT JOIN dbo.DimProduct dp ON dp.ProductID=s.ProductID AND dp.MemberType='BUSINESS' AND ((s.[Date]>=dp.ValidFrom AND s.[Date]<dp.ValidTo) OR (dp.IsInitialBaseline=1 AND s.[Date]<dp.ValidFrom))
LEFT JOIN dbo.DimStore ds ON ds.StoreID=s.StoreID AND ds.MemberType='BUSINESS'
LEFT JOIN dbo.DimPromotion dm ON (dm.PromotionID=s.PromotionID AND dm.MemberType='BUSINESS') OR (s.PromotionID IS NULL AND dm.PromotionKey=-1)
LEFT JOIN dbo.DimDate dd ON dd.[Date]=CONVERT(date,s.[Date])
LEFT JOIN dbo.Gold_SourceWarningEvidence w ON w.SilverReleaseID=@SilverReleaseID AND w.SourceTable='Sales' AND w.SourceRecordID=s._source_record_id
;

CREATE TABLE #ExpectedReturns (
 [ReturnID] varchar(128) NOT NULL,
 [SalesID] varchar(128) NOT NULL,
 [ReturnDate] date NOT NULL,
 [CustomerID] varchar(128) NOT NULL,
 [ProductID] varchar(128) NOT NULL,
 [ReturnQuantity] bigint NOT NULL,
 [ReturnReason] varchar(512) NULL,
 [RefundAmount] decimal(19,4) NOT NULL,
 [StoreID] varchar(128) NOT NULL,
 [CustomerKey] bigint NOT NULL,
 [ProductKey] bigint NOT NULL,
 [StoreKey] bigint NOT NULL,
 [ReturnDateKey] int NOT NULL,
 [CustomerBaselineAttributed] bit NOT NULL,
 [ProductBaselineAttributed] bit NOT NULL,
 [SourceWarningCodesJson] varchar(2048) NOT NULL,
 [SourceRecordID] varchar(64) NOT NULL,
 [SourceRecordHash] varchar(64) NOT NULL,
 [SilverBatchID] varchar(64) NOT NULL,
 [BronzeDeltaVersion] bigint NOT NULL,
 [SilverDeltaVersion] bigint NOT NULL,
 [SourceRuleVersion] varchar(256) NOT NULL,
 [SourceProcessedAtUTC] datetime2(6) NOT NULL,
 [GoldBatchID] varchar(64) NOT NULL
) WITH (DISTRIBUTION=ROUND_ROBIN);
INSERT #ExpectedReturns ([ReturnID],[SalesID],[ReturnDate],[CustomerID],[ProductID],[ReturnQuantity],[ReturnReason],[RefundAmount],[StoreID],[CustomerKey],[ProductKey],[StoreKey],[ReturnDateKey],[CustomerBaselineAttributed],[ProductBaselineAttributed],[SourceWarningCodesJson],[SourceRecordID],[SourceRecordHash],[SilverBatchID],[BronzeDeltaVersion],[SilverDeltaVersion],[SourceRuleVersion],[SourceProcessedAtUTC],[GoldBatchID])
SELECT s.[ReturnID],s.[SalesID],s.[ReturnDate],s.[CustomerID],s.[ProductID],s.[ReturnQuantity],s.[ReturnReason],s.[RefundAmount],sale.StoreID,dc.CustomerKey,dp.ProductKey,ds.StoreKey,dd.DateKey,CONVERT(bit,CASE WHEN sale.[Date]<dc.ValidFrom AND dc.IsInitialBaseline=1 THEN 1 ELSE 0 END),CONVERT(bit,CASE WHEN sale.[Date]<dp.ValidFrom AND dp.IsInitialBaseline=1 THEN 1 ELSE 0 END),COALESCE(w.WarningCodesJson,'[]'),s._source_record_id,s._source_record_hash,s._batch_id,s._source_delta_version,0,s._rule_version,s._processed_at_utc,@BatchID
FROM [LH_Silver].[dbo].[silver_returns] s
JOIN [LH_Silver].[dbo].[silver_sales] sale ON s.SalesID=sale.SalesID AND s.CustomerID=sale.CustomerID AND s.ProductID=sale.ProductID
LEFT JOIN dbo.DimCustomer dc ON dc.CustomerID=s.CustomerID AND dc.MemberType='BUSINESS' AND ((sale.[Date]>=dc.ValidFrom AND sale.[Date]<dc.ValidTo) OR (dc.IsInitialBaseline=1 AND sale.[Date]<dc.ValidFrom))
LEFT JOIN dbo.DimProduct dp ON dp.ProductID=s.ProductID AND dp.MemberType='BUSINESS' AND ((sale.[Date]>=dp.ValidFrom AND sale.[Date]<dp.ValidTo) OR (dp.IsInitialBaseline=1 AND sale.[Date]<dp.ValidFrom))
LEFT JOIN dbo.DimStore ds ON ds.StoreID=sale.StoreID AND ds.MemberType='BUSINESS'
LEFT JOIN dbo.DimDate dd ON dd.[Date]=s.ReturnDate
LEFT JOIN dbo.Gold_SourceWarningEvidence w ON w.SilverReleaseID=@SilverReleaseID AND w.SourceTable='Returns' AND w.SourceRecordID=s._source_record_id
;

CREATE TABLE #ExpectedTargets (
 [Month] date NOT NULL,
 [StoreID] varchar(128) NOT NULL,
 [SalesTarget] decimal(19,4) NOT NULL,
 [ProfitTarget] decimal(19,4) NOT NULL,
 [CustomerTarget] bigint NOT NULL,
 [StoreKey] bigint NOT NULL,
 [MonthDateKey] int NOT NULL,
 [SourceWarningCodesJson] varchar(2048) NOT NULL,
 [SourceRecordID] varchar(64) NOT NULL,
 [SourceRecordHash] varchar(64) NOT NULL,
 [SilverBatchID] varchar(64) NOT NULL,
 [BronzeDeltaVersion] bigint NOT NULL,
 [SilverDeltaVersion] bigint NOT NULL,
 [SourceRuleVersion] varchar(256) NOT NULL,
 [SourceProcessedAtUTC] datetime2(6) NOT NULL,
 [GoldBatchID] varchar(64) NOT NULL
) WITH (DISTRIBUTION=ROUND_ROBIN);
INSERT #ExpectedTargets ([Month],[StoreID],[SalesTarget],[ProfitTarget],[CustomerTarget],[StoreKey],[MonthDateKey],[SourceWarningCodesJson],[SourceRecordID],[SourceRecordHash],[SilverBatchID],[BronzeDeltaVersion],[SilverDeltaVersion],[SourceRuleVersion],[SourceProcessedAtUTC],[GoldBatchID])
SELECT s.[Month],s.[StoreID],s.[SalesTarget],s.[ProfitTarget],s.[CustomerTarget],ds.StoreKey,dd.DateKey,COALESCE(w.WarningCodesJson,'[]'),s._source_record_id,s._source_record_hash,s._batch_id,s._source_delta_version,0,s._rule_version,s._processed_at_utc,@BatchID
FROM [LH_Silver].[dbo].[silver_targets] s
LEFT JOIN dbo.DimStore ds ON ds.StoreID=s.StoreID AND ds.MemberType='BUSINESS'
LEFT JOIN dbo.DimDate dd ON dd.[Date]=s.[Month]
LEFT JOIN dbo.Gold_SourceWarningEvidence w ON w.SilverReleaseID=@SilverReleaseID AND w.SourceTable='Targets' AND w.SourceRecordID=s._source_record_id
;
