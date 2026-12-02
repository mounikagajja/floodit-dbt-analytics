with events as (
    select * from {{ ref('stg_firebase__events') }}
),

users as (
    select
        user_id,
        min(event_at) as first_seen_at,
        max(event_at) as last_seen_at,
        array_agg(platform ignore nulls order by event_at limit 1)[safe_offset(0)] as platform,
        array_agg(country ignore nulls order by event_at limit 1)[safe_offset(0)] as country,
        array_agg(device_category ignore nulls order by event_at limit 1)[safe_offset(0)] as device_category
    from events
    group by user_id
),

session_stats as (
    select
        user_id,
        count(*) as total_sessions,
        sum(session_duration_sec) as total_session_sec,
        sum(levels_completed) as total_levels_completed
    from {{ ref('fct_sessions') }}
    group by user_id
)

select
    u.user_id,
    u.first_seen_at,
    u.last_seen_at,
    date(u.first_seen_at) as cohort_date,
    date_trunc(date(u.first_seen_at), week) as cohort_week,
    u.platform,
    u.country,
    u.device_category,
    coalesce(s.total_sessions, 0) as total_sessions,
    coalesce(s.total_session_sec, 0) as total_session_sec,
    coalesce(s.total_levels_completed, 0) as total_levels_completed
from users u
left join session_stats s using (user_id)