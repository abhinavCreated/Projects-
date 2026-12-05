/*
Analysis queries. One block per question in the README.
The campaign scenarios at the end reuse the assumptions (conversion rate, product price, campaign fees)
from the project this one is modelled on. They are placeholders, not facts: change them to your own numbers.
*/

USE instagram_db;
GO

-- Q1. Who are the top 10 Instagram influencers with the most followers?
SELECT TOP 10
    influencer_name,
    instagram_handle,
    CAST(total_followers / 1000000.0 AS DECIMAL(10,1)) AS followers_m
FROM
    dbo.view_india_instagram
ORDER BY
    total_followers DESC, influencer_name;
GO


-- Q2. Which 3 influencers have the highest engagement rate?
SELECT TOP 3
    influencer_name,
    instagram_handle,
    engagement_rate_pct,
    CAST(total_followers / 1000000.0 AS DECIMAL(10,1)) AS followers_m
FROM
    dbo.view_india_instagram
ORDER BY
    engagement_rate_pct DESC, influencer_name;
GO


-- Q3. Which 3 influencers have the most estimated engagements per post?
--     (followers x engagement rate)
SELECT TOP 3
    influencer_name,
    instagram_handle,
    CAST(total_followers * engagement_rate_pct / 100.0 / 1000000.0 AS DECIMAL(10,2)) AS est_engagements_per_post_m,
    CAST(total_followers / 1000000.0 AS DECIMAL(10,1))                               AS followers_m,
    engagement_rate_pct
FROM
    dbo.view_india_instagram
ORDER BY
    total_followers * engagement_rate_pct DESC, influencer_name;
GO


-- Q4. Which 3 of the 10 most-followed influencers have the lowest engagement rate?
/*
# 1. Take the 10 most-followed influencers in a CTE
# 2. Sort them by engagement rate, lowest first
*/
WITH top10 AS (
    SELECT TOP 10
        influencer_name,
        instagram_handle,
        total_followers,
        engagement_rate_pct
    FROM
        dbo.view_india_instagram
    ORDER BY
        total_followers DESC
)
SELECT TOP 3
    influencer_name,
    instagram_handle,
    CAST(total_followers / 1000000.0 AS DECIMAL(10,1)) AS followers_m,
    engagement_rate_pct
FROM
    top10
ORDER BY
    engagement_rate_pct ASC, influencer_name;
GO


-- Q5. How does the average engagement rate change with follower count?
WITH banded AS (
    SELECT
        engagement_rate_pct,
        CASE
            WHEN total_followers >= 60000000 THEN '4. 60M and above'
            WHEN total_followers >= 30000000 THEN '3. 30M to 60M'
            WHEN total_followers >= 15000000 THEN '2. 15M to 30M'
            ELSE                                  '1. Under 15M'
        END AS follower_band
    FROM
        dbo.view_india_instagram
)
SELECT
    follower_band,
    COUNT(*)                                          AS influencers,
    CAST(AVG(engagement_rate_pct) AS DECIMAL(5,2))    AS avg_engagement_rate_pct
FROM
    banded
GROUP BY
    follower_band
ORDER BY
    follower_band;
GO


/* ---------------------------------------------------------------------------------------------
VALIDATION: potential return on three campaign ideas

"Potential reach" (the file's estimate of people reached per post) plays the role that
"average views per video" played in the original project.

# 1. Define variables
# 2. Calculate units sold, revenue and net profit from the potential reach
# 3. Filter the influencers (by handle)
# 4. Sort results by net profit (from highest to lowest)

Two accounts with very high engagement rates (sidhu_moosewala, sushantsinghrajput) belong to people who
have passed away, so they are left out of scenarios B and C.
--------------------------------------------------------------------------------------------- */

-- A. Product placement: the 3 most-followed influencers
-- 1.
DECLARE @conversionRate FLOAT = 0.02;       -- The conversion rate @ 2%
DECLARE @productCost    FLOAT = 5.0;        -- The product cost @ $5
DECLARE @campaignCost   FLOAT = 50000.0;    -- The campaign cost (one-time fee) @ $50,000

-- 2.
SELECT
    influencer_name,
    potential_reach,
    (potential_reach * @conversionRate)                                  AS potential_units_sold_per_post,
    (potential_reach * @conversionRate * @productCost)                   AS potential_revenue_per_post,
    ((potential_reach * @conversionRate * @productCost) - @campaignCost) AS net_profit
FROM
    dbo.view_india_instagram
-- 3.
WHERE
    instagram_handle IN ('virat.kohli', 'narendramodi', 'aliaabhatt')
-- 4.
ORDER BY
    net_profit DESC;
GO


-- B. Sponsored post series: the 3 eligible influencers with the highest engagement rate
-- 1.
DECLARE @conversionRate       FLOAT = 0.02;       -- The conversion rate @ 2%
DECLARE @productCost          FLOAT = 5.0;        -- The product cost @ $5
DECLARE @campaignCostPerPost  FLOAT = 5000.0;     -- The campaign cost per post @ $5,000
DECLARE @numberOfPosts        INT   = 11;         -- The number of posts (11)

-- 2.
SELECT
    influencer_name,
    potential_reach,
    (potential_reach * @conversionRate)                                                         AS potential_units_sold_per_post,
    (potential_reach * @conversionRate * @productCost)                                          AS potential_revenue_per_post,
    ((potential_reach * @conversionRate * @productCost) - (@campaignCostPerPost * @numberOfPosts)) AS net_profit
FROM
    dbo.view_india_instagram
-- 3.
WHERE
    instagram_handle IN ('mahi7781', 'carryminati', 'm___c___stan')
-- 4.
ORDER BY
    net_profit DESC;
GO


-- C. Influencer contract: the 3 eligible influencers with the most estimated engagements per post
-- 1.
DECLARE @conversionRate FLOAT = 0.02;        -- The conversion rate @ 2%
DECLARE @productCost    FLOAT = 5.0;         -- The product cost @ $5
DECLARE @campaignCost   FLOAT = 130000.0;    -- The campaign cost (3-month contract) @ $130,000

-- 2.
SELECT
    influencer_name,
    potential_reach,
    (potential_reach * @conversionRate)                                  AS potential_units_sold_per_post,
    (potential_reach * @conversionRate * @productCost)                   AS potential_revenue_per_post,
    ((potential_reach * @conversionRate * @productCost) - @campaignCost) AS net_profit
FROM
    dbo.view_india_instagram
-- 3.
WHERE
    instagram_handle IN ('narendramodi', 'mahi7781', 'rohitsharma45')
-- 4.
ORDER BY
    net_profit DESC;
GO
