-- 1. Revenue overview and revenue per session
WITH revenue AS (
    SELECT
        COUNT(*) AS purchase_events,
        ROUND(SUM(purchase_revenue_usd), 2) AS total_revenue_usd
    FROM    
        `industrial-cat-517006-s0.ecommerce_analytics.clean_events`
    WHERE
        event_name = 'purchase'
),

sessions_summary AS (
    SELECT
        COUNT(*) AS total_sessions,
        COUNTIF(purchase_events > 0) AS purchasing_sessions
    FROM
        `industrial-cat-517006-s0.ecommerce_analytics.sessions`
)

SELECT
    *,
    ROUND(SAFE_DIVIDE(total_revenue_usd, total_sessions), 2) AS revenue_per_session,
    ROUND(SAFE_DIVIDE(total_revenue_usd, purchasing_sessions), 2) AS revenue_per_purchasing_session
FROM
    revenue
CROSS JOIN
    sessions_summary;




-- 2a. Daily revenue trends
SELECT
    PARSE_DATE('%Y%m%d', event_date) AS day,
    COUNT(*) AS purchase_events,
    ROUND(SUM(purchase_revenue_usd), 2) AS daily_revenue_usd
FROM
    `industrial-cat-517006-s0.ecommerce_analytics.clean_events`
WHERE
    event_name = 'purchase'
GROUP BY
    day
ORDER BY
    day;

-- 2b. Monthly revenue trends (including MoM growth)
WITH monthly_summary AS (
    SELECT
        DATE_TRUNC(PARSE_DATE('%Y%m%d', event_date), MONTH) AS month,
        COUNT(*) AS purchase_events,
        ROUND(SUM(purchase_revenue_usd), 2) AS monthly_revenue_usd
    FROM
        `industrial-cat-517006-s0.ecommerce_analytics.clean_events`
    WHERE
        event_name = 'purchase'
    GROUP BY
        month
),

monthly_growth AS (
    SELECT
        month,
        monthly_revenue_usd,
        LAG(monthly_revenue_usd) OVER (ORDER BY month) AS previous_month_revenue
    FROM
        monthly_summary
)

SELECT
    month,
    monthly_revenue_usd,
    previous_month_revenue,
    ROUND(SAFE_DIVIDE(monthly_revenue_usd - previous_month_revenue, previous_month_revenue) * 100, 2) AS revenue_growth
FROM
    monthly_growth
ORDER BY
    month;




-- 3. Revenue analysis by device
WITH device_revenue AS (
    SELECT
        device_category,
        SUM(purchase_revenue_usd) AS total_revenue_usd
    FROM
        `industrial-cat-517006-s0.ecommerce_analytics.clean_events`
    WHERE
        event_name = 'purchase'
    GROUP BY
        device_category
),

device_sessions AS (
    SELECT
        device_category,
        COUNT(*) AS total_sessions
    FROM (
        SELECT
            user_pseudo_id,
            session_id,
            device_category
        FROM
            `industrial-cat-517006-s0.ecommerce_analytics.clean_events`
        GROUP BY
            user_pseudo_id,
            session_id,
            device_category
    )
    GROUP BY
        device_category
)

SELECT
    r.device_category,
    ROUND(r.total_revenue_usd, 2) AS total_revenue_usd,
    s.total_sessions,
    ROUND(SAFE_DIVIDE(r.total_revenue_usd, s.total_sessions), 2) AS revenue_per_session
FROM
    device_revenue AS r
INNER JOIN
    device_sessions AS s
    ON r.device_category = s.device_category
ORDER BY
    revenue_per_session DESC;




-- 4. Revenue analysis by acquisition source
WITH source_revenue AS (
    SELECT
        traffic_source,
        SUM(purchase_revenue_usd) AS total_revenue_usd
    FROM
        `industrial-cat-517006-s0.ecommerce_analytics.clean_events`
    WHERE
        event_name = 'purchase'
    GROUP BY
        traffic_source
),

source_sessions AS (
    SELECT
        traffic_source,
        COUNT(*) AS total_sessions
    FROM (
        SELECT
            user_pseudo_id,
            session_id,
            traffic_source
        FROM
            `industrial-cat-517006-s0.ecommerce_analytics.clean_events`
        GROUP BY
            user_pseudo_id,
            session_id,
            traffic_source
    )
    GROUP BY
        traffic_source
)

SELECT
    r.traffic_source,
    ROUND(r.total_revenue_usd, 2) AS total_revenue_usd,
    s.total_sessions,
    ROUND(SAFE_DIVIDE(r.total_revenue_usd, s.total_sessions), 2) AS revenue_per_session
FROM
    source_revenue AS r
INNER JOIN
    source_sessions AS s
    ON r.traffic_source = s.traffic_source
ORDER BY
    revenue_per_session DESC;