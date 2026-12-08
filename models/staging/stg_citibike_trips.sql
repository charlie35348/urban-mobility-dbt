WITH source AS (
    SELECT *
    FROM {{source('citibike_bronze','bronze_citibike_trips')}}
),
renamed AS(
    SELECT
        ride_id,
        rideable_type,

        CAST(started_at AS TIMESTAMP) AS started_at,
        CAST(ended_at AS TIMESTAMP) AS ended_at,    

        start_station_name,
        start_station_id,
        end_station_name,
        end_station_id,

        CAST(start_lat AS DOUBLE) AS start_lat,
        CAST(start_lng AS DOUBLE) AS start_lng,
        CAST(end_lat AS DOUBLE) AS end_lat,
        CAST(end_lng AS DOUBLE) AS end_lng,
        member_casual,
        _souce_file_name AS source_file_name,
        _ingested_at AS ingested_at

    FROM source
)

SELECT *
FROM renamed
