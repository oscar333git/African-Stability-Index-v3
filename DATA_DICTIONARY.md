# Data Dictionary

This file explains the cleaned data in `data/clean/`. There are four tables. Three come straight from v2's files
(`Scripts/transfer_cleaning.R`) and keep every value as published; the fourth, `indicator_panel`, is v2's recoding
of them, written again in R (`Scripts/recoding.R`). Three shape files for the map are described in section 5.

Every table is saved as a `.csv` and an `.rds`. The `.rds` keeps R's types (integers, logicals) when it is loaded.

---

## 1. `countries`

One row per state: the 54 African Union member states the publishers report on. Western Sahara (the Sahrawi Arab
Democratic Republic), the 55th member, has no series in any source (see `DataAuditTemplate.md`, 2.4).

| Variable | Description | Source | Type | Values | Missing % | How it was recoded |
|---|---|---|---|---|---|---|
| `iso3` | The state's ISO 3166 alpha-3 code | `inputs.csv` `REF_AREA` | text | DZA ... ZWE | 0 | Not changed |
| `name` | The state's name as v2's map shows it | `geo/countries.json` `name` | text | Algeria ... Zimbabwe | 0 | Not changed. One state is drawn as two shapes there; the first is kept |
| `rec_uma`, `rec_cen_sad`, `rec_comesa`, `rec_eac`, `rec_eccas`, `rec_ecowas`, `rec_igad`, `rec_sadc` | Current member of each of the AU's eight Regional Economic Communities | `groups.yaml` `recs` | 0/1 | 1 = member, 0 = not | 0 | One column per community (`CEN-SAD` becomes `rec_cen_sad`). Members: UMA 5, CEN-SAD 25, COMESA 21, EAC 8, ECCAS 10, ECOWAS 12, IGAD 6, SADC 16 |

## 2. `indicators` (the codebook)

One row per indicator (73), ordered by planned construct in v2's order (GOV, VOI, SEC, MAC, EXT, HUM, COH, ENV).

| Variable | Description | Source | Type | Values | Missing % | How it was recoded |
|---|---|---|---|---|---|---|
| `indicator` | Short name | registry `variable_name` | text | e.g. `ge_estimate` | 0 | Not changed |
| `label` | Full name, as published | registry `display_name` | text | e.g. "Government Effectiveness, WGI estimated score" | 0 | Not changed |
| `construct` | The planned construct it measures (v2's pillar); a hypothesis, not yet tested | registry `pillars` | text | GOV, VOI, SEC, MAC, EXT, HUM, COH, ENV | 0 | The first (and only) pillar listed |
| `source_database` | Which publisher's database | registry `database` | text | wdi (63), wgi (6), ucdp (4) | 0 | Not changed |
| `series_code` | The publisher's code for the series | registry `series_code` | text | e.g. `GOV_WGI_GE.EST` | 0 | Not changed. `gdp_growth_3yr_avg` and `growth_volatility` share `NY.GDP.MKTP.KD.ZG` |
| `keying` | Whether a higher value means more stable | registry `polarity` | text | positive (36), reverse (37) | 0 | v2's "negative" polarity = reverse-keyed |
| `role` | Whether v2 used it for scores | registry `role` | text | retained (52), auxiliary (21) | 0 | v2's "scoring" = retained, "descriptive" = auxiliary |
| `aggregation` | The yearly window (see `Scripts/study_variables.R`) | registry `aggregation` | text | most_recent (70), average_recent_3 (1), average_recent_5 (1), sd_recent_10 (1) | 0 | Not changed |
| `transform` | A derived transform | registry `transform` | text | distance_from_parity | 97.3 | Not changed; empty for the 71 indicators without one |
| `per_capita` | Converted to a rate per this many people | registry `per_capita` | number | 100,000 | 89.0 | Not changed; empty for the 65 indicators that are not counts |
| `log_flag` | v2 logged it before scoring | registry `log_transform` | TRUE/FALSE | | 0 | Not changed. Agrees with the frozen goalposts for every scored indicator |
| `justification` | v2's written reason for including it | registry `justification` | text | | 0 | Not changed |

## 3. `observations`

One row per state × series × year with a published value: 90,413 rows, 54 states, 72 series, 1995–2025. A
missing value is an absent row, never an empty cell.

| Variable | Description | Source | Type | Values | Missing % | How it was recoded |
|---|---|---|---|---|---|---|
| `iso3` | The state | `inputs.csv` `REF_AREA` | text | 54 codes | 0 | Not changed |
| `series_code` | The publisher's series | `SERIES` | text | 72 codes | 0 | Not changed |
| `year` | The year the value describes | `TIME_PERIOD` | integer | 1995–2025 | 0 | Read as an integer |
| `value` | The value as published | `OBS_VALUE` | number | | 0 | Not changed |
| `dataset` | The source and its edition | `DATASET` | text | wdi-2026-10-08 (75,107), wgi-2026-09-25 (8,674), ucdp-cy-26.1 (6,632) | 0 | Not changed |
| `comment` | The publisher's footnote | `COMMENT_OBS` | text | e.g. "Source: ITU estimate." | 91.3 | An empty footnote is NA. Only WDI values carry footnotes (7,842) |

`LOWER_BOUND`, `UPPER_BOUND`, `UNIT_MEASURE` and `OBS_STATUS` are empty in every row of `inputs.csv`, and `DERIVED` is
"False" in every row, so they are not carried over. `EDITION` repeats `DATASET`.

## 4. `indicator_panel`

One row per state × indicator × year, 2000–2025, including the cells with no value: 54 × 73 × 26 = 102,492 rows.
Made by `Scripts/recoding.R`, which copies v2's recoding (v2's `02_panel.py`, steps 1 to 5). It reproduces v2's
output in every cell (`Results/T2_v2_check.csv`).

| Variable | Description | Source | Type | Values | Missing % | How it was recoded |
|---|---|---|---|---|---|---|
| `iso3` | The state | `countries` | text | 54 codes | 0 | |
| `indicator` | The indicator | `indicators` | text | 73 names | 0 | |
| `construct` | Its planned construct | `indicators` | text | 8 codes | 0 | |
| `year` | The year | | integer | 2000–2025 | 0 | |
| `raw_value` | The indicator's value for the year, before any log or score | `observations` | number | | 13.8 | The yearly window (most recent value, a 3- or 5-year mean, or a 10-year SD of the values measured), then the derived step: the two gender parity indices folded onto min(x, 2 − x), and the eight counts divided by the same state's population in the same year × 100,000 |
| `provenance` | How the value came to exist | | text | observed (80,074), carried_forward (8,248), absent (14,170) | 0 | observed = measured that year; carried_forward = the latest value, at most 5 years old; absent = none, or older than 5 years, or a count with no population to divide by. No regional fill |
| `source_year` | The year the value was measured | `observations` | integer | | 13.8 | Equals `year` when observed |
| `transformed_value` | The value on the scale it is scored on | goalposts | number | | 33.4 | Logged as log(x + c) where v2 logged it (c makes the indicator's minimum 1), then a value beyond 3 trimmed SDs is replaced at 3.1 SDs. Empty for the 20 indicators without goalposts |
| `pomp_score` | 0–100 score against v2's fixed anchors; higher = more stable | goalposts | number | 0–100 | 33.4 | 100 × (x − min) / (max − min), or 100 × (max − x) / (max − min) when reverse-keyed. 53 indicators are scored |
| `clamped` | The score fell outside 0–100 and was clamped | | TRUE/FALSE | 9 TRUE | 0 | A value beyond the fixed anchors is set to 0 or 100 and flagged |

---

## 5. The map's shapes

`Scripts/map_geometry.R` makes three shape files for the map from v2's Natural Earth borders (public domain). They
are saved as `.rds` only (shapes, read with the `sf` package); no values are in them.

| File | One row per | Variables | How it was made |
|---|---|---|---|
| `map_states` | shape of a state (55 rows: Somalia is two shapes) | `iso3`, `name`, `geometry` | The 54 states' shapes from `geo/countries.json`; names from `countries`. Western Sahara is not among the 54 and is drawn as other land |
| `map_islands` | state under 5,000 km² (5 rows) | `iso3`, `name`, `geometry` (a point) | Area measured on an Africa Albers equal-area projection; the point is Natural Earth's label point. Cabo Verde, Comoros, Mauritius, São Tomé and Príncipe, Seychelles |
| `map_world` | country (186 rows) | `iso3`, `geometry` | Every shape in `geo/world.json`, drawn pale beneath the 54 |

---

## 6. Challenges when comparing

- **The latest years are thin.** National data reach the WDI with a lag. In 2025, only 87.9% of state-indicator
  cells have a value, and much of that is carried forward (`Results/T1_completeness_by_year.csv`).
- **Some indicators start late.** Disaster and conflict displacement, severe food insecurity and statistical
  performance have no values for the first years of the panel (`images/G1_completeness.png`).
- **Some states are data-poor.** Eritrea had 35 of the 73 indicators measured in the last five years, South Sudan
  47 and Equatorial Guinea 49 (`Results/T1_state_coverage.csv`).
- **Values are revised.** Between the WDI edition v3 holds (2026-10-08) and the release of 2026-11-11, the World
  Bank revised 643 values of one series, external debt stocks as a share of GNI (`Results/T3_worldbank_check.csv`).
- **Carried-forward values repeat a measurement.** 8,248 cells are a value measured up to five years earlier.
- **POMP scores depend on v2's frozen anchors.** They were fixed in October 2026 from the 2000–2025 panel; a new
  extreme is clamped rather than moving the scale.
