# Urban Mobility Analytics Platform

An end-to-end analytics engineering project using **dbt Core, Databricks, SQL and Delta Lake**, built around public NYC Citi Bike trip data.

## Project Overview

The Urban Mobility Analytics Platform aims to transform raw bike-sharing trip records into reliable, structured and analytics-ready datasets.

The project follows a modular dbt architecture, applying data cleaning, transformation, testing and modelling practices to support mobility analytics and business intelligence.

## Project Objectives

- Build a structured analytics engineering workflow using dbt Core.
- Implement a layered data transformation architecture.
- Apply data quality testing and validation.
- Develop reusable SQL transformations and Jinja macros.
- Implement incremental processing and historical tracking.
- Produce analytics-ready fact and dimension models.
- Document data models, dependencies and lineage.

## Technology Stack

| Technology | Purpose |
|---|---|
| dbt Core | Data transformation and modelling |
| Databricks | Cloud data platform |
| Delta Lake | Data storage and table format |
| SQL | Data transformation |
| Jinja | Reusable and dynamic SQL logic |
| Python | Supporting data preparation |
| Git & GitHub | Version control and documentation |

## Planned Architecture

```text
Public NYC Citi Bike Data
          |
          v
     Raw Data Layer
          |
          v
    Staging Models
          |
          v
 Intermediate Models
          |
          v
      Mart Models
          |
          v
 Analytics & Reporting
```

## Project Structure

```text
urban_mobility_dbt/
│
├── analyses/
├── macros/
├── models/
│   ├── staging/
│   ├── intermediate/
│   └── marts/
├── seeds/
├── snapshots/
├── tests/
├── dbt_project.yml
└── README.md
```

## Planned Analytics Areas

The platform will explore questions such as:

- How do bike usage patterns change over time?
- Which stations experience the highest trip activity?
- What are the peak usage periods?
- How do trip durations vary across user types?
- How does demand differ between weekdays and weekends?

## Development Status

**Current stage:** Project foundation and environment setup completed.

The project is under active development. Data ingestion, transformation models, testing and analytics outputs will be documented as they are implemented.

---

Built as a practical portfolio project to demonstrate analytics engineering and dbt development skills.