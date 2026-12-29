-- Checkout nudge experiment: SQL used in the analysis notebook (SQLite dialect)
-- Tables
--   events(user_id, variant, day, event_name, event_order)       one row per tracked event
--   sessions(user_id, variant, day, is_new, device, is_member, payment_mode, cart_value,
--            cart_band, eligible, nudge_shown, topped_up, final_cart, delivery_fee,
--            address_completed, payment_initiated, payment_failed, ordered,
--            item_value, fee_revenue, order_value, repeat_7d)   one row per randomized user
-- Each query below starts with a "-- name:" marker so the notebook can load it by name.

-- name: funnel_by_variant
-- Users reaching each checkout stage, as a share of users who started checkout.
WITH stage AS (
    SELECT variant, event_name, COUNT(DISTINCT user_id) AS users
    FROM events
    WHERE event_name IN ('checkout_started', 'address_completed',
                         'payment_initiated', 'order_confirmed')
    GROUP BY variant, event_name
),
started AS (
    SELECT variant, users AS started_users
    FROM stage
    WHERE event_name = 'checkout_started'
)
SELECT s.variant,
       s.event_name,
       s.users,
       ROUND(1.0 * s.users / st.started_users, 4) AS pct_of_started
FROM stage s
JOIN started st USING (variant)
ORDER BY s.variant,
         CASE s.event_name
              WHEN 'checkout_started'  THEN 1
              WHEN 'address_completed' THEN 2
              WHEN 'payment_initiated' THEN 3
              ELSE 4 END;

-- name: step_conversion
-- Step-to-step conversion, which shows WHERE a change moves the funnel.
WITH u AS (
    SELECT user_id, variant,
           MAX(event_name = 'address_completed') AS addr,
           MAX(event_name = 'payment_initiated') AS payinit,
           MAX(event_name = 'payment_failed')    AS payfail,
           MAX(event_name = 'order_confirmed')   AS ordered
    FROM events
    GROUP BY user_id, variant
)
SELECT variant,
       COUNT(*)                                             AS started,
       ROUND(AVG(addr), 4)                                  AS addr_rate,
       ROUND(1.0 * SUM(payinit)  / NULLIF(SUM(addr), 0), 4) AS payinit_given_addr,
       ROUND(1.0 * SUM(payfail)  / NULLIF(SUM(payinit), 0), 4) AS payfail_given_payinit,
       ROUND(AVG(ordered), 4)                               AS conversion
FROM u
GROUP BY variant
ORDER BY variant;

-- name: segment_summary
-- Conversion and net order value per session by arm, new vs returning, and cart band.
SELECT variant,
       CASE is_new WHEN 1 THEN 'new' ELSE 'returning' END AS user_type,
       cart_band,
       COUNT(*)                     AS sessions,
       ROUND(AVG(ordered), 4)       AS conversion,
       ROUND(AVG(order_value), 2)   AS novps
FROM sessions
GROUP BY variant, is_new, cart_band
ORDER BY user_type, cart_band, variant;

-- name: weekly_cohort_repeat
-- Cohort view: 7-day repeat rate of users who ordered, by first-checkout week and user type.
SELECT (day / 7) + 1                                     AS cohort_week,
       CASE is_new WHEN 1 THEN 'new' ELSE 'returning' END AS user_type,
       variant,
       COUNT(*)                                          AS ordered_users,
       ROUND(AVG(repeat_7d), 4)                          AS repeat_7d_rate
FROM sessions
WHERE ordered = 1
GROUP BY cohort_week, user_type, variant
ORDER BY cohort_week, user_type, variant;

-- name: nudge_reach
-- Who actually sees the nudge? Used to explain why the overall effect is diluted.
SELECT variant,
       COUNT(*)                         AS users,
       SUM(eligible)                    AS eligible_users,
       ROUND(AVG(eligible), 4)          AS eligible_share,
       SUM(nudge_shown)                 AS nudge_shown,
       SUM(topped_up)                   AS topped_up,
       ROUND(1.0 * SUM(topped_up) / NULLIF(SUM(nudge_shown), 0), 4) AS topup_rate_when_shown
FROM sessions
GROUP BY variant
ORDER BY variant;
