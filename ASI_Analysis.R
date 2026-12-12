# Describes v3's data and checks its recoding against v2's own output.
# Run after Scripts/transfer_cleaning.R and Scripts/recoding.R. Writes result tables to Results/ and graphs to
# images/. No construct or composite score is computed (PLAN.md, phase 5).

library(psych)       # describe(): n, mean, SD, skew, kurtosis
library(correlation) # correlation(): r with its CI, p and n for each pair
library(ggplot2)     # graphs

source("Scripts/study_variables.R")

countries    <- readRDS(file.path(clean_dir, "countries.rds"))
indicators   <- readRDS(file.path(clean_dir, "indicators.rds"))
observations <- readRDS(file.path(clean_dir, "observations.rds"))
panel        <- readRDS(file.path(clean_dir, "indicator_panel.rds"))

n_states <- nrow(countries)



# ----- Task 1: Describe the data -----
# Q1. How many states, indicators, series and years are there?
# Q2. For each indicator and year, how many of the 54 states have a measured value, and how many have any value
#     (measured, or carried forward up to 5 years)?
# Q3. Which states are data-poor: how many of the 73 indicators were measured for each state in the last five years?
# Q4. At the reference year, how is each indicator distributed (skew, kurtosis)?
# Q5. At the reference year, which values sit beyond |z| = 3? (flagged only; nothing is changed)
# Q6. At the reference year, how do the indicators of each planned construct correlate? (descriptive; n <= 54)


# Q1
cat("states:", n_states, "| indicators:", nrow(indicators), "| series:", length(unique(observations$series_code)),
    "| years observed:", min(observations$year), "to", max(observations$year),
    "| panel years:", min(panel$year), "to", max(panel$year), "\n")
table(indicators$construct, indicators$role) # indicators per planned construct, retained or auxiliary


# Q2: completeness by indicator and year
completeness <- aggregate(
  cbind(n_measured = provenance == "observed", n_with_value = !is.na(raw_value)) ~ indicator + year,
  data = panel, FUN = sum)
completeness$share_with_value <- round(completeness$n_with_value / n_states, 3)
completeness <- merge(indicators[c("indicator", "label", "construct", "role")], completeness, by = "indicator")
completeness <- completeness[order(match(completeness$indicator, indicators$indicator), completeness$year), ]
write.csv(completeness, "Results/T1_completeness_by_year.csv", row.names = FALSE)

# the reference year: the latest year in which at least 80% of state-indicator cells have a value
# (a stated rule, like v2's, so the year is computed rather than chosen)
share_by_year <- tapply(!is.na(panel$raw_value), panel$year, mean)
reference_year <- max(as.integer(names(share_by_year)[share_by_year >= 0.80]))
round(share_by_year, 3)
cat("reference year:", reference_year, "\n")


# Q3: measured indicators per state in the last five panel years
recent <- panel[panel$year > max(panel$year) - 5 & panel$provenance == "observed", ]
state_coverage <- aggregate(indicator ~ iso3, data = unique(recent[c("iso3", "indicator")]), FUN = length)
names(state_coverage)[2] <- "n_indicators_measured"
state_coverage <- merge(countries[c("iso3", "name")], state_coverage, by = "iso3", all.x = TRUE)
state_coverage$n_indicators_measured[is.na(state_coverage$n_indicators_measured)] <- 0
state_coverage$share <- round(state_coverage$n_indicators_measured / nrow(indicators), 3)
state_coverage <- state_coverage[order(state_coverage$n_indicators_measured), ]
write.csv(state_coverage, "Results/T1_state_coverage.csv", row.names = FALSE)
head(state_coverage) # the most data-poor states


# the reference year's values, one column per indicator (raw values: after the window and the derived step, before
# any log or score)
at_ref <- panel[panel$year == reference_year, c("iso3", "indicator", "raw_value")]
wide <- reshape(at_ref, idvar = "iso3", timevar = "indicator", direction = "wide")
names(wide) <- sub("^raw_value\\.", "", names(wide))


# Q4: distributions at the reference year
described <- describe(wide[indicators$indicator]) # psych::describe, one row per indicator
described <- data.frame(indicator = rownames(described), as.data.frame(described)[c(
  "n", "mean", "sd", "median", "min", "max", "skew", "kurtosis", "se")])
described <- merge(indicators[c("indicator", "label", "construct", "log_flag")], described, by = "indicator")
described <- described[order(match(described$indicator, indicators$indicator)), ]
write.csv(described, "Results/T1_describe.csv", row.names = FALSE)


# Q5: values beyond |z| = 3 at the reference year (z within each indicator, across the states with a value)
at_ref$z <- ave(at_ref$raw_value, at_ref$indicator, FUN = function(x) (x - mean(x, na.rm = TRUE)) / sd(x, na.rm = TRUE))
outliers <- at_ref[!is.na(at_ref$z) & abs(at_ref$z) > 3, ]
outliers <- merge(outliers, countries[c("iso3", "name")], by = "iso3")
outliers <- outliers[order(outliers$indicator, -abs(outliers$z)), c("indicator", "iso3", "name", "raw_value", "z")]
write.csv(outliers, "Results/T1_outliers.csv", row.names = FALSE)
cat("values beyond |z| = 3 at", reference_year, ":", nrow(outliers), "\n")


# Q6: correlations among the indicators of each planned construct at the reference year
# (pairwise deletion; each pair's n is reported, and no p-value adjustment, as this is descriptive)
construct_r <- do.call(rbind, lapply(constructs$construct, function(cn) {
  members <- indicators$indicator[indicators$construct == cn]
  if (length(members) < 2) return(NULL)
  r <- as.data.frame(correlation(wide[members], p_adjust = "none"))
  data.frame(construct = cn, r[c("Parameter1", "Parameter2", "r", "CI_low", "CI_high", "p", "n_Obs")])
}))
write.csv(construct_r, "Results/T1_construct_correlations.csv", row.names = FALSE)


# G1: completeness, every indicator by year
g1_data <- completeness
g1_data$indicator <- factor(g1_data$indicator, levels = rev(indicators$indicator))
g1 <- ggplot(g1_data, aes(x = year, y = indicator, fill = share_with_value)) +
  geom_tile() +
  facet_grid(construct ~ ., scales = "free_y", space = "free_y") +
  scale_fill_viridis_c(limits = c(0, 1), labels = scales::percent) +
  labs(x = NULL, y = NULL, fill = "States with\na value",
       title = "Completeness: the share of the 54 states with a value, by indicator and year",
       subtitle = "Measured, or carried forward at most 5 years (v2's rule)") +
  theme_minimal(base_size = 8) +
  theme(strip.text.y = element_text(angle = 0), panel.grid = element_blank())
ggsave("images/G1_completeness.png", g1, width = 8, height = 11, dpi = 300)


# G2: data-poor states
g2_data <- state_coverage
g2_data$name <- factor(g2_data$name, levels = g2_data$name)
g2 <- ggplot(g2_data, aes(x = n_indicators_measured, y = name)) +
  geom_col(fill = "#3c6e9f") +
  geom_vline(xintercept = nrow(indicators), linetype = "dashed") +
  labs(x = paste0("Indicators measured at least once, ", max(panel$year) - 4, "-", max(panel$year),
                  " (of ", nrow(indicators), ")"), y = NULL,
       title = "Measured indicators per state in the last five years") +
  theme_minimal(base_size = 8)
ggsave("images/G2_state_coverage.png", g2, width = 7, height = 9, dpi = 300)



# ----- Task 2: Check the recoding against v2 -----
# Q7. Does v3's recoding (Scripts/recoding.R) reproduce v2's output (data/raw/v2_transfer/v2_panel) for every
#     state, indicator and year? This is a true check: the same inputs and the same rules, written again in R.
#     Numbers count as the same within a relative 1e-9 (R and Python can differ in the last bits of a mean).

v2 <- read.csv(file.path(raw_dir, "v2_panel", "observations.csv"), stringsAsFactors = FALSE)

check <- merge(panel, v2[c("iso3", "variable_name", "year", "raw_value", "transformed_value", "score",
                           "provenance", "source_year", "clamped")],
               by.x = c("iso3", "indicator", "year"), by.y = c("iso3", "variable_name", "year"),
               all = TRUE, suffixes = c("", "_v2"))
stopifnot(nrow(check) == nrow(panel), nrow(check) == nrow(v2)) # the same cells in both

same_number <- function(a, b) (is.na(a) & is.na(b)) |
  (!is.na(a) & !is.na(b) & abs(a - b) <= 1e-9 * pmax(1, abs(a), abs(b)))
check$same_raw         <- same_number(check$raw_value, check$raw_value_v2)
check$same_transformed <- same_number(check$transformed_value, check$transformed_value_v2)
check$same_score       <- same_number(check$pomp_score, check$score)
check$same_provenance  <- check$provenance == check$provenance_v2
check$same_source_year <- same_number(check$source_year, check$source_year_v2)
check$same_clamped     <- check$clamped == as.logical(check$clamped_v2)

v2_check <- aggregate(cbind(cells = 1, same_raw, same_transformed, same_score, same_provenance, same_source_year,
                            same_clamped) ~ indicator, data = check, FUN = sum)
v2_check <- v2_check[order(match(v2_check$indicator, indicators$indicator)), ]
write.csv(v2_check, "Results/T2_v2_check.csv", row.names = FALSE)

colSums(v2_check[-1]) # every column should equal the number of cells
all_same <- all(check[c("same_raw", "same_transformed", "same_score", "same_provenance", "same_source_year",
                        "same_clamped")])
cat("v3 reproduces v2 in every cell:", all_same, "\n")
largest <- max(abs(check$pomp_score - check$score), na.rm = TRUE)
cat("largest difference in a POMP score:", signif(largest, 3), "\n")


# G3: v3's POMP scores against v2's
g3 <- ggplot(check[!is.na(check$pomp_score), ], aes(x = score, y = pomp_score)) +
  geom_abline(slope = 1, intercept = 0, colour = "grey60") +
  geom_point(alpha = 0.05, size = 0.4, colour = "#3c6e9f") +
  coord_equal() +
  labs(x = "v2 score (0-100)", y = "v3 POMP score (0-100)",
       title = "v3's recoding against v2's output, every scored state, indicator and year",
       subtitle = paste0(sum(!is.na(check$pomp_score)), " values; every point should sit on the line")) +
  theme_minimal(base_size = 9)
ggsave("images/G3_v2_check.png", g3, width = 6, height = 6, dpi = 300)



# ----- Task 3: Benchmark the transferred WDI against the World Bank's API -----
# Q8. How closely do the WDI values transferred from v2 (edition 2026-10-08) match the same series pulled again from
#     the World Bank's API (Scripts/worldbank_download.R)? A benchmark, not a true check: the World Bank revises
#     values between releases, so a difference shows a revision, not an error in v3.
#     Values count as the same within one part per million (the API's JSON carries about 15 significant digits).

api_file <- tail(sort(list.files("data/raw/worldbank_api", pattern = "^wdi_api_.*\\.csv$", full.names = TRUE)), 1)
wdi_api  <- read.csv(api_file, stringsAsFactors = FALSE)
cat("API file:", api_file, "| WDI release served:", unique(wdi_api$last_updated), "\n")

wdi_v2 <- observations[startsWith(observations$dataset, "wdi-"), c("iso3", "series_code", "year", "value")]
bench <- merge(wdi_v2, wdi_api[c("iso3", "series_code", "year", "value")],
               by = c("iso3", "series_code", "year"), all = TRUE, suffixes = c("_v2", "_api"))
relative <- abs(bench$value_v2 - bench$value_api) / pmax(abs(bench$value_v2), abs(bench$value_api), 1e-12)
bench$status <- ifelse(is.na(bench$value_api), "only_v2",
                ifelse(is.na(bench$value_v2), "only_api",
                ifelse(relative <= 1e-6, "same", "revised")))

worldbank_check <- as.data.frame.matrix(table(bench$series_code, factor(bench$status,
                                              levels = c("same", "revised", "only_v2", "only_api"))))
worldbank_check <- data.frame(series_code = rownames(worldbank_check), worldbank_check, row.names = NULL)
worldbank_check$share_same <- round(worldbank_check$same /
                                      (worldbank_check$same + worldbank_check$revised + worldbank_check$only_v2), 4)
# the median size of a revision, as a share of the larger value
worldbank_check$median_revision <- sapply(worldbank_check$series_code, function(s) {
  r <- relative[bench$series_code == s & bench$status == "revised"]
  if (length(r)) signif(median(r), 3) else NA
})
worldbank_check <- merge(unique(indicators[indicators$source_database == "wdi", c("series_code", "indicator", "label")]),
                         worldbank_check, by = "series_code")
write.csv(worldbank_check, "Results/T3_worldbank_check.csv", row.names = FALSE)

table(bench$status)
worldbank_check[worldbank_check$revised > 0 | worldbank_check$only_api > 0 | worldbank_check$only_v2 > 0,
                c("indicator", "same", "revised", "only_v2", "only_api", "median_revision")]
