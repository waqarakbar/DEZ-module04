# DEZ Module 04 — Analytics Engineering with dbt

> **Data Engineering Zoomcamp 2026 — Module 04**
> Analytics engineering project using **dbt** and **DuckDB** to model NYC taxi trip data.

## Overview

This project builds an analytics pipeline that:

1. **Ingests** yellow and green taxi trip data (2019–2020) from the [DataTalksClub NYC TLC dataset](https://github.com/DataTalksClub/nyc-tlc-data)
2. **Transforms** the data using dbt models organized in a layered architecture (staging → intermediate → marts)
3. **Stores** everything locally in a DuckDB database — no cloud infrastructure required

## Tech Stack

| Tool | Purpose |
|------|---------|
| **dbt-core** | Data transformation & modeling |
| **DuckDB** | Local analytical database |
| **uv** | Python dependency management |
| **Python 3.12+** | Runtime |

## Project Structure

```
DEZ-module04/
├── ingest.py                    # Downloads & loads raw data into DuckDB
├── main.py                      # Project entry point
├── pyproject.toml               # Python project config (uv)
├── taxi_rides_ny/               # dbt project
│   ├── dbt_project.yml
│   ├── packages.yml             # dbt packages (dbt_utils, codegen)
│   ├── models/
│   │   ├── staging/             # Source-aligned models
│   │   │   ├── stg_yellow_tripdata.sql
│   │   │   └── stg_green_tripdata.sql
│   │   ├── intermediate/        # Business logic layer
│   │   │   ├── int_trips.sql
│   │   │   └── int_trips_unioned.sql
│   │   └── marts/               # Consumption layer
│   │       ├── dim_vendors.sql
│   │       ├── dim_zones.sql
│   │       ├── fct_trips.sql
│   │       └── reporting/
│   │           └── fct_monthly_zone_revenue.sql
│   ├── macros/                  # Custom SQL macros
│   │   ├── get_trip_duration_minutes.sql
│   │   ├── get_vendor_data.sql
│   │   └── safe_cast.sql
│   └── seeds/                   # Reference/lookup data
│       ├── payment_type_lookup.csv
│       └── taxi_zone_lookup.csv
└── data/                        # Raw parquet files (gitignored)
```

## Getting Started

### Prerequisites

- Python 3.12+
- [uv](https://docs.astral.sh/uv/) package manager

### Setup

```bash
# Clone the repository
git clone <repo-url>
cd DEZ-module04

# Install dependencies
uv sync
```

### Data Ingestion

Download the NYC taxi trip data and load it into DuckDB:

```bash
uv run python ingest.py
```

This will:
- Download yellow & green taxi CSV files (2019–2020) from DataTalksClub
- Convert them to Parquet format
- Load them into the `taxi_rides_ny.duckdb` database under the `prod` schema

### Running dbt

```bash
cd taxi_rides_ny

# Install dbt packages
uv run dbt deps

# Load seed data
uv run dbt seed

# Run all models
uv run dbt run

# Run tests
uv run dbt test
```

## dbt Model Layers

| Layer | Description | Examples |
|-------|-------------|----------|
| **Staging** | Clean & rename raw source columns | `stg_yellow_tripdata`, `stg_green_tripdata` |
| **Intermediate** | Business logic, unions, joins | `int_trips`, `int_trips_unioned` |
| **Marts** | Final tables for analytics & reporting | `fct_trips`, `dim_zones`, `dim_vendors`, `fct_monthly_zone_revenue` |

## dbt Packages

- [`dbt_utils`](https://hub.getdbt.com/dbt-labs/dbt_utils) — Common utility macros
- [`codegen`](https://hub.getdbt.com/dbt-labs/codegen) — Code generation helpers



# SQL queries used for homework
```sql
SELECT 
	count(1)
from prod.fct_monthly_zone_revenue;



SELECT 
    pickup_zone,
    sum(revenue_monthly_total_amount) as total_revenue
FROM prod.fct_monthly_zone_revenue 
WHERE
    service_type = 'Green'          -- Use Single Quotes for text
    AND year(revenue_month) = 2020  -- 2020 is a number, no quotes needed
GROUP BY pickup_zone
ORDER BY total_revenue DESC         -- Sort largest to smallest
LIMIT 5;  



SELECT 
    sum(total_monthly_trips) as total_trips
FROM prod.fct_monthly_zone_revenue
WHERE 
    service_type = 'Green'
    AND year(revenue_month) = 2019
    AND month(revenue_month) = 10;
```



## License

This project is part of the [Data Engineering Zoomcamp](https://github.com/DataTalksClub/data-engineering-zoomcamp) by DataTalksClub.
