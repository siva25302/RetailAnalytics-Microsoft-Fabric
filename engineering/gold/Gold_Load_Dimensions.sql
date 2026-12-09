IF @EnableGoldWrites<>1 OR @GoldDecisionsApproved<>1 THROW 51000,'Gold execution/decision approval required',1;
IF @DateTimePresentationApproved<>1 OR @PresentationContractVersion<>'DATETIME-DISPLAY-v1' THROW 51030,'Presentation contract approval required',1;

DECLARE @TechCustomer bigint=0;
IF NOT EXISTS(SELECT 1 FROM dbo.[DimCustomer] WHERE [CustomerKey]=0) BEGIN INSERT dbo.[DimCustomer] ([CustomerKey],[CustomerID],[CustomerName],[Gender],[Age],[City],[State],[Country],[SignupDate],[Segment],[MemberType],[GoldBatchID],[SourceRecordID],[ValidFrom],[ValidTo],[IsCurrent],[IsInitialBaseline],[ValidToDisplay],[ValidToSourceText]) VALUES (0,NULL,'Unknown',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'UNKNOWN',@BatchID,NULL,CONVERT(datetime2(6),'1900-01-01'),CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'),1,0,CONVERT(datetime2(6),'9999-12-31T00:00:00'),CONVERT(char(19),CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'),126)+'.'+RIGHT('000000'+CONVERT(varchar(6),DATEPART(microsecond,CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'))),6)); SET @TechCustomer=@TechCustomer+@@ROWCOUNT; END;
DECLARE @TechProduct bigint=0;
IF NOT EXISTS(SELECT 1 FROM dbo.[DimProduct] WHERE [ProductKey]=0) BEGIN INSERT dbo.[DimProduct] ([ProductKey],[ProductID],[ProductName],[Category],[SubCategory],[Brand],[UnitCost],[UnitPrice],[MemberType],[GoldBatchID],[SourceRecordID],[ValidFrom],[ValidTo],[IsCurrent],[IsInitialBaseline],[ValidToDisplay],[ValidToSourceText]) VALUES (0,NULL,'Unknown',NULL,NULL,NULL,NULL,NULL,'UNKNOWN',@BatchID,NULL,CONVERT(datetime2(6),'1900-01-01'),CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'),1,0,CONVERT(datetime2(6),'9999-12-31T00:00:00'),CONVERT(char(19),CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'),126)+'.'+RIGHT('000000'+CONVERT(varchar(6),DATEPART(microsecond,CONVERT(datetime2(6),'9999-12-31T23:59:59.999999'))),6)); SET @TechProduct=@TechProduct+@@ROWCOUNT; END;
DECLARE @TechStore bigint=0;
IF NOT EXISTS(SELECT 1 FROM dbo.[DimStore] WHERE [StoreKey]=0) BEGIN INSERT dbo.[DimStore] ([StoreKey],[StoreID],[StoreName],[City],[State],[Region],[StoreType],[OpeningDate],[MemberType],[GoldBatchID],[SourceRecordID]) VALUES (0,NULL,'Unknown',NULL,NULL,NULL,NULL,NULL,'UNKNOWN',@BatchID,NULL); SET @TechStore=@TechStore+@@ROWCOUNT; END;
DECLARE @TechPromotion bigint=0;
IF NOT EXISTS(SELECT 1 FROM dbo.[DimPromotion] WHERE [PromotionKey]=0) BEGIN INSERT dbo.[DimPromotion] ([PromotionKey],[PromotionID],[PromotionName],[PromotionType],[StartDate],[EndDate],[DiscountPercent],[MemberType],[GoldBatchID],[SourceRecordID]) VALUES (0,NULL,'Unknown',NULL,NULL,NULL,NULL,'UNKNOWN',@BatchID,NULL); SET @TechPromotion=@TechPromotion+@@ROWCOUNT; END;
IF NOT EXISTS(SELECT 1 FROM dbo.[DimPromotion] WHERE [PromotionKey]=-1) BEGIN INSERT dbo.[DimPromotion] ([PromotionKey],[PromotionID],[PromotionName],[PromotionType],[StartDate],[EndDate],[DiscountPercent],[MemberType],[GoldBatchID],[SourceRecordID]) VALUES (-1,NULL,'Nonpromotional',NULL,NULL,NULL,NULL,'NONPROMOTIONAL',@BatchID,NULL); SET @TechPromotion=@TechPromotion+@@ROWCOUNT; END;

DECLARE @TechDate bigint=0;
IF NOT EXISTS(SELECT 1 FROM dbo.DimDate WHERE DateKey=0) BEGIN INSERT dbo.DimDate VALUES(0,NULL,0,0,0,'Unknown','0000-00',0,0,'Unknown'); SET @TechDate=@@ROWCOUNT; END;
DECLARE @FirstDate date,@LastDate date,@CalendarN int,@InsertedDates bigint;
SELECT @FirstDate=DATEFROMPARTS(YEAR(MIN(d)),1,1),@LastDate=DATEFROMPARTS(YEAR(MAX(d)),12,31)
FROM (SELECT OpeningDate d FROM [LH_Silver].dbo.silver_stores UNION ALL SELECT CONVERT(date,SignupDate) FROM [LH_Silver].dbo.silver_customers
 UNION ALL SELECT CONVERT(date,[Date]) FROM [LH_Silver].dbo.silver_sales UNION ALL SELECT ReturnDate FROM [LH_Silver].dbo.silver_returns
 UNION ALL SELECT [Month] FROM [LH_Silver].dbo.silver_targets UNION ALL SELECT StartDate FROM [LH_Silver].dbo.silver_promotions UNION ALL SELECT EndDate FROM [LH_Silver].dbo.silver_promotions) dates;
SET @CalendarN=DATEDIFF(day,@FirstDate,@LastDate)+1;
IF @CalendarN IS NULL OR @CalendarN<1 OR @CalendarN>100000 THROW 51002,'Calendar generator infrastructure bounds exceeded',1;
WITH digits AS (SELECT n FROM (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9))v(n)), nums AS
(SELECT a.n+10*b.n+100*c.n+1000*d.n+10000*e.n n FROM digits a CROSS JOIN digits b CROSS JOIN digits c CROSS JOIN digits d CROSS JOIN digits e),
cal AS (SELECT DATEADD(day,n,@FirstDate) d FROM nums WHERE n<@CalendarN)
INSERT dbo.DimDate
SELECT CONVERT(int,CONVERT(char(8),d,112)),d,YEAR(d),(MONTH(d)-1)/3+1,MONTH(d),
 CASE MONTH(d) WHEN 1 THEN 'January' WHEN 2 THEN 'February' WHEN 3 THEN 'March' WHEN 4 THEN 'April' WHEN 5 THEN 'May' WHEN 6 THEN 'June' WHEN 7 THEN 'July' WHEN 8 THEN 'August' WHEN 9 THEN 'September' WHEN 10 THEN 'October' WHEN 11 THEN 'November' ELSE 'December' END,
 CONVERT(char(7),d,126),YEAR(d)*100+MONTH(d),((DATEDIFF(day,CONVERT(date,'19000101'),d)%7)+7)%7+1,
 CASE ((DATEDIFF(day,CONVERT(date,'19000101'),d)%7)+7)%7 WHEN 0 THEN 'Monday' WHEN 1 THEN 'Tuesday' WHEN 2 THEN 'Wednesday' WHEN 3 THEN 'Thursday' WHEN 4 THEN 'Friday' WHEN 5 THEN 'Saturday' ELSE 'Sunday' END
FROM cal WHERE NOT EXISTS(SELECT 1 FROM dbo.DimDate old WHERE old.[Date]=cal.d);
SET @InsertedDates=@@ROWCOUNT;
INSERT #GoldMetrics SELECT 'DimDate',@CalendarN,(SELECT COUNT_BIG(*) FROM dbo.DimDate),@InsertedDates+@TechDate,0,0;

-- Next execute Gold_SCD_Type2.sql and Gold_SCD_Type1.sql in the same approved transaction.
