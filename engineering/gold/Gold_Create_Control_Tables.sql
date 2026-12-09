IF @EnableGoldWrites<>1 OR @GoldDecisionsApproved<>1 THROW 51000,'Gold execution/decision approval required',1;
IF @DateTimePresentationApproved<>1 OR @PresentationContractVersion<>'DATETIME-DISPLAY-v1' THROW 51030,'Presentation contract approval required',1;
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
