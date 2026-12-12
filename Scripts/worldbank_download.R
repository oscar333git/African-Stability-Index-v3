# Re-pulls every WDI series in the codebook from the World Bank's API, for the 54 states, 1995 onwards.
# ASI_Analysis.R (task 3) compares these values with the ones transferred from v2 (WDI edition 2026-10-08). The
# World Bank revises WDI between editions, so a difference is not an error by itself: each one is explained there.
#
# Needs an internet connection. Writes data/raw/worldbank_api/wdi_api_<date>.csv, a new raw file, never edited.
# It only has to be run again to refresh the check; ASI_Analysis.R reads the newest file in that folder.

library(jsonlite) # reads the API's JSON

source("Scripts/study_variables.R")

countries  <- readRDS(file.path(clean_dir, "countries.rds"))
indicators <- readRDS(file.path(clean_dir, "indicators.rds"))

wdi_series <- unique(indicators$series_code[indicators$source_database == "wdi"])
api_dir    <- "data/raw/worldbank_api"
dir.create(api_dir, showWarnings = FALSE)



# ----- Download -----

# one request per series, for all 54 states at once (source=2 is WDI)
api_url <- function(series) paste0(
  "https://api.worldbank.org/v2/country/", paste(countries$iso3, collapse = ";"),
  "/indicator/", series, "?format=json&per_page=20000&date=1995:2030&source=2")

read_api <- function(url, tries = 3) {
  for (i in seq_len(tries)) {
    got <- tryCatch(fromJSON(url), error = function(e) NULL)
    if (!is.null(got)) return(got)
    Sys.sleep(2 * i) # wait a little longer before each retry
  }
  stop("no answer from ", url)
}

pulled <- list()
for (series in wdi_series) {
  answer <- read_api(api_url(series))
  page <- answer[[1]]
  rows <- answer[[2]]
  stopifnot(page$pages == 1) # every row on one page
  if (length(rows) == 0 || is.null(nrow(rows))) {
    cat(series, ": no rows\n")
    next
  }
  pulled[[series]] <- data.frame(
    series_code  = series,
    iso3         = rows$countryiso3code,
    year         = as.integer(rows$date),
    value        = rows$value,         # NA where the World Bank has no value
    last_updated = page$lastupdated,   # the date of the WDI release the API served
    stringsAsFactors = FALSE
  )
  Sys.sleep(0.5) # one request at a time, gently
}
wdi_api <- do.call(rbind, pulled)
wdi_api <- wdi_api[!is.na(wdi_api$value), ] # keep only published values, as inputs.csv does



# ----- Save -----

out <- file.path(api_dir, paste0("wdi_api_", Sys.Date(), ".csv"))
write.csv(wdi_api, out, row.names = FALSE)
cat("series:", length(pulled), "of", length(wdi_series), "| values:", nrow(wdi_api), "| saved", out, "\n")
