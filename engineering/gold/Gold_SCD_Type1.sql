IF @EnableGoldWrites<>1 OR @GoldDecisionsApproved<>1 THROW 51000,'Gold execution/decision approval required',1;
IF @DateTimePresentationApproved<>1 OR @PresentationContractVersion<>'DATETIME-DISPLAY-v1' THROW 51030,'Presentation contract approval required',1;

-- Null-safe exact tracked-attribute comparison; stable surrogate keys.
DECLARE @UpdatedStore bigint;
UPDATE d SET [StoreName]=s.[StoreName],[City]=s.[City],[State]=s.[State],[Region]=s.[Region],[StoreType]=s.[StoreType],[OpeningDate]=s.[OpeningDate],GoldBatchID=@BatchID,SourceRecordID=s._source_record_id
FROM dbo.[DimStore] d JOIN [LH_Silver].[dbo].[silver_stores] s ON d.[StoreID]=s.[StoreID] WHERE d.MemberType='BUSINESS' AND EXISTS (SELECT d.[StoreName],d.[City],d.[State],d.[Region],d.[StoreType],d.[OpeningDate] EXCEPT SELECT s.[StoreName],s.[City],s.[State],s.[Region],s.[StoreType],s.[OpeningDate]);
SET @UpdatedStore=@@ROWCOUNT;
DECLARE @NDStore bigint,@StartDStore bigint;
SELECT @NDStore=COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_stores] s WHERE NOT EXISTS(SELECT 1 FROM dbo.[DimStore] d WHERE d.[StoreID]=s.[StoreID] AND d.MemberType='BUSINESS');
UPDATE dbo.Gold_KeyAllocator SET NextKey=NextKey+@NDStore WHERE EntityName='DimStore';
IF @@ROWCOUNT<>1 THROW 51001,'Missing allocator row: DimStore',1;
SELECT @StartDStore=NextKey-@NDStore FROM dbo.Gold_KeyAllocator WHERE EntityName='DimStore';
INSERT INTO dbo.[DimStore] ([StoreKey],[StoreID],[StoreName],[City],[State],[Region],[StoreType],[OpeningDate],[MemberType],[GoldBatchID],[SourceRecordID])
SELECT @StartDStore+ROW_NUMBER() OVER(ORDER BY s.[StoreID])-1,s.[StoreID],s.[StoreName],s.[City],s.[State],s.[Region],s.[StoreType],s.[OpeningDate],'BUSINESS',@BatchID,s.[_source_record_id]
FROM [LH_Silver].[dbo].[silver_stores] s WHERE NOT EXISTS(SELECT 1 FROM dbo.[DimStore] d WHERE d.[StoreID]=s.[StoreID] AND d.MemberType='BUSINESS');
INSERT #GoldMetrics SELECT 'DimStore',(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_stores]),(SELECT COUNT_BIG(*) FROM dbo.[DimStore]),@NDStore+@TechStore,@UpdatedStore,0;
DECLARE @UpdatedPromotion bigint;
UPDATE d SET [PromotionName]=s.[PromotionName],[PromotionType]=s.[PromotionType],[StartDate]=s.[StartDate],[EndDate]=s.[EndDate],[DiscountPercent]=s.[DiscountPercent],GoldBatchID=@BatchID,SourceRecordID=s._source_record_id
FROM dbo.[DimPromotion] d JOIN [LH_Silver].[dbo].[silver_promotions] s ON d.[PromotionID]=s.[PromotionID] WHERE d.MemberType='BUSINESS' AND EXISTS (SELECT d.[PromotionName],d.[PromotionType],d.[StartDate],d.[EndDate],d.[DiscountPercent] EXCEPT SELECT s.[PromotionName],s.[PromotionType],s.[StartDate],s.[EndDate],s.[DiscountPercent]);
SET @UpdatedPromotion=@@ROWCOUNT;
DECLARE @NDPromotion bigint,@StartDPromotion bigint;
SELECT @NDPromotion=COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_promotions] s WHERE NOT EXISTS(SELECT 1 FROM dbo.[DimPromotion] d WHERE d.[PromotionID]=s.[PromotionID] AND d.MemberType='BUSINESS');
UPDATE dbo.Gold_KeyAllocator SET NextKey=NextKey+@NDPromotion WHERE EntityName='DimPromotion';
IF @@ROWCOUNT<>1 THROW 51001,'Missing allocator row: DimPromotion',1;
SELECT @StartDPromotion=NextKey-@NDPromotion FROM dbo.Gold_KeyAllocator WHERE EntityName='DimPromotion';
INSERT INTO dbo.[DimPromotion] ([PromotionKey],[PromotionID],[PromotionName],[PromotionType],[StartDate],[EndDate],[DiscountPercent],[MemberType],[GoldBatchID],[SourceRecordID])
SELECT @StartDPromotion+ROW_NUMBER() OVER(ORDER BY s.[PromotionID])-1,s.[PromotionID],s.[PromotionName],s.[PromotionType],s.[StartDate],s.[EndDate],s.[DiscountPercent],'BUSINESS',@BatchID,s.[_source_record_id]
FROM [LH_Silver].[dbo].[silver_promotions] s WHERE NOT EXISTS(SELECT 1 FROM dbo.[DimPromotion] d WHERE d.[PromotionID]=s.[PromotionID] AND d.MemberType='BUSINESS');
INSERT #GoldMetrics SELECT 'DimPromotion',(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_promotions]),(SELECT COUNT_BIG(*) FROM dbo.[DimPromotion]),@NDPromotion+@TechPromotion,@UpdatedPromotion,0;
