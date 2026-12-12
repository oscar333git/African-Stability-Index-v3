# Recodes each indicator the way v2 did, for every state and year from 2000 (v2's 02_panel.py, steps 1 to 5):
#   1. the yearly window: each year's value from the observations at or before it, carried forward at most 5 years
#   2. derived values: gender parity folded onto distance from 1, and counts turned into rates per 100,000 people
#   3. no regional fill: a gap stays a gap
#   4. log, outlier caps and 0-100 POMP scores against v2's frozen anchors (goalposts)
# The result is data/clean/indicator_panel, one row per state, indicator and year. No construct score or composite
# score is computed (held until the measurement model is settled; see PLAN.md, phase 5).

library(yaml) # reads v2's frozen goalposts

source("Scripts/study_variables.R")



# ----- Read clean data -----

indicators   <- readRDS(file.path(clean_dir, "indicators.rds"))
observations <- readRDS(file.path(clean_dir, "observations.rds"))
countries    <- readRDS(file.path(clean_dir, "countries.rds"))
goalposts    <- read_yaml(file.path(raw_dir, "goalposts.yaml"))$indicators # one entry per indicator v2 scored

panel_end <- max(observations$year)  # the latest year in the data (2025)
years     <- panel_start:panel_end   # 2000 to 2025



# ----- Step 1: the yearly window -----

# One state's observations of one indicator -> the value for `year`, how it came to exist, and the year it came
# from. A copy of v2's window_value() (asi/pipeline/panel.py):
#   - a value measured in `year` itself is "observed"
#   - an older value, at most max_carry years old, is "carried_forward" and keeps the year it came from
#   - anything older is "absent": a fifteen-year-old number is not evidence about this year
window_value <- function(obs_years, obs_values, year, mode, window_years, max_carry) {
  absent <- list(value = NA_real_, provenance = "absent", source_year = NA_integer_)
  prior <- obs_years <= year                             # observations at or before this year
  if (!any(prior)) return(absent)
  latest <- max(obs_years[prior])                        # the most recent of them
  if (year - latest > max_carry) return(absent)          # too old to stand for this year
  provenance <- if (latest == year) "observed" else "carried_forward"

  if (mode == "rolling_mean") {
    # the mean of the values measured inside the trailing window (0 years = every year up to now)
    start  <- if (window_years > 0) year - window_years + 1 else min(obs_years[prior])
    inside <- prior & obs_years >= start
    if (any(inside)) return(list(value = mean(obs_values[inside]), provenance = provenance, source_year = latest))
    # nothing measured inside the window, but a recent value exists: carry it
    return(list(value = obs_values[obs_years == latest], provenance = "carried_forward", source_year = latest))
  }

  if (mode == "rolling_sd") {
    # volatility: the standard deviation (n - 1) of the values inside the window, only when at least half of the
    # window was measured; the spread of two or three numbers says little about a decade
    start  <- year - window_years + 1
    inside <- prior & obs_years >= start
    if (sum(inside) < max(2, window_years %/% 2)) return(absent)
    return(list(value = sd(obs_values[inside]), provenance = provenance, source_year = latest))
  }

  # most_recent: the latest value itself
  list(value = obs_values[obs_years == latest], provenance = provenance, source_year = latest)
}

# a series can feed two indicators (real GDP growth feeds the 3-year mean and the 10-year volatility)
obs <- merge(observations[c("iso3", "series_code", "year", "value")],
             indicators[c("indicator", "series_code")], by = "series_code")
by_cell <- split(obs, paste(obs$indicator, obs$iso3)) # one data frame per indicator and state

cells <- vector("list", nrow(indicators) * nrow(countries))
k <- 0
for (i in seq_len(nrow(indicators))) {
  ind    <- indicators$indicator[i]
  window <- windows[windows$aggregation == indicators$aggregation[i], ]
  for (iso3 in countries$iso3) {
    one <- by_cell[[paste(ind, iso3)]]
    if (is.null(one)) one <- data.frame(year = integer(0), value = numeric(0)) # never measured
    yearly <- lapply(years, function(y)
      window_value(one$year, one$value, y, window$mode, window$window_years, max_carry_forward))
    k <- k + 1
    cells[[k]] <- data.frame(
      iso3        = iso3,
      indicator   = ind,
      year        = years,
      raw_value   = vapply(yearly, function(v) as.numeric(v$value), numeric(1)),
      provenance  = vapply(yearly, function(v) v$provenance, character(1)),
      source_year = vapply(yearly, function(v) as.integer(v$source_year), integer(1)),
      stringsAsFactors = FALSE
    )
  }
}
panel <- do.call(rbind, cells)

stopifnot(nrow(panel) == nrow(indicators) * nrow(countries) * length(years)) # every state, indicator and year
print(table(panel$provenance))



# ----- Step 2: derived values -----

# gender parity: 1.0 is parity, and 0.8 (girls behind) and 1.2 (boys behind) are the same distance from it, so the
# ratio is folded onto min(x, 2 - x): higher is closer to parity (v2's distance_from_parity)
for (ind in indicators$indicator[indicators$transform %in% "distance_from_parity"]) {
  rows <- panel$indicator == ind
  panel$raw_value[rows] <- pmin(panel$raw_value[rows], 2 - panel$raw_value[rows]) # NA stays NA
}

# counts per 100,000 people: divided by the same state's population in the same year (after its own window)
population <- panel[panel$indicator == population_indicator, c("iso3", "year", "raw_value")]
for (i in which(!is.na(indicators$per_capita))) {
  rows  <- panel$indicator == indicators$indicator[i]
  count <- panel$raw_value[rows]
  pop   <- population$raw_value[match(paste(panel$iso3[rows], panel$year[rows]),
                                      paste(population$iso3, population$year))]
  panel$raw_value[rows] <- ifelse(!is.na(count) & !is.na(pop) & pop > 0,
                                  count / pop * indicators$per_capita[i], NA)
  # a count that had no population to divide by is absent, not carried forward
  lost <- rows & is.na(panel$raw_value)
  panel$provenance[lost]  <- "absent"
  panel$source_year[lost] <- NA
}



# ----- Step 3: missing data -----
# No regional fill: a value is observed, carried forward up to max_carry_forward years, or missing.



# ----- Step 4: log, outlier caps and POMP scores -----
# v2's normalize_panel() (asi/pipeline/normalize.py), with its frozen bounds:
#   transformed = log(x + c), for an indicator v2 logged (c makes its minimum 1, so its log is 0)
#   capped      = a value beyond the outlier bounds is replaced with the bound's replacement value
#   POMP score  = 100 * (capped - min) / (max - min), or 100 * (max - capped) / (max - min) if reverse-keyed,
#                 against the fixed anchors (goalposts); a score outside 0-100 is clamped and flagged

panel$transformed_value <- NA_real_
panel$pomp_score        <- NA_real_
panel$clamped           <- FALSE

keying <- setNames(indicators$keying, indicators$indicator)
for (ind in names(goalposts)) {
  b <- goalposts[[ind]]
  stopifnot(ind %in% indicators$indicator,                                    # a known indicator
            identical(b$polarity == "negative", keying[[ind]] == "reverse")) # keyed the same way as the codebook
  rows <- panel$indicator == ind
  x <- panel$raw_value[rows]

  # log
  if (isTRUE(b$log_transform)) {
    x <- if (!is.null(b$log_constant)) log(pmax(x + b$log_constant, log_floor)) else log1p(pmax(x, 0))
  }

  # outlier caps: beyond 3 trimmed SDs, replaced at 3.1 (v2's rule)
  lo <- b$winsor_lower
  hi <- b$winsor_upper
  if (!is.null(lo) && !is.null(hi)) {
    if (!is.null(b$winsor_lower_to)) {
      if (is.finite(lo)) {
        x <- ifelse(!is.na(x) & x < lo, b$winsor_lower_to, x)
        x <- ifelse(!is.na(x) & x > hi, b$winsor_upper_to, x)
      }
    } else {
      x <- pmin(pmax(x, lo), hi) # v1's rule (Tukey fences, clipped); no indicator uses it any more
    }
  }

  # POMP score against the fixed anchors
  span <- b$goalpost_max - b$goalpost_min
  if (span <= 0) {
    score   <- ifelse(is.na(x), NA, 50) # an indicator that never varies scores 50 everywhere
    clamped <- rep(FALSE, length(x))
  } else {
    score <- if (identical(b$polarity, "negative")) (b$goalpost_max - x) / span * 100 else
      (x - b$goalpost_min) / span * 100
    clamped <- !is.na(score) & (score < 0 | score > 100)
    score   <- pmin(100, pmax(0, score))
  }

  panel$transformed_value[rows] <- x
  panel$pomp_score[rows]        <- score
  panel$clamped[rows]           <- clamped
}

cat("indicators with POMP scores:", length(goalposts), "of", nrow(indicators), "\n")
cat("values clamped into 0-100:", sum(panel$clamped), "\n")

# v2's log decision in its goalposts versus the codebook's log flag (the goalposts are what was applied)
logged <- names(goalposts)[vapply(goalposts, function(b) isTRUE(b$log_transform), logical(1))]
flagged <- indicators$indicator[indicators$log_flag %in% TRUE & indicators$indicator %in% names(goalposts)]
cat("logged but not flagged:", setdiff(logged, flagged), "| flagged but not logged:", setdiff(flagged, logged), "\n")



# ----- Save -----

panel$construct <- indicators$construct[match(panel$indicator, indicators$indicator)]
panel <- panel[order(match(panel$indicator, indicators$indicator), panel$iso3, panel$year),
               c("iso3", "indicator", "construct", "year", "raw_value", "provenance", "source_year",
                 "transformed_value", "pomp_score", "clamped")]
rownames(panel) <- NULL

write.csv(panel, file.path(clean_dir, "indicator_panel.csv"), row.names = FALSE)
saveRDS(panel, file.path(clean_dir, "indicator_panel.rds"))
cat("indicator_panel:", nrow(panel), "rows\n")
