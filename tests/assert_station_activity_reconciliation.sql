WITH trips AS(
    SELECT * FROM {{ref('int_citibike_trips')}}
),
expected_total AS (
    SELECT 
    COUNT(start_station_id) AS expected_departures,
    COUNT(end_station_id) AS expected_arrivals
    FROM trips
),
 actual_total AS (
    SELECT
    SUM(departure_rides) AS actual_departures,
    SUM(arrival_rides) AS actual_arrivals
    FROM {{ref('mart_station_activity')}}
 ),
 comparison AS (
    select
    e.expected_departures,
    e.expected_arrivals,
    a.actual_departures,
    a.actual_arrivals
    from expected_total as e
    cross join actual_total as a
 )

 SELECT * FROM comparison
 WHERE expected_departures != actual_departures or expected_arrivals != actual_arrivals
