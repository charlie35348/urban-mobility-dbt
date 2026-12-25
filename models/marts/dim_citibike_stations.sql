{{
    config(
        materialized='table'
    )
}}
WITH station_records AS (
    SELECT
        start_station_id AS station_id,
        start_station_name AS station_name
        FROM {{ ref('int_citibike_trips') }}
    UNION ALL
    SELECT
        end_station_id AS station_id,
        end_station_name AS station_name
        FROM {{ ref('int_citibike_trips') }}
),
station_name_frequency AS(
    SELECT
        station_id,
        station_name,
        COUNT(*) AS station_name_frequency
        FROM station_records
        WHERE station_id IS NOT NULL AND station_name IS NOT NULL
        GROUP BY station_id,station_name
),
ranked_station_names AS (
    SELECT
        station_id,
        station_name,
        ROW_NUMBER() OVER(PARTITION BY station_id ORDER BY station_name_frequency DESC, station_name ASC) AS name_rank
    FROM station_name_frequency
)
SELECT
    station_id,
    station_name
FROM ranked_station_names
WHERE name_rank = 1
