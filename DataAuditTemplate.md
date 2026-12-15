# African Stability Index v3: Project Overview and Data Source Audit
Oscar S-B
2026-12-15

- [1: Project Overview](#1-project-overview)
- [2: Data Sources](#2-data-sources)
  - [2.1 Summary of sources](#21-summary-of-sources)
  - [2.2.1: World Development Indicators
    (WDI)](#221-world-development-indicators-wdi)
  - [2.2.2 Worldwide Governance Indicators
    (WGI)](#222-worldwide-governance-indicators-wgi)
  - [2.2.3 UCDP Country-Year Dataset on Organized Violence,
    26.1](#223-ucdp-country-year-dataset-on-organized-violence-261)
  - [2.2.4 Natural Earth countries](#224-natural-earth-countries)
  - [2.2.5 EOxCloudless 2025 satellite
    imagery](#225-eoxcloudless-2025-satellite-imagery)
  - [2.3: Investigated and rejected
    sources](#23-investigated-and-rejected-sources)
  - [2.4: What I could not find](#24-what-i-could-not-find)
- [3: Licensing and permissions](#3-licensing-and-permissions)
  - [3.1: Licence by source](#31-licence-by-source)
  - [3.3: Downstream permissions](#33-downstream-permissions)
- [4: Consent and identifiability](#4-consent-and-identifiability)
- [5: Exclusions and harms](#5-exclusions-and-harms)
  - [5.1: Excluded data from the
    audit](#51-excluded-data-from-the-audit)
  - [5.2: Who could be harmed](#52-who-could-be-harmed)
  - [5.3: Unreleased working data](#53-unreleased-working-data)
- [6: Data Stewardship](#6-data-stewardship)
- [7: Use of AI](#7-use-of-ai)
- [8: Session information](#8-session-information)

# 1: Project Overview

ASI v3 rebuilds the African Stability Index in R. It holds the
indicators assigned to each of the 54 African Union member states, by
year, as their publishers released them, recodes them the way v2 did,
and will let a reader compare any selection of states over time. No
construct or composite score is computed yet; that waits until the
measurement model is settled (see `PLAN.md`).

------------------------------------------------------------------------

# 2: Data Sources

Every value reached v3 through ASI v2’s files, copied unchanged into
`data/raw/v2_transfer/` (their SHA-256 are listed in that folder’s
README). v2 had read each source whole from its publisher and recorded
its terms. A fresh pull of the WDI from the World Bank’s API is used
only as a benchmark for the transferred values.

## 2.1 Summary of sources

| Source | Producer | Format | Coverage | Using |
|:---|:---|:---|:---|:---|
| World Development Indicators (WDI), edition 2026-10-08 | The World Bank | CSV (bulk), via v2 | 54 states, 1995-2025 | Yes |
| Worldwide Governance Indicators (WGI), edition 2026-09-25 | The World Bank | CSV (bulk), via v2 | 54 states, 1996-2025 | Yes |
| UCDP Country-Year Dataset on Organized Violence, version 26.1 | Uppsala Conflict Data Program | CSV, via v2 | 54 states, 1995-2025 | Yes |
| Natural Earth 1:50m admin-0 countries, v5.1.2 | Natural Earth | GeoJSON, via v2 | the world | Yes (borders) |
| EOxCloudless 2025 (Sentinel-2 cloudless imagery) | EOX IT Services GmbH | Map tiles, loaded live | the world | Yes (satellite map background only) |
| WDI through the World Bank API (v2) | The World Bank | API (JSON) | 54 states, 1995 on | Benchmark only (task 3) |
| ASI v1’s frozen pull of 2026-08-08 | The World Bank, via v1 | Excel | 54 states, 2000-2024 | No, see 2.3 |

## 2.2.1: World Development Indicators (WDI)

**Producer and authority.** The World Bank’s Development Data Group,
which compiles the WDI from national statistical offices and
international agencies as part of the Bank’s open data programme.

**Original Dataset Purpose.** Cross-country statistics on development
for every economy, for policy and research. It was not made to measure
stability.

**Collection method.** Compiled: each series comes from a named primary
source (national accounts, household surveys, UN agencies’ estimates and
models), noted in the series’ metadata.

**Coverage and resolution.** Every economy, yearly, from 1960 for many
series. In v3: 63 of the 73 indicators (62 series, since two indicators
share real GDP growth), for the 54 states.

**Licence.** CC BY 4.0, unless a series’ licence type says otherwise.

**Access.** Bulk download
(`https://databank.worldbank.org/data/download/WDI_CSV.zip`), edition
2026-10-08, read by v2; copied into v3 on 2026-12-10. A future user can
download the same file, but the World Bank replaces it with each new
edition, so the edition matters.

**Known problems.** The latest years are thin because national data
arrive with a lag; values are revised between editions; some series are
modelled estimates rather than measurements; 7,842 values carry a
publisher’s footnote (kept in `observations$comment`).

    # A tibble: 3 × 6
      DATASET         rows states series first_year last_year
      <chr>          <int>  <int>  <int>      <dbl>     <dbl>
    1 ucdp-cy-26.1    6632     54      4       1995      2025
    2 wdi-2026-10-08 75107     54     62       1995      2025
    3 wgi-2026-09-25  8674     54      6       1996      2025

The transferred file is in long format: one row per dataset, series,
state and year, with the published value in `OBS_VALUE`. A missing value
is an absent row, never an empty cell.

## 2.2.2 Worldwide Governance Indicators (WGI)

**Producer and authority.** The World Bank (Kaufmann, Kraay and
Mastruzzi’s method), published as part of its governance research.

**Original Dataset Purpose.** To compare perceptions of governance
across countries and over time.

**Collection method.** An unobserved components model combining many
surveys and expert assessments; each estimate is on a standard normal
scale with its own standard error.

**Coverage and resolution.** About 200 economies, yearly since 2002
(every two years before). In v3: 6 indicators (government effectiveness,
rule of law, control of corruption, regulatory quality, political
stability, voice and accountability).

**Licence.** CC BY 4.0, unless a series’ licence type says otherwise.

**Access.** Bulk download
(`https://databank.worldbank.org/data/download/WGI_CSV.zip`), edition
2026-09-25, read by v2; copied into v3 on 2026-12-10.

**Known problems.** Perceptions, not measurements; the standard errors
are wide, so small differences between states are not meaningful.

## 2.2.3 UCDP Country-Year Dataset on Organized Violence, 26.1

**Producer and authority.** The Uppsala Conflict Data Program,
Department of Peace and Conflict Research, Uppsala University.

**Original Dataset Purpose.** Counts of deaths in organised violence
within each country’s borders, by type, for research on conflict.

**Collection method.** Coded from news reports, NGO and official
sources, event by event, then summed by country and year.

**Coverage and resolution.** Every country, yearly, 1989-2025. In v3: 4
indicators (deaths in state-based, non-state and one-sided violence, and
their total), converted to rates per 100,000 people in the recoding.

**Licence.** CC BY 4.0; free to use and redistribute, citing the
publications listed with the dataset.

**Access.** `https://ucdp.uu.se/downloads/`, version 26.1, read by v2;
copied into v3 on 2026-12-10.

**Known problems.** A year without an event is a true zero, so the
counts are zero-heavy; deaths are best estimates with low and high
bounds that v3 does not carry.

## 2.2.4 Natural Earth countries

**Producer and authority.** Natural Earth, a volunteer project supported
by the North American Cartographic Information Society.

**Original Dataset Purpose.** Free borders and features for small-scale
maps.

**Collection method.** Digitised and maintained by cartographers.

**Coverage and resolution.** Every country at 1:50 million.

**Licence.** Public domain.

**Access.** v5.1.2 from the project’s GitHub release, read by v2 and
simplified for its map; copied into v3 on 2026-12-10.

**Known problems.** De facto borders, with Western Sahara drawn
separately; one state is drawn as two shapes.

## 2.2.5 EOxCloudless 2025 satellite imagery

**Producer and authority.** EOX IT Services GmbH, from the European
Union’s Copernicus Sentinel-2 satellites.

**Original Dataset Purpose.** A cloud-free picture of the Earth for map
backgrounds.

**Collection method.** Sentinel-2 images from 2025 combined so that each
place shows a cloud-free view.

**Coverage and resolution.** The world, served to zoom level 15;
Sentinel-2’s own resolution is 10 m.

**Licence.** CC BY-NC-SA 4.0 (non-commercial, share alike).

**Access.** Not downloaded or stored: the app’s map loads the tiles from
EOX’s server only when the satellite view is switched on, as v2 did. No
values are taken from it.

**Known problems.** Non-commercial only, so the satellite view could not
be part of a commercial use of the app; the flat map does not use it.

## 2.3: Investigated and rejected sources

**ASI v1’s frozen pull (2026-08-08).** The World Bank series v1 pulled
through its API in August 2026. v2 replaced it with full editions of the
WDI and WGI, which v3 inherits, so it is not used.

**v2’s other datasets** (the UNDP Human Development Report, Transparency
International’s CPI, the IMF’s World Economic Outlook and Producer
Prices, FAOSTAT, CEPII BACI, the USGS) fed v2’s comparison tab and
infrastructure map. They are not transferred yet: v3 starts from the 73
indicators and adds a source only when a comparison needs it (PLAN.md,
D9).

## 2.4: What I could not find

**Western Sahara (the Sahrawi Arab Democratic Republic)** is an African
Union member state, but the World Bank and UCDP publish no series for
it, so v3, like v1 and v2, describes 54 of the 55 member states.

------------------------------------------------------------------------

# 3: Licensing and permissions

## 3.1: Licence by source

| Source | Licence | Attribution_required | Attribution_given |
|:---|:---|:---|:---|
| WDI | CC BY 4.0 | Yes | Yes, see below |
| WGI | CC BY 4.0 | Yes | Yes, see below |
| UCDP 26.1 | CC BY 4.0, citing its listed publications | Yes | Yes, see below |
| Natural Earth | Public domain | No | Yes (credited anyway) |
| EOxCloudless | CC BY-NC-SA 4.0 | Yes | Yes, on the map |

**Attribution statements.**

- The World Bank: World Development Indicators (edition 2026-10-08). CC
  BY 4.0.
- The World Bank: Worldwide Governance Indicators (edition 2026-09-25).
  CC BY 4.0.
- UCDP Country-Year Dataset on Organized Violence 26.1: Davies,
  Pettersson & Öberg (2026), *Journal of Peace Research*; Sundberg &
  Melander (2013), *Journal of Peace Research* 50(4). CC BY 4.0.
- Made with Natural Earth.
- EOxCloudless https://cloudless.eox.at by EOX IT Services GmbH
  (Contains modified Copernicus Sentinel data 2025). CC BY-NC-SA 4.0.
  Shown on the map whenever the satellite view is on.

## 3.3: Downstream permissions

Every input to the data is CC BY 4.0 or public domain, so v3’s cleaned
data and results can be shared under CC BY 4.0 with the attributions
above. The code is MIT-licensed (`LICENSE`). The satellite imagery is
not part of the data or the repository; it is only displayed, under its
non-commercial licence.

------------------------------------------------------------------------

# 4: Consent and identifiability

The data do not describe people. Every value is a national aggregate (a
state’s GDP, its share of children enrolled, its deaths in organised
violence in a year); no individual, household or named person appears in
any file.

------------------------------------------------------------------------

# 5: Exclusions and harms

## 5.1: Excluded data from the audit

From the transferred `inputs.csv`, five columns are not carried into the
clean data because they are empty or constant in every row
(`LOWER_BOUND`, `UPPER_BOUND`, `UNIT_MEASURE`, `OBS_STATUS`, and
`DERIVED`, which is “False” throughout). Values before 2000 are kept in
`observations` but enter the recoded panel only as history for the
yearly windows, which start in 2000. Construct and composite scores are
deliberately not computed.

## 5.2: Who could be harmed

The states compared, and the people in them, if an indicator or
comparison is read as a judgement of a people or as a ranking. The
states with the least data are the easiest to misjudge. Eritrea had only
35 of the 73 indicators measured in the last five years and South Sudan
47 (`Results/T1_state_coverage.csv`), so what is missing there says as
much about statistical capacity as about conditions. v3 shows how many
states have a value, leaves missing data missing, counts each state
once, and ranks no one.

## 5.3: Unreleased working data

Nothing is held back: every input is public and licensed for
redistribution, so the raw, clean and result files are all in this
repository.

------------------------------------------------------------------------

# 6: Data Stewardship

**Where it lives.** This GitHub repository
(`oscar333git/African-Stability-Index-v3`).

**Who maintains it.** Me.

**Formats and dependencies.** CSV (readable anywhere) and RDS (R’s own
format, which keeps types), built with R 4.6.1 and the packages listed
in section 8. The raw files’ SHA-256 let anyone confirm they are
unchanged.

**Lifespan.** Each WDI and WGI edition is replaced within a year. The
data stay usable as a record of these editions; a refresh means new raw
files, re-running the scripts, and repeating the checks.

------------------------------------------------------------------------

# 7: Use of AI

AI has been used on this project.

**AI log:** [`log/AI-log.md`](log/AI-log.md), maintained from 10
December 2026 and committed alongside each stage of work.

Claude (Opus 5.5, through Claude Code) evaluated v1 and v2 and drafted
the plan; from 12 December 2026, at my request, it wrote the first build
(the cleaning, the recoding copied from v2, the descriptive analysis,
the checks, the first comparison view, the map and the country page) and
the factual parts of this audit. I review each script and may redo the
recoding.

------------------------------------------------------------------------

# 8: Session information

    R version 4.6.1 (2026-06-24 ucrt)
    Platform: x86_64-w64-mingw32/x64
    Running under: Windows 11 x64 (build 26300)

    Matrix products: default
      LAPACK version 3.12.1

    locale:
    [1] LC_COLLATE=English_Europe.utf8  LC_CTYPE=English_Europe.utf8   
    [3] LC_MONETARY=English_Europe.utf8 LC_NUMERIC=C                   
    [5] LC_TIME=English_Europe.utf8    

    time zone: America/Halifax
    tzcode source: internal

    attached base packages:
    [1] stats     graphics  grDevices datasets  utils     methods   base     

    other attached packages:
     [1] lubridate_1.9.5 forcats_1.0.1   stringr_1.6.0   dplyr_1.2.1    
     [5] purrr_1.2.2     readr_2.2.0     tidyr_1.3.2     tibble_3.3.1   
     [9] ggplot2_4.0.3   tidyverse_2.0.0

    loaded via a namespace (and not attached):
     [1] bit_4.6.0          gtable_0.3.6       jsonlite_2.0.0     crayon_1.5.3      
     [5] compiler_4.6.1     renv_1.3.1         tidyselect_1.2.1   parallel_4.6.1    
     [9] scales_1.4.0       yaml_2.3.12        fastmap_1.2.0      R6_2.6.1          
    [13] generics_0.1.4     knitr_1.52         pillar_1.11.1      RColorBrewer_1.1-3
    [17] tzdb_0.5.0         rlang_1.3.0        utf8_1.2.6         stringi_1.8.9     
    [21] xfun_0.60          S7_0.2.2           bit64_4.8.6        otel_0.2.0        
    [25] timechange_0.4.0   cli_3.6.6          withr_3.0.3        magrittr_2.0.5    
    [29] digest_0.6.39      grid_4.6.1         vroom_1.7.1        hms_1.1.4         
    [33] lifecycle_1.0.5    vctrs_0.7.3        evaluate_1.0.5     glue_1.8.1        
    [37] farver_2.1.2       rmarkdown_2.32     tools_4.6.1        pkgconfig_2.0.3   
    [41] htmltools_0.5.9   
