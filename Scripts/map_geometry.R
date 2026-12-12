# Turns v2's borders (Natural Earth, public domain) into the map layers the comparison view draws:
#   map_states   the 54 states' shapes (one state, Somalia, is drawn as two shapes)
#   map_islands  a point for each state too small to click on the map, at Natural Earth's label point
#   map_world    every country's shape, drawn pale beneath the 54
# Saved as .rds only: they are shapes, not tables.

library(sf) # reads and measures the shapes

source("Scripts/study_variables.R")

island_km2 <- 5000 # a state smaller than this gets a point on the map, so it can be seen, hovered and clicked



# ----- Read raw data -----

borders   <- st_read(file.path(raw_dir, "geo", "countries.json"), quiet = TRUE) # Africa, with label points
world     <- st_read(file.path(raw_dir, "geo", "world.json"), quiet = TRUE)     # the whole world, outlines only
countries <- readRDS(file.path(clean_dir, "countries.rds"))                     # written by transfer_cleaning.R



# ----- map_states -----

map_states <- borders[borders$iso3 %in% countries$iso3, "iso3"]
map_states$name <- countries$name[match(map_states$iso3, countries$iso3)]
stopifnot(setequal(map_states$iso3, countries$iso3), nrow(map_states) == 55) # 54 states, Somalia in two shapes



# ----- map_islands -----

# area on an equal-area projection for Africa (Africa Albers), in km²; each state's shapes summed
area_km2 <- as.numeric(st_area(st_transform(map_states, "ESRI:102022"))) / 1e6
area_km2 <- tapply(area_km2, map_states$iso3, sum)
small    <- names(area_km2)[area_km2 < island_km2]

labels <- borders[borders$iso3 %in% small & !duplicated(borders$iso3), ]
map_islands <- st_as_sf(
  data.frame(iso3 = labels$iso3,
             lon  = vapply(labels$label, `[`, numeric(1), 1),
             lat  = vapply(labels$label, `[`, numeric(1), 2)),
  coords = c("lon", "lat"), crs = 4326)
map_islands$name <- countries$name[match(map_islands$iso3, countries$iso3)]
stopifnot(setequal(map_islands$iso3, c("CPV", "COM", "MUS", "STP", "SYC")))



# ----- map_world -----

map_world <- world[, "iso3"]



# ----- Save -----

saveRDS(map_states,  file.path(clean_dir, "map_states.rds"))
saveRDS(map_islands, file.path(clean_dir, "map_islands.rds"))
saveRDS(map_world,   file.path(clean_dir, "map_world.rds"))
