# Complexity scoring methodology

Each view gets a numeric score based on T-SQL feature density. The score guides the selection of representative views and helps interpret Translator results.

## Formula

```
score = case_when * 2
      + scalar_subquery * 3
      + left_join * 1
      + inner_join * 1
      + cross_apply * 4
      + outer_apply * 4
      + union * 2
      + window_function * 4   (OVER + PARTITION BY + ROW_NUMBER)
      + pivot * 5
      + cte * 3
      + top_n * 2
      + datediff * 2
      + dateadd * 2
      + convert * 2
      + cast * 2
      + floor(lines / 10)
```

## Two variants

| Variant | Input | Purpose |
|---|---|---|
| **Raw score** | Full file including comments | Reflects what the Translator actually receives |
| **Active score** | Comments stripped | Reflects live production logic |

These can differ substantially (see `Dim_VAT`, `Dim_Aussendienstmitarbeiter_Ass`) when legacy code is preserved as comments.

## Distribution across the 113 views (active code)

| Percentile | Score |
|---|---|
| min | 0 |
| 25% (Q1) | 1 |
| 50% (median) | 4 |
| 75% (Q3) | 6 |
| max | 92 |

## The 6 selected views — both variants

| View | Lines raw | Lines active | Raw score | Active score | Rationale |
|---|---|---|---|---|---|
| Dim_StockMoveTime | 1 | 1 | 2 | 2 | Baseline, also tests CONVERT(TIME,...) |
| Dim_Country | 8 | 8 | 4 | 4 | Typical translation pattern, high reuse |
| Dim_Address | 89 | 89 | 18 | 18 | Top source-coverage (116), INNER + LEFT JOIN mix |
| Dim_Aussendienstmitarbeiter_Ass | 22 | 3 | 19 | 2 | Active trivial; comments hold CTE+UNION test material |
| Dim_VAT | 36 | 7 | 28 | 0 | Active trivial; comments hold CONVERT+DATEADD test material |
| Dim_BusinessType | 64 | 64 | 92 | 92 | Stress ceiling — 26 scalar subqueries |

Rows 4 and 5 are deliberately kept despite their low active score. Their commented-out legacy code tests how the Translator handles embedded T-SQL fragments (pivoting on whether comments survive, whether commented SQL is parsed at all, whether comments affect fidelity). This is a realistic test because the actual migration will feed full file content, not sanitized extracts.
