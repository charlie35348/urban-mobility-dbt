
WITH staging AS (

    SELECT *
    FROM {{ ref('stg_citibike_trips') }}

),

transformed AS (

    SELECT
        ride_id,
        rideable_type,
        started_at,
        ended_at,

        start_station_name,
        start_station_id,
        end_station_name,
        end_station_id,

        start_lat,
        start_lng,
        end_lat,
        end_lng,

        member_casual,

        source_file_name,
        ingested_at,

        TIMESTAMPDIFF(
            SECOND,
            started_at,
            ended_at
        ) AS ride_duration_seconds

    FROM staging

)

SELECT *
FROM transformed
