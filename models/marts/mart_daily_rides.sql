WITH trips AS (
    SELECT * FROM {{ref('int_citibike_trips')}}
),

daily_metrics AS (
    SELECT

        CAST(started_at AS DATE) AS ride_date,
        COUNT(*) AS total_rides,
        SUM(
            CASE WHEN member_casual = 'member' THEN 1 ELSE 0 END
            ) AS member_rides,
        SUM(
             CASE WHEN member_casual = 'casual' THEN 1 ELSE 0 END
            ) AS casual_rides,
        ROUND(AVG(ride_duration_seconds)/60.0,2) AS avg_ride_duration_minutes,
         SUM(
            CASE WHEN rideable_type = 'classic_bike' THEN 1 ELSE 0 END
             ) AS classic_bike_rides,
        SUM(
            CASE WHEN rideable_type = 'electric_bike' THEN 1 ELSE 0 END
           ) AS electric_bike_rides

    FROM trips
    GROUP BY CAST(started_at AS DATE)

)
SELECT * FROM daily_metrics

