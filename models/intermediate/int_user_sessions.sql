with events as (
    select user_id, event_at, event_name
    from {{ ref('stg_firebase__events') }}
),

flagged as (
    select
        *,
        case
            when timestamp_diff(
                event_at,
                lag(event_at) over (partition by user_id order by event_at),
                minute
            ) <= {{ var('session_timeout_minutes') }} then 0
            else 1
        end as is_new_session
    from events
),

numbered as (
    select
        *,
        sum(is_new_session) over (
            partition by user_id order by event_at
            rows between unbounded preceding and current row
        ) as session_number
    from flagged
)

select
    to_hex(md5(concat(user_id, '|', cast(session_number as string)))) as session_id,
    user_id,
    session_number,
    min(event_at) as session_start_at,
    max(event_at) as session_end_at,
    timestamp_diff(max(event_at), min(event_at), second) as session_duration_sec,
    count(*) as event_count,
    countif(starts_with(event_name, 'level_start')) as levels_started,
    countif(starts_with(event_name, 'level_complete')) as levels_completed,
    countif(starts_with(event_name, 'level_fail')) as levels_failed
from numbered
group by user_id, session_number