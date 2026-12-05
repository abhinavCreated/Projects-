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
