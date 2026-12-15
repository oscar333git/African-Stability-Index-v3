# AI-log

2026-12-15

# Instructions

Remember to use this to log your project process every time you use AI.
Each time you add a row, commit it, with relevant notes about updating
the log. This allows me to be able to see how you worked through
problems if using LLMs.

------------------------------------------------------------------------

# How AI is used in this project

AI is used for set purposes: planning, explaining concepts and syntax,
finding sources and licences, reviewing scripts, and independently
re-checking results.

From 12 December 2026 the first build is written by Claude Code at my
request, copying v2’s recoding logic, so that v3 starts from code that
is shown to reproduce v2’s values. I review every script, may redo the
recoding, and log what I change. “To review” in the last column marks
work I have not reviewed yet.

------------------------------------------------------------------------

# AI Log

| Date | Stage | Tool | What I asked | What I did with it |
|----|----|----|----|----|
| 2026-12-10 | Planning | Claude (Opus 5.5) | Evaluate v1 and v2, plan v3 in R, set up the folders and copy v2’s indicator data across unchanged; no analysis code | To review |
| 2026-12-12 | Set-up | Claude (Opus 5.5) | Merge the course Final-Project template I copied into the GitHub repo with the v3 scaffold, keeping the template’s layout (the .Rmd data audit and AI log, the clean-data placeholder) and the layout of my mental health project | To review |
| 2026-12-12 | Data transfer | Claude (Opus 5.5) | Copy v2’s frozen goalposts and v2’s recoded output (the benchmark for the recoding check) into `data/raw/v2_transfer/`, unchanged, with their SHA-256 | To review |
| 2026-12-12 | Cleaning | Claude (Opus 5.5) | Write `Scripts/study_variables.R` (shared settings) and `Scripts/transfer_cleaning.R` (three clean tables: countries, the indicator codebook, observations as published) | To review |
| 2026-12-12 | Recoding | Claude (Opus 5.5) | Write `Scripts/recoding.R`, copying v2’s recoding logic: the yearly window with up to 5 years carried forward, the parity fold, rates per 100,000, logs, outlier caps and 0-100 POMP scores against v2’s frozen anchors; no construct or composite scores | To review |
| 2026-12-12 | Analysis | Claude (Opus 5.5) | Write `ASI_Analysis.R`: task 1 describes the data (completeness, state coverage, distributions, outliers, correlations within each planned construct); task 2 checks the recoding against v2’s output | To review |
| 2026-12-12 | Validation | Claude (Opus 5.5) | Write `Scripts/worldbank_download.R` and task 3 of `ASI_Analysis.R`: re-pull every WDI series from the World Bank’s API and compare it with the transferred values | To review |
| 2026-12-12 | Documentation | Claude (Opus 5.5) | Fill `DATA_DICTIONARY.md` and the factual parts of `DataAuditTemplate.Rmd`, update the README and PLAN | To review |
| 2026-12-12 | Reproducibility | Claude (Opus 5.5) | Set up renv and record every package version in `renv.lock`; rerun the pipeline inside it (identical outputs) | To review |
| 2026-12-12 | Comparison view | Claude (Opus 5.5) | Write `app/app.R`, the first comparison view (Shiny): choosing states from a list or whole regional communities, a table, lines over time and a relation view, with unweighted or population-weighted group summaries; colours from the dataviz skill’s validated palette | To review |
| 2026-12-12 | Map | Claude (Opus 5.5) | At my request (states added by clicking where they are hovered, as in v2’s Data view): write `Scripts/map_geometry.R` (the map’s shapes, with dots for the five smallest island states) and add the map to `app/app.R` with mapgl: v1’s flat look coloured by indicator and year, hover for the value, click to add or remove a state, a switch to v2’s satellite view; a click on a point in the relation view also adds or removes its state. Record mapgl and its dependencies in renv; update the README, PLAN, data dictionary and audit | To review |
| 2026-12-15 | Country page | Claude (Opus 5.5) | At my request (“continue the build”): add phase 4 to `app/app.R`, a Country page beside Compare: a state’s 73 indicators grouped by planned construct, each with its value, the year measured, its source, the publisher’s note, its derivation where derived, and a small chart over time against the median of the states; data completeness counts for the year; links between the two pages. No composite. Update the README, PLAN and audit | To review |
