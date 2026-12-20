-- Initial overview of entire GA4 dataset
SELECT
    COUNT(*) AS event_count,
    COUNT(DISTINCT user_pseudo_id) AS user_count,
    COUNT(DISTINCT event_date) AS day_count
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';


-- Check for missing user IDs
SELECT
    COUNTIF(user_pseudo_id IS NULL) AS missing_user_ids
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';


-- Check for missing session IDs
SELECT
    COUNTIF(
        (SELECT ep.value.int_value
         FROM UNNEST(event_params) AS ep
         WHERE ep.key = 'ga_session_id') IS NULL
    ) AS missing_session_ids
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';