{{ config(cluster_by=['user_id']) }}

select
    session_id,
    user_id,
    session_number,
    date(session_start_at) as session_date,
    session_start_at,
    session_end_at,
    session_duration_sec,
    event_count,
    levels_started,
    levels_completed,
    levels_failed,
    session_number = 1 as is_first_session
from {{ ref('int_user_sessions') }}