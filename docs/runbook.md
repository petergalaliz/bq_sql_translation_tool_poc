# D-07 runbook — evaluating the BigQuery Interactive SQL Translator

Step-by-step instructions for running the 6 source views through the BigQuery Migration API and capturing the evaluation data.

## Prerequisites

- [ ] GCP project `peter-gal-sandbox` accessible via `gcloud`
- [ ] `bq` CLI authenticated (`gcloud auth login`)
- [ ] `python3` available
- [ ] Dataset and tables created (`bash scripts/01_setup_dataset.sh`)
- [ ] Dummy data loaded (`bash scripts/02_generate_and_load_data.sh minimal`)

## Step 1 — Confirm the environment works

Run a simple query end-to-end to verify the dummy data is queryable.

```bash
bq query --use_legacy_sql=false --format=prettyjson \
  "SELECT COUNT(*) AS n FROM \`peter-gal-sandbox.d07_poc.BPA_BASLCL\`"
```

Expected: at minimum 2 rows at `minimal` scale.

## Step 2 — Translate each view via the Interactive SQL Translator

Reference: https://docs.cloud.google.com/bigquery/docs/interactive-sql-translator

For each of the 6 views in `sources/`:

**2a.** Open the BigQuery console → SQL Workspace → the **SQL Translation** tab.

**2b.** In the translator:
- **Source dialect:** `SQL Server`
- **Target dialect:** `BigQuery (GoogleSQL)`
- **Target project:** `peter-gal-sandbox`
- **Target dataset:** `d07_poc`

**2c.** Paste the full content of `sources/NN_name.sql` (including the `-- Source view:` comment header — we want to see if the Translator preserves comments).

**2d.** Start a timer. Click **Translate**.

**2e.** Capture:
- The full output SQL
- Any warnings or messages the Translator shows
- Wall-clock time from click to result
- Whether the Translator reported success, partial success, or failure

**2f.** Save the output to `translated/NN_name.sql` — verbatim, before any manual editing.

## Step 3 — Attempt to run each translated view in BigQuery

```bash
bash scripts/03_validate_translated.sh
```

This will:
- Try to `CREATE OR REPLACE VIEW` from each file in `translated/`
- If that succeeds, run `SELECT COUNT(*) LIMIT 5` against the view
- Log each attempt to `validation/NN_name.log`
- Print PASS/FAIL summary

## Step 4 — If a view fails, manually fix and document

For each failing view:

**4a.** Copy `translated/NN_name.sql` to `fixes/NN_name.sql`.

**4b.** Apply the minimum required changes to make it work. Keep a running log of each change as a comment at the top:

```sql
-- FIXES APPLIED:
-- 1. BPA.CODCTR → d07_poc.BPA_CODCTR  (schema flatten)
-- 2. rtrim(isnull(X, '#')) → rtrim(IFNULL(X, '#'))  (T-SQL isnull → BQ IFNULL)
-- 3. [X#] → `X#`  (bracket identifier → backtick)
```

**4c.** Re-run `bash scripts/03_validate_translated.sh`. The validator prefers `fixes/` over `translated/` when both exist.

**4d.** Record fix effort in the evaluation matrix (next step).

## Step 5 — Fill the evaluation matrix

Open `evaluation/matrix.xlsx` (or edit `evaluation/matrix.csv` from the command line). One row per view, with:

| Column | What to fill |
|--------|--------------|
| view | View name |
| lines_raw | Original file line count |
| lines_active | Non-comment lines |
| complexity_score | From `docs/complexity_scores.md` |
| translator_result | `pass` / `partial` / `fail` |
| translator_time_sec | Wall-clock from click to result |
| translator_warnings | Count of warnings/messages |
| bq_dry_run_pass | `yes`/`no` — does `CREATE VIEW` succeed? |
| bq_select_pass | `yes`/`no` — does `SELECT` succeed? |
| fixes_applied | Count of manual changes |
| fix_time_min | Minutes spent on manual fixes |
| fix_categories | Comma-separated: `identifier`, `function`, `syntax`, `semantic`, `schema` |
| verdict_75pct | `yes`/`no` — per the 75% success definition agreed with client |
| notes | Any specific observation |

## Step 6 — Classify errors into the catalog

For each failure or manual fix, tag it with a category in `evaluation/error_catalog.md`. Expected categories based on T-SQL → BQ differences:

- **Identifier quoting** — `[X]` → `` `X` ``, `X#` column naming
- **Null functions** — `isnull(x, y)` → `IFNULL(x, y)` or `COALESCE`
- **String concat** — `a + b` (T-SQL) → `CONCAT(a, b)` or `a || b`
- **Date functions** — `GETDATE()`, `DATEADD`, `CONVERT(datetime, ...)`, `DATEDIFF`
- **Type conversion** — `CAST`, `CONVERT` behaviour diffs
- **Scalar subquery** — correlated subqueries in SELECT list
- **Schema reference** — `BPA.X` → `d07_poc.BPA_X`
- **Comment preservation** — does the Translator keep SQL comments?
- **Set operations** — `UNION`, `EXCEPT`, `INTERSECT` syntax diffs
- **CTE** — `WITH ... AS (...)` behaviour
- **TOP N** — T-SQL `TOP(n)` → BQ `LIMIT n`

## Step 7 — Summarize findings

Write `docs/findings.md` with:

- **Overall success ratio** — X / 6 passed (zero-shot, i.e. no manual fixes needed)
- **Pass ratio with fixes** — Y / 6 passed after ≤30 minutes of manual work
- **Most common error categories** — top 3 with counts
- **Extrapolation to 113 views** — given the fix-time per error category, estimated effort for full migration
- **Recommendation** — Translator alone sufficient? / Translator + LLM? / Mostly manual?

This `findings.md` is the draft of the D-07 client deliverable.
