WITH trips AS (
    SELECT * FROM {{ ref('int_citibike_trips') }}
),
station_records AS (
    SELECT
        start_station_id AS station_id,
        start_station_name AS station_name,
        'departure' AS activity_type
    FROM trips

    UNION ALL
    SELECT
        end_station_id AS station_id,
        end_station_name AS station_name,
        'arrival' AS activity_type
    FROM trips
),

valid_station_records AS (
    SELECT * FROM station_records
    WHERE station_id IS NOT NULL
),

station_name_frequency AS(
    SELECT
        station_id,
        station_name,
        COUNT(*) AS name_frequency
    FROM valid_station_records
    WHERE station_name IS NOT NULL
    GROUP BY station_id, station_name
),
ranked_station_names AS(
    SELECT
        station_id,
        station_name,
        name_frequency,
        ROW_NUMBER()OVER(PARTITION BY station_id ORDER BY name_frequency DESC, station_name ASC) AS name_rank
    FROM station_name_frequency
),

station_names AS(
    SELECT 
        station_id,
        station_name
    FROM ranked_station_names
    WHERE name_rank=1
),

station_activity AS (
    SELECT
        station_id,
        SUM(CASE WHEN activity_type='departure' THEN 1 ELSE 0 END) AS departure_rides,
        SUM(CASE WHEN activity_type='arrival' THEN 1 ELSE 0 END) AS arrival_rides
    FROM valid_station_records
    GROUP BY station_id
)

SELECT
    activity.station_id,
    names.station_name,
    activity.departure_rides,
    activity.arrival_rides,
    
    activity.departure_rides + activity.arrival_rides AS total_station_activity
FROM station_activity AS activity

LEFT JOIN station_names AS names
    ON activity.station_id = names.station_id