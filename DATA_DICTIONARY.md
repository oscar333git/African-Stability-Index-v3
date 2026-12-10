# Data Dictionary

This file explains the cleaned data in `data/clean/`. Every table is saved as a `.csv` and an `.rds` (the `.rds`
keeps R's types).

*Template, to be written in phase 1, task 3. The columns below are the ones proposed in PLAN.md, task 2; change
them freely.*

---

## 1. `countries`

One row per African Union member state (54).

| Column | Description | Source | Type | Values | Missing % | How it was recoded |
|---|---|---|---|---|---|---|
| `iso3` | | | | | | |
| `name` | | | | | | |
| *one column per published grouping* | | | | | | |

## 2. `indicators` (the codebook)

One row per indicator (73).

| Column | Description | Source | Type | Values | Missing % | How it was recoded |
|---|---|---|---|---|---|---|
| `indicator` | | | | | | |
| `label` | | | | | | |
| `source` | | | | | | |
| `series_code` | | | | | | |
| `unit` | | | | | | |
| `keying` | | | | | | |
| `construct` | | | | | | |
| `role` | | | | | | |
| `log_flag` | | | | | | |

## 3. `observations`

One row per state × indicator × year with a published value.

| Column | Description | Source | Type | Values | Missing % | How it was recoded |
|---|---|---|---|---|---|---|
| `iso3` | | | | | | |
| `indicator` | | | | | | |
| `year` | | | | | | |
| `value` | | | | | | |
| `source_edition` | | | | | | |
| `flag` | | | | | | |

---

## 4. Challenges when comparing

*To write: series that changed definition, states with gaps, indicators that are thin in some years.*
