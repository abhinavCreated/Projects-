/*
# 1. Select the required columns
# 2. Extract the display name and the Instagram handle from the 'NAME' column ('Display name @handle')
# 3. Convert the text numbers ('267.1M', '0.02%') into real numbers
# 4. Create a view to store the transformed data
*/

USE instagram_db;
GO

-- 4.
CREATE OR ALTER VIEW dbo.view_india_instagram AS

SELECT
    -- 2. Everything before the '@'. One account ('@parineetichopra') has no display name,
    --    so when '@' is the first character we use the handle instead.
    CAST(
        CASE
            WHEN CHARINDEX('@', [NAME]) > 1
                THEN LTRIM(RTRIM(SUBSTRING([NAME], 1, CHARINDEX('@', [NAME]) - 1)))
            ELSE SUBSTRING([NAME], CHARINDEX('@', [NAME]) + 1, LEN([NAME]))
        END AS NVARCHAR(100))                                                          AS influencer_name,

    -- 2. Everything after the '@'
    CAST(SUBSTRING([NAME], CHARINDEX('@', [NAME]) + 1, LEN([NAME])) AS VARCHAR(100))   AS instagram_handle,

    -- 3. '267.1M' -> 267100000
    CAST(CAST(REPLACE([FOLLOWERS], 'M', '') AS DECIMAL(10,2)) * 1000000 AS INT)        AS total_followers,

    -- 3. '0.02%' -> 0.02
    CAST(REPLACE([ER], '%', '') AS DECIMAL(5,2))                                       AS engagement_rate_pct,

    -- 3. '80.1M' -> 80100000
    CAST(CAST(REPLACE([POTENTIAL REACH], 'M', '') AS DECIMAL(10,2)) * 1000000 AS INT)  AS potential_reach,

    CAST([TOPIC OF INFLUENCE] AS NVARCHAR(300))                                        AS topic_of_influence

-- 1.
FROM
    dbo.top_india_instagram;
GO
