select *
from {{ ref('mart_retention_cohorts') }}
where weeks_since_first_seen = 0
  and retention_rate != 1
  