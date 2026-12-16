# app.R
# Mercer County to Philadelphia Commuting Dashboard

library(shiny)
library(tidyverse)
library(sf)


# The Data ---------------------------------------------------------------------------------------

mercer_data  <- read_csv("data/clean_mercer_master.csv", show_col_types = FALSE)
raw_nj_towns <- st_read("data/njgin_municipal_boundaries.geojson", quiet = TRUE)

# Prepare Mercer County map data
mercer_map <- filter(raw_nj_towns, COUNTY == "MERCER")
mercer_map <- mutate(mercer_map, town = str_to_title(MUN_LABEL))
mercer_map <- mutate(mercer_map, town = if_else(town == "Trenton", "Trenton City", town))
mercer_map <- mutate(mercer_map, short_label = str_remove(town, " Township| Borough| City"))
mercer_map <- mutate(mercer_map, short_label = if_else(town == "Hopewell Borough", "Hopewell Boro", short_label))
mercer_map <- mutate(mercer_map, short_label = if_else(town == "Hopewell Township", "Hopewell Twp", short_label))
mercer_map <- select(mercer_map, town, short_label, geometry)
mercer_map <- left_join(mercer_map, mercer_data, by = "town")

# Point for Trenton Transit Center
trenton_station <- tibble(
  name = "Trenton Transit Center",
  lon  = -74.7542,
  lat  = 40.2189
) |>
  st_as_sf(coords = c("lon", "lat"), crs = 4326)


# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(
  
  titlePanel("Mercer County to Philadelphia Commute Dashboard"),
  p("This dashboard is for current or prospective Mercer County residents commuting to Philadelphia."),
  p("This dashboard will tell you which Mercer County municipality offers the fastest and most affordable Philadelphia commute, and how taking the SEPTA train compares to driving."),
  
  h3("Door-to-Door Train vs. Driving Commute Time by Town"),
  selectInput(
    inputId  = "trip_mult",
    label    = "Select Commute View:",
    choices  = c("One-Way Morning Commute (Minutes)" = 1,
                 "Round-Trip Daily Commute (Minutes)" = 2),
    selected = 1
  ),
  plotOutput(outputId = "fig_1", height = "600px"),
  p("This chart compares total commute time on the SEPTA Trenton Line (driving from town center to Trenton Transit Center + 51-minute scheduled train ride to 30th Street Station) against direct driving time under normal road speeds. The dashed lines mark the Mercer County municipal medians for train time (navy) and direct driving time (red)."),
  
  h3("One-Way Train vs. Driving Commute Cost by Town"),
  selectInput(
    inputId  = "ticket_type",
    label    = "Select SEPTA Fare Option:",
    choices  = c("Single SEPTA Ticket ($11.00/trip + drive to Trenton)" = "single",
                 "Monthly Anywhere TrailPass ($6.38/trip + drive to Trenton)" = "pass"),
    selected = "single",
    width    = "420px"
  ),
  plotOutput(outputId = "fig_2", height = "600px"),
  p("This chart compares the one-way driving cost to Philadelphia (based on the 2026 IRS standard mileage rate of $0.76 per mile) against the total one-way SEPTA train cost (your selected SEPTA fare plus the $0.76/mile local drive to Trenton Transit Center). The dashed lines mark the Mercer County municipal medians for train cost (navy) and driving cost (red)."),
  
  h3("Map of Door-to-Door Train Commute Across Mercer County"),
  selectInput(
    inputId = "pick",
    label   = "Pick a Municipality to Highlight on the Map:",
    choices = mercer_data$town
  ),
  plotOutput(outputId = "fig_3", height = "580px"),
  tableOutput(outputId = "town_summary"),
  p("This map shows all 12 Mercer County municipalities shaded by their total train commute time to Philadelphia (lighter blue = faster commute; darker blue = longer commute), with a red outline around your selected town and a red dot marking Trenton Transit Center. Monthly costs in the summary table assume 20 workdays (40 one-way trips per month)."),
  
  h3("Benchmark: Mercer County Municipal Medians"),
  p("The first two charts compare individual municipalities against the Mercer County municipal medians (dashed navy line for train; dashed red line for driving), where each of the 12 municipalities counts equally regardless of population size. The median is used instead of the mean so that large or geographically outlying townships do not skew the typical town-level commute."),
  
  h3("What this dashboard cannot tell you"),
  p("Driving times come from OpenStreetMap normal road speeds (2026) and do not capture peak I-95/I-76 rush-hour congestion, any accidents that could cause roads to close, Delaware River bridge tolls ($2.00–$6.00), or Center City Philadelphia garage parking costs ($20–$30/day). Similarly, train times reflect scheduled rail travel plus driving to Trenton without parking or platform walking time, train costs exclude daily parking fees at Trenton Transit Center, and the U.S. Census baseline reflects average commute times to all job destinations rather than Philadelphia commuters alone.")
  
)


# The Server (how the figures are made) ----------------------------------------------------------

server <- function(input, output) {
  
  # Figure 1: Train vs. Driving Time
  output$fig_1 <- renderPlot({
    
    mult       <- as.numeric(input$trip_mult)
    trip_label <- if_else(mult == 1, "One-Way", "Round-Trip")
    
    med_train_time <- median(mercer_data$total_train_commute_min * mult, na.rm = TRUE)
    med_drive_time <- median(mercer_data$drive_to_philly_min * mult, na.rm = TRUE)
    
    time_benchmarks <- tibble(
      line_type = c("Train Median", "Drive Median"),
      val       = c(med_train_time, med_drive_time)
    )
    
    fig1_data <- mercer_data |>
      mutate(
        Train = round(total_train_commute_min * mult, 1),
        Drive = round(drive_to_philly_min * mult, 1)
      ) |>
      select(town, Train, Drive) |>
      pivot_longer(
        cols      = c(Train, Drive),
        names_to  = "mode",
        values_to = "minutes"
      ) |>
      mutate(
        mode = if_else(mode == "Train", "SEPTA Train", "Direct Driving")
      )
    
    ggplot(fig1_data, aes(
      x    = minutes,
      y    = reorder(town, -minutes),
      fill = mode
    )) +
      geom_col(position = position_dodge(width = 0.8), width = 0.74) +
      geom_text(
        aes(label = minutes),
        position = position_dodge(width = 0.8),
        hjust    = -0.15,
        size     = 5.2,
        fontface = "bold"
      ) +
      geom_vline(
        data      = time_benchmarks,
        aes(xintercept = val, color = line_type),
        linetype  = "dashed",
        linewidth = 0.9
      ) +
      xlim(0, 105 * mult) +
      scale_fill_manual(values = c(
        "SEPTA Train"    = "steelblue",
        "Direct Driving" = "darkorange"
      )) +
      scale_color_manual(
        values = c(
          "Train Median" = "navy",
          "Drive Median" = "red"
        ),
        labels = c(
          "Train Median" = paste0("Mercer Median Train (", round(med_train_time, 1), " min)"),
          "Drive Median" = paste0("Mercer Median Drive (", round(med_drive_time, 1), " min)")
        )
      ) +
      labs(
        x       = paste("Total", trip_label, "Commute Time (Minutes)"),
        y       = NULL,
        fill    = NULL,
        color   = NULL,
        caption = "Sources: SEPTA GTFS (2026), NJGIN Municipal Boundaries (2026), OpenStreetMap (2026)"
      ) +
      theme_minimal(base_size = 18) +
      theme(
        legend.position    = "top",
        legend.box         = "vertical",
        legend.text        = element_text(size = 14, face = "bold"),
        axis.text.y        = element_text(size = 16, face = "bold", color = "#111111"),
        axis.text.x        = element_text(size = 14, color = "#222222"),
        axis.title.x       = element_text(size = 16, face = "bold"),
        plot.caption       = element_text(size = 13, color = "#444444"),
        panel.grid.major.y = element_blank()
      )
    
  })
  
  # Figure 2: Train vs. Driving Cost
  output$fig_2 <- renderPlot({
    
    if (input$ticket_type == "pass") {
      fig2_wide <- mutate(mercer_data, Train = one_way_train_cost_pass, Drive = one_way_drive_cost)
    } else {
      fig2_wide <- mutate(mercer_data, Train = one_way_train_cost_single, Drive = one_way_drive_cost)
    }
    
    med_train_cost <- median(fig2_wide$Train, na.rm = TRUE)
    med_drive_cost <- median(fig2_wide$Drive, na.rm = TRUE)
    
    cost_benchmarks <- tibble(
      line_type = c("Train Median", "Drive Median"),
      val       = c(med_train_cost, med_drive_cost)
    )
    
    fig2_data <- fig2_wide |>
      select(town, Train, Drive) |>
      pivot_longer(
        cols      = c(Train, Drive),
        names_to  = "mode",
        values_to = "cost"
      ) |>
      mutate(
        mode = if_else(mode == "Train", "SEPTA Train + Feeder Drive", "Direct Driving ($0.76/mi)")
      )
    
    ggplot(fig2_data, aes(
      x    = cost,
      y    = reorder(town, -cost),
      fill = mode
    )) +
      geom_col(position = position_dodge(width = 0.8), width = 0.74) +
      geom_text(
        aes(label = sprintf("$%.2f", cost)),
        position = position_dodge(width = 0.8),
        hjust    = -0.15,
        size     = 5.2,
        fontface = "bold"
      ) +
      geom_vline(
        data      = cost_benchmarks,
        aes(xintercept = val, color = line_type),
        linetype  = "dashed",
        linewidth = 0.9
      ) +
      xlim(0, 50) +
      scale_fill_manual(values = c(
        "SEPTA Train + Feeder Drive" = "steelblue",
        "Direct Driving ($0.76/mi)"  = "darkorange"
      )) +
      scale_color_manual(
        values = c(
          "Train Median" = "navy",
          "Drive Median" = "red"
        ),
        labels = c(
          "Train Median" = paste0("Mercer Median Train (", sprintf("$%.2f", med_train_cost), ")"),
          "Drive Median" = paste0("Mercer Median Drive (", sprintf("$%.2f", med_drive_cost), ")")
        )
      ) +
      labs(
        x       = "Estimated One-Way Commute Cost ($ USD)",
        y       = NULL,
        fill    = NULL,
        color   = NULL,
        caption = "Sources: IRS Standard Mileage Rate (2026), SEPTA Fares (2026), OpenStreetMap (2026)"
      ) +
      theme_minimal(base_size = 18) +
      theme(
        legend.position    = "top",
        legend.box         = "vertical",
        legend.text        = element_text(size = 14, face = "bold"),
        axis.text.y        = element_text(size = 16, face = "bold", color = "#111111"),
        axis.text.x        = element_text(size = 14, color = "#222222"),
        axis.title.x       = element_text(size = 16, face = "bold"),
        plot.caption       = element_text(size = 13, color = "#444444"),
        panel.grid.major.y = element_blank()
      )
    
  })
  
  # Figure 3: Spatial Map of Mercer County
  output$fig_3 <- renderPlot({
    
    selected_town <- filter(mercer_map, town == input$pick)
    
    ggplot(mercer_map) +
      geom_sf(aes(fill = total_train_commute_min), color = "white", linewidth = 0.9) +
      geom_sf_text(
        aes(label = short_label),
        size     = 4.6,
        fontface = "bold",
        color    = "#111111"
      ) +
      geom_sf(data = trenton_station, color = "red", size = 5) +
      geom_sf(data = selected_town, fill = NA, color = "red", linewidth = 2.5) +
      scale_fill_gradient(low = "#D6EAF8", high = "#1B4F72") +
      labs(
        fill    = "Train Commute\n(Minutes)",
        caption = "Sources: NJGIN Municipal Boundaries (2026), SEPTA GTFS (2026), OpenStreetMap (2026)"
      ) +
      theme_void(base_size = 18) +
      theme(
        legend.title = element_text(size = 15, face = "bold"),
        legend.text  = element_text(size = 14),
        plot.caption = element_text(size = 13, color = "#444444")
      )
    
  })
  
  # Selected Town Summary Table under Figure 3
  output$town_summary <- renderTable({
    
    mercer_data |>
      filter(town == input$pick) |>
      mutate(
        `Train Time (min)`          = round(total_train_commute_min, 1),
        `Drive Time (min)`          = round(drive_to_philly_min, 1),
        `Monthly Train (Single)`    = sprintf("$%.2f", monthly_train_cost_single),
        `Monthly Train (TrailPass)` = sprintf("$%.2f", monthly_train_cost_pass),
        `Monthly Driving`           = sprintf("$%.2f", monthly_drive_cost)
      ) |>
      select(
        Municipality = town,
        `Train Time (min)`,
        `Drive Time (min)`,
        `Monthly Train (Single)`,
        `Monthly Train (TrailPass)`,
        `Monthly Driving`
      )
    
  })
  
}


# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)