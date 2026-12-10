# Creating my second figure for my repository
# Figure 2: One-Way Train vs. Driving Commute Cost to Philadelphia by Town

library(tidyverse)

# Load the clean master dataset
mercer_data <- read_csv("data/clean_mercer_master.csv", show_col_types = FALSE)

# Reshape Train vs. Drive costs for a clean side-by-side comparison
fig2_data <- mercer_data |>
  select(town, one_way_train_cost_single, one_way_drive_cost) |>
  pivot_longer(
    cols      = c(one_way_train_cost_single, one_way_drive_cost),
    names_to  = "mode",
    values_to = "cost"
  ) |>
  mutate(
    mode = if_else(
      mode == "one_way_train_cost_single",
      "SEPTA Train ($11.00 Ticket + Feeder Drive)",
      "Direct Driving ($0.76/mi IRS Rate)"
    )
  )

# Build a clear horizontal grouped bar chart sorted from cheapest to most expensive
fig2 <- ggplot(fig2_data, aes(
  x    = cost,
  y    = reorder(town, -cost),
  fill = mode
)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.7) +
  geom_text(
    aes(label = sprintf("$%.2f", cost)),
    position = position_dodge(width = 0.75),
    hjust    = -0.15,
    size     = 3.2
  ) +
  xlim(0, 46) +
  scale_fill_manual(values = c(
    "SEPTA Train ($11.00 Ticket + Feeder Drive)" = "steelblue",
    "Direct Driving ($0.76/mi IRS Rate)"         = "darkorange"
  )) +
  labs(
    title    = "One-Way Train vs. Driving Commute Cost to Philadelphia by Town",
    subtitle = "Based on 2026 IRS mileage rate ($0.76/mi) and SEPTA NJ-to-Center City single ticket ($11.00)",
    x        = "Estimated One-Way Commute Cost ($ USD)",
    y        = "Municipality",
    fill     = "Commute Mode",
    caption  = "Sources: IRS Standard Mileage Rate (2026), SEPTA Fares (2026), OpenStreetMap"
  ) +
  theme_minimal() +
  theme(legend.position = "top")

# View in RStudio and save to my repository
print(fig2)
dir.create("figures", showWarnings = FALSE)
ggsave("figures/fig2_train_vs_drive_cost.png", plot = fig2, width = 8, height = 5.5)