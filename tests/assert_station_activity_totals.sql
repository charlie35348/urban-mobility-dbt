SELECT * FROM {{ref('mart_station_activity')}} 
WHERE total_station_activity != departure_rides + arrival_rides