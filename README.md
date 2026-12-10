# African Stability Index v3

*A rebuild of the African Stability Index in R: the data backend first, then a comparison view and a map, added one
purposeful step at a time.*

v3 holds the indicators assigned to each of the 54 African Union member states, by year, exactly as their
publishers released them, and will let a reader compare any selection of states over time. The composite score is
deliberately held back until its measurement model is settled. See [PLAN.md](PLAN.md) for the evaluation of v1 and
v2, the phases and the open decisions.

**Status:** phase 0, set-up. No analysis code yet.

## How to run this project

1. Open `African-Stability-Index-v3.Rproj` in RStudio. All paths are relative to this folder.
2. Run the scripts in `Scripts/` in order (written in phase 1).

## Folder layout

```
data/raw/v2_transfer/  v2's indicator values, registry, groupings and borders, copied unchanged (see its README)
data/clean/            cleaned tables (.csv to share, .rds keeps R types), written by Scripts/
Scripts/               R scripts, run in order
Results/               result tables (.csv) written by the scripts
images/                graphs written by the scripts
log/                   AI use log
PLAN.md                evaluation, phases and decisions
DATA_DICTIONARY.md     every column of the cleaned data
DataAudit.md           sources, licences, harms and stewardship
```

## Data sources

| Source | Publisher | Licence |
|---|---|---|
| World Development Indicators (WDI), 2026-10-08 | The World Bank | CC BY 4.0 |
| Worldwide Governance Indicators (WGI), 2026-09-25 | The World Bank | CC BY 4.0 |
| UCDP Country-Year Dataset on Organized Violence, 26.1 | Uppsala Conflict Data Program | CC BY 4.0, citing its listed publications |
| Natural Earth 1:50m countries | Natural Earth | public domain |

All four reached v3 through v2's files (`data/raw/v2_transfer/`). Details in [DataAudit.md](DataAudit.md).

## AI use

Every use of AI is recorded in [log/AI-log.md](log/AI-log.md). The statistics and the R code are written by hand;
AI is used for planning, explanation, sources and review.

## Licence

Code: MIT (see `LICENSE`). Data keep their publishers' licences, listed above.
