select *
from {{ ref('fct_sessions') }}
where session_end_at < session_start_at