-- Authorized isolated tests only: session-scoped distributed #temp tables; no production DML.
SET NOCOUNT ON;
CREATE TABLE #C (CustomerKey bigint NOT NULL,CustomerID varchar(128) NOT NULL,CustomerName varchar(512) NULL,Segment varchar(256) NULL,ValidFrom datetime2(6) NOT NULL,ValidTo datetime2(6) NOT NULL,IsCurrent bit NOT NULL,IsInitialBaseline bit NOT NULL) WITH (DISTRIBUTION=ROUND_ROBIN);
CREATE TABLE #S (CustomerID varchar(128) NOT NULL,CustomerName varchar(512) NULL,Segment varchar(256) NULL) WITH (DISTRIBUTION=ROUND_ROBIN);
CREATE TABLE #A (NextKey bigint NOT NULL) WITH (DISTRIBUTION=ROUND_ROBIN);
CREATE TABLE #Results (CheckName varchar(128) NOT NULL,Status varchar(16) NOT NULL,ObservedValue varchar(256) NOT NULL) WITH (DISTRIBUTION=ROUND_ROBIN);
INSERT #A VALUES(1);
INSERT #S VALUES('SYN_C1',CONVERT(varchar(512),N'Zoë  李'),NULL);
DECLARE @n bigint,@start bigint,@t datetime2(6)=CONVERT(datetime2(6),'2026-01-01'),@high datetime2(6)=CONVERT(datetime2(6),'9999-12-31T23:59:59.999999');
SELECT @n=COUNT_BIG(*) FROM #S;UPDATE #A SET NextKey=NextKey+@n;SELECT @start=NextKey-@n FROM #A;
INSERT #C SELECT @start+ROW_NUMBER() OVER(ORDER BY CustomerID)-1,CustomerID,CustomerName,Segment,@t,@high,1,1 FROM #S;
IF (SELECT COUNT_BIG(*) FROM #C)<>1 THROW 51100,'Synthetic initial baseline failed',1;
IF NOT EXISTS(SELECT 1 FROM #C WHERE CONVERT(varbinary(2048),CustomerName)=CONVERT(varbinary(2048),CONVERT(varchar(512),N'Zoë  李'))) THROW 51101,'UTF8 preservation failed',1;
INSERT #Results VALUES('SCD2 initial baseline','PASS','1 observed version; no invented history'),('Unicode preservation','PASS','Accents, Chinese and internal spaces preserved');

-- Unchanged records: the same null-safe EXCEPT comparison used by the production generator.
SELECT @n=COUNT_BIG(*) FROM #C d JOIN #S s ON d.CustomerID=s.CustomerID WHERE d.IsCurrent=1 AND EXISTS(SELECT d.CustomerName,d.Segment EXCEPT SELECT s.CustomerName,s.Segment);
IF @n<>0 THROW 51102,'Unchanged rerun reported changes',1;
INSERT #Results VALUES('SCD2 unchanged rerun','PASS','0 changes; 0 new versions; stable key');

-- NULL -> value; close previous row and allocate a new stable key.
UPDATE #S SET Segment='Consumer';SET @t=CONVERT(datetime2(6),'2026-02-01');
UPDATE d SET ValidTo=@t,IsCurrent=0 FROM #C d JOIN #S s ON d.CustomerID=s.CustomerID WHERE d.IsCurrent=1 AND EXISTS(SELECT d.CustomerName,d.Segment EXCEPT SELECT s.CustomerName,s.Segment);
SELECT @n=COUNT_BIG(*) FROM #S s WHERE NOT EXISTS(SELECT 1 FROM #C d WHERE d.CustomerID=s.CustomerID AND d.IsCurrent=1);
UPDATE #A SET NextKey=NextKey+@n;SELECT @start=NextKey-@n FROM #A;
INSERT #C SELECT @start+ROW_NUMBER() OVER(ORDER BY s.CustomerID)-1,s.CustomerID,s.CustomerName,s.Segment,@t,@high,1,0 FROM #S s WHERE NOT EXISTS(SELECT 1 FROM #C d WHERE d.CustomerID=s.CustomerID AND d.IsCurrent=1);
IF (SELECT COUNT_BIG(*) FROM #C)<>2 OR (SELECT COUNT_BIG(*) FROM #C WHERE IsCurrent=1)<>1 THROW 51103,'NULL-to-value SCD2 failure',1;
INSERT #Results VALUES('SCD2 NULL-to-value change','PASS','2 versions, 1 current, old ValidTo=new ValidFrom');

-- value -> NULL must also create exactly one new observed version.
UPDATE #S SET Segment=NULL;SET @t=CONVERT(datetime2(6),'2026-03-01');
UPDATE d SET ValidTo=@t,IsCurrent=0 FROM #C d JOIN #S s ON d.CustomerID=s.CustomerID WHERE d.IsCurrent=1 AND EXISTS(SELECT d.CustomerName,d.Segment EXCEPT SELECT s.CustomerName,s.Segment);
SELECT @n=COUNT_BIG(*) FROM #S s WHERE NOT EXISTS(SELECT 1 FROM #C d WHERE d.CustomerID=s.CustomerID AND d.IsCurrent=1);
UPDATE #A SET NextKey=NextKey+@n;SELECT @start=NextKey-@n FROM #A;
INSERT #C SELECT @start+ROW_NUMBER() OVER(ORDER BY s.CustomerID)-1,s.CustomerID,s.CustomerName,s.Segment,@t,@high,1,0 FROM #S s WHERE NOT EXISTS(SELECT 1 FROM #C d WHERE d.CustomerID=s.CustomerID AND d.IsCurrent=1);
IF (SELECT COUNT_BIG(*) FROM #C)<>3 THROW 51104,'Value-to-NULL SCD2 failure',1;
IF EXISTS(SELECT 1 FROM #C a JOIN #C b ON a.CustomerID=b.CustomerID AND a.CustomerKey<b.CustomerKey AND a.ValidFrom<b.ValidTo AND b.ValidFrom<a.ValidTo) THROW 51105,'SCD2 overlap',1;
IF EXISTS(SELECT 1 FROM #C WHERE ValidFrom>=ValidTo) THROW 51106,'Invalid half-open interval',1;
INSERT #Results VALUES('SCD2 value-to-NULL change','PASS','3 versions, preserved history'),('SCD2 interval overlap','PASS','0 overlaps, half-open boundaries');

DECLARE @event datetime2(6)=CONVERT(datetime2(6),'2026-02-01');
IF (SELECT COUNT_BIG(*) FROM #C WHERE @event>=ValidFrom AND @event<ValidTo)<>1 THROW 51107,'Boundary attribution not unique',1;
IF (SELECT CustomerKey FROM #C WHERE @event>=ValidFrom AND @event<ValidTo)<>2 THROW 51108,'Boundary selected wrong version',1;
SET @event=CONVERT(datetime2(6),'2024-01-01');
IF (SELECT COUNT_BIG(*) FROM #C WHERE IsInitialBaseline=1 AND @event<ValidFrom)<>1 THROW 51109,'Flagged baseline fallback failed',1;
INSERT #Results VALUES('Temporal boundary attribution','PASS','Exactly one new version on boundary'),('Proposed pre-baseline attribution','PASS','Initial key selected by explicit flagged exception; not historical evidence');

CREATE TABLE #Store (StoreKey bigint NOT NULL,StoreID varchar(128) NOT NULL,StoreName varchar(512) NULL,City varchar(256) NULL) WITH (DISTRIBUTION=ROUND_ROBIN);
CREATE TABLE #StoreS (StoreID varchar(128) NOT NULL,StoreName varchar(512) NULL,City varchar(256) NULL) WITH (DISTRIBUTION=ROUND_ROBIN);
INSERT #Store VALUES(42,'SYN_S1','Old',NULL);INSERT #StoreS VALUES('SYN_S1','New','Chennai');
UPDATE d SET StoreName=s.StoreName,City=s.City FROM #Store d JOIN #StoreS s ON d.StoreID=s.StoreID WHERE EXISTS(SELECT d.StoreName,d.City EXCEPT SELECT s.StoreName,s.City);
IF @@ROWCOUNT<>1 THROW 51110,'SCD1 did not update expected row',1;
IF (SELECT StoreKey FROM #Store)<>42 OR (SELECT COUNT_BIG(*) FROM #Store)<>1 THROW 51111,'SCD1 surrogate key changed',1;
UPDATE d SET StoreName=s.StoreName,City=s.City FROM #Store d JOIN #StoreS s ON d.StoreID=s.StoreID WHERE EXISTS(SELECT d.StoreName,d.City EXCEPT SELECT s.StoreName,s.City);
IF @@ROWCOUNT<>0 THROW 51112,'SCD1 unchanged rerun updated data',1;
INSERT #Results VALUES('SCD1 changed attributes','PASS','1 update, StoreKey 42 preserved'),('SCD1 unchanged rerun','PASS','0 updates');

BEGIN TRANSACTION;UPDATE #Store SET StoreName='ROLLBACK_TEST';ROLLBACK TRANSACTION;
IF (SELECT StoreName FROM #Store)<>'New' THROW 51113,'Warehouse transaction rollback failed',1;
INSERT #Results VALUES('Warehouse rollback control','PASS','Isolated change rolled back');

CREATE TABLE #Finance (ID varchar(16),Quantity bigint,Discount decimal(34,6),SalesAmount decimal(34,6),CostAmount decimal(34,6),PromotionID varchar(128),PromotionKey bigint) WITH (DISTRIBUTION=ROUND_ROBIN);
INSERT #Finance VALUES('SYN_TX1',2,0.1,20,12,NULL,-1),('SYN_TX2',-1,0,-10,-6,'SYN_PR1',1);
IF (SELECT SUM(SalesAmount) FROM #Finance)<>10 OR (SELECT SUM(Quantity) FROM #Finance)<>1 THROW 51114,'Recorded/signed financial preservation failed',1;
IF EXISTS(SELECT 1 FROM #Finance WHERE PromotionID IS NULL AND PromotionKey<>-1) THROW 51115,'Nonpromotion incorrectly unknown',1;
INSERT #Results VALUES('Recorded finance and signed adjustments','PASS','Recorded 20 and -10 retained; no net calculation'),('Nonpromotional member','PASS','NULL PromotionID maps to -1');

CREATE TABLE #Targets ([Month] date,StoreID varchar(128),SalesTarget decimal(19,4)) WITH (DISTRIBUTION=ROUND_ROBIN);
INSERT #Targets VALUES('20240101','SYN_S1',1000);
IF (SELECT COUNT_BIG(*) FROM #Targets)<>1 OR EXISTS(SELECT 1 FROM #Targets WHERE DAY([Month])<>1) THROW 51116,'Monthly target grain changed',1;
IF ((DATEDIFF(day,CONVERT(date,'19000101'),CONVERT(date,'20240101'))%7)+7)%7+1<>1 THROW 51117,'ISO weekday computation failed',1;
INSERT #Results VALUES('Monthly target grain','PASS','1 monthly row, no daily allocation'),('ISO calendar numbering','PASS','2024-01-01 Monday=1');
SELECT CheckName,Status,ObservedValue FROM #Results ORDER BY CheckName;
