# Transferred from ASI v2 (unchanged)

These files were copied on 2026-12-10 (and the last two in the table on 2026-12-12), byte for byte, from the ASI
v2 repository at commit `0a9dee5`. Treat them as
raw data, like the RTRA tables in a survey project: they are read, never edited. Cleaning happens in `Scripts/` and
writes to `data/clean/`.

| File | What it holds | From v2 |
|---|---|---|
| `inputs.csv` | Every value v2 read for its indicators: 90,413 rows, 54 states, 72 series, 1995 to 2025, one row per state, series and year. No missing values in `OBS_VALUE` (missing country-years are absent rows). | `data/inputs.csv` |
| `indicators/pillar_*.yaml` | v2's indicator registry: 73 indicators, each with its series code, source database, keyed direction (`polarity`), planned construct (`pillars`), v2 role (52 `scoring`, 21 `descriptive`), log flag and a written justification | `indicators_list/` |
| `groups.yaml` | The African Union's eight Regional Economic Communities with their current members (a compilation made for v1, checked against Wikidata in v2), and the rule v2 used for other organisations | `registry/groups.yaml` |
| `geo/countries.json` | The 54 member states' borders and label points (Natural Earth 1:50m, public domain), as v2's map draws them | `web/public/geo/countries.json` |
| `geo/world.json` | Every other country as an outline (Natural Earth, public domain) | `web/public/geo/world.json` |
| `goalposts.yaml` | v2's frozen recoding bounds for 53 indicators: whether each is logged and with what constant, its outlier bounds and the values beyond them are replaced with, and its fixed anchors (goalposts) for 0–100 scores. Copied 2026-12-12 | `registry/goalposts.yaml` |
| `v2_panel/observations.csv` | v2's recoded output for every state × indicator × year, 2000–2025 (raw value, provenance, source year, transformed value, 0–100 score, clamped flag). The benchmark `ASI_Analysis.R` checks v3's recoding against. Copied 2026-12-12 | `data/panel/observations.csv` |

Rows in `inputs.csv` by source dataset: WDI (2026-10-08) 75,107; WGI (2026-09-25) 8,674; UCDP Country-Year 26.1
6,632. Two indicators share one series: `gdp_growth_3yr_avg` and `growth_volatility` are both computed from
`NY.GDP.MKTP.KD.ZG` (real GDP growth), which is why 73 indicators come from 72 series.

## Columns of `inputs.csv`

`DATASET` (source and its edition), `SERIES` (the publisher's series code), `REF_AREA` (ISO3 code), `TIME_PERIOD`
(year), `OBS_VALUE` (the published value), `LOWER_BOUND` and `UPPER_BOUND` (empty unless the publisher gives an
interval), `UNIT_MEASURE`, `OBS_STATUS`, `COMMENT_OBS`, `EDITION`, `DERIVED`. One `COMMENT_OBS` contains a quoted
comma, so read the file with a CSV reader (`read.csv`), not by splitting lines on commas.

## SHA-256 of each file as copied

Recheck with `digest::digest(file = "...", algo = "sha256")`; a different hash means the file was changed.

```
9a1d094cd928d8dc25b8866cbf87a97d6c126c7b39544b010e53f565e036496d  inputs.csv
ef8614a195050f9f4059d9637dda969dc4f757f1bebaf45b9ea37ee19b1b7586  groups.yaml
752cde4f4ca22b5004117dff832a44b1357e1a8d28cf919a7a9fc3ac1d4034fd  indicators/pillar_coh.yaml
ffb867d70e0862142f82db512757324f202c0a675009950dae0c0d5da9ee6c28  indicators/pillar_env.yaml
684679a6747ccbf174bdbe3689b8508a1839131790505b9c4c0ab84450c572ed  indicators/pillar_ext.yaml
cb421ee6ae9311ef1d00bcf152c2b31952aba053fa6008a557ce7d63a4bd44c9  indicators/pillar_gov.yaml
aa9f8b8bcd243d4fe75e6d6b36338a9974e50588693f0dbe2dc821c535d7ee9b  indicators/pillar_hum.yaml
15f64bc97b0441522cebbabe535798f265b32a93e42caaee9b62a7240ecea80c  indicators/pillar_mac.yaml
5bb0b93bddbe36bfefc38893e1765b83054e9925d687d3a8fac52b4b6ee1830e  indicators/pillar_sec.yaml
9a42519c6d1b3dd1f9e533d79f145636bc13c119349aa65052f84fae338ea57c  indicators/pillar_voi.yaml
273489738af8655bb2cfbc608b305df207c6ee13439ac86aa977947d436899b6  geo/countries.json
d8fd6bbdfeb99ed659274989c614f76fa27414854a089c8649926dd25fc0985f  geo/world.json
3f0c4f8c09e4326aeaed92571220bc15fe897c73901002312c90922b2457bcf5  goalposts.yaml
ff263367659019c314d3c55dfcbeed5416395f64c8894f5771479c10cacc3b6e  v2_panel/observations.csv
```

## Licences

WDI and WGI: CC BY 4.0 (The World Bank). UCDP: CC BY 4.0, citing the publications listed with the dataset. Natural
Earth: public domain. Details in [DataAudit.md](../../../DataAudit.md).
