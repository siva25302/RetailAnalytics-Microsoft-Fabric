-- READ ONLY. Discovered schemas and actual executed queries. Run each section only in its indicated source or Bronze context. Failed historical SQL is commented out; original requests and failures are preserved in Query_Execution_Log.json. Keys other than Customers.CustomerID and Sales.SalesID are proposed business assumptions. Category lists and numeric policies require owner approval.

-- Context: Bronze; Table: ALL; Check: Schema; actual outcome: Success
SELECT TABLE_SCHEMA,TABLE_NAME,COLUMN_NAME,ORDINAL_POSITION,DATA_TYPE,IS_NULLABLE,CHARACTER_MAXIMUM_LENGTH,NUMERIC_PRECISION,NUMERIC_SCALE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' ORDER BY TABLE_NAME,ORDINAL_POSITION;
GO

-- Context: Bronze; Table: ALL; Check: DeclaredForeignKeys; actual outcome: Success
SELECT fk.name,OBJECT_SCHEMA_NAME(fk.parent_object_id) AS ChildSchema,OBJECT_NAME(fk.parent_object_id) AS ChildTable,pc.name AS ChildColumn,OBJECT_NAME(fk.referenced_object_id) AS ParentTable,rc.name AS ParentColumn FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id JOIN sys.columns pc ON pc.object_id=fkc.parent_object_id AND pc.column_id=fkc.parent_column_id JOIN sys.columns rc ON rc.object_id=fkc.referenced_object_id AND rc.column_id=fkc.referenced_column_id;
GO

-- Context: Bronze; Table: Customers; Check: RowCount; actual outcome: Failed
-- Historical failed request: SELECT COUNT(*) AS RowCount FROM [dbo].[Customers]

-- Context: Bronze; Table: Customers; Check: NullBlankProfile; actual outcome: Success
SELECT 'CustomerID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([CustomerID]) AS NullCount, SUM(CASE WHEN [CustomerID] IS NOT NULL AND LTRIM(RTRIM([CustomerID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Customers] UNION ALL SELECT 'CustomerName' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([CustomerName]) AS NullCount, SUM(CASE WHEN [CustomerName] IS NOT NULL AND LTRIM(RTRIM([CustomerName]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Customers] UNION ALL SELECT 'Gender' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Gender]) AS NullCount, SUM(CASE WHEN [Gender] IS NOT NULL AND LTRIM(RTRIM([Gender]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Customers] UNION ALL SELECT 'Age' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Age]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Customers] UNION ALL SELECT 'City' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([City]) AS NullCount, SUM(CASE WHEN [City] IS NOT NULL AND LTRIM(RTRIM([City]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Customers] UNION ALL SELECT 'State' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([State]) AS NullCount, SUM(CASE WHEN [State] IS NOT NULL AND LTRIM(RTRIM([State]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Customers] UNION ALL SELECT 'Country' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Country]) AS NullCount, SUM(CASE WHEN [Country] IS NOT NULL AND LTRIM(RTRIM([Country]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Customers] UNION ALL SELECT 'SignupDate' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([SignupDate]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Customers] UNION ALL SELECT 'Segment' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Segment]) AS NullCount, SUM(CASE WHEN [Segment] IS NOT NULL AND LTRIM(RTRIM([Segment]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Customers; Check: DuplicateKey; actual outcome: Success
SELECT COUNT_BIG(*) AS DuplicateGroups,COALESCE(SUM(n-1),0) AS ExcessRows FROM (SELECT [CustomerID],COUNT_BIG(*) n FROM [dbo].[Customers] GROUP BY [CustomerID] HAVING COUNT_BIG(*)>1) d;
GO

-- Context: Bronze; Table: Customers; Check: DateProfile:SignupDate; actual outcome: Success
SELECT MIN([SignupDate]) AS MinDate,MAX([SignupDate]) AS MaxDate,SUM(CASE WHEN [SignupDate] IS NOT NULL AND TRY_CONVERT(date,[SignupDate]) IS NULL THEN 1 ELSE 0 END) AS InvalidDates FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Customers; Check: NumericProfile:Age; actual outcome: Success
SELECT MIN([Age]) AS MinValue,MAX([Age]) AS MaxValue,SUM(CONVERT(decimal(38,6),[Age])) AS Total,SUM(CASE WHEN [Age]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Customers; Check: TextProfile:CustomerID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [CustomerID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([CustomerID])<>DATALENGTH(LTRIM(RTRIM([CustomerID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[CustomerID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([CustomerID]))))) AS NormalizedDistinct FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Customers; Check: TextProfile:CustomerName; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [CustomerName]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([CustomerName])<>DATALENGTH(LTRIM(RTRIM([CustomerName]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[CustomerName])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([CustomerName]))))) AS NormalizedDistinct FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Customers; Check: TextProfile:Gender; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [Gender]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([Gender])<>DATALENGTH(LTRIM(RTRIM([Gender]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[Gender])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([Gender]))))) AS NormalizedDistinct FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Customers; Check: Categories:Gender; actual outcome: Success
SELECT TOP (100) [Gender] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Customers] GROUP BY [Gender] ORDER BY COUNT_BIG(*) DESC,[Gender];
GO

-- Context: Bronze; Table: Customers; Check: TextProfile:City; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [City]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([City])<>DATALENGTH(LTRIM(RTRIM([City]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[City])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([City]))))) AS NormalizedDistinct FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Customers; Check: TextProfile:State; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [State]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([State])<>DATALENGTH(LTRIM(RTRIM([State]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[State])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([State]))))) AS NormalizedDistinct FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Customers; Check: Categories:State; actual outcome: Success
SELECT TOP (100) [State] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Customers] GROUP BY [State] ORDER BY COUNT_BIG(*) DESC,[State];
GO

-- Context: Bronze; Table: Customers; Check: TextProfile:Country; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [Country]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([Country])<>DATALENGTH(LTRIM(RTRIM([Country]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[Country])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([Country]))))) AS NormalizedDistinct FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Customers; Check: Categories:Country; actual outcome: Success
SELECT TOP (100) [Country] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Customers] GROUP BY [Country] ORDER BY COUNT_BIG(*) DESC,[Country];
GO

-- Context: Bronze; Table: Customers; Check: TextProfile:Segment; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [Segment]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([Segment])<>DATALENGTH(LTRIM(RTRIM([Segment]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[Segment])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([Segment]))))) AS NormalizedDistinct FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Customers; Check: Categories:Segment; actual outcome: Success
SELECT TOP (100) [Segment] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Customers] GROUP BY [Segment] ORDER BY COUNT_BIG(*) DESC,[Segment];
GO

-- Context: Bronze; Table: Sales; Check: RowCount; actual outcome: Failed
-- Historical failed request: SELECT COUNT(*) AS RowCount FROM [dbo].[Sales]

-- Context: Bronze; Table: Sales; Check: NullBlankProfile; actual outcome: Success
SELECT 'SalesID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([SalesID]) AS NullCount, SUM(CASE WHEN [SalesID] IS NOT NULL AND LTRIM(RTRIM([SalesID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Sales] UNION ALL SELECT 'Date' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Date]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Sales] UNION ALL SELECT 'CustomerID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([CustomerID]) AS NullCount, SUM(CASE WHEN [CustomerID] IS NOT NULL AND LTRIM(RTRIM([CustomerID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Sales] UNION ALL SELECT 'ProductID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([ProductID]) AS NullCount, SUM(CASE WHEN [ProductID] IS NOT NULL AND LTRIM(RTRIM([ProductID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Sales] UNION ALL SELECT 'StoreID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([StoreID]) AS NullCount, SUM(CASE WHEN [StoreID] IS NOT NULL AND LTRIM(RTRIM([StoreID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Sales] UNION ALL SELECT 'PromotionID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([PromotionID]) AS NullCount, SUM(CASE WHEN [PromotionID] IS NOT NULL AND LTRIM(RTRIM([PromotionID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Sales] UNION ALL SELECT 'Quantity' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Quantity]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Sales] UNION ALL SELECT 'UnitPrice' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([UnitPrice]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Sales] UNION ALL SELECT 'Discount' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Discount]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Sales] UNION ALL SELECT 'SalesAmount' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([SalesAmount]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Sales] UNION ALL SELECT 'CostAmount' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([CostAmount]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: DuplicateKey; actual outcome: Success
SELECT COUNT_BIG(*) AS DuplicateGroups,COALESCE(SUM(n-1),0) AS ExcessRows FROM (SELECT [SalesID],COUNT_BIG(*) n FROM [dbo].[Sales] GROUP BY [SalesID] HAVING COUNT_BIG(*)>1) d;
GO

-- Context: Bronze; Table: Sales; Check: DateProfile:Date; actual outcome: Success
SELECT MIN([Date]) AS MinDate,MAX([Date]) AS MaxDate,SUM(CASE WHEN [Date] IS NOT NULL AND TRY_CONVERT(date,[Date]) IS NULL THEN 1 ELSE 0 END) AS InvalidDates FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: NumericProfile:Quantity; actual outcome: Success
SELECT MIN([Quantity]) AS MinValue,MAX([Quantity]) AS MaxValue,SUM(CONVERT(decimal(38,6),[Quantity])) AS Total,SUM(CASE WHEN [Quantity]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: NumericProfile:UnitPrice; actual outcome: Success
SELECT MIN([UnitPrice]) AS MinValue,MAX([UnitPrice]) AS MaxValue,SUM(CONVERT(decimal(38,6),[UnitPrice])) AS Total,SUM(CASE WHEN [UnitPrice]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: NumericProfile:Discount; actual outcome: Success
SELECT MIN([Discount]) AS MinValue,MAX([Discount]) AS MaxValue,SUM(CONVERT(decimal(38,6),[Discount])) AS Total,SUM(CASE WHEN [Discount]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: NumericProfile:SalesAmount; actual outcome: Success
SELECT MIN([SalesAmount]) AS MinValue,MAX([SalesAmount]) AS MaxValue,SUM(CONVERT(decimal(38,6),[SalesAmount])) AS Total,SUM(CASE WHEN [SalesAmount]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: NumericProfile:CostAmount; actual outcome: Success
SELECT MIN([CostAmount]) AS MinValue,MAX([CostAmount]) AS MaxValue,SUM(CONVERT(decimal(38,6),[CostAmount])) AS Total,SUM(CASE WHEN [CostAmount]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: TextProfile:SalesID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [SalesID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([SalesID])<>DATALENGTH(LTRIM(RTRIM([SalesID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[SalesID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([SalesID]))))) AS NormalizedDistinct FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: TextProfile:CustomerID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [CustomerID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([CustomerID])<>DATALENGTH(LTRIM(RTRIM([CustomerID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[CustomerID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([CustomerID]))))) AS NormalizedDistinct FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: TextProfile:ProductID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [ProductID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([ProductID])<>DATALENGTH(LTRIM(RTRIM([ProductID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[ProductID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([ProductID]))))) AS NormalizedDistinct FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: TextProfile:StoreID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [StoreID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([StoreID])<>DATALENGTH(LTRIM(RTRIM([StoreID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[StoreID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([StoreID]))))) AS NormalizedDistinct FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Sales; Check: TextProfile:PromotionID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [PromotionID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([PromotionID])<>DATALENGTH(LTRIM(RTRIM([PromotionID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[PromotionID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([PromotionID]))))) AS NormalizedDistinct FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Products; Check: RowCount; actual outcome: Failed
-- Historical failed request: SELECT COUNT(*) AS RowCount FROM [dbo].[Products]

-- Context: Bronze; Table: Products; Check: NullBlankProfile; actual outcome: Success
SELECT 'ProductID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([ProductID]) AS NullCount, SUM(CASE WHEN [ProductID] IS NOT NULL AND LTRIM(RTRIM([ProductID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Products] UNION ALL SELECT 'ProductName' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([ProductName]) AS NullCount, SUM(CASE WHEN [ProductName] IS NOT NULL AND LTRIM(RTRIM([ProductName]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Products] UNION ALL SELECT 'Category' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Category]) AS NullCount, SUM(CASE WHEN [Category] IS NOT NULL AND LTRIM(RTRIM([Category]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Products] UNION ALL SELECT 'SubCategory' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([SubCategory]) AS NullCount, SUM(CASE WHEN [SubCategory] IS NOT NULL AND LTRIM(RTRIM([SubCategory]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Products] UNION ALL SELECT 'Brand' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Brand]) AS NullCount, SUM(CASE WHEN [Brand] IS NOT NULL AND LTRIM(RTRIM([Brand]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Products] UNION ALL SELECT 'UnitCost' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([UnitCost]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Products] UNION ALL SELECT 'UnitPrice' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([UnitPrice]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Products; Check: DuplicateKey; actual outcome: Success
SELECT COUNT_BIG(*) AS DuplicateGroups,COALESCE(SUM(n-1),0) AS ExcessRows FROM (SELECT [ProductID],COUNT_BIG(*) n FROM [dbo].[Products] GROUP BY [ProductID] HAVING COUNT_BIG(*)>1) d;
GO

-- Context: Bronze; Table: Products; Check: NumericProfile:UnitCost; actual outcome: Success
SELECT MIN([UnitCost]) AS MinValue,MAX([UnitCost]) AS MaxValue,SUM(CONVERT(decimal(38,6),[UnitCost])) AS Total,SUM(CASE WHEN [UnitCost]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Products; Check: NumericProfile:UnitPrice; actual outcome: Success
SELECT MIN([UnitPrice]) AS MinValue,MAX([UnitPrice]) AS MaxValue,SUM(CONVERT(decimal(38,6),[UnitPrice])) AS Total,SUM(CASE WHEN [UnitPrice]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Products; Check: TextProfile:ProductID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [ProductID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([ProductID])<>DATALENGTH(LTRIM(RTRIM([ProductID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[ProductID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([ProductID]))))) AS NormalizedDistinct FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Products; Check: TextProfile:ProductName; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [ProductName]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([ProductName])<>DATALENGTH(LTRIM(RTRIM([ProductName]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[ProductName])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([ProductName]))))) AS NormalizedDistinct FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Products; Check: TextProfile:Category; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [Category]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([Category])<>DATALENGTH(LTRIM(RTRIM([Category]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[Category])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([Category]))))) AS NormalizedDistinct FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Products; Check: Categories:Category; actual outcome: Success
SELECT TOP (100) [Category] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Products] GROUP BY [Category] ORDER BY COUNT_BIG(*) DESC,[Category];
GO

-- Context: Bronze; Table: Products; Check: TextProfile:SubCategory; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [SubCategory]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([SubCategory])<>DATALENGTH(LTRIM(RTRIM([SubCategory]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[SubCategory])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([SubCategory]))))) AS NormalizedDistinct FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Products; Check: Categories:SubCategory; actual outcome: Success
SELECT TOP (100) [SubCategory] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Products] GROUP BY [SubCategory] ORDER BY COUNT_BIG(*) DESC,[SubCategory];
GO

-- Context: Bronze; Table: Products; Check: TextProfile:Brand; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [Brand]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([Brand])<>DATALENGTH(LTRIM(RTRIM([Brand]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[Brand])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([Brand]))))) AS NormalizedDistinct FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Products; Check: Categories:Brand; actual outcome: Success
SELECT TOP (100) [Brand] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Products] GROUP BY [Brand] ORDER BY COUNT_BIG(*) DESC,[Brand];
GO

-- Context: Bronze; Table: Stores; Check: RowCount; actual outcome: Failed
-- Historical failed request: SELECT COUNT(*) AS RowCount FROM [dbo].[Stores]

-- Context: Bronze; Table: Stores; Check: NullBlankProfile; actual outcome: Success
SELECT 'StoreID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([StoreID]) AS NullCount, SUM(CASE WHEN [StoreID] IS NOT NULL AND LTRIM(RTRIM([StoreID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Stores] UNION ALL SELECT 'StoreName' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([StoreName]) AS NullCount, SUM(CASE WHEN [StoreName] IS NOT NULL AND LTRIM(RTRIM([StoreName]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Stores] UNION ALL SELECT 'City' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([City]) AS NullCount, SUM(CASE WHEN [City] IS NOT NULL AND LTRIM(RTRIM([City]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Stores] UNION ALL SELECT 'State' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([State]) AS NullCount, SUM(CASE WHEN [State] IS NOT NULL AND LTRIM(RTRIM([State]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Stores] UNION ALL SELECT 'Region' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Region]) AS NullCount, SUM(CASE WHEN [Region] IS NOT NULL AND LTRIM(RTRIM([Region]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Stores] UNION ALL SELECT 'StoreType' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([StoreType]) AS NullCount, SUM(CASE WHEN [StoreType] IS NOT NULL AND LTRIM(RTRIM([StoreType]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Stores] UNION ALL SELECT 'OpeningDate' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([OpeningDate]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Stores; Check: DuplicateKey; actual outcome: Success
SELECT COUNT_BIG(*) AS DuplicateGroups,COALESCE(SUM(n-1),0) AS ExcessRows FROM (SELECT [StoreID],COUNT_BIG(*) n FROM [dbo].[Stores] GROUP BY [StoreID] HAVING COUNT_BIG(*)>1) d;
GO

-- Context: Bronze; Table: Stores; Check: DateProfile:OpeningDate; actual outcome: Success
SELECT MIN([OpeningDate]) AS MinDate,MAX([OpeningDate]) AS MaxDate,SUM(CASE WHEN [OpeningDate] IS NOT NULL AND TRY_CONVERT(date,[OpeningDate]) IS NULL THEN 1 ELSE 0 END) AS InvalidDates FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Stores; Check: TextProfile:StoreID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [StoreID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([StoreID])<>DATALENGTH(LTRIM(RTRIM([StoreID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[StoreID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([StoreID]))))) AS NormalizedDistinct FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Stores; Check: TextProfile:StoreName; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [StoreName]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([StoreName])<>DATALENGTH(LTRIM(RTRIM([StoreName]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[StoreName])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([StoreName]))))) AS NormalizedDistinct FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Stores; Check: TextProfile:City; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [City]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([City])<>DATALENGTH(LTRIM(RTRIM([City]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[City])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([City]))))) AS NormalizedDistinct FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Stores; Check: TextProfile:State; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [State]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([State])<>DATALENGTH(LTRIM(RTRIM([State]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[State])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([State]))))) AS NormalizedDistinct FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Stores; Check: Categories:State; actual outcome: Success
SELECT TOP (100) [State] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Stores] GROUP BY [State] ORDER BY COUNT_BIG(*) DESC,[State];
GO

-- Context: Bronze; Table: Stores; Check: TextProfile:Region; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [Region]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([Region])<>DATALENGTH(LTRIM(RTRIM([Region]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[Region])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([Region]))))) AS NormalizedDistinct FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Stores; Check: Categories:Region; actual outcome: Success
SELECT TOP (100) [Region] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Stores] GROUP BY [Region] ORDER BY COUNT_BIG(*) DESC,[Region];
GO

-- Context: Bronze; Table: Stores; Check: TextProfile:StoreType; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [StoreType]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([StoreType])<>DATALENGTH(LTRIM(RTRIM([StoreType]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[StoreType])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([StoreType]))))) AS NormalizedDistinct FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Stores; Check: Categories:StoreType; actual outcome: Success
SELECT TOP (100) [StoreType] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Stores] GROUP BY [StoreType] ORDER BY COUNT_BIG(*) DESC,[StoreType];
GO

-- Context: Bronze; Table: Returns; Check: RowCount; actual outcome: Failed
-- Historical failed request: SELECT COUNT(*) AS RowCount FROM [dbo].[Returns]

-- Context: Bronze; Table: Returns; Check: NullBlankProfile; actual outcome: Success
SELECT 'ReturnID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([ReturnID]) AS NullCount, SUM(CASE WHEN [ReturnID] IS NOT NULL AND LTRIM(RTRIM([ReturnID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Returns] UNION ALL SELECT 'SalesID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([SalesID]) AS NullCount, SUM(CASE WHEN [SalesID] IS NOT NULL AND LTRIM(RTRIM([SalesID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Returns] UNION ALL SELECT 'ReturnDate' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([ReturnDate]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Returns] UNION ALL SELECT 'CustomerID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([CustomerID]) AS NullCount, SUM(CASE WHEN [CustomerID] IS NOT NULL AND LTRIM(RTRIM([CustomerID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Returns] UNION ALL SELECT 'ProductID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([ProductID]) AS NullCount, SUM(CASE WHEN [ProductID] IS NOT NULL AND LTRIM(RTRIM([ProductID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Returns] UNION ALL SELECT 'ReturnQuantity' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([ReturnQuantity]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Returns] UNION ALL SELECT 'ReturnReason' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([ReturnReason]) AS NullCount, SUM(CASE WHEN [ReturnReason] IS NOT NULL AND LTRIM(RTRIM([ReturnReason]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Returns] UNION ALL SELECT 'RefundAmount' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([RefundAmount]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Returns; Check: DuplicateKey; actual outcome: Success
SELECT COUNT_BIG(*) AS DuplicateGroups,COALESCE(SUM(n-1),0) AS ExcessRows FROM (SELECT [ReturnID],COUNT_BIG(*) n FROM [dbo].[Returns] GROUP BY [ReturnID] HAVING COUNT_BIG(*)>1) d;
GO

-- Context: Bronze; Table: Returns; Check: DateProfile:ReturnDate; actual outcome: Success
SELECT MIN([ReturnDate]) AS MinDate,MAX([ReturnDate]) AS MaxDate,SUM(CASE WHEN [ReturnDate] IS NOT NULL AND TRY_CONVERT(date,[ReturnDate]) IS NULL THEN 1 ELSE 0 END) AS InvalidDates FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Returns; Check: NumericProfile:ReturnQuantity; actual outcome: Success
SELECT MIN([ReturnQuantity]) AS MinValue,MAX([ReturnQuantity]) AS MaxValue,SUM(CONVERT(decimal(38,6),[ReturnQuantity])) AS Total,SUM(CASE WHEN [ReturnQuantity]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Returns; Check: NumericProfile:RefundAmount; actual outcome: Success
SELECT MIN([RefundAmount]) AS MinValue,MAX([RefundAmount]) AS MaxValue,SUM(CONVERT(decimal(38,6),[RefundAmount])) AS Total,SUM(CASE WHEN [RefundAmount]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Returns; Check: TextProfile:ReturnID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [ReturnID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([ReturnID])<>DATALENGTH(LTRIM(RTRIM([ReturnID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[ReturnID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([ReturnID]))))) AS NormalizedDistinct FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Returns; Check: TextProfile:SalesID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [SalesID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([SalesID])<>DATALENGTH(LTRIM(RTRIM([SalesID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[SalesID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([SalesID]))))) AS NormalizedDistinct FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Returns; Check: TextProfile:CustomerID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [CustomerID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([CustomerID])<>DATALENGTH(LTRIM(RTRIM([CustomerID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[CustomerID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([CustomerID]))))) AS NormalizedDistinct FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Returns; Check: TextProfile:ProductID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [ProductID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([ProductID])<>DATALENGTH(LTRIM(RTRIM([ProductID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[ProductID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([ProductID]))))) AS NormalizedDistinct FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Returns; Check: TextProfile:ReturnReason; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [ReturnReason]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([ReturnReason])<>DATALENGTH(LTRIM(RTRIM([ReturnReason]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[ReturnReason])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([ReturnReason]))))) AS NormalizedDistinct FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Returns; Check: Categories:ReturnReason; actual outcome: Success
SELECT TOP (100) [ReturnReason] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Returns] GROUP BY [ReturnReason] ORDER BY COUNT_BIG(*) DESC,[ReturnReason];
GO

-- Context: Bronze; Table: Promotions; Check: RowCount; actual outcome: Failed
-- Historical failed request: SELECT COUNT(*) AS RowCount FROM [dbo].[Promotions]

-- Context: Bronze; Table: Promotions; Check: NullBlankProfile; actual outcome: Success
SELECT 'PromotionID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([PromotionID]) AS NullCount, SUM(CASE WHEN [PromotionID] IS NOT NULL AND LTRIM(RTRIM([PromotionID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Promotions] UNION ALL SELECT 'PromotionName' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([PromotionName]) AS NullCount, SUM(CASE WHEN [PromotionName] IS NOT NULL AND LTRIM(RTRIM([PromotionName]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Promotions] UNION ALL SELECT 'PromotionType' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([PromotionType]) AS NullCount, SUM(CASE WHEN [PromotionType] IS NOT NULL AND LTRIM(RTRIM([PromotionType]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Promotions] UNION ALL SELECT 'StartDate' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([StartDate]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Promotions] UNION ALL SELECT 'EndDate' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([EndDate]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Promotions] UNION ALL SELECT 'DiscountPercent' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([DiscountPercent]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Promotions];
GO

-- Context: Bronze; Table: Promotions; Check: DuplicateKey; actual outcome: Success
SELECT COUNT_BIG(*) AS DuplicateGroups,COALESCE(SUM(n-1),0) AS ExcessRows FROM (SELECT [PromotionID],COUNT_BIG(*) n FROM [dbo].[Promotions] GROUP BY [PromotionID] HAVING COUNT_BIG(*)>1) d;
GO

-- Context: Bronze; Table: Promotions; Check: DateProfile:StartDate; actual outcome: Success
SELECT MIN([StartDate]) AS MinDate,MAX([StartDate]) AS MaxDate,SUM(CASE WHEN [StartDate] IS NOT NULL AND TRY_CONVERT(date,[StartDate]) IS NULL THEN 1 ELSE 0 END) AS InvalidDates FROM [dbo].[Promotions];
GO

-- Context: Bronze; Table: Promotions; Check: DateProfile:EndDate; actual outcome: Success
SELECT MIN([EndDate]) AS MinDate,MAX([EndDate]) AS MaxDate,SUM(CASE WHEN [EndDate] IS NOT NULL AND TRY_CONVERT(date,[EndDate]) IS NULL THEN 1 ELSE 0 END) AS InvalidDates FROM [dbo].[Promotions];
GO

-- Context: Bronze; Table: Promotions; Check: NumericProfile:DiscountPercent; actual outcome: Success
SELECT MIN([DiscountPercent]) AS MinValue,MAX([DiscountPercent]) AS MaxValue,SUM(CONVERT(decimal(38,6),[DiscountPercent])) AS Total,SUM(CASE WHEN [DiscountPercent]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Promotions];
GO

-- Context: Bronze; Table: Promotions; Check: TextProfile:PromotionID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [PromotionID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([PromotionID])<>DATALENGTH(LTRIM(RTRIM([PromotionID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[PromotionID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([PromotionID]))))) AS NormalizedDistinct FROM [dbo].[Promotions];
GO

-- Context: Bronze; Table: Promotions; Check: TextProfile:PromotionName; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [PromotionName]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([PromotionName])<>DATALENGTH(LTRIM(RTRIM([PromotionName]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[PromotionName])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([PromotionName]))))) AS NormalizedDistinct FROM [dbo].[Promotions];
GO

-- Context: Bronze; Table: Promotions; Check: TextProfile:PromotionType; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [PromotionType]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([PromotionType])<>DATALENGTH(LTRIM(RTRIM([PromotionType]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[PromotionType])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([PromotionType]))))) AS NormalizedDistinct FROM [dbo].[Promotions];
GO

-- Context: Bronze; Table: Promotions; Check: Categories:PromotionType; actual outcome: Success
SELECT TOP (100) [PromotionType] AS Value,COUNT_BIG(*) AS Frequency FROM [dbo].[Promotions] GROUP BY [PromotionType] ORDER BY COUNT_BIG(*) DESC,[PromotionType];
GO

-- Context: Bronze; Table: Targets; Check: RowCount; actual outcome: Failed
-- Historical failed request: SELECT COUNT(*) AS RowCount FROM [dbo].[Targets]

-- Context: Bronze; Table: Targets; Check: NullBlankProfile; actual outcome: Success
SELECT 'Month' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([Month]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Targets] UNION ALL SELECT 'StoreID' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([StoreID]) AS NullCount, SUM(CASE WHEN [StoreID] IS NOT NULL AND LTRIM(RTRIM([StoreID]))='' THEN CAST(1 AS bigint) ELSE 0 END) AS BlankCount FROM [dbo].[Targets] UNION ALL SELECT 'SalesTarget' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([SalesTarget]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Targets] UNION ALL SELECT 'ProfitTarget' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([ProfitTarget]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Targets] UNION ALL SELECT 'CustomerTarget' AS ColumnName, COUNT_BIG(*)-COUNT_BIG([CustomerTarget]) AS NullCount, CAST(NULL AS bigint) AS BlankCount FROM [dbo].[Targets];
GO

-- Context: Bronze; Table: Targets; Check: DuplicateKey; actual outcome: Success
SELECT COUNT_BIG(*) AS DuplicateGroups,COALESCE(SUM(n-1),0) AS ExcessRows FROM (SELECT [Month],[StoreID],COUNT_BIG(*) n FROM [dbo].[Targets] GROUP BY [Month],[StoreID] HAVING COUNT_BIG(*)>1) d;
GO

-- Context: Bronze; Table: Targets; Check: DateProfile:Month; actual outcome: Success
SELECT MIN([Month]) AS MinDate,MAX([Month]) AS MaxDate,SUM(CASE WHEN [Month] IS NOT NULL AND TRY_CONVERT(date,[Month]) IS NULL THEN 1 ELSE 0 END) AS InvalidDates FROM [dbo].[Targets];
GO

-- Context: Bronze; Table: Targets; Check: NumericProfile:SalesTarget; actual outcome: Success
SELECT MIN([SalesTarget]) AS MinValue,MAX([SalesTarget]) AS MaxValue,SUM(CONVERT(decimal(38,6),[SalesTarget])) AS Total,SUM(CASE WHEN [SalesTarget]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Targets];
GO

-- Context: Bronze; Table: Targets; Check: NumericProfile:ProfitTarget; actual outcome: Success
SELECT MIN([ProfitTarget]) AS MinValue,MAX([ProfitTarget]) AS MaxValue,SUM(CONVERT(decimal(38,6),[ProfitTarget])) AS Total,SUM(CASE WHEN [ProfitTarget]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Targets];
GO

-- Context: Bronze; Table: Targets; Check: NumericProfile:CustomerTarget; actual outcome: Success
SELECT MIN([CustomerTarget]) AS MinValue,MAX([CustomerTarget]) AS MaxValue,SUM(CONVERT(decimal(38,6),[CustomerTarget])) AS Total,SUM(CASE WHEN [CustomerTarget]<0 THEN CAST(1 AS bigint) ELSE 0 END) AS NegativeCount FROM [dbo].[Targets];
GO

-- Context: Bronze; Table: Targets; Check: TextProfile:StoreID; actual outcome: Success
SELECT COUNT_BIG(DISTINCT [StoreID]) AS DistinctValues,SUM(CASE WHEN DATALENGTH([StoreID])<>DATALENGTH(LTRIM(RTRIM([StoreID]))) THEN CAST(1 AS bigint) ELSE 0 END) AS WhitespaceRows,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),[StoreID])) AS ExactDistinct,COUNT_BIG(DISTINCT CONVERT(varbinary(8000),UPPER(LTRIM(RTRIM([StoreID]))))) AS NormalizedDistinct FROM [dbo].[Targets];
GO

-- Context: Bronze; Table: Promotions; Check: PromotionDateOrder; actual outcome: Success
SELECT COUNT_BIG(*) AS Violations FROM [dbo].[Promotions] WHERE [EndDate]<[StartDate];
GO

-- Context: Bronze; Table: Promotions; Check: DiscountPercentRange; actual outcome: Success
SELECT COUNT_BIG(*) AS Violations FROM [dbo].[Promotions] WHERE [DiscountPercent]<0 OR [DiscountPercent]>100;
GO

-- Context: Bronze; Table: Customers; Check: AgeRange; actual outcome: Success
SELECT COUNT_BIG(*) AS Violations FROM [dbo].[Customers] WHERE [Age]<0 OR [Age]>120;
GO

-- Context: Bronze; Table: Returns; Check: ReturnQuantityPositive; actual outcome: Success
SELECT COUNT_BIG(*) AS Violations FROM [dbo].[Returns] WHERE [ReturnQuantity]<=0;
GO

-- Context: Bronze; Table: Targets; Check: MonthlyGrain; actual outcome: Success
SELECT COUNT_BIG(*) AS Violations FROM [dbo].[Targets] WHERE DAY([Month])<>1;
GO

-- Context: Bronze; Table: Sales; Check: Reference:CustomerID->Customers; actual outcome: Success
SELECT COUNT_BIG(*) AS OrphanRows,COUNT_BIG(DISTINCT c.[CustomerID]) AS OrphanKeys FROM [dbo].[Sales] c WHERE c.[CustomerID] IS NOT NULL AND LTRIM(RTRIM(c.[CustomerID]))<>'' AND NOT EXISTS (SELECT 1 FROM [dbo].[Customers] p WHERE p.[CustomerID]=c.[CustomerID]);
GO

-- Context: Bronze; Table: Sales; Check: Reference:ProductID->Products; actual outcome: Success
SELECT COUNT_BIG(*) AS OrphanRows,COUNT_BIG(DISTINCT c.[ProductID]) AS OrphanKeys FROM [dbo].[Sales] c WHERE c.[ProductID] IS NOT NULL AND LTRIM(RTRIM(c.[ProductID]))<>'' AND NOT EXISTS (SELECT 1 FROM [dbo].[Products] p WHERE p.[ProductID]=c.[ProductID]);
GO

-- Context: Bronze; Table: Sales; Check: Reference:StoreID->Stores; actual outcome: Success
SELECT COUNT_BIG(*) AS OrphanRows,COUNT_BIG(DISTINCT c.[StoreID]) AS OrphanKeys FROM [dbo].[Sales] c WHERE c.[StoreID] IS NOT NULL AND LTRIM(RTRIM(c.[StoreID]))<>'' AND NOT EXISTS (SELECT 1 FROM [dbo].[Stores] p WHERE p.[StoreID]=c.[StoreID]);
GO

-- Context: Bronze; Table: Returns; Check: Reference:SalesID->Sales; actual outcome: Success
SELECT COUNT_BIG(*) AS OrphanRows,COUNT_BIG(DISTINCT c.[SalesID]) AS OrphanKeys FROM [dbo].[Returns] c WHERE c.[SalesID] IS NOT NULL AND LTRIM(RTRIM(c.[SalesID]))<>'' AND NOT EXISTS (SELECT 1 FROM [dbo].[Sales] p WHERE p.[SalesID]=c.[SalesID]);
GO

-- Context: Bronze; Table: Returns; Check: Reference:CustomerID->Customers; actual outcome: Success
SELECT COUNT_BIG(*) AS OrphanRows,COUNT_BIG(DISTINCT c.[CustomerID]) AS OrphanKeys FROM [dbo].[Returns] c WHERE c.[CustomerID] IS NOT NULL AND LTRIM(RTRIM(c.[CustomerID]))<>'' AND NOT EXISTS (SELECT 1 FROM [dbo].[Customers] p WHERE p.[CustomerID]=c.[CustomerID]);
GO

-- Context: Bronze; Table: Returns; Check: Reference:ProductID->Products; actual outcome: Success
SELECT COUNT_BIG(*) AS OrphanRows,COUNT_BIG(DISTINCT c.[ProductID]) AS OrphanKeys FROM [dbo].[Returns] c WHERE c.[ProductID] IS NOT NULL AND LTRIM(RTRIM(c.[ProductID]))<>'' AND NOT EXISTS (SELECT 1 FROM [dbo].[Products] p WHERE p.[ProductID]=c.[ProductID]);
GO

-- Context: Bronze; Table: Sales; Check: Reference:PromotionID->Promotions; actual outcome: Success
SELECT COUNT_BIG(*) AS OrphanRows,COUNT_BIG(DISTINCT c.[PromotionID]) AS OrphanKeys FROM [dbo].[Sales] c WHERE c.[PromotionID] IS NOT NULL AND LTRIM(RTRIM(c.[PromotionID]))<>'' AND NOT EXISTS (SELECT 1 FROM [dbo].[Promotions] p WHERE p.[PromotionID]=c.[PromotionID]);
GO

-- Context: Bronze; Table: Targets; Check: Reference:StoreID->Stores; actual outcome: Success
SELECT COUNT_BIG(*) AS OrphanRows,COUNT_BIG(DISTINCT c.[StoreID]) AS OrphanKeys FROM [dbo].[Targets] c WHERE c.[StoreID] IS NOT NULL AND LTRIM(RTRIM(c.[StoreID]))<>'' AND NOT EXISTS (SELECT 1 FROM [dbo].[Stores] p WHERE p.[StoreID]=c.[StoreID]);
GO

-- Context: Bronze; Table: Returns; Check: ReturnCustomerMismatch; actual outcome: Success
SELECT COUNT_BIG(*) AS Violations FROM dbo.Returns r JOIN dbo.Sales s ON s.SalesID=r.SalesID WHERE r.[CustomerID]<>s.[CustomerID];
GO

-- Context: Bronze; Table: Returns; Check: ReturnProductMismatch; actual outcome: Success
SELECT COUNT_BIG(*) AS Violations FROM dbo.Returns r JOIN dbo.Sales s ON s.SalesID=r.SalesID WHERE r.[ProductID]<>s.[ProductID];
GO

-- Context: Bronze; Table: Returns; Check: ReturnBeforeSale; actual outcome: Success
SELECT COUNT_BIG(*) AS Violations FROM dbo.Returns r JOIN dbo.Sales s ON s.SalesID=r.SalesID WHERE r.[ReturnDate]<CONVERT(date,s.[Date]);
GO

-- Context: Source localhost/RetailAnalytics; Table: Customers,Sales; Check: SourceConstraints; actual outcome: Success
SELECT tc.TABLE_NAME,tc.CONSTRAINT_TYPE,kcu.COLUMN_NAME,kcu.ORDINAL_POSITION FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu ON tc.CONSTRAINT_NAME=kcu.CONSTRAINT_NAME AND tc.CONSTRAINT_SCHEMA=kcu.CONSTRAINT_SCHEMA WHERE tc.TABLE_SCHEMA='dbo';
GO

-- Context: Source localhost/RetailAnalytics; Table: Customers,Sales; Check: SourceForeignKeys; actual outcome: Success
SELECT fk.name,OBJECT_NAME(fk.parent_object_id) ChildTable,pc.name ChildColumn,OBJECT_NAME(fk.referenced_object_id) ParentTable,rc.name ParentColumn FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id JOIN sys.columns pc ON pc.object_id=fkc.parent_object_id AND pc.column_id=fkc.parent_column_id JOIN sys.columns rc ON rc.object_id=fkc.referenced_object_id AND rc.column_id=fkc.referenced_column_id;
GO

-- Context: Source localhost/RetailAnalytics; Table: Customers; Check: SourceFingerprint; actual outcome: Failed
-- Historical failed request: SELECT COUNT_BIG(*) AS RowCount,COUNT_BIG(DISTINCT [CustomerID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM([CustomerID],[CustomerName],[Gender],[Age],[City],[State],[Country],[SignupDate],[Segment])) AS RowChecksum FROM dbo.[Customers]

-- Context: Bronze; Table: Customers; Check: BronzeFingerprint; actual outcome: Failed
-- Historical failed request: SELECT COUNT_BIG(*) AS RowCount,COUNT_BIG(DISTINCT [CustomerID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM([CustomerID],[CustomerName],[Gender],[Age],[City],[State],[Country],[SignupDate],[Segment])) AS RowChecksum FROM dbo.[Customers]

-- Context: Source localhost/RetailAnalytics; Table: Sales; Check: SourceFingerprint; actual outcome: Failed
-- Historical failed request: SELECT COUNT_BIG(*) AS RowCount,COUNT_BIG(DISTINCT [SalesID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM([SalesID],[Date],[CustomerID],[ProductID],[StoreID],[PromotionID],[Quantity],[UnitPrice],[Discount],[SalesAmount],[CostAmount])) AS RowChecksum FROM dbo.[Sales]

-- Context: Bronze; Table: Sales; Check: BronzeFingerprint; actual outcome: Failed
-- Historical failed request: SELECT COUNT_BIG(*) AS RowCount,COUNT_BIG(DISTINCT [SalesID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM([SalesID],[Date],[CustomerID],[ProductID],[StoreID],[PromotionID],[Quantity],[UnitPrice],[Discount],[SalesAmount],[CostAmount])) AS RowChecksum FROM dbo.[Sales]

-- Context: Bronze; Table: Returns; Check: CSVReconciliationRead; actual outcome: Success
SELECT [ReturnID],[SalesID],[ReturnDate],[CustomerID],[ProductID],[ReturnQuantity],[ReturnReason],[RefundAmount] FROM dbo.[Returns];
GO

-- Context: Bronze; Table: Promotions; Check: CSVReconciliationRead; actual outcome: Success
SELECT [PromotionID],[PromotionName],[PromotionType],[StartDate],[EndDate],[DiscountPercent] FROM dbo.[Promotions];
GO

-- Context: Bronze; Table: Targets; Check: CSVReconciliationRead; actual outcome: Success
SELECT [Month],[StoreID],[SalesTarget],[ProfitTarget],[CustomerTarget] FROM dbo.[Targets];
GO

-- Context: Bronze; Table: Customers; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Sales; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Products; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Stores; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Returns; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Promotions; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Promotions];
GO

-- Context: Bronze; Table: Targets; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Targets];
GO

-- Context: Source localhost/RetailAnalytics; Table: Customers; Check: SourceFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [CustomerID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[CustomerName]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Gender]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Age]),CONVERT(nvarchar(4000),[City]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[State]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Country]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[SignupDate]),126),CONVERT(nvarchar(4000),[Segment]) COLLATE Latin1_General_100_BIN2)) AS RowChecksum FROM dbo.[Customers];
GO

-- Context: Bronze; Table: Customers; Check: BronzeFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [CustomerID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[CustomerName]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Gender]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Age]),CONVERT(nvarchar(4000),[City]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[State]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Country]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[SignupDate]),126),CONVERT(nvarchar(4000),[Segment]) COLLATE Latin1_General_100_BIN2)) AS RowChecksum FROM dbo.[Customers];
GO

-- Context: Source localhost/RetailAnalytics; Table: Customers; Check: ExactSourceRead; actual outcome: Success
SELECT [CustomerID],[CustomerName],[Gender],[Age],[City],[State],[Country],[SignupDate],[Segment] FROM dbo.[Customers];
GO

-- Context: Bronze; Table: Customers; Check: ExactBronzeRead; actual outcome: Success
SELECT [CustomerID],[CustomerName],[Gender],[Age],[City],[State],[Country],[SignupDate],[Segment] FROM dbo.[Customers];
GO

-- Context: Source localhost/RetailAnalytics; Table: Sales; Check: SourceFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [SalesID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[SalesID]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[Date]),126),CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[ProductID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[StoreID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[PromotionID]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Quantity]),CONVERT(decimal(38,6),[UnitPrice]),CONVERT(decimal(38,6),[Discount]),CONVERT(decimal(38,6),[SalesAmount]),CONVERT(decimal(38,6),[CostAmount]))) AS RowChecksum FROM dbo.[Sales];
GO

-- Context: Bronze; Table: Sales; Check: BronzeFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [SalesID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[SalesID]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[Date]),126),CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[ProductID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[StoreID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[PromotionID]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Quantity]),CONVERT(decimal(38,6),[UnitPrice]),CONVERT(decimal(38,6),[Discount]),CONVERT(decimal(38,6),[SalesAmount]),CONVERT(decimal(38,6),[CostAmount]))) AS RowChecksum FROM dbo.[Sales];
GO

-- Context: Bronze; Table: Customers; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Sales; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Products; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Stores; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Returns; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Promotions; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Promotions];
GO

-- Context: Bronze; Table: Targets; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Targets];
GO

-- Context: Source localhost/RetailAnalytics; Table: Customers; Check: SourceFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [CustomerID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[CustomerName]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Gender]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Age]),CONVERT(nvarchar(4000),[City]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[State]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Country]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[SignupDate]),126),CONVERT(nvarchar(4000),[Segment]) COLLATE Latin1_General_100_BIN2)) AS RowChecksum FROM dbo.[Customers];
GO

-- Context: Bronze; Table: Customers; Check: BronzeFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [CustomerID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[CustomerName]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Gender]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Age]),CONVERT(nvarchar(4000),[City]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[State]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Country]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[SignupDate]),126),CONVERT(nvarchar(4000),[Segment]) COLLATE Latin1_General_100_BIN2)) AS RowChecksum FROM dbo.[Customers];
GO

-- Context: Source localhost/RetailAnalytics; Table: Customers; Check: ExactSourceRead; actual outcome: Success
SELECT [CustomerID],[CustomerName],[Gender],[Age],[City],[State],[Country],[SignupDate],[Segment] FROM dbo.[Customers];
GO

-- Context: Bronze; Table: Customers; Check: ExactBronzeRead; actual outcome: Success
SELECT [CustomerID],[CustomerName],[Gender],[Age],[City],[State],[Country],[SignupDate],[Segment] FROM dbo.[Customers];
GO

-- Context: Source localhost/RetailAnalytics; Table: Sales; Check: SourceFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [SalesID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[SalesID]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[Date]),126),CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[ProductID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[StoreID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[PromotionID]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Quantity]),CONVERT(decimal(38,6),[UnitPrice]),CONVERT(decimal(38,6),[Discount]),CONVERT(decimal(38,6),[SalesAmount]),CONVERT(decimal(38,6),[CostAmount]))) AS RowChecksum FROM dbo.[Sales];
GO

-- Context: Bronze; Table: Sales; Check: BronzeFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [SalesID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[SalesID]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[Date]),126),CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[ProductID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[StoreID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[PromotionID]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Quantity]),CONVERT(decimal(38,6),[UnitPrice]),CONVERT(decimal(38,6),[Discount]),CONVERT(decimal(38,6),[SalesAmount]),CONVERT(decimal(38,6),[CostAmount]))) AS RowChecksum FROM dbo.[Sales];
GO

-- Context: Source; Table: Sales; Check: OrderedSHA256Read; actual outcome: Success
SELECT HASHBYTES('SHA2_256',CONCAT(CONVERT(nvarchar(max),N''),CASE WHEN [SalesID] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[SalesID])),N':',CONVERT(nvarchar(max),[SalesID]),N';') END,CASE WHEN [Date] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(33),CONVERT(datetime2(7),[Date]),126)),N':',CONVERT(nvarchar(33),CONVERT(datetime2(7),[Date]),126),N';') END,CASE WHEN [CustomerID] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[CustomerID])),N':',CONVERT(nvarchar(max),[CustomerID]),N';') END,CASE WHEN [ProductID] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[ProductID])),N':',CONVERT(nvarchar(max),[ProductID]),N';') END,CASE WHEN [StoreID] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[StoreID])),N':',CONVERT(nvarchar(max),[StoreID]),N';') END,CASE WHEN [PromotionID] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[PromotionID])),N':',CONVERT(nvarchar(max),[PromotionID]),N';') END,CASE WHEN [Quantity] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[Quantity])),N':',CONVERT(nvarchar(max),[Quantity]),N';') END,CASE WHEN [UnitPrice] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(80),CONVERT(decimal(38,6),[UnitPrice]))),N':',CONVERT(nvarchar(80),CONVERT(decimal(38,6),[UnitPrice])),N';') END,CASE WHEN [Discount] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(80),CONVERT(decimal(38,6),[Discount]))),N':',CONVERT(nvarchar(80),CONVERT(decimal(38,6),[Discount])),N';') END,CASE WHEN [SalesAmount] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(80),CONVERT(decimal(38,6),[SalesAmount]))),N':',CONVERT(nvarchar(80),CONVERT(decimal(38,6),[SalesAmount])),N';') END,CASE WHEN [CostAmount] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(80),CONVERT(decimal(38,6),[CostAmount]))),N':',CONVERT(nvarchar(80),CONVERT(decimal(38,6),[CostAmount])),N';') END)) AS RowHash FROM dbo.Sales ORDER BY SalesID COLLATE Latin1_General_100_BIN2;
GO

-- Context: Bronze; Table: Sales; Check: OrderedSHA256Read; actual outcome: Success
SELECT HASHBYTES('SHA2_256',CONCAT(CONVERT(nvarchar(max),N''),CASE WHEN [SalesID] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[SalesID])),N':',CONVERT(nvarchar(max),[SalesID]),N';') END,CASE WHEN [Date] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(33),CONVERT(datetime2(7),[Date]),126)),N':',CONVERT(nvarchar(33),CONVERT(datetime2(7),[Date]),126),N';') END,CASE WHEN [CustomerID] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[CustomerID])),N':',CONVERT(nvarchar(max),[CustomerID]),N';') END,CASE WHEN [ProductID] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[ProductID])),N':',CONVERT(nvarchar(max),[ProductID]),N';') END,CASE WHEN [StoreID] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[StoreID])),N':',CONVERT(nvarchar(max),[StoreID]),N';') END,CASE WHEN [PromotionID] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[PromotionID])),N':',CONVERT(nvarchar(max),[PromotionID]),N';') END,CASE WHEN [Quantity] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(max),[Quantity])),N':',CONVERT(nvarchar(max),[Quantity]),N';') END,CASE WHEN [UnitPrice] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(80),CONVERT(decimal(38,6),[UnitPrice]))),N':',CONVERT(nvarchar(80),CONVERT(decimal(38,6),[UnitPrice])),N';') END,CASE WHEN [Discount] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(80),CONVERT(decimal(38,6),[Discount]))),N':',CONVERT(nvarchar(80),CONVERT(decimal(38,6),[Discount])),N';') END,CASE WHEN [SalesAmount] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(80),CONVERT(decimal(38,6),[SalesAmount]))),N':',CONVERT(nvarchar(80),CONVERT(decimal(38,6),[SalesAmount])),N';') END,CASE WHEN [CostAmount] IS NULL THEN N'N;' ELSE CONCAT(N'V',DATALENGTH(CONVERT(nvarchar(80),CONVERT(decimal(38,6),[CostAmount]))),N':',CONVERT(nvarchar(80),CONVERT(decimal(38,6),[CostAmount])),N';') END)) AS RowHash FROM dbo.Sales ORDER BY SalesID COLLATE Latin1_General_100_BIN2;
GO

-- Context: Bronze; Table: Customers; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Customers];
GO

-- Context: Bronze; Table: Sales; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Sales];
GO

-- Context: Bronze; Table: Products; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Products];
GO

-- Context: Bronze; Table: Stores; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Stores];
GO

-- Context: Bronze; Table: Returns; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Returns];
GO

-- Context: Bronze; Table: Promotions; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Promotions];
GO

-- Context: Bronze; Table: Targets; Check: RowCountRerun; actual outcome: Success
SELECT COUNT(*) AS [RowCount] FROM [dbo].[Targets];
GO

-- Context: Source localhost/RetailAnalytics; Table: Customers; Check: SourceFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [CustomerID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[CustomerName]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Gender]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Age]),CONVERT(nvarchar(4000),[City]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[State]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Country]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[SignupDate]),126),CONVERT(nvarchar(4000),[Segment]) COLLATE Latin1_General_100_BIN2)) AS RowChecksum FROM dbo.[Customers];
GO

-- Context: Bronze; Table: Customers; Check: BronzeFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [CustomerID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[CustomerName]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Gender]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Age]),CONVERT(nvarchar(4000),[City]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[State]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[Country]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[SignupDate]),126),CONVERT(nvarchar(4000),[Segment]) COLLATE Latin1_General_100_BIN2)) AS RowChecksum FROM dbo.[Customers];
GO

-- Context: Source localhost/RetailAnalytics; Table: Sales; Check: SourceFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [SalesID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[SalesID]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[Date]),126),CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[ProductID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[StoreID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[PromotionID]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Quantity]),CONVERT(decimal(38,6),[UnitPrice]),CONVERT(decimal(38,6),[Discount]),CONVERT(decimal(38,6),[SalesAmount]),CONVERT(decimal(38,6),[CostAmount]))) AS RowChecksum FROM dbo.[Sales];
GO

-- Context: Bronze; Table: Sales; Check: BronzeFingerprintRerun; actual outcome: Success
SELECT COUNT_BIG(*) AS [RowCount],COUNT_BIG(DISTINCT [SalesID]) AS DistinctKeys,CHECKSUM_AGG(BINARY_CHECKSUM(CONVERT(nvarchar(4000),[SalesID]) COLLATE Latin1_General_100_BIN2,CONVERT(varchar(33),CONVERT(datetime2(7),[Date]),126),CONVERT(nvarchar(4000),[CustomerID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[ProductID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[StoreID]) COLLATE Latin1_General_100_BIN2,CONVERT(nvarchar(4000),[PromotionID]) COLLATE Latin1_General_100_BIN2,CONVERT(bigint,[Quantity]),CONVERT(decimal(38,6),[UnitPrice]),CONVERT(decimal(38,6),[Discount]),CONVERT(decimal(38,6),[SalesAmount]),CONVERT(decimal(38,6),[CostAmount]))) AS RowChecksum FROM dbo.[Sales];
GO

-- Context: Source localhost/RetailAnalytics; Table: Customers; Check: ExactSourceRead; actual outcome: Success
SELECT [CustomerID],[CustomerName],[Gender],[Age],[City],[State],[Country],[SignupDate],[Segment] FROM dbo.[Customers];
GO

-- Context: Bronze; Table: Customers; Check: ExactBronzeRead; actual outcome: Success
SELECT [CustomerID],[CustomerName],[Gender],[Age],[City],[State],[Country],[SignupDate],[Segment] FROM dbo.[Customers];
GO

-- Context: Bronze; Table: ALL; Check: SchemaWithDateTimePrecision; actual outcome: Success
SELECT TABLE_SCHEMA,TABLE_NAME,COLUMN_NAME,ORDINAL_POSITION,DATA_TYPE,IS_NULLABLE,CHARACTER_MAXIMUM_LENGTH,NUMERIC_PRECISION,NUMERIC_SCALE,DATETIME_PRECISION FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' ORDER BY TABLE_NAME,ORDINAL_POSITION;
GO

