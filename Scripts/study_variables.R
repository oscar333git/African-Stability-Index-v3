# Settings shared by every script. Each script sources this file first:
# source("Scripts/study_variables.R")



# ----- Folders -----

raw_dir   <- "data/raw/v2_transfer" # v2's files, copied unchanged (see the README in that folder)
clean_dir <- "data/clean"           # everything the scripts write for later use



# ----- v2's recoding settings -----
# Copied from v2 (asi/core/constants.py and asi/core/schema.py) so the recoding gives the same values as v2.
# They may be redone later; change them here, never inside a script.

panel_start       <- 2000 # first year of the yearly panel (v2's PANEL_START)
max_carry_forward <- 5    # a value is carried forward at most 5 years, then it is missing (DEFAULT_MAX_CARRY_FORWARD)
log_floor         <- 1e-9 # a value at or below -c cannot be logged, so log(x + c) is floored at this first

# per-capita rates divide by this indicator's value for the same state and year
population_indicator <- "population_total"

# v2's aggregation names: which yearly window each indicator uses and how many years it spans
# (AGGREGATION_TO_WINDOW in v2). 0 years = every year available up to that year.
windows <- data.frame(
  aggregation  = c("most_recent", "average_recent_3", "average_recent_5", "average",      "sd_recent_10"),
  mode         = c("most_recent", "rolling_mean",     "rolling_mean",     "rolling_mean", "rolling_sd"),
  window_years = c(1,             3,                  5,                  0,              10)
)



# ----- The planned constructs -----
# v2's eight pillars, in v2's order (PILLAR_DEFS). Kept as the starting hypothesis for which indicators measure
# which construct; nothing is scored by construct yet.

constructs <- data.frame(
  construct = c("GOV", "VOI", "SEC", "MAC", "EXT", "HUM", "COH", "ENV"),
  construct_name = c("Governance and State Capacity",
                     "Political Voice and Representation",
                     "Security and Violence",
                     "Macroeconomic and Fiscal Stability",
                     "External Exposure and Economic Structure",
                     "Human Development and Demography",
                     "Social Cohesion and Equity",
                     "Environment and Climate Exposure")
)
