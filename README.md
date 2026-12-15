# African Stability Index v3

*A rebuild of the African Stability Index in R: the data backend first, then a comparison view and a map, added one
purposeful step at a time.*

v3 holds the 73 indicators assigned to each of the 54 African Union member states, by year, as their publishers
released them, recodes them the way v2 did, and will let a reader compare any selection of states over time. The
composite score is deliberately held back until its measurement model is settled. See [PLAN.md](PLAN.md) for the
evaluation of v1 and v2, the phases and the decisions.

**Status:** phase 1 (the data backend) is built: the clean tables, v2's recoding written again in R, the
descriptive results, and two checks. The recoding reproduces v2's output in all 102,492 state-indicator-years.
Phase 2 has a first comparison view (`app/app.R`): any indicator, any selection of states or whole regional
communities, as a table, over time, or against a second indicator. Phase 3's map is beside it: v1's light, flat map
coloured by the indicator and year, with a switch to v2's satellite view; hover a state for its value and click it
to add it to the comparison or take it out, as in v2's Data view. Phase 4 adds a page for each state (v1's country
profile, minimal): its 73 indicators grouped by planned construct, each with its value, the year it was measured,
its source, the publisher's note on that value, and a small chart over time against the median of the 54 states. A
state's name in the comparison table opens its page; an indicator's name on the page opens it in the comparison.

## Questions

**Primary:** what does each indicator show for each of the 54 states, year by year, and how complete is it?

**Validation:**

- Does v3's recoding, written again in R, reproduce v2's output exactly? (a true check: the same inputs and rules)
- Do the transferred World Bank values match the World Bank's own API today? (a benchmark: the World Bank revises
  between releases)

## What datasets were used?

| Source | Publisher | Licence |
|---|---|---|
| World Development Indicators (WDI), 2026-10-08 | The World Bank | CC BY 4.0 |
| Worldwide Governance Indicators (WGI), 2026-09-25 | The World Bank | CC BY 4.0 |
| UCDP Country-Year Dataset on Organized Violence, 26.1 | Uppsala Conflict Data Program | CC BY 4.0, citing its listed publications |
| Natural Earth 1:50m countries | Natural Earth | public domain |
| EOxCloudless 2025 satellite imagery (map background only, loaded live) | EOX IT Services GmbH | CC BY-NC-SA 4.0 |

The first four reached v3 through v2's files, copied unchanged into `data/raw/v2_transfer/` (with their SHA-256).
The WDI is also pulled again from the World Bank's API, as a benchmark. The satellite imagery is not stored here: the
map loads it from EOX's tile server when the satellite view is switched on, and credits it on the map. Details in
[DataAuditTemplate.md](DataAuditTemplate.md).

## How to run this project

1. Open `African-Stability-Index-v3.Rproj` in RStudio. All paths are relative to this folder.
2. Install the packages:

```r
install.packages(c("yaml", "jsonlite", "psych", "correlation", "ggplot2", "tidyverse", "shiny", "bslib", "sf",
                   "mapgl"))
```

3. Run `Scripts/transfer_cleaning.R`. It turns v2's files in `data/raw/v2_transfer/` into `countries`, `indicators`
   and `observations` in `data/clean/`.
4. Run `Scripts/recoding.R`. It recodes every indicator the way v2 did into `data/clean/indicator_panel`.
5. Run `Scripts/map_geometry.R`. It turns v2's borders into the map's shapes (`map_states`, `map_islands`,
   `map_world`) in `data/clean/`.
6. *(Optional, needs the internet)* Run `Scripts/worldbank_download.R`. It pulls the WDI series again from the World
   Bank's API into `data/raw/worldbank_api/`. The pull of 2026-12-12 is already there, so you can skip this step.
7. Run `ASI_Analysis.R`. It describes the data, runs the two checks, saves the result tables to `Results/` and the
   graphs to `images/`.
8. Open `app/app.R` and click **Run App** (or run `shiny::runApp("app")`) for the comparison view, the map and the
   country pages. It reads
   only `data/clean/`, so steps 3–5 must have run first (their outputs are already committed). The satellite view
   needs the internet.

Package versions are recorded with renv (`renv.lock`): `renv::restore()` installs exactly those versions.

## Folder layout

```
data/raw/v2_transfer/   v2's indicator values, registry, goalposts, groupings, borders and recoded output,
                        copied unchanged (see its README)
data/raw/worldbank_api/ the WDI pulled again from the World Bank's API (benchmark only)
data/clean/             cleaned outputs (.csv for sharing, .rds keeps R types)
Scripts/                settings, cleaning, recoding, map-shape and download scripts
Results/                result tables (.csv) made by ASI_Analysis.R
images/                 graphs made by ASI_Analysis.R
log/                    AI use log
app/app.R               the comparison view, the map and the country pages (Shiny, mapgl)
ASI_Analysis.R          descriptive statistics, the two checks and the graphs
DATA_DICTIONARY.md      every variable in the cleaned data
DataAuditTemplate.Rmd   sources, licences, harms and stewardship (rendered to DataAuditTemplate.md)
PLAN.md                 evaluation of v1 and v2, phases and decisions
```

## Results so far

All tables are made and saved by `ASI_Analysis.R`.

- **Task 1, describing the data:** completeness by indicator and year (`T1_completeness_by_year.csv`), measured
  indicators per state (`T1_state_coverage.csv`), distributions (`T1_describe.csv`), values beyond |z| = 3
  (`T1_outliers.csv`, flagged only) and correlations within each planned construct (`T1_construct_correlations.csv`),
  at the reference year (the latest with at least 80% of cells filled: 2025).
- **Task 2, the recoding check:** v3 reproduces v2 in every one of 102,492 cells; the largest difference in a score
  is 2.8 × 10⁻¹⁴ (`T2_v2_check.csv`).
- **Task 3, the World Bank benchmark:** 74,464 of 75,107 WDI values are unchanged in the World Bank's release of
  2026-11-11; all 643 revisions are in one series, external debt stocks as a share of GNI (`T3_worldbank_check.csv`).

## Graphs

- **G1** (`images/G1_completeness.png`): the share of the 54 states with a value, for every indicator and year.
- **G2** (`images/G2_state_coverage.png`): how many of the 73 indicators were measured for each state in the last
  five years.
- **G3** (`images/G3_v2_check.png`): v3's 0–100 scores against v2's, every scored state, indicator and year.

**Limits:**

- Values carried forward (up to 5 years) repeat an older measurement; `provenance` marks every one.
- The 0–100 scores use v2's frozen anchors, set in October 2026.
- The constructs are v2's assignments, a hypothesis not yet tested; nothing is scored by construct.
- The map's colours for published values are fifths of the states with a value in that year, so the same colour
  can mean a different value in another year; the 0–100 score uses fixed fifths, which do compare across years.
- Thirteen "published values" are derived from a published series by a stated formula (counts per 100,000 people,
  3- and 5-year means, a 10-year SD, gender parity folded onto 1); the table and the country page say which.
- The median on a country page includes values carried forward, as the map does.

## AI use

**AI was used** in building this project. Every use is recorded in [log/AI-log.md](log/AI-log.md). From
12 December 2026 the first build was written by Claude Code, copying v2's recoding logic; each script is marked
for my review in the log.

## Licence

Code: MIT (see `LICENSE`). Data keep their publishers' licences, listed above.
