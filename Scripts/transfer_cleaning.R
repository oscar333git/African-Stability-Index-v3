# Turns v2's transferred files into v3's three clean tables:
#   countries     one row per state (54)
#   indicators    the codebook, one row per indicator (73)
#   observations  one row per state, series and year, exactly as published
# Nothing is recoded here: every value stays as its publisher released it. Recoding is in Scripts/recoding.R.

library(yaml)     # reads v2's indicator registry and groupings
library(jsonlite) # reads v2's borders file, which carries the states' names

source("Scripts/study_variables.R")



# ----- Read raw data -----

inputs <- read.csv(file.path(raw_dir, "inputs.csv"), stringsAsFactors = FALSE) # one row per state, series and year

registry_files <- list.files(file.path(raw_dir, "indicators"), pattern = "^pillar_.*\\.yaml$", full.names = TRUE)
registry <- unlist(lapply(registry_files, read_yaml), recursive = FALSE) # one list entry per indicator

groups  <- read_yaml(file.path(raw_dir, "groups.yaml"))
borders <- fromJSON(file.path(raw_dir, "geo", "countries.json"), simplifyVector = FALSE)

# check against the counts in data/raw/v2_transfer/README.md
stopifnot(nrow(inputs) == 90413, length(registry) == 73)



# ----- countries -----

states <- sort(unique(inputs$REF_AREA)) # the 54 states v2 holds data for
stopifnot(length(states) == 54)

# names as v2's map shows them; one state is drawn as two shapes, so keep the first of each
border_names <- do.call(rbind, lapply(borders$features, function(f)
  data.frame(iso3 = f$properties$iso3, name = f$properties$name)))
border_names <- border_names[!duplicated(border_names$iso3), ]

countries <- data.frame(iso3 = states)
countries$name <- border_names$name[match(countries$iso3, border_names$iso3)]
stopifnot(!anyNA(countries$name)) # every state has a name

# one 0/1 column per Regional Economic Community: 1 = a current member (groups.yaml, the AU's eight RECs)
for (rec in groups$recs) {
  members <- unlist(rec$members)
  stopifnot(all(members %in% states)) # a REC lists only states we hold
  column <- paste0("rec_", gsub("-", "_", tolower(rec$id))) # e.g. CEN-SAD -> rec_cen_sad
  countries[[column]] <- as.integer(countries$iso3 %in% members)
}

countries <- countries[order(countries$name), ]
rownames(countries) <- NULL



# ----- indicators (the codebook) -----

field <- function(entry, name) if (is.null(entry[[name]])) NA else entry[[name]] # a field v2 left out is NA

indicators <- data.frame(
  indicator       = sapply(registry, field, "variable_name"),
  label           = sapply(registry, field, "display_name"),
  construct       = sapply(registry, function(e) unlist(e$pillars)[1]), # each indicator has one planned construct
  source_database = sapply(registry, field, "database"),                # wdi, wgi or ucdp
  series_code     = sapply(registry, field, "series_code"),             # the publisher's code for the series
  # v2's polarity: negative = a higher value means less stable, so the indicator is reverse-keyed
  keying          = ifelse(sapply(registry, field, "polarity") == "negative", "reverse", "positive"),
  # v2's role: scoring indicators were retained for scores; descriptive ones were shown only
  role            = ifelse(sapply(registry, field, "role") == "scoring", "retained", "auxiliary"),
  aggregation     = sapply(registry, field, "aggregation"),             # the yearly window (see study_variables.R)
  transform       = sapply(registry, field, "transform"),               # distance_from_parity, or NA
  per_capita      = as.numeric(sapply(registry, field, "per_capita")),  # rate per this many people, or NA
  log_flag        = as.logical(sapply(registry, field, "log_transform")), # v2 logged this indicator before scoring
  justification   = sapply(registry, field, "justification"),
  stringsAsFactors = FALSE
)

stopifnot(
  !anyDuplicated(indicators$indicator),                                # one row per indicator
  all(lengths(lapply(registry, `[[`, "pillars")) == 1),               # each has exactly one construct
  all(indicators$construct %in% constructs$construct),                 # a known construct
  all(indicators$aggregation %in% windows$aggregation),                # a known window
  all(indicators$series_code %in% inputs$SERIES),                      # its series is in the data
  population_indicator %in% indicators$indicator                       # per-capita rates have their denominator
)

# order by construct (v2's order), then as the registry lists them
indicators <- indicators[order(match(indicators$construct, constructs$construct)), ]
rownames(indicators) <- NULL



# ----- observations -----
# LOWER_BOUND, UPPER_BOUND, UNIT_MEASURE and OBS_STATUS are empty in every row, and DERIVED is "False" in every
# row, so they are not carried over.

observations <- data.frame(
  iso3        = inputs$REF_AREA,
  series_code = inputs$SERIES,
  year        = as.integer(inputs$TIME_PERIOD),
  value       = inputs$OBS_VALUE,                                        # as published
  dataset     = inputs$DATASET,                                          # source and edition, e.g. wdi-2026-10-08
  comment     = ifelse(inputs$COMMENT_OBS == "", NA, inputs$COMMENT_OBS), # the publisher's footnote, if any
  stringsAsFactors = FALSE
)

stopifnot(
  !anyDuplicated(observations[c("iso3", "series_code", "year")]), # one value per state, series and year
  !anyNA(observations$value),                                     # a missing value is an absent row, not an NA
  all(observations$iso3 %in% countries$iso3)
)

observations <- observations[order(observations$series_code, observations$iso3, observations$year), ]
rownames(observations) <- NULL



# ----- Save -----
# .csv to share; .rds keeps R's types

for (name in c("countries", "indicators", "observations")) {
  table <- get(name)
  write.csv(table, file.path(clean_dir, paste0(name, ".csv")), row.names = FALSE)
  saveRDS(table, file.path(clean_dir, paste0(name, ".rds")))
  cat(name, ":", nrow(table), "rows\n")
}
