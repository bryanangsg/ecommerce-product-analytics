-- Create session-level table
CREATE OR REPLACE TABLE
    `industrial-cat-517006-s0.ecommerce_analytics.sessions` AS
SELECT
    user_pseudo_id,
    session_id,
    MIN(event_timestamp) AS session_start,
    MAX(event_timestamp) AS session_end,
    COUNT(*) AS event_count,
    COUNTIF(event_name = 'view_item') AS product_views,
    COUNTIF(event_name = 'add_to_cart') AS cart_additions,
    COUNTIF(event_name = 'begin_checkout') AS checkout_events,
    COUNTIF(event_name = 'purchase') AS purchase_events
FROM
    `industrial-cat-517006-s0.ecommerce_analytics.clean_events`
GROUP BY
    user_pseudo_id,
    session_id;

-- Validate session-level aggregation
SELECT
    COUNT(*) AS total_sessions,
    SUM(event_count) AS total_events,
    SUM(purchase_events) AS purchase_events
FROM
    `industrial-cat-517006-s0.ecommerce_analytics.sessions`;

-- Check duplicate session keys
SELECT
    user_pseudo_id,
    session_id,
    COUNT(*) AS session_count
FROM
    `industrial-cat-517006-s0.ecommerce_analytics.sessions`
GROUP BY
    user_pseudo_id,
    session_id
HAVING
    COUNT(*) > 1;



-- Calculate session-level conversion metrics:
-- Number of sessions containing product views
-- Number of sessions containing cart additions
-- Number of sessions containing checkout events
-- Number of sessions containing purchases
-- Overall purchase rate
SELECT
    COUNT(*) AS total_sessions,
    COUNTIF(product_views > 0) AS sessions_with_views,
    COUNTIF(cart_additions > 0) AS sessions_with_cart_additions,
    COUNTIF(checkout_events > 0) AS sessions_with_checkouts,
    COUNTIF(purchase_events > 0) AS sessions_with_purchases,

    ROUND(SAFE_DIVIDE(COUNTIF(purchase_events > 0), COUNT(*)) * 100, 2) AS purchase_rate,
FROM
    `industrial-cat-517006-s0.ecommerce_analytics.sessions`