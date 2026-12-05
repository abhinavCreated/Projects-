/*
Run this first in SSMS, connected to your server.

# 1. Create the database
# 2. Create the raw table, using the same column names as the CSV header
# 3. Load the CSV into the raw table

There are two ways to do step 3. Use Option A if you are unsure.

Option A (recommended): in SSMS, right-click the database > Tasks > Import Flat File..., choose
data/raw/instagram_data_india.csv, name the table top_india_instagram, keep every column as text
(nvarchar) except "#". Skip step 2 and the BULK INSERT below in that case.

Option B: BULK INSERT as below. Copy the CSV to C:\data\ first so the SQL Server service can read it.
The file is UTF-8 and contains emoji and Hindi/Punjabi characters, which is why the columns are NVARCHAR
and CODEPAGE is 65001. This statement needs SQL Server 2017 or newer, and I have not been able to run it,
so fall back to Option A if it errors.
*/

-- 1.
IF DB_ID('instagram_db') IS NULL
    CREATE DATABASE instagram_db;
GO

USE instagram_db;
GO

-- 2.
IF OBJECT_ID('dbo.top_india_instagram', 'U') IS NOT NULL
    DROP TABLE dbo.top_india_instagram;
GO

CREATE TABLE dbo.top_india_instagram (
    [#]                   INT            NULL,
    [NAME]                NVARCHAR(300)  NULL,   -- 'Display name @handle'
    [FOLLOWERS]           NVARCHAR(50)   NULL,   -- text such as '267.1M'
    [ER]                  NVARCHAR(50)   NULL,   -- text such as '0.02%'
    [COUNTRY]             NVARCHAR(50)   NULL,
    [TOPIC OF INFLUENCE]  NVARCHAR(300)  NULL,
    [POTENTIAL REACH]     NVARCHAR(50)   NULL    -- text such as '80.1M'
);
GO

-- 3. Option B
BULK INSERT dbo.top_india_instagram
FROM 'C:\data\instagram_data_india.csv'
WITH (
    FORMAT = 'CSV',
    FIELDQUOTE = '"',
    FIRSTROW = 2,
    CODEPAGE = '65001'
);
GO

-- Quick look: should return 100 rows
SELECT COUNT(*) AS rows_loaded FROM dbo.top_india_instagram;
GO
