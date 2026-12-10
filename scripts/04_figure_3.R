# Creating my third figure for my repository
# Figure 3: Spatial Map of Door-to-Door Train Commute Across Mercer County

library(tidyverse)
library(sf)

# Load the clean master dataset and NJGIN municipal boundaries
mercer_data  <- read_csv("data/clean_mercer_master.csv", show_col_types = FALSE)
raw_nj_towns <- st_read("data/njgin_municipal_boundaries.geojson", quiet = TRUE)

# Filter to Mercer County and standardize town names to match clean_mercer_master.csv
mercer_map <- filter(raw_nj_towns, COUNTY == "MERCER")
mercer_map <- mutate(mercer_map, town = str_to_title(MUN_LABEL))
mercer_map <- mutate(mercer_map, town = if_else(town == "Trenton", "Trenton City", town))
mercer_map <- select(mercer_map, town, geometry)
mercer_map <- left_join(mercer_map, mercer_data, by = "town")

# Create a point for Trenton Transit Center to anchor the map visually
trenton_station <- tibble(
  name = "Trenton Transit Center",
  lon  = -74.7542,
  lat  = 40.2189
) |>
  st_as_sf(coords = c("lon", "lat"), crs = 4326)

# Build the Mercer County choropleth map
fig3 <- ggplot(mercer_map) +
  geom_sf(aes(fill = total_train_commute_min), color = "white", linewidth = 0.7) +
  geom_sf_text(aes(label = str_remove(town, " Township| Borough| City")), size = 2.8, color = "#111111") +
  geom_sf(data = trenton_station, color = "red", size = 3) +
  scale_fill_gradient(low = "#D6EAF8", high = "#1B4F72") +
  labs(
    title    = "Door-to-Door SEPTA Train Commute Across Mercer County",
    subtitle = "Shaded by total one-way minutes to Philadelphia (Red dot = Trenton Transit Center)",
    fill     = "Train Commute (Min)",
    caption  = "Sources: NJGIN Municipal Boundaries, SEPTA GTFS (2026), OpenStreetMap"
  ) +
  theme_void() +
  theme(
    plot.title    = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(size = 10, color = "#444444"),
    plot.caption  = element_text(size = 8.5, color = "#666666")
  )

# View in RStudio and save to my repository
print(fig3)
dir.create("figures", showWarnings = FALSE)
ggsave("figures/fig3_mercer_commute_map.png", plot = fig3, width = 8, height = 5.5)

