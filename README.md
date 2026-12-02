# Flood-It Game Analytics with dbt and BigQuery

A dbt project that turns raw mobile game event data into tested, documented tables for engagement and retention analysis.

The source is Google's public Firebase Analytics export for **Flood-It**, a mobile puzzle game, hosted in BigQuery at `firebase-public-project.analytics_153293282.events_*`. Each row is one event, and event details are stored in a nested `event_params` array.

## What it builds

```
source: firebase events_* (raw, nested)
   |
stg_firebase__events      flatten event_params, deduplicate, type columns
   |
int_user_sessions         sessionize events with a 30 minute inactivity rule
   |
   +-- fct_sessions               one row per session
   +-- dim_users                  one row per user, with weekly cohort
   +-- mart_daily_engagement      DAU, new users, sessions, level completion rate
   +-- mart_retention_cohorts     weekly cohort retention
```

| Layer | Model | Grain |
|---|---|---|
| Staging | `stg_firebase__events` | One deduplicated event |
| Intermediate | `int_user_sessions` | One user session |
| Marts | `fct_sessions` | One user session |
| Marts | `dim_users` | One user |
| Marts | `mart_daily_engagement` | One day |
| Marts | `mart_retention_cohorts` | One cohort week and week offset |

## Highlights

- **Nested data flattening:** a reusable `event_param` macro pulls typed values out of the repeated `event_params` field.
- **Sessionization:** window functions (`lag`, running `sum`) split each user's events into sessions after 30 minutes of inactivity. The timeout is a project variable.
- **Data quality:** 22 tests, including uniqueness, not null, accepted values, a relationship test from sessions to users, and custom SQL tests (session end after start, retention between 0 and 1, week 0 retention equals 100%).
- **Documentation:** every model has a description in YAML, viewable with `dbt docs`.
- **CI:** GitHub Actions runs `dbt build` on every push and pull request.

## Results

From a full `dbt build` on the BigQuery sandbox (numbers from `analyses/project_stats.sql`):

| Metric | Value |
|---|---|
| Raw events processed | 5,700,000 |
| Clean events after deduplication | 5,699,809 (191 duplicates removed) |
| Users | 15,175 |
| Sessions | 89,865 |
| Date range | 2018-06-12 to 2018-10-04 (115 days) |
| Average week 1 retention across cohorts | 21.92% |
| Models built | 6 |
| Data tests passing | 22 of 22 |
| Full build time | about 38 seconds |

## Run it locally

1. Create a Google Cloud project and enable BigQuery. The free sandbox works.
2. Install the Google Cloud CLI and sign in:
   ```bash
   gcloud auth application-default login
   ```
3. Install dbt:
   ```bash
   python -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   ```
4. Point dbt at your project and build:
   ```bash
   export GCP_PROJECT=your-project-id
   export DBT_PROFILES_DIR=.
   dbt debug
   dbt build
   ```
5. Browse the docs and lineage graph:
   ```bash
   dbt docs generate
   dbt docs serve
   ```

## CI setup

Add two repository secrets in GitHub (Settings, Secrets and variables, Actions):

- `GCP_PROJECT`: your Google Cloud project ID
- `GCP_SA_KEY`: the JSON key of a service account with the BigQuery Data Editor and BigQuery Job User roles

## Tech

dbt Core, BigQuery, SQL, Jinja, GitHub Actions