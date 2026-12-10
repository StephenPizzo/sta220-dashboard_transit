# Creating my first figure for my repository
# Figure 1: Door-to-Door Train Commute vs. Direct Driving Time by Town

library(tidyverse)

# Load the clean master dataset
mercer_data <- read_csv("data/clean_mercer_master.csv", show_col_types = FALSE)

# Reshape Train vs. Drive times for a clean side-by-side comparison
fig1_data <- mercer_data |>
  select(town, total_train_commute_min, drive_to_philly_min, mercer_median_train_min) |>
  pivot_longer(
    cols      = c(total_train_commute_min, drive_to_philly_min),
    names_to  = "mode",
    values_to = "minutes"
  ) |>
  mutate(
    mode = if_else(mode == "total_train_commute_min",
                   "SEPTA Train (Door-to-Door)",
                   "Direct Driving")
  )

# Build a clear horizontal grouped bar chart sorted from fastest to slowest train commute
fig1 <- ggplot(fig1_data, aes(
  x    = minutes,
  y    = reorder(town, -minutes),
  fill = mode
)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.7) +
  geom_text(
    aes(label = minutes),
    position = position_dodge(width = 0.75),
    hjust    = -0.15,
    size     = 3.2
  ) +
  geom_vline(
    aes(xintercept = mercer_median_train_min),
    linetype = "dashed",
    color    = "red"
  ) +
  xlim(0, 105) +
  scale_fill_manual(values = c(
    "SEPTA Train (Door-to-Door)" = "steelblue",
    "Direct Driving"             = "darkorange"
  )) +
  labs(
    title    = "Door-to-Door Train vs. Driving Commute to Philadelphia by Town",
    subtitle = "One-way morning commute in minutes (Red dashed line = Mercer County train median)",
    x        = "Total One-Way Commute Time (Minutes)",
    y        = "Municipality",
    fill     = "Commute Mode",
    caption  = "Sources: SEPTA (2026), NJGIN, OpenStreetMap"
  ) +
  theme_minimal() +
  theme(legend.position = "top")

# View in RStudio and save to my repository
print(fig1)
dir.create("figures", showWarnings = FALSE)
ggsave("figures/fig1_train_vs_drive_time.png", plot = fig1, width = 8, height = 5.5)