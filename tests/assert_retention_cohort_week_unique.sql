select cohort_week, weeks_since_first_seen, count(*) as row_count
from {{ ref('mart_retention_cohorts') }}
group by 1, 2
having count(*) > 1