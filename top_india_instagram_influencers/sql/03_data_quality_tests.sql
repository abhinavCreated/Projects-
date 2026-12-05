/*
Data quality tests. Run each block and compare with the expected result in the comment.
Take a screenshot of each result for the README (assets/images/).
*/

USE instagram_db;
GO

-- 1. Row count check. Expected: 100
SELECT
    COUNT(*) AS no_of_rows
FROM
    dbo.view_india_instagram;


-- 2. Column count check. Expected: 6
SELECT
    COUNT(*) AS column_count
FROM
    INFORMATION_SCHEMA.COLUMNS
WHERE
    TABLE_NAME = 'view_india_instagram';


-- 3. Data type check. Expected:
--    influencer_name nvarchar | instagram_handle varchar | total_followers int
--    engagement_rate_pct decimal | potential_reach int | topic_of_influence nvarchar
SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM
    INFORMATION_SCHEMA.COLUMNS
WHERE
    TABLE_NAME = 'view_india_instagram';


-- 4. Duplicate count check, by influencer name. Expected: no rows
SELECT
    influencer_name,
    COUNT(*) AS duplicate_count
FROM
    dbo.view_india_instagram
GROUP BY
    influencer_name
HAVING
    COUNT(*) > 1;


-- 5. Duplicate count check, by Instagram handle. Expected: no rows
SELECT
    instagram_handle,
    COUNT(*) AS duplicate_count
FROM
    dbo.view_india_instagram
GROUP BY
    instagram_handle
HAVING
    COUNT(*) > 1;


-- 6. Null and blank check. Expected: every count is 0
SELECT
    SUM(CASE WHEN influencer_name IS NULL OR LTRIM(RTRIM(influencer_name)) = '' THEN 1 ELSE 0 END) AS blank_names,
    SUM(CASE WHEN instagram_handle IS NULL OR instagram_handle = ''             THEN 1 ELSE 0 END) AS blank_handles,
    SUM(CASE WHEN total_followers IS NULL OR total_followers <= 0               THEN 1 ELSE 0 END) AS bad_followers,
    SUM(CASE WHEN engagement_rate_pct IS NULL OR engagement_rate_pct NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END) AS bad_engagement_rate
FROM
    dbo.view_india_instagram;


-- 7. Unit check on the raw table. Expected: no rows
--    (the view assumes every follower count is in millions and every rate has a % sign)
SELECT
    [NAME], [FOLLOWERS], [ER], [POTENTIAL REACH]
FROM
    dbo.top_india_instagram
WHERE
    [FOLLOWERS] NOT LIKE '%M'
    OR [POTENTIAL REACH] NOT LIKE '%M'
    OR [ER] NOT LIKE '%[%]'
    OR CHARINDEX('@', [NAME]) = 0;
