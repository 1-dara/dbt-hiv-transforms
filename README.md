# dbt HIV Surveillance Transformation Layer

**Tools:** dbt Core 1.11, PostgreSQL
**Data Source:** WHO GHO API (loaded into PostgreSQL via a Python pipeline)

## What This Project Demonstrates

This is the **transformation layer** of a public health data pipeline. A Python script fetches raw HIV data from the WHO API and loads it into PostgreSQL. This dbt project takes that raw table and turns it into a clean, analysis-ready view that Tableau can query.

It proves I can:
- Build a dbt model that reads from a live PostgreSQL table
- Calculate derived metrics (death rate per PLHIV) in SQL
- Handle null values and division-by-zero with `CASE` statements
- Version-control a data transformation project with Git

## The Pipeline

WHO GHO API
    |
    v
Python (fetch_hiv_data.py) --> PostgreSQL (hiv_surveillance table)
                                    |
                                    v
                            dbt (stg_hiv_surveillance view)
                                    |
                                    v
                            Tableau Dashboard

## The dbt Model

`models/example/stg_hiv_surveillance.sql`

This model:
- Reads from `public.hiv_surveillance`
- Filters out rows where `country` or `year` is null
- Calculates `death_rate_pct` as `(aids_deaths / people_living_with_hiv) * 100`
- Returns `NULL` instead of dividing by zero when `people_living_with_hiv = 0`

{{ config(materialized='view') }}

SELECT
    country,
    year,
    aids_deaths,
    new_infections,
    people_living_with_hiv,
    CASE
        WHEN people_living_with_hiv > 0 THEN
            ROUND((aids_deaths / people_living_with_hiv) * 100, 2)
        ELSE NULL
    END AS death_rate_pct
FROM public.hiv_surveillance
WHERE country IS NOT NULL
  AND year IS NOT NULL

## How to Run It

1. Activate the virtual environment:
   source ../.venv/bin/activate
2. Confirm the PostgreSQL connection:
   dbt debug
3. Run the model:
   dbt run
4. Verify in PostgreSQL:
   SELECT * FROM dbt_hiv.stg_hiv_surveillance LIMIT 5;

## Setup Notes

- `profiles.yml` lives at `~/.dbt/profiles.yml` and is not tracked in this repo (it contains local connection credentials).
- The database is PostgreSQL 16 running locally on port 5432.
- The dbt schema is `dbt_hiv`, kept separate from the raw `public` schema.
- Built on a machine with limited RAM and disk space, so dbt Core 1.11 was used instead of 1.12 to avoid a dependency download bug.

## What's Next

- Add dbt tests for data quality (`not_null` on `country` and `year`)
- Add a second model that aggregates the data by region
- Orchestrate the Python fetch and dbt run with a single scheduler