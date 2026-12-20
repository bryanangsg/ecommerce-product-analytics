-- Calculate chronological conversion funnel
WITH first_view AS (
    SELECT
        user_pseudo_id,
        session_id,
        MIN(event_timestamp) AS view_time
    FROM
        `industrial-cat-517006-s0.ecommerce_analytics.clean_events`
    WHERE
        event_name = 'view_item'
    GROUP BY
        user_pseudo_id,
        session_id
),

first_cart AS (
    SELECT
        e.user_pseudo_id,
        e.session_id,
        MIN(e.event_timestamp) AS cart_time
    FROM
        `industrial-cat-517006-s0.ecommerce_analytics.clean_events` AS e
    INNER JOIN first_view AS v
        ON e.user_pseudo_id = v.user_pseudo_id
        AND e.session_id = v.session_id
    WHERE
        e.event_name = 'add_to_cart'
        AND e.event_timestamp > v.view_time
    GROUP BY
        e.user_pseudo_id,
        e.session_id
),

first_checkout AS (
    SELECT
        e.user_pseudo_id,
        e.session_id,
        MIN(e.event_timestamp) AS checkout_time
    FROM
        `industrial-cat-517006-s0.ecommerce_analytics.clean_events` AS e
    INNER JOIN first_cart AS c
        ON e.user_pseudo_id = c.user_pseudo_id
        AND e.session_id = c.session_id
    WHERE
        e.event_name = 'begin_checkout'
        AND e.event_timestamp > c.cart_time
    GROUP BY
        e.user_pseudo_id,
        e.session_id
),

first_purchase AS (
    SELECT
        e.user_pseudo_id,
        e.session_id,
        MIN(e.event_timestamp) AS purchase_time
    FROM
        `industrial-cat-517006-s0.ecommerce_analytics.clean_events` AS e
    INNER JOIN first_checkout AS c
        ON e.user_pseudo_id = c.user_pseudo_id
        AND e.session_id = c.session_id
    WHERE
        e.event_name = 'purchase'
        AND e.event_timestamp > c.checkout_time
    GROUP BY
        e.user_pseudo_id,
        e.session_id
),

funnel_counts AS (
    SELECT
        (SELECT COUNT(*) FROM first_view) AS view_sessions,
        (SELECT COUNT(*) FROM first_cart) AS cart_sessions,
        (SELECT COUNT(*) FROM first_checkout) AS checkout_sessions,
        (SELECT COUNT(*) FROM first_purchase) AS purchase_sessions
)

SELECT
    view_sessions,
    cart_sessions,
    checkout_sessions,
    purchase_sessions,

    -- Stage-to-stage conversion rates (%)
    ROUND(100 * SAFE_DIVIDE(cart_sessions, view_sessions), 2) AS view_to_cart_rate,
    ROUND(100 * SAFE_DIVIDE(checkout_sessions, cart_sessions), 2) AS cart_to_checkout_rate,
    ROUND(100 * SAFE_DIVIDE(purchase_sessions, checkout_sessions), 2) AS checkout_to_purchase_rate,
    ROUND(100 * SAFE_DIVIDE(purchase_sessions, view_sessions), 2) AS view_to_purchase_rate,

    -- Stage-to-stage drop-off counts
    (view_sessions - cart_sessions) AS view_to_cart_dropoff,
    (cart_sessions - checkout_sessions) AS cart_to_checkout_dropoff,
    (checkout_sessions - purchase_sessions) AS checkout_to_purchase_dropoff,

    -- Stage-to-stage drop-off rates (%)
    ROUND(100 * SAFE_DIVIDE(view_sessions - cart_sessions, view_sessions), 2) AS view_to_cart_dropoff_rate,
    ROUND(100 * SAFE_DIVIDE(cart_sessions - checkout_sessions, cart_sessions), 2) AS cart_to_checkout_dropoff_rate,
    ROUND(100 * SAFE_DIVIDE(checkout_sessions - purchase_sessions, checkout_sessions), 2) AS checkout_to_purchase_dropoff_rate

FROM
    funnel_counts;