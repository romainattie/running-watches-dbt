# Two running watches, one clean table

[![CI](https://github.com/romainattie/running-watches-dbt/actions/workflows/ci.yml/badge.svg)](https://github.com/romainattie/running-watches-dbt/actions/workflows/ci.yml)

*[Version française](README.fr.md)*

A runner changes watches in the middle of the season. The new one writes the same run in a different way.
This small dbt project turns both exports into one table, so the training history continues as if nothing had happened.

## The same run, written by each watch

| | Garmin | Suunto | In the final table |
|---|---|---|---|
| Sport | `running` | `Run` | `running` |
| Cadence | 170 (both feet) | 85 (one foot) | 170 steps/min |
| Stride | 104.0 (cm) | 1.04 (m) | 1.04 m |
| Heart rate zones | five fields | one list | five columns, in seconds |
| Date | `2026-04-02 18:00:00` | `2026-04-02T18:00:00` | one timestamp |

Mix them without care and the cadence is halved on the day of the switch.

## How it works

```mermaid
flowchart LR
    G[Garmin export] --> SG[stg_garmin__activities]
    S[Suunto export] --> SS[stg_suunto__workouts]
    SG --> U[int_activities_unioned]
    SS --> U
    T[activity_types<br/>shared vocabulary] --> F
    U --> F[fct_activities<br/>one row per session]
    F --> W[running_weekly<br/>one row per week]
```

- **Staging** translates each watch: names, types and units. Nothing else.
- **Intermediate** stacks them. A third watch means one staging model, one line here and its sport names in the seed.
- **Marts** answer the questions: how far, how fast, how easy, week after week.

## Three choices worth explaining

1. **The two staging models sign the same contract.** Same columns, same types. If one drifts, the build stops there.
2. **An unknown sport fails a test.** It is not dropped silently by an inner join.
3. **The weekly pace is total time over total distance.** Averaging the paces would give a 1 km warm-up as much weight as
   a long run. A unit test keeps it that way.

Another test checks that every session in the raw files reaches the final table.

## Run it

You need [uv](https://docs.astral.sh/uv/). No account, no database server: everything runs locally with DuckDB.

```bash
git clone https://github.com/romainattie/running-watches-dbt.git
cd running-watches-dbt
uv sync
uv run dbt build
uv run dbt show --select running_weekly --limit 30
```

## About the data

The runner is invented. `scripts/generate_data.py` creates the sessions with a fixed seed, and the CI checks that it still
produces the same files. The formats are simplified from what the two brands really export (the Suunto one goes through
intervals.icu).

The idea comes from Tempo, my own training app, one of the projects shown on [datavibe.cloud](https://datavibe.cloud).
Not affiliated with Garmin or Suunto.
