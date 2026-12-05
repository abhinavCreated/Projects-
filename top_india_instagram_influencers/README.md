# Data Portfolio: CSV to Power BI, Top Instagram Influencers in India

> Structure and approach adapted from the [Top UK YouTubers 2024](https://github.com/sdw-online/top_uk_youtubers_2024) project by sdw-online. The data, SQL, DAX, analysis and conclusions in this repository are new and cover Instagram accounts in India. See [Credits](#credits).

# Table of contents

- [Objective](#objective)
- [Data source](#data-source)
- [Stages](#stages)
- [Design](#design)
  - [Dashboard components required](#dashboard-components-required)
  - [Dashboard mockup](#dashboard-mockup)
  - [Tools](#tools)
- [Development](#development)
  - [Pseudocode](#pseudocode)
  - [Data exploration notes](#data-exploration-notes)
  - [Data cleaning](#data-cleaning)
  - [Transform the data](#transform-the-data)
- [Testing](#testing)
  - [Data quality tests](#data-quality-tests)
- [Visualization](#visualization)
  - [Results](#results)
  - [DAX measures](#dax-measures)
- [Analysis](#analysis)
  - [Findings](#findings)
  - [Validation](#validation)
  - [Discovery](#discovery)
- [Recommendations](#recommendations)
  - [Potential ROI](#potential-roi)
  - [Action plan](#action-plan)
- [Limitations](#limitations)
- [How to reproduce](#how-to-reproduce)
- [Credits](#credits)

# Objective

- What is the key pain point?

The Head of Marketing wants to find out who the top Instagram influencers in India are, to decide which of them would be best to run marketing campaigns with.

- What is the ideal solution?

To create a dashboard that provides insights into the top Instagram influencers in India, including their
- follower count
- engagement rate
- estimated engagements per post, and
- potential reach

This will help the marketing team make informed decisions about which influencers to collaborate with for their marketing campaigns.

## User story

As the Head of Marketing, I want to use a dashboard that analyses Instagram influencer data in India.

This dashboard should allow me to identify the top performing influencers based on metrics like follower base and engagement rate.

With this information, I can make more informed decisions about which influencers are right to collaborate with, and therefore maximize how effective each marketing campaign is.


# Data source

- What data is needed to achieve our objective?

We need data on the top Instagram influencers in India that includes their
- display names and Instagram handles
- follower counts
- engagement rates
- potential reach

- Where is the data coming from?

The data is a CSV extract of the top 100 Instagram accounts in India, stored in [`data/raw/instagram_data_india.csv`](data/raw/instagram_data_india.csv). The file does not state when it was captured, and it contains no view, video or post counts.


# Stages

- Design
- Development
- Testing
- Analysis


# Design

## Dashboard components required

- What should the dashboard contain based on the requirements provided?

To understand what it should contain, we need to figure out what questions we need the dashboard to answer:

1. Who are the top 10 Instagram influencers with the most followers?
2. Which 3 influencers have the highest engagement rate?
3. Which 3 influencers have the most estimated engagements per post (followers x engagement rate)?
4. Which 3 of the 10 most-followed influencers have the lowest engagement rate?
5. How does the average engagement rate change with follower count?

For now, these are the questions we need to answer; this may change as we progress down our analysis.

## Dashboard mockup

- What should it look like?

Some of the data visuals that may be appropriate in answering our questions include:

1. Scorecards
2. Horizontal bar chart
3. Table
4. Column chart

| Area | Visual | Answers |
| --- | --- | --- |
| Top row | Scorecards: Influencer Count, Total Followers (M), Avg Engagement Rate (%) | Overall size of the list |
| Left | Horizontal bar chart: top 10 by followers | Question 1 |
| Middle | Table: influencer, followers, engagement rate, est. engagements per post | Questions 2, 3 and 4 |
| Right | Column chart: average engagement rate by follower band | Question 5 |

## Tools

| Tool | Purpose |
| --- | --- |
| Excel / CSV viewer | Exploring the data |
| SQL Server | Cleaning, testing, and analyzing the data |
| Power BI | Visualizing the data via interactive dashboards |
| Python (standard library) | Independent cross-check of the SQL results |
| GitHub | Hosting the project documentation and version control |


# Development

## Pseudocode

- What's the general approach in creating this solution from start to finish?

1. Get the data
2. Explore the data
3. Load the data into SQL Server
4. Clean the data with SQL
5. Test the data with SQL
6. Visualize the data in Power BI
7. Generate the findings based on the insights
8. Cross-check the findings independently in Python
9. Write the documentation + commentary
10. Publish the project to GitHub

## Data exploration notes

This is the stage where you have a scan of what's in the data: errors, inconsistencies, bugs, weird and corrupted characters etc.

- What are your initial observations with this dataset? What's caught your attention so far?

1. The file has the fields we need (name, followers, engagement rate, reach), so we have everything we need without contacting the client for more data.
2. The `NAME` column combines the display name and the Instagram handle, separated by an `@` symbol. We need to extract both.
3. One row (`@parineetichopra`) has no display name before the `@`, so the handle is used as the name for that row.
4. Display names contain emoji, Devanagari and Gurmukhi characters, and styled Unicode letters, so the text columns must be `NVARCHAR`. Some of these may not render in every font.
5. Followers, engagement rate and potential reach are stored as text (`267.1M`, `0.02%`), so they must be converted into numbers.
6. `COUNTRY` is "India" on every row and `#` is only a row rank, so neither is needed.
7. Potential reach is between 29.5% and 30.6% of followers on every row. It is a rough multiplier of the follower count and carries almost no extra information.
8. `TOPIC OF INFLUENCE` is free text made of run-together tags (for example `Sports Cricket Athlete`) that cannot be split reliably, so it is kept in the view but not analysed.
9. Some engagement rates look unreliable, and some accounts belong to people who have passed away. See [Limitations](#limitations).

## Data cleaning

- What do we expect the clean data to look like? (What should it contain? What constraints should we apply to it?)

The aim is to refine our dataset to ensure it is structured and ready for analysis.

The cleaned data should meet the following criteria and constraints:

- Only relevant columns should be retained.
- All data types should be appropriate for the contents of each column.
- No column should contain null values, indicating complete data for all records.

Below is a table outlining the constraints on our cleaned dataset:

| Property | Description |
| --- | --- |
| Number of Rows | 100 |
| Number of Columns | 6 |

And here is a tabular representation of the expected schema for the clean data:

| Column Name | Data Type | Nullable |
| --- | --- | --- |
| influencer_name | NVARCHAR | NO |
| instagram_handle | VARCHAR | NO |
| total_followers | INTEGER | NO |
| engagement_rate_pct | DECIMAL | NO |
| potential_reach | INTEGER | NO |
| topic_of_influence | NVARCHAR | NO |

- What steps are needed to clean and shape the data into the desired format?

1. Remove unnecessary columns by only selecting the ones you need
2. Extract the display name and the Instagram handle from the `NAME` column
3. Convert the text values (`267.1M`, `0.02%`) into numbers
4. Rename columns using aliases

### Transform the data

The raw CSV is loaded into `dbo.top_india_instagram` ([`sql/01_create_table_and_load.sql`](sql/01_create_table_and_load.sql)). The cleaning is stored as a view so the raw data is never changed:

```sql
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
```


# Testing

- What data quality and validation checks are you going to create?

Here are the data quality tests conducted. All of them are in [`sql/03_data_quality_tests.sql`](sql/03_data_quality_tests.sql):

| Test | Expected result |
| --- | --- |
| Row count check | 100 |
| Column count check | 6 |
| Data type check | text for name, handle and topic; numeric for followers, engagement rate and reach |
| Duplicate count check (name and handle) | no rows |
| Null and blank check | every count is 0 |
| Unit check on the raw table | no rows |

The same rules are also checked independently, outside the database, by [`python/verify_findings.py`](python/verify_findings.py).

<details>
<summary>Show the SQL for all tests</summary>

```sql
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
```

</details>


# Visualization

## Results

- What does the dashboard look like?

_The Power BI dashboard screenshot goes here once it is built from `view_india_instagram`._

## DAX measures

### 1. Total Followers (M)
```dax
Total Followers (M) = 
VAR million = 1000000
VAR sumOfFollowers = SUM(view_india_instagram[total_followers])
VAR totalFollowers = DIVIDE(sumOfFollowers, million)

RETURN totalFollowers
```

### 2. Total Potential Reach (M)
```dax
Total Potential Reach (M) = 
VAR million = 1000000
VAR sumOfReach = SUM(view_india_instagram[potential_reach])
VAR totalReach = DIVIDE(sumOfReach, million)

RETURN totalReach
```

### 3. Avg Engagement Rate (%)
```dax
Avg Engagement Rate (%) = 
VAR avgEngagementRate = AVERAGE(view_india_instagram[engagement_rate_pct])

RETURN avgEngagementRate
```

### 4. Est. Engagements per Post (M)
```dax
Est. Engagements per Post (M) = 
VAR million = 1000000
VAR sumOfEngagements = 
    SUMX(
        view_india_instagram,
        view_india_instagram[total_followers] * view_india_instagram[engagement_rate_pct] / 100
    )
VAR engagementsInMillions = DIVIDE(sumOfEngagements, million, BLANK())

RETURN engagementsInMillions
```

### 5. Influencer Count
```dax
Influencer Count = 
VAR influencerCount = COUNTROWS(view_india_instagram)

RETURN influencerCount
```

### 6. Follower Band (calculated column, used for the engagement-by-size chart)
```dax
Follower Band = 
SWITCH(
    TRUE(),
    view_india_instagram[total_followers] >= 60000000, "4. 60M and above",
    view_india_instagram[total_followers] >= 30000000, "3. 30M to 60M",
    view_india_instagram[total_followers] >= 15000000, "2. 15M to 30M",
    "1. Under 15M"
)
```


# Analysis

## Findings

- What did we find?

For this analysis, we're going to focus on the questions below to get the information we need for our marketing client. Every table in this section can be reproduced with [`sql/04_analysis_queries.sql`](sql/04_analysis_queries.sql) and cross-checked with `python/verify_findings.py`.

### 1. Who are the top 10 Instagram influencers with the most followers?

| Rank | Influencer | Handle | Followers (M) |
|---|---|---|---|
| 1 | Virat Kohli | @virat.kohli | 267.1 |
| 2 | Narendra Modi | @narendramodi | 87.3 |
| 3 | Alia Bhatt 💛 | @aliaabhatt | 83.7 |
| 4 | Katrina Kaif | @katrinakaif | 79.7 |
| 5 | दीपिका पादुकोण | @deepikapadukone | 78.9 |
| 6 | Neha Kakkar | @nehakakkar | 77.7 |
| 7 | Salman Khan | @beingsalmankhan | 69.2 |
| 8 | Akshay Kumar | @akshaykumar | 68.3 |
| 9 | disha patani (paatni) 🦋 | @dishapatani | 61.0 |
| 10 | Sunny Leone | @sunnyleone | 55.3 |

### 2. Which 3 influencers have the highest engagement rate?

| Rank | Influencer | Handle | Engagement rate (%) | Followers (M) |
|---|---|---|---|---|
| 1 | Sidhu Moosewala (ਮੂਸੇ ਆਲਾ) | @sidhu_moosewala | 23.22 | 13.9 |
| 2 | Sushant Singh Rajput | @sushantsinghrajput | 19.81 | 13.1 |
| 3 | MC STΔN 💔 | @m___c___stan | 13.19 | 11.1 |

### 3. Which 3 influencers have the most estimated engagements per post?

| Rank | Influencer | Handle | Est. engagements per post (M) | Followers (M) | Engagement rate (%) |
|---|---|---|---|---|---|
| 1 | M S Dhoni | @mahi7781 | 6.08 | 46.8 | 13.00 |
| 2 | Sidhu Moosewala (ਮੂਸੇ ਆਲਾ) | @sidhu_moosewala | 3.23 | 13.9 | 23.22 |
| 3 | Sushant Singh Rajput | @sushantsinghrajput | 2.60 | 13.1 | 19.81 |

### 4. Which 3 of the 10 most-followed influencers have the lowest engagement rate?

| Influencer | Handle | Followers (M) | Engagement rate (%) |
|---|---|---|---|
| Akshay Kumar | @akshaykumar | 68.3 | 0.02 |
| Alia Bhatt 💛 | @aliaabhatt | 83.7 | 0.02 |
| Virat Kohli | @virat.kohli | 267.1 | 0.02 |

### 5. How does the average engagement rate change with follower count?

| Follower band | Influencers | Average engagement rate (%) |
|---|---|---|
| 1. Under 15M | 29 | 3.97 |
| 2. 15M to 30M | 41 | 2.42 |
| 3. 30M to 60M | 21 | 1.85 |
| 4. 60M and above | 9 | 0.92 |

### Notes

- The accounts ranked 1 and 2 for engagement rate (Sidhu Moosewala and Sushant Singh Rajput) belong to people who have passed away, so they are not campaign candidates. They stay in the findings tables because they are in the data, and they are left out of the campaign scenarios below.
- Engagement rates of 0.02% for the three accounts in question 4 look unreliable. See [Limitations](#limitations).


## Validation

The scenarios below apply the assumptions from the project this one is adapted from: a 2% conversion rate, a $5 product, and campaign fees of $50,000 (one-off), $5,000 per post for 11 posts, and $130,000 (3-month contract). They are placeholders, not facts. Potential reach plays the role that average views per video played in the original.

Worked example for scenario A, Virat Kohli:

- Potential reach = 80.1 million
- Product cost = $5
- Potential units sold per post = 80.1 million x 2% conversion rate = 1,602,000 units sold
- Potential revenue per post = 1,602,000 x $5 = $8,010,000
- Campaign cost (one-time fee) = $50,000
- **Net profit = $8,010,000 - $50,000 = $7,960,000**

### Scenario A. Product placement, one-off fee $50,000 (top 3 by followers)

| Influencer | Handle | Potential reach | Units sold | Revenue | Net profit |
|---|---|---|---|---|---|
| Virat Kohli | @virat.kohli | 80.1M | 1,602,000 | $8,010,000 | $7,960,000 |
| Narendra Modi | @narendramodi | 26.2M | 524,000 | $2,620,000 | $2,570,000 |
| Alia Bhatt 💛 | @aliaabhatt | 25.1M | 502,000 | $2,510,000 | $2,460,000 | 

### Scenario B. Sponsored series, 11 posts at $5,000 each = $55,000 (top 3 eligible by engagement rate)

| Influencer | Handle | Potential reach | Units sold | Revenue | Net profit |
|---|---|---|---|---|---|
| M S Dhoni | @mahi7781 | 14.0M | 280,000 | $1,400,000 | $1,345,000 |
| 𝑨𝒋𝒆𝒚 𝑵𝒂𝒈𝒂𝒓 | @carryminati | 5.6M | 112,000 | $560,000 | $505,000 |
| MC STΔN 💔 | @m___c___stan | 3.3M | 66,000 | $330,000 | $275,000 | 

### Scenario C. Influencer contract, 3 months at $130,000 (top 3 eligible by estimated engagements per post)

| Influencer | Handle | Potential reach | Units sold | Revenue | Net profit |
|---|---|---|---|---|---|
| Narendra Modi | @narendramodi | 26.2M | 524,000 | $2,620,000 | $2,490,000 |
| M S Dhoni | @mahi7781 | 14.0M | 280,000 | $1,400,000 | $1,270,000 |
| Rohit Sharma | @rohitsharma45 | 10.7M | 214,000 | $1,070,000 | $940,000 |

Because potential reach is about 30% of followers for everyone, these rankings follow follower count and ignore engagement rate. Treat them as arithmetic on assumptions, not forecasts.

## Discovery

- What did we learn?

We discovered that

1. Virat Kohli has by far the largest following (267.1M, about three times the next account), and the top 10 is made up of film actors, a cricketer, a singer and a politician.
2. Engagement rate falls as the following grows: from an average of 3.97% for accounts under 15M followers to 0.92% for accounts with 60M or more.
3. M S Dhoni has the most estimated engagements per post of any account on the list (6.08M), because he combines a large following (46.8M) with a high engagement rate (13%).
4. Three of the 10 most-followed accounts (Virat Kohli, Alia Bhatt and Akshay Kumar) all show an engagement rate of 0.02%, far below the rest of the list. This needs checking before any decision relies on it.


# Recommendations

- What do you recommend based on the insights gathered?

1. M S Dhoni is the strongest all-round candidate in this data: a large audience, a high engagement rate, and the most estimated engagements per post on the list.
2. If the goal is maximum reach, Virat Kohli is the largest account, but the file shows a 0.02% engagement rate for him, so confirm his real engagement with a live audit before committing budget.
3. If the goal is high engagement from a smaller audience, MC STAN and CarryMinati (Ajey Nagar) combine engagement rates above 10% with 11M to 19M followers.
4. Do not choose between influencers on the scenario profit figures alone, because they are built on placeholder assumptions and ignore engagement.

### Potential ROI

- What ROI do we expect if we take this course of action?

On the placeholder assumptions above, the scenarios give these net profits. Use your own conversion rate, product price and fees before drawing any conclusion.

1. Product placement with Virat Kohli: $7,960,000 per post
2. Influencer contract with Narendra Modi: $2,490,000, or with M S Dhoni: $1,270,000
3. Sponsored series with M S Dhoni: $1,345,000

### Action plan

- What course of action should we take and why?

Based on this analysis, we believe the best influencer to start with is M S Dhoni, then to expand to the others once the engagement figures have been verified.

- What steps do we take to implement the recommended decisions effectively?

1. Verify the engagement rate of each shortlisted account with a live audit, starting with Virat Kohli, Alia Bhatt and Akshay Kumar
2. Reach out to the teams behind each of the shortlisted accounts, starting with M S Dhoni
3. Negotiate contracts within the budgets allocated to each marketing campaign
4. Kick off the campaigns and track each of their performances against the KPIs
5. Review how the campaigns have gone, gather insights and optimize based on feedback from converted customers and each influencer's audience


# Limitations

- The file does not say when the data was captured or how engagement rate and potential reach were calculated, and it has no view, video or post counts.
- Potential reach is about 30% of followers on every row, so it adds no independent information.
- The engagement rate of 0.02% for Virat Kohli, Alia Bhatt and Akshay Kumar is much lower than the rest of the list. It may be a measurement problem in the source rather than real behaviour.
- Two accounts in the engagement rankings belong to people who have passed away, and one account in the top 10 is a politician, so brand fit has not been assessed.
- Topic of influence is free text and is not analysed.
- The campaign scenarios use placeholder assumptions in US dollars carried over from the original project.
- This is an educational analysis, not marketing or investment advice.


# How to reproduce

1. Install SQL Server (Developer or Express), SQL Server Management Studio and Power BI Desktop.
2. Run [`sql/01_create_table_and_load.sql`](sql/01_create_table_and_load.sql), then `02`, `03` and `04` in order.
3. Optional cross-check: `python python/verify_findings.py` (Python 3.9 or newer, no extra packages).
4. In Power BI Desktop, connect to the SQL Server database `instagram_db`, import `view_india_instagram`, and add the measures from [`powerbi/dax_measures.md`](powerbi/dax_measures.md).


# Credits

- Project structure and approach: [sdw-online/top_uk_youtubers_2024](https://github.com/sdw-online/top_uk_youtubers_2024)
- Data: `data/raw/instagram_data_india.csv`, a top-100 Instagram list for India
