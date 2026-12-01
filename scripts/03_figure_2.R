# This Will be figure 2.
# I will create the second figure from the clean master dataset and save it to the github.

library(tidyverse)
library(sf)

# Load the clean master dataset and Mercer County town shapes
mercer_data  <- read_csv("data/clean_mercer_master.csv", show_col_types = FALSE)
raw_nj_towns <- st_read("data/njgin_municipal_boundaries.geojson", quiet = TRUE)

# Clean the town names and join them with your commute numbers
mercer_map <- filter(raw_nj_towns, COUNTY == "MERCER")
mercer_map <- mutate(mercer_map, town = str_to_title(MUN_LABEL))
mercer_map <- mutate(mercer_map, town = if_else(town == "Trenton", "Trenton City", town))
mercer_map <- select(mercer_map, town, geometry)
mercer_map <- left_join(mercer_map, mercer_data, by = "town")

# Build the map shaded by door-to-door train commute time
fig2 <- ggplot(mercer_map) +
  geom_sf(aes(fill = total_train_commute_min), color = "white", linewidth = 0.6) +
  labs(
    title = "Door-to-Door Train Commute to Philadelphia Across Mercer County",
    subtitle = "Lighter blue = faster commute; darker blue = longer commute",
    fill = "Train Commute (Min)",
    caption = "Sources: NJGIN Municipal Boundaries, SEPTA GTFS (2026), OpenStreetMap"
  ) +
  theme_void()

# View in RStudio and save to the existing output folder
print(fig2)
ggsave("output/fig2_mercer_commute_map.png", plot = fig2, width = 8, height = 5)