select
    (select count(*) from {{ source('firebase', 'events') }}) as raw_events,
    (select count(*) from {{ ref('stg_firebase__events') }}) as clean_events,
    (select count(*) from {{ ref('dim_users') }}) as users,
    (select count(*) from {{ ref('fct_sessions') }}) as sessions,
    (select min(activity_date) from {{ ref('mart_daily_engagement') }}) as first_day,
    (select max(activity_date) from {{ ref('mart_daily_engagement') }}) as last_day,
    (select round(avg(retention_rate), 4)
       from {{ ref('mart_retention_cohorts') }}
       where weeks_since_first_seen = 1) as avg_week1_retention