# Code Review Guide

This repository is a proof of concept for evaluating how well the BigQuery Interactive SQL Translator can convert a small, representative slice of legacy T-SQL into BigQuery SQL.

The codebase is not an application or library. It is a test harness made of:

1. Source SQL files that are fed into the translator.
2. BigQuery DDL that creates a dummy source schema.
3. A Python data generator that seeds that schema with deterministic sample data.
4. Shell scripts that set up the dataset, load data, and validate translated output.
5. Evaluation templates where a human records the outcome.

## What "working" means in this repo

The happy path is:

1. Create a BigQuery dataset and dummy tables.
2. Generate seed data and load it.
3. Paste each source SQL file into the BigQuery Interactive SQL Translator UI.
4. Save the raw translator output into `translated/`.
5. Optionally save corrected SQL into `fixes/`.
6. Run the validator to see whether each translated view can be created and queried.
7. Record outcomes in `evaluation/` and summarize findings in `docs/findings.md`.

This means the repo intentionally combines automation and a manual UI step. The translation itself is not automated in code; only the setup, validation, and reporting scaffolding are.

## End-to-end flow

### 1. Shared configuration

[`config.sh`](../config.sh) exports the project, dataset, location, and shared paths used by every shell script.

Important detail: the file currently computes `POC_ROOT` as the parent of the directory containing `config.sh`, not the repo itself. Because `config.sh` already lives at the repo root, that makes derived paths like `dummy_ddl/` and `translated/` point one level too high. Reviewers should treat this as a real issue, not just a documentation quirk.

### 2. Dataset setup

[`scripts/01_setup_dataset.sh`](../scripts/01_setup_dataset.sh):

- sources `config.sh`
- checks that `bq` exists and `gcloud` is authenticated
- creates the target dataset if needed
- executes [`dummy_ddl/all_tables.sql`](../dummy_ddl/all_tables.sql)

The DDL creates the tables that stand in for the legacy `BPA.*` objects. Because BigQuery table names cannot contain dots, the PoC flattens names like `BPA.CODCTR` into `BPA_CODCTR` inside dataset `d07_poc`.

### 3. Seed data generation and loading

[`scripts/02_generate_and_load_data.sh`](../scripts/02_generate_and_load_data.sh):

- accepts a scale (`minimal`, `medium`, `realistic`)
- runs [`dummy_data/generate.py`](../dummy_data/generate.py)
- writes a generated SQL seed file
- truncates existing tables
- loads the generated inserts into BigQuery

`generate.py` is the largest logic file in the repo. It is responsible for:

- defining scale profiles in `SCALES`
- generating deterministic sample data from a random seed
- maintaining simple relationships between lookup tables and fact-like tables
- emitting valid BigQuery `INSERT` statements

Most of the PoC's "programming logic" lives here rather than in the shell scripts.

### 4. Manual translation step

The six source views in [`sources/`](../sources/) are the canonical translator inputs. The reviewer should think of them as fixtures, not code that is meant to run locally.

The operator follows [`docs/runbook.md`](./runbook.md), pastes each file into the Interactive SQL Translator, and saves the result into:

- [`translated/`](../translated/) for raw translator output
- [`fixes/`](../fixes/) for manually corrected SQL

This manual step is deliberate. The PoC is evaluating the product behavior of the UI translator, including its handling of comments and legacy syntax that appears inside commented blocks.

### 5. Validation

[`scripts/03_validate_translated.sh`](../scripts/03_validate_translated.sh):

- prefers `fixes/` over `translated/`
- runs the SQL file through `bq query` to create or replace the view
- extracts the created view name with a simple regex
- runs a `SELECT COUNT(*)` against that view
- writes one log per view into [`validation/`](../validation/)

Validation is intentionally lightweight. It answers "does this translated SQL compile and return rows?" but not "is the result semantically identical to SQL Server output?"

### 6. Reporting

Human-entered evaluation artifacts live in:

- [`evaluation/matrix.csv`](../evaluation/matrix.csv)
- [`evaluation/error_catalog.md`](../evaluation/error_catalog.md)
- [`docs/findings.md`](./findings.md)

These files turn a translation run into a migration recommendation.

## Main code areas and what they own

### Shell scripts

The shell scripts are orchestration only. They do not transform SQL. Their responsibilities are:

- environment checks
- invoking BigQuery CLI commands
- generating and loading data
- iterating through translated files
- writing logs and summaries

If a reviewer is looking for core logic bugs, the highest-value script concerns are path handling, quoting, and assumptions about file naming.

### DDL

[`dummy_ddl/all_tables.sql`](../dummy_ddl/all_tables.sql) defines the dummy schema. It is intentionally compatibility-oriented rather than production-faithful:

- codes and identifiers are mostly `STRING`
- timestamps are simplified to `DATETIME`
- several legacy views are modeled as tables because the translator only sees SQL text
- some tables exist only as minimal stubs to support commented-out legacy fragments

### Data generator

[`dummy_data/generate.py`](../dummy_data/generate.py) creates consistent seed data across:

- locales and locale descriptions (`BPA_BASLCL`)
- country codes (`BPA_CODCTR`)
- translated object names (`BPA_OBJOBJTRL`)
- caption lookups (`BPA_CODCAPTION`)
- stock moves (`BPA_MATPRDACC`)
- business types (`BPA_VBI_D_BUSINESS_TYPE`)
- VAT rows (`BPA_VBI_D_VAT_PFB`)
- sales rep assignments (`BPA_VBI_D_USER_SALESREP_ASS_PFB`)
- address-related tables (`BPA_ADRADR`, `BPA_ADRPER`, `BPA_ADRADRLOC`, `BPA_VBI_D_ADDRESS`)

This file is where reviewer attention should go if seeded data looks inconsistent or a translated query returns no rows unexpectedly.

### Source SQL fixtures

The six files in [`sources/`](../sources/) were chosen to cover a spread of translator difficulty:

| File | Why it matters |
| --- | --- |
| `01_dim_stockmovetime.sql` | Minimal smoke test for `CONVERT(TIME, ...)` |
| `02_dim_country.sql` | Typical join + scalar subquery + string concatenation pattern |
| `03_dim_address.sql` | Large denormalized select with commented historical logic |
| `04_dim_aussendienst_ass.sql` | Small active query with commented CTE + `UNION` branch |
| `05_dim_vat.sql` | Small active query with commented date-conversion logic |
| `06_dim_businesstype.sql` | Stress case with many scalar subqueries and CASE expressions |

Several files include substantial commented SQL. That is part of the test surface, because the translator is fed the entire file as-is.

## What each source view is doing

### `01_dim_stockmovetime.sql`

Projects a distinct time-of-day from `BPA.MATPRDACC.PRDACCMOVDATETIME`. This is the simplest translation case and mainly checks T-SQL `CONVERT(time, ...)`.

### `02_dim_country.sql`

Builds a country dimension from `BPA.CODCTR`, then joins German-language object translations through `BPA.OBJOBJTRL`. It also derives a concatenated code-and-name field using T-SQL `isnull`, `rtrim`, `ltrim`, and string `+`.

### `03_dim_address.sql`

The active query reads from a denormalized `BPA.VBI_D_ADDRESS` object and exposes address, person, and country-related columns. A large commented block preserves an older implementation that joined `ADRADR`, `ADRADRLOC`, `ADRPER`, `OBJOBJTRL`, and `CODCTR` directly.

This file matters for two reasons:

1. It is the broadest real-world shape in the sample.
2. It mixes active SQL with commented legacy subqueries, which is exactly the kind of input that often breaks automated translators.

### `04_dim_aussendienst_ass.sql`

The active query is a simple projection from `BPA.VBI_D_USER_SALESREP_ASS_PFB`. The commented block preserves the more complex historical version that used a CTE, `UNION`, and several joins. This lets the PoC test whether commented complexity influences translator behavior even when the live query is simple.

### `05_dim_vat.sql`

The active query reads directly from `BPA.VBI_D_VAT_PFB` and derives a concatenated description. The large leading comment block preserves older VAT-rate and date-validity logic with `DATEADD`, `CONVERT`, `substring`, and correlated subqueries.

### `06_dim_businesstype.sql`

This is the stress test. It reads `BPA.VBI_D_BUSINESS_TYPE`, derives subtype codes with CASE expressions, and performs repeated scalar subqueries into `BPA.CODCAPTION` using locale resolution through `BPA.BASLCL`.

If the translator struggles with correlated lookups or repeated T-SQL string cleanup patterns, this is the file most likely to expose it.

## Data model shortcuts

A reviewer should understand these simplifications up front:

- The PoC is testing translation viability, not source-system fidelity.
- Some real source views are represented as tables in BigQuery.
- Most columns are typed for convenience and compatibility, not precise semantics.
- Several stub tables exist only because commented SQL mentions them.
- The generated data is shaped to make translated queries runnable, not to mirror production distributions.

Those choices are reasonable for a translator PoC, but they also mean a validation pass here is weaker than a full migration proof.

## Review hotspots

These are the first things worth challenging in review:

1. `config.sh` path resolution
   The current `POC_ROOT` computation points outside the repo, which will break DDL, data, translated SQL, and validation paths unless the working directory layout happens to mask the problem.

2. `Dim_Address` schema drift
   The active SQL in [`sources/03_dim_address.sql`](../sources/03_dim_address.sql) expects many `BPA.VBI_D_ADDRESS` columns such as `MDT#`, `ADR_PERTITLE`, `ADR_PERNUMBER`, `ADR_CTROBJTRANSLATION_DE`, and `ADR_LCLLOCALE`. The modeled table in [`dummy_ddl/all_tables.sql`](../dummy_ddl/all_tables.sql) only includes a much smaller column set. That means the translation harness is not currently modeling this source object closely enough for a faithful validation of `Dim_Address`.

3. Validation only checks executability
   The validator proves that a view can be created and queried, but it does not compare row counts or content against a ground truth result set.

4. Manual translator dependency
   Reproducibility depends on a human following the runbook and saving files in the expected locations. This is acceptable for a UI-product evaluation, but it is still an operational dependency.

5. Comment-sensitive test design
   The PoC intentionally includes commented legacy SQL in the inputs. Any change that strips comments before translation would materially change what is being evaluated.

## Suggested review order

If you are reviewing this repo for the first time, this order gives the fastest path to understanding:

1. [`README.md`](../README.md) for scope and directory map.
2. This document for architecture and reviewer context.
3. [`config.sh`](../config.sh) and the scripts in [`scripts/`](../scripts/) for the execution flow.
4. [`dummy_ddl/all_tables.sql`](../dummy_ddl/all_tables.sql) and [`dummy_data/generate.py`](../dummy_data/generate.py) for the modeled schema and generated data.
5. The six files in [`sources/`](../sources/) to understand what is actually being translated.
6. [`docs/runbook.md`](./runbook.md) and [`evaluation/matrix.csv`](../evaluation/matrix.csv) for the operator workflow and output recording.

## Bottom line

The repository is best understood as a migration-evaluation harness with three layers:

- fixtures to translate (`sources/`)
- infrastructure to make those fixtures runnable in BigQuery (`dummy_ddl/`, `dummy_data/`, `scripts/`)
- artifacts used to judge the translator (`translated/`, `fixes/`, `validation/`, `evaluation/`, `docs/findings.md`)

For code review, the most important question is not "is this a clean software architecture?" It is "does this harness model the migration scenario accurately enough that the evaluation result is trustworthy?" The current path handling and `Dim_Address` schema mismatch are the two main places where that trust can break down.
