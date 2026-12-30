# Urban Mobility Analytics Platform

An end-to-end analytics engineering project built with **dbt Core, Databricks, Delta Lake and SQL**, transforming public NYC Citi Bike trip data into structured, tested and analytics-ready datasets.

## Project Overview

The Urban Mobility Analytics Platform demonstrates how raw bike-sharing trip records can be transformed into reliable analytical datasets using modern analytics engineering practices.

Built around January 2025 NYC Citi Bike trip data, the platform implements a layered transformation architecture, incremental processing, data quality testing, historical tracking and automated CI validation.

The resulting datasets support analysis of daily ride demand, rider behaviour, bicycle usage and station activity.

## Business Objectives

The platform addresses several analytical questions:

- How many rides take place each day?
- How does usage differ between members and casual riders?
- What is the distribution of classic and electric bike usage?
- Which stations experience the highest departure and arrival activity?
- How can station-name changes be tracked over time?
- How can data quality and transformation reliability be validated?

## Technology Stack

| Technology | Purpose |
|---|---|
| dbt Core | SQL-based transformation, modelling and testing |
| Databricks | Cloud data platform and SQL execution |
| Delta Lake | Reliable table storage |
| SQL | Data transformation and analytical modelling |
| Jinja | Dynamic and reusable SQL logic |
| Python | Supporting development environment |
| Git and GitHub | Version control and collaboration |
| GitHub Actions | Continuous integration and automated validation |

## Architecture

The project follows a layered architecture inspired by the Medallion Architecture pattern.

```mermaid
flowchart TD
    A["Public NYC Citi Bike Data"] --> B["Bronze Layer<br/>bronze_citibike_trips"]
    B --> C["Staging<br/>stg_citibike_trips"]
    C --> D["Intermediate<br/>int_citibike_trips"]
    D --> E["Daily Rides Mart<br/>mart_daily_rides"]
    D --> F["Station Activity Mart<br/>mart_station_activity"]
    D --> G["Station Dimension<br/>dim_citibike_stations"]
    G --> H["SCD Type 2 Snapshot<br/>snap_citibike_stations"]
    E --> I["Analytics and Reporting"]
    F --> I
    G --> I
```

### dbt Lineage Graph

The dbt Docs lineage graph shows the actual dependencies across the transformation pipeline.

![dbt lineage graph](docs/images/dbt_lineage.png)


### Data Layers

**Bronze — Raw Data**

The source table `bronze_citibike_trips` is stored in Databricks and contains the original trip attributes, station information, coordinates and ingestion metadata.

**Silver — Transformation and Standardisation**

- `stg_citibike_trips`: standardises raw fields and data types.
- `int_citibike_trips`: calculates ride duration, deduplicates records and supports incremental processing.

**Gold — Analytics Models**

- `mart_daily_rides`: daily ride metrics by rider category and bicycle type.
- `mart_station_activity`: station-level departure, arrival and total activity.
- `dim_citibike_stations`: station dimension containing a representative station name for each station ID.

## Key Engineering Features

### 1. Incremental Processing

The intermediate model uses dbt incremental materialisation with a Databricks merge strategy.

Key implementation details:

- `ride_id` is used as the unique merge key.
- Records are deduplicated using `ROW_NUMBER()`.
- The latest ingestion timestamp and source filename determine the preferred record.
- A one-day lookback window supports processing of recently arriving or updated records.

This reduces the need to fully rebuild the intermediate dataset for every incremental run.

### 2. Data Deduplication

The intermediate transformation uses:

```sql
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY ride_id
    ORDER BY ingested_at DESC, source_file_name DESC
) = 1
```

This ensures that only one selected record per ride ID proceeds through the transformation.

### 3. Historical Tracking — SCD Type 2

A dbt snapshot tracks changes in station names.

The snapshot uses:

- Check-based snapshot strategy.
- `station_id` as the unique key.
- `station_name` as the tracked column.

When a tracked station name changes, dbt can preserve the previous version and create a new historical version.

### 4. Data Quality and Reconciliation

The project implements dbt schema tests and custom singular SQL tests.

Validation includes:

- Not-null constraints.
- Unique ride and station identifiers.
- Accepted rider categories.
- Accepted bicycle types.
- Unique daily ride dates.
- Station activity reconciliation.
- Overall station activity total reconciliation.

### 5. Documentation and Lineage

The project includes model and source descriptions, column-level documentation, reusable model selectors and a dbt exposure documenting the intended downstream analytics dashboard dependency.


### Model Documentation

Documented model details for the incremental intermediate model, including its configuration and metadata.

![Intermediate model details](docs/images/dbt_model_details.png)


### 6. Continuous Integration

GitHub Actions automatically validates the dbt project when changes are pushed to or submitted through a pull request against the `main` branch.

The workflow:

1. Sets up Python 3.12.
2. Installs pinned dbt dependencies.
3. Creates a temporary CI profile.
4. Runs `dbt parse`.
5. Validates the core pipeline model selection using `dbt ls`.

The current CI workflow validates project structure and model selection. It does not execute transformations against a live Databricks warehouse.

## Data Validation Results

The project was validated against **2,124,475 Citi Bike trip records** from January 2025.

| Metric | Validated result |
|---|---:|
| Total rides | 2,124,475 |
| Member rides | 1,922,616 |
| Casual rides | 201,859 |
| Classic bike rides | 630,924 |
| Electric bike rides | 1,493,551 |
| Daily ride records | 33 |
| Unique stations | 2,277 |
| Intermediate unique ride IDs | 2,124,475 |
| Intermediate duplicate ride IDs | 0 |


### Successful Pipeline Execution

Successful dbt build demonstrating model execution and data quality validation, with all 25 tests passing.

![Successful dbt build](docs/images/dbt_build_success.png)


### Build and Test Results

| Validation | Result |
|---|---:|
| dbt data tests | 25/25 passed |
| Core transformation models | 5 built successfully |
| Build errors | 0 |
| Build warnings | 0 |
| Duplicate intermediate ride IDs | 0 |

The daily ride totals were reconciled against the intermediate dataset, and the station activity reconciliation tests passed.

## Project Structure

```text
urban_mobility_dbt/
│
├── .github/
│   └── workflows/
│       └── dbt-ci.yml
│
├── analyses/
├── data/
├── docs/
├── macros/
│
├── models/
│   ├── staging/
│   │   ├── stg_citibike_trips.sql
│   │   ├── _models.yml
│   │   └── _sources.yaml
│   │
│   ├── intermediate/
│   │   ├── int_citibike_trips.sql
│   │   └── _models.yml
│   │
│   └── marts/
│       ├── dim_citibike_stations.sql
│       ├── mart_daily_rides.sql
│       ├── mart_station_activity.sql
│       ├── _models.yml
│       └── _exposure.yml
│
├── snapshots/
│   └── snap_citibike_stations.sql
│
├── tests/
│   ├── assert_station_activity_reconciliation.sql
│   └── assert_station_activity_totals.sql
│
├── dbt_project.yml
├── requirements.txt
├── selectors.yml
└── README.md
```

## Getting Started

### Prerequisites

- Python 3.12 recommended.
- Access to a Databricks workspace.
- A Databricks SQL warehouse.
- Appropriate permissions to read the Bronze source table and create or update target models.
- Git installed locally.

### 1. Clone the repository

```bash
git clone https://github.com/charlie35348/urban-mobility-dbt.git

cd urban-mobility-dbt
```

### 2. Create a virtual environment

```bash
python3.12 -m venv .venv

source .venv/bin/activate
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Configure the Databricks profile

Create a dbt profile named `urban_mobility_dbt` in:

```text
~/.dbt/profiles.yml
```

Configure the Databricks adapter with your workspace host, SQL warehouse HTTP path, authentication token, catalog and development schema.

Keep credentials outside the repository. Never commit access tokens or other secrets.

The source configuration expects the Bronze table at:

```text
workspace.urban_mobility.bronze_citibike_trips
```

### 5. Validate the project

```bash
dbt debug --target dev

dbt parse --target dev

dbt test --target dev
```

### 6. Build the core pipeline

```bash
dbt build --target dev --selector core_pipeline
```

### 7. Generate documentation

```bash
dbt docs generate --target dev

dbt docs serve --target dev
```

Documentation provides model descriptions, test information and lineage.

## Project Limitations and Future Improvements

- The current analytical dataset covers January 2025 rather than a continuous multi-month period.
- The incremental model uses a one-day lookback window, so records arriving later than that window may require a full refresh or additional late-arriving-data handling.
- The SCD Type 2 snapshot is implemented, but historical station-name changes will only appear when changes are observed in subsequent source data.
- The current GitHub Actions workflow performs static dbt validation and model-selection checks; live warehouse execution is not part of CI.

Potential future improvements include:

- Expanding the source dataset across multiple months.
- Improving late-arriving-data handling.
- Adding more analytical dimensions and business metrics.
- Introducing warehouse-backed integration testing in CI.
- Connecting the documented analytics exposure to a Power BI dashboard.

## Project Status

**Core engineering implementation and technical validation completed.**

The project demonstrates modular dbt modelling, incremental transformations, deduplication, SCD Type 2 snapshots, data quality testing, reconciliation, documentation and GitHub Actions CI validation.

---

**Built as a practical analytics engineering portfolio project using dbt Core and Databricks.**

---
## Author: CHARLIE
