# ASI v3: plan

*Started 2026-12-10. A rebuild of the African Stability Index in R, from the ground up: the data first, then the
comparison view, then the map, one purposeful step at a time. The composite score is held back until the
measurement model behind it is settled.*

---

## 1. What v3 is for

Stripped to its core, v3 does three things:

1. **Holds the data well.** Every indicator assigned to each of the 54 African Union member states, by year, exactly
   as its publisher released it, with a codebook that says what each one is, where it came from and which construct
   it is planned to measure.
2. **Lets a reader compare states.** Any indicator, any selection of states or published groups, over time.
3. **Shows Africa clearly.** v1's light, flat map by default, with a switch to v2's satellite view.

What it does not do yet: compute a composite (scale) score, rank states, or write about them.

## 2. How we work

The rule from your mental health project carries over: **you design the statistics and write the R**; AI is used
for set purposes and every use is logged in [log/AI-log.md](log/AI-log.md).

| You | Claude |
|---|---|
| Decide every indicator, recode, rule and threshold | Keeps this plan current when you ask, and lists the decisions each step needs |
| Write every script in `Scripts/` and, later, the app | Explains concepts and syntax; finds sources, licences and documentation |
| Write the data dictionary and the data audit | Reviews your scripts read-only and lists what it finds; you make each fix |
| Commit your own work | Re-checks your results independently, with a separate script that never touches yours |
| Keep AI-suggested code only once you can explain every line in your own comments | Drafts documents only when asked, for you to edit; never writes whole scripts |

**Changed on 2026-12-12, at your request:** Claude Code writes the first build autonomously, copying v2's recoding
logic, so v3 starts from code shown to reproduce v2. Every script is logged in the AI log and marked "to review";
you review it, may redo the recoding, and log what you change. The table above is the arrangement for your own
rework from there.

---

## 3. What v1 and v2 did well and badly

**v1** (edition 1, Sept 2026): a Python Dash dashboard, 7 pillars, 32 scoring indicators, 4 weighting methods,
2000–2024. Run locally from the `edition-1` tag on 2026-12-10; snapshots in `C:\Code\_asi-edition-1-snapshots`.

| Strengths | Weaknesses |
|---|---|
| One calm, light page: a flat choropleth of Africa, four summary numbers, the highest and lowest five | Its prose (history, key periods, "what drives it") was written by an AI model and never checked |
| A year slider that recoloured the whole map, 2000–2024 | Home-made regions, an "Islands" region and an option to exclude island states |
| A full-page country profile: its own year slider with the country's events marked, a chart over time, seven pillar cards with data-quality badges | Gaps filled with regional averages |
| A pillar page listing every indicator's raw value, series code and whether it was measured or estimated | Exact ranks (#14 of 52) that the uncertainty does not support |
| States greyed out when too much of their data was estimated | Built mostly by AI; parts you could not explain |
| Lens switch: each weighting method or any pillar on the map | Python running in the browser (Pyodide): slow to start |

**v2** (edition 2, Oct–Dec 2026): a Python pipeline (12 stages, about 2,600 lines, plus about 9,500 in its package,
checks and tests) and a React/MapLibre site. 8 pillars, 73 indicators (52 scored, 21 descriptive).

| Strengths | Weaknesses |
|---|---|
| Every byte read is kept and its SHA-256 recorded; each source's terms are read and dated | Heavy for one person: a shared Python kit, WSL, 337 tests, a component manifest, a nine-section notes vault |
| Missing data stays missing; only published groupings; each state counts once | You played a small part in writing it; parts you could not explain |
| Uncertainty shown honestly: 95% intervals, tiers, rank ranges instead of exact ranks | Dark glass panels over satellite imagery: dense, and v1's clarity was lost |
| An independent check layer that re-derives results with different code | No year slider on the map; the country view squeezed into a side panel |
| The Data tab: 1,895 measures, groups, 7 views, shareable links | Comparing states was capped at four, and choosing states and groups was clumsy |
| The satellite globe (EOX Sentinel-2) with infrastructure layers | Scope kept growing (economy, finance, wonders, links added then deleted) |
| History as checked facts (COLDAT, Wikidata) | Its terms came from the composite-indicator handbook, not from psychometrics |

### Feature by feature

| Feature | v1 | v2 | v3 |
|---|---|---|---|
| Language | Python (Dash) | Python + React | **R**, in RStudio |
| Who writes the code | mostly AI | mostly AI | **you** |
| Data in | a frozen 2026-08 pull | whole databases, hash-locked | v2's values transferred unchanged; your R re-pull later checks them |
| Indicators | 32 scored | 73 (52 scored) | **all 73, as raw values**; none scored |
| Missing data | regional means, carried forward | carried forward up to 5 years | **left missing**; any handling is your later decision |
| Groupings | home-made regions | published RECs and organisations | **published groupings only** |
| Map | light, flat, year slider | dark satellite globe, fixed year | **v1's flat map, with a switch to v2's satellite** |
| Country view | full page, drill-down | side panel | v1's full page (phase 4) |
| Comparison | rankings, compare by region | Data tab, at most 4 states | **rebuilt, with a new way to choose states** (phase 2) |
| Data quality shown | greyed states, badges | intervals, tiers | n of states with a value, latest year, missingness |
| Composite | 4 weighting methods, exact ranks | intervals, tiers, rank ranges | **held** (phase 5, you lead) |
| Notes | README, methodology | nine-section vault | your set: README, plan, data dictionary, data audit, AI log |

### What is stripped out

From v2: the shared Python kit (athena-kit), WSL, the React site, the component manifest, the nine-section notes, the
automated lock files (replaced by a hash table in the raw folder's README), the economy, finance, infrastructure and
wonders sections, the Data tab's 1,895 measures (v3 starts from the 73), template narratives, backtests and the
composite. From v1: regional imputation, home-made regions, the island option, exact ranks and AI-written prose.
Each can come back only as a purposeful step you choose.

### What carries over as rules

- **Publishers' data only.** A figure of our own only as a stated formula over published values, labelled derived.
- **Each state counts once.** No state is excluded, adjusted or reweighted for being small, an island or data-poor.
- **Missing stays missing.** No regional means.
- **Published groupings only.** The AU's eight RECs (`groups.yaml`), UN regions or other published lists.
- **Raw is never edited.** `data/raw/` is read; `Scripts/` writes `data/clean/`.
- **Every source's licence is recorded** in the data audit before it is used.

---

## 4. Terms

v2 used the vocabulary of the OECD/JRC composite-indicator handbook. v3 uses the psychometric terms for the same
things. Two are more than renames: v2's "reliability" meant how much of a state's data was measured, which in
psychometrics is **completeness**, not reliability; and v2's goalposts are **POMP scores** against fixed anchors.

| v2 term | v3 term | Note |
|---|---|---|
| state, country | case; the unit of analysis (n = 54) | each case counts once |
| indicator | indicator (observed or manifest variable) | the same word as in SEM |
| pillar | construct (subscale) | v2's 8 assignments are a hypothesis, not yet tested |
| scoring / descriptive | retained / auxiliary | |
| polarity | keying (positively or reverse-keyed) | |
| goalposts (fixed min–max to 0–100) | POMP scores (percent of maximum possible) against fixed anchors; Cohen, Cohen, Aiken & West (1999) | the alternative, z-scores, depends on the year's sample |
| imputation, carry-forward | missing-data handling; last observation carried forward (LOCF) | none by default |
| coverage, admission floor | missingness; a retention criterion | |
| "reliability" tiers | data completeness | renamed |
| overlap screen (partial r) | redundancy; discriminant validity among indicators | |
| weights (equal, entropy, PCA) | unit weights or factor loadings | |
| composite | composite (scale) score | held |
| robustness | sensitivity analysis | |
| other institutions' appraisals | convergent validity | |
| backtests | predictive (criterion) validity | |
| 95% interval, rank range | confidence interval (bootstrap); CI around a rank | |
| panel | longitudinal (repeated-measures) data, state × year | a state's years are not independent |

---

## 5. Phases

Each phase ends with something that runs and that you can explain. Nothing from a later phase is built early.

### Phase 0: strip down and set up (done, 2026-12-10 and 12)

This folder and its layout, merged with the course's Final-Project template you copied into the GitHub repo
(`DataAuditTemplate.Rmd`, `log/AI-log.Rmd`), the unchanged copy of v2's data in `data/raw/v2_transfer/` (see its
README), and this plan. Decisions D1–D9 agreed on 2026-12-12.

### Phase 1: the data backend (built, 2026-12-12; to review)

The core of v3. Built as `Scripts/transfer_cleaning.R` (tasks 1–2), `Scripts/recoding.R` (v2's recoding),
`ASI_Analysis.R` (tasks 4–5 and the recoding check) and `Scripts/worldbank_download.R` (task 5). The results:

- the recoding reproduces v2's output in all 102,492 state-indicator-years (largest score difference 2.8 × 10⁻¹⁴);
- Q3: the two growth indicators are computed by v2's formulas (a 3-year mean and a 10-year SD) in the recoding;
- Q10: 74,464 of 75,107 WDI values are unchanged in the World Bank's release of 2026-11-11; all 643 revisions are in
  external debt stocks as a share of GNI, which also has 57 new values;
- the reference year rule (at least 80% of cells with a value) gives 2025, but only because values are carried
  forward: just 37.6% of 2025's cells were measured that year. The same rule on measured values alone gives 2022
  (80.1%). Your answer on 2026-12-12: "Go with defaults", so both stay as built: the descriptives use 2025 (the rule
  with carried-forward values) and the app opens on 2022 (the rule on measured values).

The tasks as first planned:

**Task 1: read the transferred files** (`data/raw/v2_transfer/`).
- Q1. How many states, indicators, series and years are there? (For checking: 54 states, 73 indicators, 72 series,
  1995–2025, 90,413 rows.)
- Q2. Does every indicator in the registry have its series in `inputs.csv`?
- Q3. Which indicators are computed from a series rather than read from one (3-year average growth and growth
  volatility, both from real GDP growth)? Compute them in cleaning by a stated formula, or leave them out for now?

**Task 2: build three clean tables** (long, tidy format; saved as `.csv` and `.rds` in `data/clean/`).
- `countries`: one row per state (54): ISO3 code, name, and membership of each published grouping.
- `indicators` (the codebook): one row per indicator (73): its name, source, series code, unit, keying, planned
  construct, v2 role (retained or auxiliary) and log flag, all as metadata. Nothing is applied yet.
- `observations`: one row per state × indicator × year with a value: the raw value, its source and edition, and any
  publisher flag. No rescaling, no imputation, no carry-forward.
- Q4. Do the three tables join without loss (every observation's state and indicator found)?

**Task 3: document it.** Fill [DATA_DICTIONARY.md](DATA_DICTIONARY.md) and [DataAudit.md](DataAudit.md).

**Task 4: describe the data** (results to `Results/`, graphs to `images/`).
- Q5. For each indicator and year, how many of the 54 states have a value? Which indicators and years are too thin
  to compare?
- Q6. For each state, what is its latest year per indicator? Which states are data-poor, and on what?
- Q7. Distributions: skew and kurtosis per indicator (`psych::describe`); which need a log transform, as v2 assumed?
- Q8. Outliers: which values sit beyond |z| = 3? Flag them; do not change them.
- Q9. Within each planned construct, how do its indicators correlate (descriptive only, n = 54)?

**Task 5: validate the transfer** (the RTRA check of this project).
- Q10. Re-pull a set of series from the World Bank's API in R and compare them with `inputs.csv`. Same publisher, so
  this is a true check, except where the World Bank has since revised a value. Explain every difference.

**Done when** running the scripts in order rebuilds `data/clean/` and `Results/` from `data/raw/`, and the dictionary
and audit describe every column.

### Phase 2: the comparison view (first version built, 2026-12-12; to review)

`app/app.R`. Built so far: the indicator picker grouped by construct; published value or 0–100 score; states from
a searchable list or a whole REC at once, all 54, or clear, with no cap; the table (value, the year it was measured,
how, and the selection's mean and median with its n), lines over time (hollow points carried forward; past eight
states, grey lines with the selection's mean), and the relation view (all states in grey, the selection in blue,
Pearson r with n). Group summaries are unweighted, with population weighting as a visible option. Colours are the
dataviz skill's validated palette, and each state keeps its colour while others are added or removed. On
2026-12-12 you asked that states can also be added by clicking them where they are hovered, as in v2's Data view:
a click on the map (phase 3) or on a point in the relation view adds the state, or takes it out if it is already
chosen. The sidebar shows how many of the 54 are chosen.

The plan as first written:

- **Choosing states.** The tweak you asked for. Proposed: choose states on the map, from a searchable list, or a
  whole published group at once, then add or remove single states. The selection is always listed, with its n. No
  fixed cap of four. Past a few states, lines are drawn grey and the chosen ones highlighted. (Your call: section 6.)
- **Three views to start:** a table (value, year, n), lines over time, and a relation view (two indicators, with r
  and n). v2's other views (groups, grid, snapshot, change, composition) return one at a time, only when needed.
- **Group summaries:** each state counts once (unweighted mean and median, with the n of states that have a value);
  population weighting only as a choice the reader makes and sees.

### Phase 3: the map (first version built, 2026-12-12; to review)

Built beside the comparison view, as v2's Data view had it, with mapgl 0.5.2 (MIT; MapLibre, v2's map engine).
`Scripts/map_geometry.R` turns v2's Natural Earth borders into the map's shapes. Built so far:

- v1's look: pale sea, white land with grey outlines, the 54 states coloured by the chosen indicator and year (the
  sidebar's year slider), grey for no value. Colours are the dataviz skill's sequential blue in five steps, darker
  for higher. Published values are split into fifths of the states with a value that year; the 0–100 score into
  fixed fifths (0–20 … 80–100), which compare across years. The legend gives each colour's range and the count with
  no value, and says when an indicator is reverse-keyed.
- Hover a state for its name, value and the year it was measured (or carried forward from); click it to add it to
  the comparison or take it out. Chosen states are outlined.
- The five states under 5,000 km² (Cabo Verde, Comoros, Mauritius, São Tomé and Príncipe, Seychelles) are also drawn
  as dots at Natural Earth's label points, so they can be seen and clicked (v1 left islands out; see the fair
  treatment rule).
- A switch to v2's satellite view: EOxCloudless 2025 imagery (CC BY-NC-SA 4.0, credited on the map) on a globe, with
  the states' colours over it.

The plan as first written:

- v1's look by default: light, flat, the 54 states coloured by the chosen indicator and year, the rest of the world
  as pale outlines, grey for no value, a year slider for the whole map.
- A switch to v2's satellite view: EOX Sentinel-2 cloudless imagery (CC BY-NC-SA 4.0, credited on the map).
- Clicking a state adds it to the comparison.

### Phase 4: the country page (first version built, 2026-12-15; to review)

The app now has two pages, Compare and Country. Built so far, in `app/app.R`:

- Choose a state (searchable, all 54) and a year (its own slider; opening a page from Compare carries Compare's
  year over). The page names the state's regional economic communities and counts, for that year, how many of the
  73 indicators were measured, carried forward, or have no value (data completeness).
- Eight cards, one per planned construct, each with its own counts. Each indicator gives its value in the year, the
  year it was measured (or carried forward from), its 0–100 score where it is scored, the median of the states with
  a value, its publisher, release and series code, whether it is retained or auxiliary and reverse-keyed, the
  publisher's own note on that value where there is one (for example "ITU estimate." or an uncertainty bound), and,
  for the 13 derived indicators, the formula.
- A small chart over time per indicator: the state's line (hollow points carried forward, gaps missing), the median
  of the states with a value behind it, the chosen year marked; hover a year for its values.
- Links between the pages: a state's name in the Compare table opens its page; an indicator's name on the page opens
  it in Compare in the page's year, with the state added; a button adds the state to the comparison or takes it out.
- No composite score, pillar scores or ranks (held for phase 5).

Not built: v2's checked History. Its facts (COLDAT colonial records, Wikidata) would be new sources for v3, with
their own licences to record, so they wait for your decision (see "Later, only when chosen").

The plan as first written: v1's full-page profile, minimal: the state's indicators grouped by planned construct,
each with its raw value, year and source, and a small chart over time. Facts (v2's checked History) can be
transferred then.

### Phase 5: measurement model and composite (held; you lead)

Not started until phases 1–4 stand. The questions to settle first:

- **Reflective or formative?** Psych scales are usually reflective (the construct causes its items), and alpha,
  omega and factor analysis assume that. Stability indices are usually formative (the indicators make up the
  construct); Bollen & Lennox (1991). Which one holds decides whether alpha, EFA and CFA apply at all.
- **n = 54 cases.** Small for factor analysis; models per construct, and parallel analysis (`psych::fa.parallel`).
- **Rescaling:** POMP against fixed anchors or z-scores, and over which years.
- **Missing data:** is it MCAR or MAR, and FIML or multiple imputation (`mice`) rather than deletion. Never
  regional means.
- **Weighting:** unit weights or loadings, with a sensitivity analysis.
- **Longitudinal measurement invariance:** does each construct mean the same thing in 2005 and 2024?
- **Validity:** convergent (other institutions' indices), discriminant, predictive (v2's backtests).
- **Uncertainty:** bootstrap CIs; CIs around ranks rather than ranks.

### Later, only when chosen

Publishing (a static Shinylive export, or a server), v2's infrastructure layers, the History, the wonders.

---

## 6. Decisions

All nine recommendations were agreed on 2026-12-12.

| # | Decision | Agreed |
|---|---|---|
| D1 | Where v3 lives | `C:\Code\African-Stability-Index-v3`, pushed to `oscar333git/African-Stability-Index-v3` (public; made by you on 2026-12-12). v2 stays live on GitHub Pages until v3 replaces it |
| D2 | Format of the notes | Your mental health project's set (README, data dictionary, data audit, AI log), not Athena's nine sections and component manifest |
| D3 | Package versions | `renv` from Phase 1, so the project rebuilds with the same versions |
| D4 | Which indicators | All 73 transferred as raw values, with v2's construct assignments kept as a starting hypothesis you revise |
| D5 | The app | Shiny with bslib (both MIT). For the map, mapgl (MapLibre in R, the same engine as v2) can draw both the flat view and the satellite view in one map; check its licence when installing. Fallback: plotly for the flat view, as v1 used. Installed 2026-12-12: mapgl 0.5.2, MIT |
| D6 | GPL packages | psych, car, lavaan, rstatix and digest are GPL; shiny, tidyverse, arrow and httr2 are permissive. Athena's "no GPL" rule doesn't fit R's statistics packages. Recommended: use them as installed tools, keep v3's own code MIT. The map's packages (2026-12-12): mapgl, wk, geojsonsf and htmlwidgets are MIT; sf is GPL-2 or MIT; s2 is Apache 2.0; terra, units, classInt, e1071, proxy and png are GPL, used the same way |
| D7 | Choosing states | Click on the map + search list + whole groups, no cap |
| D8 | Group summaries | Unweighted by default (each state once); population weighting as a visible option |
| D9 | Wider catalogue | Start from the 73; add more of the WDI only when a comparison needs it |
