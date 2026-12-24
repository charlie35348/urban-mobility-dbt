{{
    config(
        materialized='incremental',
        unique_key='ride_id',
        incremental_strategy='merge'
    )
}}



WITH staging AS (

    SELECT *
    FROM {{ ref('stg_citibike_trips') }}

),

deduplicated AS (

    SELECT *
    FROM staging

    QUALIFY ROW_NUMBER() OVER (PARTITION BY ride_id ORDER BY ingested_at DESC, source_file_name DESC) = 1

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

    FROM deduplicated

    {% if is_incremental() %}
    WHERE ingested_at>=(
        SELECT MAX(ingested_at) - INTERVAL 1 DAY FROM {{this}}
    )
    {% endif %}

)

SELECT *
FROM transformed
