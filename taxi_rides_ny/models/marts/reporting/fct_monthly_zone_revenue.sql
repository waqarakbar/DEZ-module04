{{
    config(
        materialized='view'
    )
}}

select
    -- FIXED: We use 't.pickup_zone' to refer to the source column
    -- and 'as pickup_zone' to name the result column.
    coalesce(t.pickup_zone, 'Unknown Zone') as pickup_zone,

    {% if target.type == 'bigquery' %}cast(date_trunc(t.pickup_datetime, month) as date)
    {% elif target.type == 'duckdb' %}date_trunc('month', t.pickup_datetime)
    {% endif %} as revenue_month,

    t.service_type,

    -- Revenue breakdown
    sum(t.fare_amount) as revenue_monthly_fare,
    sum(t.extra) as revenue_monthly_extra,
    sum(t.mta_tax) as revenue_monthly_mta_tax,
    sum(t.tip_amount) as revenue_monthly_tip_amount,
    sum(t.tolls_amount) as revenue_monthly_tolls_amount,
    sum(t.ehail_fee) as revenue_monthly_ehail_fee,
    sum(t.improvement_surcharge) as revenue_monthly_improvement_surcharge,
    sum(t.total_amount) as revenue_monthly_total_amount,

    -- Additional metrics
    count(t.trip_id) as total_monthly_trips,
    avg(t.passenger_count) as avg_monthly_passenger_count,
    avg(t.trip_distance) as avg_monthly_trip_distance

from {{ ref('fct_trips') }} as t  -- NOTE: We added 'as t' here
group by 1, 2, 3