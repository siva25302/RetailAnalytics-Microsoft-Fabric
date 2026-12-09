IF @EnableGoldWrites<>1 OR @GoldDecisionsApproved<>1 THROW 51000,'Gold execution/decision approval required',1;
IF @DateTimePresentationApproved<>1 OR @PresentationContractVersion<>'DATETIME-DISPLAY-v1' THROW 51030,'Presentation contract approval required',1;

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
IF (SELECT COUNT_BIG(*) FROM #ExpectedSales)<>(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_sales]) THROW 51003,'Fact mapping lost/multiplied input rows: Sales',1;
IF EXISTS(SELECT 1 FROM #ExpectedSales GROUP BY [SalesID] HAVING COUNT_BIG(*)>1) THROW 51004,'Ambiguous fact grain: Sales',1;
DECLARE @UpdatedSales bigint;
UPDATE d SET [SalesID]=s.[SalesID],[Date]=s.[Date],[CustomerID]=s.[CustomerID],[ProductID]=s.[ProductID],[StoreID]=s.[StoreID],[PromotionID]=s.[PromotionID],[Quantity]=s.[Quantity],[UnitPrice]=s.[UnitPrice],[Discount]=s.[Discount],[SalesAmount]=s.[SalesAmount],[CostAmount]=s.[CostAmount],[CustomerKey]=s.[CustomerKey],[ProductKey]=s.[ProductKey],[StoreKey]=s.[StoreKey],[PromotionKey]=s.[PromotionKey],[DateKey]=s.[DateKey],[CustomerBaselineAttributed]=s.[CustomerBaselineAttributed],[ProductBaselineAttributed]=s.[ProductBaselineAttributed],[SourceWarningCodesJson]=s.[SourceWarningCodesJson],[SourceRecordID]=s.[SourceRecordID],[SourceRecordHash]=s.[SourceRecordHash],[SilverBatchID]=s.[SilverBatchID],[BronzeDeltaVersion]=s.[BronzeDeltaVersion],[SilverDeltaVersion]=s.[SilverDeltaVersion],[SourceRuleVersion]=s.[SourceRuleVersion],[SourceProcessedAtUTC]=s.[SourceProcessedAtUTC],[GoldBatchID]=s.[GoldBatchID],[PromotionPeriodWarning]=s.[PromotionPeriodWarning],[PromotionDiscountWarning]=s.[PromotionDiscountWarning],[OtherSourceWarning]=s.[OtherSourceWarning] FROM dbo.[FactSales] d JOIN #ExpectedSales s ON d.[SalesID]=s.[SalesID] WHERE EXISTS (SELECT d.[SalesID],d.[Date],d.[CustomerID],d.[ProductID],d.[StoreID],d.[PromotionID],d.[Quantity],d.[UnitPrice],d.[Discount],d.[SalesAmount],d.[CostAmount],d.[CustomerKey],d.[ProductKey],d.[StoreKey],d.[PromotionKey],d.[DateKey],d.[CustomerBaselineAttributed],d.[ProductBaselineAttributed],d.[SourceWarningCodesJson],d.[SourceRecordID],d.[SourceRecordHash],d.[SilverBatchID],d.[BronzeDeltaVersion],d.[SilverDeltaVersion],d.[SourceRuleVersion],d.[SourceProcessedAtUTC],d.[GoldBatchID],d.[PromotionPeriodWarning],d.[PromotionDiscountWarning],d.[OtherSourceWarning] EXCEPT SELECT s.[SalesID],s.[Date],s.[CustomerID],s.[ProductID],s.[StoreID],s.[PromotionID],s.[Quantity],s.[UnitPrice],s.[Discount],s.[SalesAmount],s.[CostAmount],s.[CustomerKey],s.[ProductKey],s.[StoreKey],s.[PromotionKey],s.[DateKey],s.[CustomerBaselineAttributed],s.[ProductBaselineAttributed],s.[SourceWarningCodesJson],s.[SourceRecordID],s.[SourceRecordHash],s.[SilverBatchID],s.[BronzeDeltaVersion],s.[SilverDeltaVersion],s.[SourceRuleVersion],s.[SourceProcessedAtUTC],s.[GoldBatchID],s.[PromotionPeriodWarning],s.[PromotionDiscountWarning],s.[OtherSourceWarning]);
SET @UpdatedSales=@@ROWCOUNT;
DECLARE @NFSales bigint,@StartFSales bigint;
SELECT @NFSales=COUNT_BIG(*) FROM #ExpectedSales s WHERE NOT EXISTS(SELECT 1 FROM dbo.[FactSales] d WHERE d.[SalesID]=s.[SalesID]);
UPDATE dbo.Gold_KeyAllocator SET NextKey=NextKey+@NFSales WHERE EntityName='FactSales';
IF @@ROWCOUNT<>1 THROW 51001,'Missing allocator row: FactSales',1;
SELECT @StartFSales=NextKey-@NFSales FROM dbo.Gold_KeyAllocator WHERE EntityName='FactSales';
INSERT INTO dbo.[FactSales] ([SalesKey],[SalesID],[Date],[CustomerID],[ProductID],[StoreID],[PromotionID],[Quantity],[UnitPrice],[Discount],[SalesAmount],[CostAmount],[CustomerKey],[ProductKey],[StoreKey],[PromotionKey],[DateKey],[CustomerBaselineAttributed],[ProductBaselineAttributed],[SourceWarningCodesJson],[SourceRecordID],[SourceRecordHash],[SilverBatchID],[BronzeDeltaVersion],[SilverDeltaVersion],[SourceRuleVersion],[SourceProcessedAtUTC],[GoldBatchID],[PromotionPeriodWarning],[PromotionDiscountWarning],[OtherSourceWarning])
SELECT @StartFSales+ROW_NUMBER() OVER(ORDER BY s.[SalesID])-1,s.[SalesID],s.[Date],s.[CustomerID],s.[ProductID],s.[StoreID],s.[PromotionID],s.[Quantity],s.[UnitPrice],s.[Discount],s.[SalesAmount],s.[CostAmount],s.[CustomerKey],s.[ProductKey],s.[StoreKey],s.[PromotionKey],s.[DateKey],s.[CustomerBaselineAttributed],s.[ProductBaselineAttributed],s.[SourceWarningCodesJson],s.[SourceRecordID],s.[SourceRecordHash],s.[SilverBatchID],s.[BronzeDeltaVersion],s.[SilverDeltaVersion],s.[SourceRuleVersion],s.[SourceProcessedAtUTC],s.[GoldBatchID],s.[PromotionPeriodWarning],s.[PromotionDiscountWarning],s.[OtherSourceWarning]
FROM #ExpectedSales s WHERE NOT EXISTS(SELECT 1 FROM dbo.[FactSales] d WHERE d.[SalesID]=s.[SalesID]);
INSERT #GoldMetrics SELECT 'FactSales',(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_sales]),(SELECT COUNT_BIG(*) FROM dbo.[FactSales]),@NFSales,@UpdatedSales,0;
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
IF (SELECT COUNT_BIG(*) FROM #ExpectedReturns)<>(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_returns]) THROW 51003,'Fact mapping lost/multiplied input rows: Returns',1;
IF EXISTS(SELECT 1 FROM #ExpectedReturns GROUP BY [ReturnID] HAVING COUNT_BIG(*)>1) THROW 51004,'Ambiguous fact grain: Returns',1;
DECLARE @UpdatedReturns bigint;
UPDATE d SET [ReturnID]=s.[ReturnID],[SalesID]=s.[SalesID],[ReturnDate]=s.[ReturnDate],[CustomerID]=s.[CustomerID],[ProductID]=s.[ProductID],[ReturnQuantity]=s.[ReturnQuantity],[ReturnReason]=s.[ReturnReason],[RefundAmount]=s.[RefundAmount],[StoreID]=s.[StoreID],[CustomerKey]=s.[CustomerKey],[ProductKey]=s.[ProductKey],[StoreKey]=s.[StoreKey],[ReturnDateKey]=s.[ReturnDateKey],[CustomerBaselineAttributed]=s.[CustomerBaselineAttributed],[ProductBaselineAttributed]=s.[ProductBaselineAttributed],[SourceWarningCodesJson]=s.[SourceWarningCodesJson],[SourceRecordID]=s.[SourceRecordID],[SourceRecordHash]=s.[SourceRecordHash],[SilverBatchID]=s.[SilverBatchID],[BronzeDeltaVersion]=s.[BronzeDeltaVersion],[SilverDeltaVersion]=s.[SilverDeltaVersion],[SourceRuleVersion]=s.[SourceRuleVersion],[SourceProcessedAtUTC]=s.[SourceProcessedAtUTC],[GoldBatchID]=s.[GoldBatchID] FROM dbo.[FactReturns] d JOIN #ExpectedReturns s ON d.[ReturnID]=s.[ReturnID] WHERE EXISTS (SELECT d.[ReturnID],d.[SalesID],d.[ReturnDate],d.[CustomerID],d.[ProductID],d.[ReturnQuantity],d.[ReturnReason],d.[RefundAmount],d.[StoreID],d.[CustomerKey],d.[ProductKey],d.[StoreKey],d.[ReturnDateKey],d.[CustomerBaselineAttributed],d.[ProductBaselineAttributed],d.[SourceWarningCodesJson],d.[SourceRecordID],d.[SourceRecordHash],d.[SilverBatchID],d.[BronzeDeltaVersion],d.[SilverDeltaVersion],d.[SourceRuleVersion],d.[SourceProcessedAtUTC],d.[GoldBatchID] EXCEPT SELECT s.[ReturnID],s.[SalesID],s.[ReturnDate],s.[CustomerID],s.[ProductID],s.[ReturnQuantity],s.[ReturnReason],s.[RefundAmount],s.[StoreID],s.[CustomerKey],s.[ProductKey],s.[StoreKey],s.[ReturnDateKey],s.[CustomerBaselineAttributed],s.[ProductBaselineAttributed],s.[SourceWarningCodesJson],s.[SourceRecordID],s.[SourceRecordHash],s.[SilverBatchID],s.[BronzeDeltaVersion],s.[SilverDeltaVersion],s.[SourceRuleVersion],s.[SourceProcessedAtUTC],s.[GoldBatchID]);
SET @UpdatedReturns=@@ROWCOUNT;
DECLARE @NFReturns bigint,@StartFReturns bigint;
SELECT @NFReturns=COUNT_BIG(*) FROM #ExpectedReturns s WHERE NOT EXISTS(SELECT 1 FROM dbo.[FactReturns] d WHERE d.[ReturnID]=s.[ReturnID]);
UPDATE dbo.Gold_KeyAllocator SET NextKey=NextKey+@NFReturns WHERE EntityName='FactReturns';
IF @@ROWCOUNT<>1 THROW 51001,'Missing allocator row: FactReturns',1;
SELECT @StartFReturns=NextKey-@NFReturns FROM dbo.Gold_KeyAllocator WHERE EntityName='FactReturns';
INSERT INTO dbo.[FactReturns] ([ReturnKey],[ReturnID],[SalesID],[ReturnDate],[CustomerID],[ProductID],[ReturnQuantity],[ReturnReason],[RefundAmount],[StoreID],[CustomerKey],[ProductKey],[StoreKey],[ReturnDateKey],[CustomerBaselineAttributed],[ProductBaselineAttributed],[SourceWarningCodesJson],[SourceRecordID],[SourceRecordHash],[SilverBatchID],[BronzeDeltaVersion],[SilverDeltaVersion],[SourceRuleVersion],[SourceProcessedAtUTC],[GoldBatchID])
SELECT @StartFReturns+ROW_NUMBER() OVER(ORDER BY s.[ReturnID])-1,s.[ReturnID],s.[SalesID],s.[ReturnDate],s.[CustomerID],s.[ProductID],s.[ReturnQuantity],s.[ReturnReason],s.[RefundAmount],s.[StoreID],s.[CustomerKey],s.[ProductKey],s.[StoreKey],s.[ReturnDateKey],s.[CustomerBaselineAttributed],s.[ProductBaselineAttributed],s.[SourceWarningCodesJson],s.[SourceRecordID],s.[SourceRecordHash],s.[SilverBatchID],s.[BronzeDeltaVersion],s.[SilverDeltaVersion],s.[SourceRuleVersion],s.[SourceProcessedAtUTC],s.[GoldBatchID]
FROM #ExpectedReturns s WHERE NOT EXISTS(SELECT 1 FROM dbo.[FactReturns] d WHERE d.[ReturnID]=s.[ReturnID]);
INSERT #GoldMetrics SELECT 'FactReturns',(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_returns]),(SELECT COUNT_BIG(*) FROM dbo.[FactReturns]),@NFReturns,@UpdatedReturns,0;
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
IF (SELECT COUNT_BIG(*) FROM #ExpectedTargets)<>(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_targets]) THROW 51003,'Fact mapping lost/multiplied input rows: Targets',1;
IF EXISTS(SELECT 1 FROM #ExpectedTargets GROUP BY [Month],[StoreID] HAVING COUNT_BIG(*)>1) THROW 51004,'Ambiguous fact grain: Targets',1;
DECLARE @UpdatedTargets bigint;
UPDATE d SET [Month]=s.[Month],[StoreID]=s.[StoreID],[SalesTarget]=s.[SalesTarget],[ProfitTarget]=s.[ProfitTarget],[CustomerTarget]=s.[CustomerTarget],[StoreKey]=s.[StoreKey],[MonthDateKey]=s.[MonthDateKey],[SourceWarningCodesJson]=s.[SourceWarningCodesJson],[SourceRecordID]=s.[SourceRecordID],[SourceRecordHash]=s.[SourceRecordHash],[SilverBatchID]=s.[SilverBatchID],[BronzeDeltaVersion]=s.[BronzeDeltaVersion],[SilverDeltaVersion]=s.[SilverDeltaVersion],[SourceRuleVersion]=s.[SourceRuleVersion],[SourceProcessedAtUTC]=s.[SourceProcessedAtUTC],[GoldBatchID]=s.[GoldBatchID] FROM dbo.[FactTargets] d JOIN #ExpectedTargets s ON d.[Month]=s.[Month] AND d.[StoreID]=s.[StoreID] WHERE EXISTS (SELECT d.[Month],d.[StoreID],d.[SalesTarget],d.[ProfitTarget],d.[CustomerTarget],d.[StoreKey],d.[MonthDateKey],d.[SourceWarningCodesJson],d.[SourceRecordID],d.[SourceRecordHash],d.[SilverBatchID],d.[BronzeDeltaVersion],d.[SilverDeltaVersion],d.[SourceRuleVersion],d.[SourceProcessedAtUTC],d.[GoldBatchID] EXCEPT SELECT s.[Month],s.[StoreID],s.[SalesTarget],s.[ProfitTarget],s.[CustomerTarget],s.[StoreKey],s.[MonthDateKey],s.[SourceWarningCodesJson],s.[SourceRecordID],s.[SourceRecordHash],s.[SilverBatchID],s.[BronzeDeltaVersion],s.[SilverDeltaVersion],s.[SourceRuleVersion],s.[SourceProcessedAtUTC],s.[GoldBatchID]);
SET @UpdatedTargets=@@ROWCOUNT;
DECLARE @NFTargets bigint,@StartFTargets bigint;
SELECT @NFTargets=COUNT_BIG(*) FROM #ExpectedTargets s WHERE NOT EXISTS(SELECT 1 FROM dbo.[FactTargets] d WHERE d.[Month]=s.[Month] AND d.[StoreID]=s.[StoreID]);
UPDATE dbo.Gold_KeyAllocator SET NextKey=NextKey+@NFTargets WHERE EntityName='FactTargets';
IF @@ROWCOUNT<>1 THROW 51001,'Missing allocator row: FactTargets',1;
SELECT @StartFTargets=NextKey-@NFTargets FROM dbo.Gold_KeyAllocator WHERE EntityName='FactTargets';
INSERT INTO dbo.[FactTargets] ([TargetKey],[Month],[StoreID],[SalesTarget],[ProfitTarget],[CustomerTarget],[StoreKey],[MonthDateKey],[SourceWarningCodesJson],[SourceRecordID],[SourceRecordHash],[SilverBatchID],[BronzeDeltaVersion],[SilverDeltaVersion],[SourceRuleVersion],[SourceProcessedAtUTC],[GoldBatchID])
SELECT @StartFTargets+ROW_NUMBER() OVER(ORDER BY s.[Month],s.[StoreID])-1,s.[Month],s.[StoreID],s.[SalesTarget],s.[ProfitTarget],s.[CustomerTarget],s.[StoreKey],s.[MonthDateKey],s.[SourceWarningCodesJson],s.[SourceRecordID],s.[SourceRecordHash],s.[SilverBatchID],s.[BronzeDeltaVersion],s.[SilverDeltaVersion],s.[SourceRuleVersion],s.[SourceProcessedAtUTC],s.[GoldBatchID]
FROM #ExpectedTargets s WHERE NOT EXISTS(SELECT 1 FROM dbo.[FactTargets] d WHERE d.[Month]=s.[Month] AND d.[StoreID]=s.[StoreID]);
INSERT #GoldMetrics SELECT 'FactTargets',(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_targets]),(SELECT COUNT_BIG(*) FROM dbo.[FactTargets]),@NFTargets,@UpdatedTargets,0;
