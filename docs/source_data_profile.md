# Source Data Profile — Citi Bike January 2025

## 1. Data Source

- Provider: Citi Bike
- Source: https://citibikenyc.com/system-data
- Dataset: January 2025 Trip History
- Archive: 202501-citibike-tripdata.zip
- Archive contains three CSV files.
- Total records: 2,124,475
- Total source columns: 13

The raw dataset is stored locally and excluded from Git.
This repository contains the project code and documentation,
not a redistributed copy of the source dataset.

## 2. Source Schema

| Column | Description | Planned data type |
|---|---|---|
| ride_id | Unique ride identifier | STRING |
| rideable_type | Type of bicycle | STRING |
| started_at | Ride start timestamp | TIMESTAMP |
| ended_at | Ride end timestamp | TIMESTAMP |
| start_station_name | Starting station name | STRING |
| start_station_id | Starting station identifier | STRING |
| end_station_name | Ending station name | STRING |
| end_station_id | Ending station identifier | STRING |
| start_lat | Starting latitude | DOUBLE |
| start_lng | Starting longitude | DOUBLE |
| end_lat | Ending latitude | DOUBLE |
| end_lng | Ending longitude | DOUBLE |
| member_casual | Rider membership category | STRING |

## 3. Initial Data Quality Assessment

### Record counts
- Total records: 2,124,475
- Unique ride IDs: 2,124,475
- Duplicate ride IDs: 0

### Missing values

| Column | Missing records |
|---|---:|
| start_station_name | 564 |
| start_station_id | 564 |
| end_station_name | 3,975 |
| end_station_id | 4,322 |
| start_lat | 564 |
| start_lng | 564 |
| end_lat | 4,310 |
| end_lng | 4,310 |

All other inspected columns had zero missing values.

### Timestamp and duration checks
- Invalid start timestamps: 0
- Invalid end timestamps: 0
- Non-positive ride durations: 0

### Date range
- Earliest ride start: 2024-12-30
- Latest ride start: 2025-01-31
- December 30 starts: 1
- December 31 starts: 206

December-starting rides will be retained in the raw layer.
January reporting models will define their reporting period using
the ride start timestamp.

### Categorical distributions

| Bike type | Rides |
|---|---:|
| Electric bike | 1,493,551 |
| Classic bike | 630,924 |

| Rider category | Rides |
|---|---:|
| Member | 1,922,616 |
| Casual | 201,859 |

## 4. Data Quality Decisions

1. Use ride_id as the candidate primary key.
2. Treat station identifiers as strings because values include
   numeric-looking and alphanumeric identifiers.
3. Preserve records with missing station information.
4. Convert started_at and ended_at into timestamp types.
5. Calculate ride duration during transformation.
6. Retain December boundary records in the raw dataset.
7. Apply an explicit January reporting filter in the relevant
   analytical models.
8. Investigate unusual station identifiers rather than silently
   modifying them.

## 5. Further Validation

The following checks remain for later pipeline development:

- Validate accepted bike and rider categories.
- Investigate unusually long ride durations.
- Validate geographic coordinate ranges.
- Monitor null rates and schema changes.
- Enforce uniqueness and not-null tests on ride_id in dbt.

## 6. Planned Data Architecture

The project will use a medallion-style architecture:

- Bronze: Raw trip records ingested into Databricks.
- Silver: Cleaned and standardised dbt staging and intermediate models.
- Gold: Analytics-ready marts for rider behaviour, station
  performance and usage trends.

This profile represents the initial January 2025 development sample.
