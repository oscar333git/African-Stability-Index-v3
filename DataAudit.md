# ASI v3: Data Source Audit

*Template, to be written in phase 1, task 3. The facts already known (sources, licences, the terms v2 read and
dated) are filled in; every section marked "to write" is yours.*

## 1: Project overview

*To write.*

## 2: Data sources

### 2.1 Summary of sources

| Source | Producer | Format | Coverage | Using |
|:---|:---|:---|:---|:---|
| World Development Indicators, edition 2026-10-08 | The World Bank | CSV (bulk download), via v2 | 54 states, 1995–2025 | Yes |
| Worldwide Governance Indicators, edition 2026-09-25 | The World Bank | CSV (bulk download), via v2 | 54 states | Yes |
| UCDP Country-Year Dataset on Organized Violence within Country Borders, 26.1 | Uppsala Conflict Data Program | CSV, via v2 | 54 states | Yes |
| Natural Earth 1:50m admin-0 countries, v5.1.2 | Natural Earth | GeoJSON, via v2 | the world | Yes (borders) |

All four reached v3 as v2's files, copied unchanged on 2026-12-10 (`data/raw/v2_transfer/`, with their SHA-256).

### 2.2 Each source

*To write: producer and authority, original purpose, collection method, coverage, access date, known problems.*

## 3: Licensing and permissions

### 3.1 Licence by source

| Source | Licence | Terms (as v2 read and dated them) |
|---|---|---|
| WDI | CC BY 4.0 unless a series' licence type says otherwise | https://www.worldbank.org/ext/en/legal/terms-conditions/datasets (read 2026-10-17). Attribute as "The World Bank: Dataset name: Data source" |
| WGI | CC BY 4.0 unless a series' licence type says otherwise | as WDI (read 2026-10-17) |
| UCDP 26.1 | CC BY 4.0; free to use and redistribute, citing the publications listed with the dataset | https://ucdp.uu.se/downloads/ (read 2026-10-18) |
| Natural Earth | public domain, no credit needed | https://www.naturalearthdata.com/about/terms-of-use/ (read 2026-10-18) |

### 3.2 Downstream permissions

*To write.*

## 4: Consent and identifiability

*To write. (Every value is a national aggregate; no individual appears in the data.)*

## 5: Exclusions and harms

*To write: who could be harmed by how states are compared or shown, and what is excluded and why.*

## 6: Data stewardship

*To write.*

## 7: Use of AI

See [log/AI-log.md](log/AI-log.md).

## 8: Session information

*To add: the output of `sessionInfo()` once the scripts run.*
