IF @EnableGoldWrites<>1 OR @GoldDecisionsApproved<>1 THROW 51000,'Gold execution/decision approval required',1;
IF @DateTimePresentationApproved<>1 OR @PresentationContractVersion<>'DATETIME-DISPLAY-v1' THROW 51030,'Presentation contract approval required',1;

-- No DROP, TRUNCATE, schema evolution or permissions change. Review existing-object schemas first.
IF OBJECT_ID('dbo.DimCustomer','U') IS NULL
CREATE TABLE dbo.[DimCustomer] (
 [CustomerKey] bigint NOT NULL,
 [CustomerID] varchar(128) NULL,
 [CustomerName] varchar(512) NULL,
 [Gender] varchar(256) NULL,
 [Age] int NULL,
 [City] varchar(256) NULL,
 [State] varchar(256) NULL,
 [Country] varchar(256) NULL,
 [SignupDate] datetime2(6) NULL,
 [Segment] varchar(256) NULL,
 [MemberType] varchar(24) NOT NULL,
 [GoldBatchID] varchar(64) NOT NULL,
 [SourceRecordID] varchar(64) NULL,
 [ValidFrom] datetime2(6) NOT NULL,
 [ValidTo] datetime2(6) NOT NULL,
 [IsCurrent] bit NOT NULL,
 [IsInitialBaseline] bit NOT NULL,
 [ValidToDisplay] datetime2(6) NULL,
 [ValidToSourceText] varchar(40) NULL
);
IF OBJECT_ID('dbo.DimProduct','U') IS NULL
CREATE TABLE dbo.[DimProduct] (
 [ProductKey] bigint NOT NULL,
 [ProductID] varchar(128) NULL,
 [ProductName] varchar(512) NULL,
 [Category] varchar(256) NULL,
 [SubCategory] varchar(256) NULL,
 [Brand] varchar(256) NULL,
 [UnitCost] decimal(38,10) NULL,
 [UnitPrice] decimal(38,10) NULL,
 [MemberType] varchar(24) NOT NULL,
 [GoldBatchID] varchar(64) NOT NULL,
 [SourceRecordID] varchar(64) NULL,
 [ValidFrom] datetime2(6) NOT NULL,
 [ValidTo] datetime2(6) NOT NULL,
 [IsCurrent] bit NOT NULL,
 [IsInitialBaseline] bit NOT NULL,
 [ValidToDisplay] datetime2(6) NULL,
 [ValidToSourceText] varchar(40) NULL
);
IF OBJECT_ID('dbo.DimStore','U') IS NULL
CREATE TABLE dbo.[DimStore] (
 [StoreKey] bigint NOT NULL,
 [StoreID] varchar(128) NULL,
 [StoreName] varchar(512) NULL,
 [City] varchar(256) NULL,
 [State] varchar(256) NULL,
 [Region] varchar(256) NULL,
 [StoreType] varchar(256) NULL,
 [OpeningDate] date NULL,
 [MemberType] varchar(24) NOT NULL,
 [GoldBatchID] varchar(64) NOT NULL,
 [SourceRecordID] varchar(64) NULL
);
IF OBJECT_ID('dbo.DimPromotion','U') IS NULL
CREATE TABLE dbo.[DimPromotion] (
 [PromotionKey] bigint NOT NULL,
 [PromotionID] varchar(128) NULL,
 [PromotionName] varchar(512) NULL,
 [PromotionType] varchar(256) NULL,
 [StartDate] date NULL,
 [EndDate] date NULL,
 [DiscountPercent] decimal(9,6) NULL,
 [MemberType] varchar(24) NOT NULL,
 [GoldBatchID] varchar(64) NOT NULL,
 [SourceRecordID] varchar(64) NULL
);
IF OBJECT_ID('dbo.DimDate','U') IS NULL
CREATE TABLE dbo.[DimDate] (
 [DateKey] int NOT NULL,
 [Date] date NULL,
 [Year] smallint NULL,
 [Quarter] smallint NULL,
 [MonthNumber] smallint NULL,
 [MonthName] varchar(16) NULL,
 [YearMonth] char(7) NULL,
 [YearMonthSort] int NULL,
 [DayOfWeek] smallint NULL,
 [DayName] varchar(16) NULL
);
IF OBJECT_ID('dbo.FactSales','U') IS NULL
CREATE TABLE dbo.[FactSales] (
 [SalesKey] bigint NOT NULL,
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
);
IF OBJECT_ID('dbo.FactReturns','U') IS NULL
CREATE TABLE dbo.[FactReturns] (
 [ReturnKey] bigint NOT NULL,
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
);
IF OBJECT_ID('dbo.FactTargets','U') IS NULL
CREATE TABLE dbo.[FactTargets] (
 [TargetKey] bigint NOT NULL,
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
);
IF OBJECT_ID('dbo.Gold_KeyAllocator','U') IS NULL
CREATE TABLE dbo.[Gold_KeyAllocator] (
 [EntityName] varchar(64) NOT NULL,
 [NextKey] bigint NOT NULL
);
IF OBJECT_ID('dbo.Gold_ReleaseControl','U') IS NULL
CREATE TABLE dbo.[Gold_ReleaseControl] (
 [ControlID] int NOT NULL,
 [SequenceNumber] bigint NOT NULL,
 [OwnerAttemptID] varchar(36) NULL,
 [State] varchar(32) NOT NULL,
 [BatchID] varchar(64) NULL
);
IF OBJECT_ID('dbo.Gold_Load_Audit','U') IS NULL
CREATE TABLE dbo.[Gold_Load_Audit] (
 [EventID] varchar(36) NOT NULL,
 [BatchID] varchar(64) NOT NULL,
 [AttemptID] varchar(36) NOT NULL,
 [EntityName] varchar(128) NOT NULL,
 [SourceVersionsJson] varchar(4000) NOT NULL,
 [StartUTC] datetime2(6) NOT NULL,
 [EndUTC] datetime2(6) NULL,
 [InputRows] bigint NULL,
 [OutputRows] bigint NULL,
 [InsertedRows] bigint NULL,
 [UpdatedRows] bigint NULL,
 [ExpiredRows] bigint NULL,
 [ExecutionStatus] varchar(32) NOT NULL,
 [ErrorDetails] varchar(4000) NULL
);
IF OBJECT_ID('dbo.Gold_SourceWarningEvidence','U') IS NULL
CREATE TABLE dbo.[Gold_SourceWarningEvidence] (
 [SilverReleaseID] varchar(128) NOT NULL,
 [SourceTable] varchar(32) NOT NULL,
 [SourceRecordID] varchar(64) NOT NULL,
 [SilverDeltaVersion] bigint NOT NULL,
 [SourceTableID] varchar(36) NOT NULL,
 [BusinessKeyJson] varchar(512) NOT NULL,
 [WarningCodesJson] varchar(2048) NOT NULL,
 [PromotionPeriodWarning] bit NOT NULL,
 [PromotionDiscountWarning] bit NOT NULL,
 [OtherSourceWarning] bit NOT NULL
);
IF NOT EXISTS(SELECT 1 FROM dbo.Gold_ReleaseControl WHERE ControlID=1) INSERT dbo.Gold_ReleaseControl VALUES(1,0,NULL,'IDLE',NULL);
IF NOT EXISTS(SELECT 1 FROM dbo.Gold_KeyAllocator WHERE EntityName='DimCustomer') INSERT dbo.Gold_KeyAllocator VALUES('DimCustomer',1);
IF NOT EXISTS(SELECT 1 FROM dbo.Gold_KeyAllocator WHERE EntityName='DimProduct') INSERT dbo.Gold_KeyAllocator VALUES('DimProduct',1);
IF NOT EXISTS(SELECT 1 FROM dbo.Gold_KeyAllocator WHERE EntityName='DimStore') INSERT dbo.Gold_KeyAllocator VALUES('DimStore',1);
IF NOT EXISTS(SELECT 1 FROM dbo.Gold_KeyAllocator WHERE EntityName='DimPromotion') INSERT dbo.Gold_KeyAllocator VALUES('DimPromotion',1);
IF NOT EXISTS(SELECT 1 FROM dbo.Gold_KeyAllocator WHERE EntityName='FactSales') INSERT dbo.Gold_KeyAllocator VALUES('FactSales',1);
IF NOT EXISTS(SELECT 1 FROM dbo.Gold_KeyAllocator WHERE EntityName='FactReturns') INSERT dbo.Gold_KeyAllocator VALUES('FactReturns',1);
IF NOT EXISTS(SELECT 1 FROM dbo.Gold_KeyAllocator WHERE EntityName='FactTargets') INSERT dbo.Gold_KeyAllocator VALUES('FactTargets',1);
