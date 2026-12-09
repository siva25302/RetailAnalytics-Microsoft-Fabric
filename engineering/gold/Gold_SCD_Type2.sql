IF @EnableGoldWrites<>1 OR @GoldDecisionsApproved<>1 THROW 51000,'Gold execution/decision approval required',1;
IF @DateTimePresentationApproved<>1 OR @PresentationContractVersion<>'DATETIME-DISPLAY-v1' THROW 51030,'Presentation contract approval required',1;

-- Current observations only. Historical attribution requires D01; no backdated SCD history.
DECLARE @ExpiredCustomer bigint;
UPDATE d SET ValidTo=@ObservedUTC,ValidToDisplay=@ObservedUTC,ValidToSourceText=CONVERT(char(19),@ObservedUTC,126)+'.'+RIGHT('000000'+CONVERT(varchar(6),DATEPART(microsecond,@ObservedUTC)),6),IsCurrent=0 FROM dbo.[DimCustomer] d JOIN [LH_Silver].[dbo].[silver_customers] s ON d.[CustomerID]=s.[CustomerID] WHERE d.MemberType='BUSINESS' AND d.IsCurrent=1 AND EXISTS (SELECT d.[CustomerName],d.[Gender],d.[Age],d.[City],d.[State],d.[Country],d.[SignupDate],d.[Segment] EXCEPT SELECT s.[CustomerName],s.[Gender],s.[Age],s.[City],s.[State],s.[Country],s.[SignupDate],s.[Segment]);
SET @ExpiredCustomer=@@ROWCOUNT;
DECLARE @NDCustomer bigint,@StartDCustomer bigint;
SELECT @NDCustomer=COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_customers] s WHERE NOT EXISTS(SELECT 1 FROM dbo.[DimCustomer] d WHERE d.[CustomerID]=s.[CustomerID] AND d.IsCurrent=1 AND d.MemberType='BUSINESS');
UPDATE dbo.Gold_KeyAllocator SET NextKey=NextKey+@NDCustomer WHERE EntityName='DimCustomer';
IF @@ROWCOUNT<>1 THROW 51001,'Missing allocator row: DimCustomer',1;
SELECT @StartDCustomer=NextKey-@NDCustomer FROM dbo.Gold_KeyAllocator WHERE EntityName='DimCustomer';
INSERT INTO dbo.[DimCustomer] ([CustomerKey],[CustomerID],[CustomerName],[Gender],[Age],[City],[State],[Country],[SignupDate],[Segment],[MemberType],[GoldBatchID],[SourceRecordID],[ValidFrom],[ValidTo],[IsCurrent],[IsInitialBaseline],[ValidToDisplay],[ValidToSourceText])
SELECT @StartDCustomer+ROW_NUMBER() OVER(ORDER BY s.[CustomerID])-1,s.[CustomerID],s.[CustomerName],s.[Gender],s.[Age],s.[City],s.[State],s.[Country],s.[SignupDate],s.[Segment],'BUSINESS',@BatchID,s.[_source_record_id],@ObservedUTC,CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'),1,CASE WHEN EXISTS(SELECT 1 FROM dbo.[DimCustomer] old WHERE old.[CustomerID]=s.[CustomerID]) THEN 0 ELSE 1 END,CONVERT(datetime2(6),'9999-12-31T00:00:00'),CONVERT(char(19),CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'),126)+'.'+RIGHT('000000'+CONVERT(varchar(6),DATEPART(microsecond,CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'))),6)
FROM [LH_Silver].[dbo].[silver_customers] s WHERE NOT EXISTS(SELECT 1 FROM dbo.[DimCustomer] d WHERE d.[CustomerID]=s.[CustomerID] AND d.IsCurrent=1 AND d.MemberType='BUSINESS');
INSERT #GoldMetrics SELECT 'DimCustomer',(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_customers]),(SELECT COUNT_BIG(*) FROM dbo.[DimCustomer]),@NDCustomer+@TechCustomer,0,@ExpiredCustomer;
DECLARE @ExpiredProduct bigint;
UPDATE d SET ValidTo=@ObservedUTC,ValidToDisplay=@ObservedUTC,ValidToSourceText=CONVERT(char(19),@ObservedUTC,126)+'.'+RIGHT('000000'+CONVERT(varchar(6),DATEPART(microsecond,@ObservedUTC)),6),IsCurrent=0 FROM dbo.[DimProduct] d JOIN [LH_Silver].[dbo].[silver_products] s ON d.[ProductID]=s.[ProductID] WHERE d.MemberType='BUSINESS' AND d.IsCurrent=1 AND EXISTS (SELECT d.[ProductName],d.[Category],d.[SubCategory],d.[Brand],d.[UnitCost],d.[UnitPrice] EXCEPT SELECT s.[ProductName],s.[Category],s.[SubCategory],s.[Brand],s.[UnitCost],s.[UnitPrice]);
SET @ExpiredProduct=@@ROWCOUNT;
DECLARE @NDProduct bigint,@StartDProduct bigint;
SELECT @NDProduct=COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_products] s WHERE NOT EXISTS(SELECT 1 FROM dbo.[DimProduct] d WHERE d.[ProductID]=s.[ProductID] AND d.IsCurrent=1 AND d.MemberType='BUSINESS');
UPDATE dbo.Gold_KeyAllocator SET NextKey=NextKey+@NDProduct WHERE EntityName='DimProduct';
IF @@ROWCOUNT<>1 THROW 51001,'Missing allocator row: DimProduct',1;
SELECT @StartDProduct=NextKey-@NDProduct FROM dbo.Gold_KeyAllocator WHERE EntityName='DimProduct';
INSERT INTO dbo.[DimProduct] ([ProductKey],[ProductID],[ProductName],[Category],[SubCategory],[Brand],[UnitCost],[UnitPrice],[MemberType],[GoldBatchID],[SourceRecordID],[ValidFrom],[ValidTo],[IsCurrent],[IsInitialBaseline],[ValidToDisplay],[ValidToSourceText])
SELECT @StartDProduct+ROW_NUMBER() OVER(ORDER BY s.[ProductID])-1,s.[ProductID],s.[ProductName],s.[Category],s.[SubCategory],s.[Brand],s.[UnitCost],s.[UnitPrice],'BUSINESS',@BatchID,s.[_source_record_id],@ObservedUTC,CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'),1,CASE WHEN EXISTS(SELECT 1 FROM dbo.[DimProduct] old WHERE old.[ProductID]=s.[ProductID]) THEN 0 ELSE 1 END,CONVERT(datetime2(6),'9999-12-31T00:00:00'),CONVERT(char(19),CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'),126)+'.'+RIGHT('000000'+CONVERT(varchar(6),DATEPART(microsecond,CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'))),6)
FROM [LH_Silver].[dbo].[silver_products] s WHERE NOT EXISTS(SELECT 1 FROM dbo.[DimProduct] d WHERE d.[ProductID]=s.[ProductID] AND d.IsCurrent=1 AND d.MemberType='BUSINESS');
INSERT #GoldMetrics SELECT 'DimProduct',(SELECT COUNT_BIG(*) FROM [LH_Silver].[dbo].[silver_products]),(SELECT COUNT_BIG(*) FROM dbo.[DimProduct]),@NDProduct+@TechProduct,0,@ExpiredProduct;
