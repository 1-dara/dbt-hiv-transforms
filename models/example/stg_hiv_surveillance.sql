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