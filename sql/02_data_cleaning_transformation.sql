-- Investigate potentially duplicated events
SELECT
    user_pseudo_id,
    event_timestamp,
    event_name,
    COUNT(*) AS event_count
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY
    user_pseudo_id,
    event_timestamp,
    event_name
HAVING
    COUNT(*) > 1;


-- Check traffic source distribution and missing values
SELECT
    traffic_source.source AS source_name,
    COUNT(*) AS event_count
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY
    source_name
ORDER BY
    event_count DESC;

-- Check country distribution and missing values
SELECT
    geo.country AS country,
    COUNT(*) AS country_count
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY
    country
ORDER BY
    country_count DESC;

-- Check device category distribution and missing values
SELECT
    device.category AS device_category,
    COUNT(*) AS event_count
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY
    device_category
ORDER BY
    event_count DESC;

-- Check missing purchase revenue and transaction IDs
SELECT
    COUNT(*) AS purchase_events,
    COUNTIF(ecommerce.purchase_revenue_in_usd IS NULL) AS missing_revenue,
    COUNTIF(ecommerce.transaction_id IS NULL OR ecommerce.transaction_id = '(not set)') AS unavailable_transaction_ids
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'purchase';


-- Create cleaned event-level table
CREATE OR REPLACE TABLE
    `industrial-cat-517006-s0.ecommerce_analytics.clean_events` AS
SELECT
    event_date,
    event_timestamp,
    event_name,
    user_pseudo_id,
    (SELECT ep.value.int_value
     FROM UNNEST(event_params) AS ep
     WHERE ep.key = 'ga_session_id') AS session_id,
    device.category AS device_category,
    geo.country AS country,
    traffic_source.source AS traffic_source,
    ecommerce.purchase_revenue_in_usd AS purchase_revenue_usd,
    ecommerce.transaction_id AS transaction_id
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';

-- Validate cleaned event-level table
SELECT
    COUNT(*) AS total_events,
    COUNTIF(event_name = 'purchase') AS purchase_events,
    COUNTIF(session_id IS NULL) AS missing_session_ids,
    COUNTIF(event_name = 'purchase' AND purchase_revenue_usd IS NULL) AS missing_purchase_revenue
FROM
    `industrial-cat-517006-s0.ecommerce_analytics.clean_events`;