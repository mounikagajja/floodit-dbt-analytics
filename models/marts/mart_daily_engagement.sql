select
    session_date as activity_date,
    count(distinct user_id) as daily_active_users,
    countif(is_first_session) as new_users,
    count(*) as sessions,
    round(avg(session_duration_sec), 1) as avg_session_duration_sec,
    sum(levels_started) as levels_started,
    sum(levels_completed) as levels_completed,
    round(safe_divide(sum(levels_completed), sum(levels_started)), 4) as level_completion_rate
from {{ ref('fct_sessions') }}
group by session_date