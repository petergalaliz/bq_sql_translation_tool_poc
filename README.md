# D-07 SQL Translator PoC — `peter-gal-sandbox`

Proof of concept for evaluating the BigQuery Interactive SQL Translator against a representative slice of the `BisonProcessDWH_PFS.trans` schema (6 views out of 113).

## Scope

- **Source dialect:** T-SQL (SQL Server)
- **Target dialect:** GoogleSQL (BigQuery)
- **Tool under evaluation:** BigQuery Migration API / Interactive SQL Translator
- **Sample size:** 6 views chosen for complexity spectrum coverage and source-table reuse maximization
- **Environment:** GCP project `peter-gal-sandbox`, BigQuery dataset `d07_poc`

## The 6 views

| # | View | Lines (raw) | Active complexity | Purpose |
|---|------|-------------|-------------------|---------|
| 1 | `Dim_StockMoveTime` | 1 | `CONVERT(TIME,...)` | Smoke test baseline |
| 2 | `Dim_Country` | 8 | scalar subquery + LEFT JOIN | Typical locale pattern (reuse: 49 views) |
| 3 | `Dim_Address` | 89 | 9 tables, INNER JOIN, CASE | Top source-coverage (116), mixed joins |
| 4 | `Dim_Aussendienstmitarbeiter_Ass` | 22 | Commented-out CTE + UNION | Tests commented T-SQL handling |
| 5 | `Dim_VAT` | 36 | Commented-out CONVERT×6 + DATEADD | Tests commented date-function handling |
| 6 | `Dim_BusinessType` | 64 | 26 scalar subqueries + 4 CASE | Stress test ceiling |

Views 4 and 5 have their complex logic commented out in the original file — they are included **because** the Translator will receive the full file content in practice, and its behavior with commented T-SQL is itself an evaluation criterion.

## Directory layout

```
sources/         # Original T-SQL view definitions (1 file per view)
dummy_ddl/       # BigQuery CREATE TABLE statements for the 9 source tables
dummy_data/      # Configurable seed data generator (INSERT statements)
translated/      # Translator output — populated manually after UI runs
fixes/           # Manual corrections applied to translated SQL
validation/      # Smoke-test queries verifying translated views execute
scripts/         # Setup, teardown, and orchestration scripts
evaluation/      # Result matrix and error catalog
docs/            # Runbook and findings
```

## Review guide

For a reviewer-oriented explanation of how the PoC is wired together, read [`docs/code_review_guide.md`](docs/code_review_guide.md).

## Quick start

```bash
# 1. Prerequisites: gcloud installed, authenticated, project set
gcloud config set project peter-gal-sandbox

# 2. Create dataset and tables
bash scripts/01_setup_dataset.sh

# 3. Generate and load dummy data (minimal scale)
bash scripts/02_generate_and_load_data.sh minimal

# 4. Follow the runbook for the Translator UI
open docs/runbook.md

# 5. After translating each view, place output in translated/
#    then run validation
bash scripts/03_validate_translated.sh

# 6. Fill evaluation matrix
open evaluation/matrix.xlsx
```

## Scaling the dummy data

The generator in `dummy_data/generate.py` accepts a `--scale` flag:

- `minimal` — 10–20 rows per table (default, fast)
- `medium`  — 100–200 rows per table (edge cases: NULL, empty string, missing translations)
- `realistic` — 500–1000 rows per table (multi-MDT, full locale coverage)

Add further scales by editing the `SCALES` dict in `dummy_data/generate.py`.

## Scaling to additional views

To evaluate additional views beyond the initial 6:

1. Extract the view from `trans-Views.sql` into `sources/NN_name.sql`.
2. Identify any new source tables it references.
3. For new tables, add DDL to `dummy_ddl/` and a seeder block to `dummy_data/generate.py`.
4. Add a row to `evaluation/matrix.xlsx`.
5. Re-run the pipeline.

The 9 source tables wired in the initial PoC cover ~26 additional views with ≥70% source overlap — those are cheapest to add next.
