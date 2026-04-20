# Error catalog — observed translator issues

Template. Fill in during Step 6 of the runbook.

## Format

Each entry: the exact error or required manual change, the category, and which view(s) it appeared in. This catalog drives the effort extrapolation.

---

## Category: identifier quoting

_Populate as you observe._

## Category: null functions (isnull/nvl)

## Category: string concatenation

## Category: date functions

## Category: type conversion (CAST / CONVERT)

## Category: scalar subquery

## Category: schema reference

## Category: comment preservation

## Category: set operations

## Category: CTE

## Category: TOP N / LIMIT

## Category: other

---

## Summary table (fill at end)

| Category | View count | Total occurrences | Avg fix time (min) | Auto-fixable? |
|---|---|---|---|---|
| identifier quoting | | | | |
| null functions | | | | |
| string concat | | | | |
| date functions | | | | |
| type conversion | | | | |
| scalar subquery | | | | |
| schema reference | | | | yes (sed) |
| comment preservation | | | | |
| set operations | | | | |
| CTE | | | | |
| TOP N | | | | |
| other | | | | |

"Auto-fixable" means: could be patched by a 1-line sed/regex script on all 113 views. Those are the cheapest categories to address at scale.
