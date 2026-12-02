with users as (
    select user_id, cohort_week from {{ ref('dim_users') }}
),

activity as (
    select distinct user_id, date_trunc(session_date, week) as activity_week
    from {{ ref('fct_sessions') }}
),

cohort_sizes as (
    select cohort_week, count(*) as cohort_users
    from users
    group by cohort_week
),

active_by_week as (
    select
        u.cohort_week,
        date_diff(a.activity_week, u.cohort_week, week) as weeks_since_first_seen,
        count(distinct a.user_id) as active_users
    from users u
    join activity a using (user_id)
    group by 1, 2
)

select
    a.cohort_week,
    a.weeks_since_first_seen,
    c.cohort_users,
    a.active_users,
    round(safe_divide(a.active_users, c.cohort_users), 4) as retention_rate
from active_by_week a
join cohort_sizes c using (cohort_week)