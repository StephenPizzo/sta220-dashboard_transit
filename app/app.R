# app.R
# Mercer County to Philadelphia Commuting Dashboard

library(shiny)
library(tidyverse)
library(sf)


# The Data ---------------------------------------------------------------------------------------

mercer_data  <- read_csv("data/clean_mercer_master.csv", show_col_types = FALSE)
raw_nj_towns <- st_read("data/njgin_municipal_boundaries.geojson", quiet = TRUE)

mercer_map <- filter(raw_nj_towns, COUNTY == "MERCER")
mercer_map <- mutate(mercer_map, town = str_to_title(MUN_LABEL))
mercer_map <- mutate(mercer_map, town = if_else(town == "Trenton", "Trenton City", town))
mercer_map <- mutate(
  mercer_map,
  short_label = case_when(
    town == "Hopewell Borough"   ~ "Hopewell\nBoro",
    town == "Hopewell Township"  ~ "Hopewell Twp",
    town == "Pennington Borough" ~ "Pennington",
    town == "Hightstown Borough" ~ "Hightstown",
    TRUE ~ str_remove(town, " Township| Borough| City")
  )
)
mercer_map <- select(mercer_map, town, short_label, geometry)
mercer_map <- left_join(mercer_map, mercer_data, by = "town")

trenton_station <- tibble(
  name = "Trenton Transit Center",
  lon  = -74.7542,
  lat  = 40.2189
) |>
  st_as_sf(coords = c("lon", "lat"), crs = 4326)


# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(
  
  titlePanel("Mercer County to Philadelphia Commute Dashboard"),
  p("For: Current or prospective Mercer County residents commuting to Philadelphia."),
  p("The decision: Which Mercer County municipality offers the fastest and most affordable Philadelphia commute, and how does taking the SEPTA train compare to driving?"),
  
  h3("Figure 1. Door-to-Door Train vs. Driving Commute Time by Town"),
  selectInput(
    inputId  = "trip_mult",
    label    = "Select Commute View:",
    choices  = c("One-Way Morning Commute (Minutes)" = 1,
                 "Round-Trip Daily Commute (Minutes)" = 2),
    selected = 1
  ),
  plotOutput(outputId = "fig_1"),
  p("This chart compares total door-to-door commute time on the SEPTA Trenton Line (driving from town center to Trenton Transit Center + 10-minute parking buffer + 51-minute train ride to 30th Street Station) against direct driving time under normal road speeds. The dashed red line marks the Mercer County median train commute."),
  
  h3("Figure 2. One-Way Train vs. Driving Commute Cost by Town"),
  selectInput(
    inputId  = "ticket_type",
    label    = "Select SEPTA Fare Option:",
    choices  = c("Single SEPTA Ticket ($11.00/trip + drive to Trenton)" = "single",
                 "Monthly Anywhere TrailPass ($6.38/trip + drive to Trenton)" = "pass"),
    selected = "single"
  ),
  plotOutput(outputId = "fig_2"),
  p("This chart compares the one-way driving cost to Philadelphia (based on the 2026 IRS standard mileage rate of $0.76 per mile) against the total one-way SEPTA train cost (your selected SEPTA fare plus the $0.76/mile local drive to Trenton Transit Center)."),
  
  h3("Figure 3. Map of Door-to-Door Train Commute Across Mercer County"),
  selectInput(
    inputId = "pick",
    label   = "Pick a Municipality to Highlight on the Map:",
    choices = mercer_data$town
  ),
  plotOutput(outputId = "fig_3"),
  p("This map shows all 12 Mercer County municipalities shaded by their total door-to-door train commute time to Philadelphia (lighter blue = faster commute; darker blue = longer commute), with a red outline around your selected town and a red dot marking Trenton Transit Center."),
  
  h3("What this dashboard cannot tell you"),
  p("Driving times come from OpenStreetMap normal road speeds and do not capture peak I-95/I-76 rush-hour congestion, Delaware River bridge tolls ($2.00–$6.00), or Center City Philadelphia garage parking costs ($20–$30/day). Similarly, train costs exclude daily parking fees at Trenton Transit Center, and the U.S. Census baseline reflects average commute times to all job destinations rather than Philadelphia commuters alone.")
  
)


# The Server (how the figures are made) ----------------------------------------------------------

server <- function(input, output) {
  
  output$fig_1 <- renderPlot({
    
    mult       <- as.numeric(input$trip_mult)
    trip_label <- if_else(mult == 1, "One-Way", "Round-Trip")
    
    fig1_data <- mercer_data |>
      mutate(
        Train = round(total_train_commute_min * mult, 1),
        Drive = round(drive_to_philly_min * mult, 1)
      ) |>
      select(town, Train, Drive, mercer_median_train_min) |>
      pivot_longer(
        cols      = c(Train, Drive),
        names_to  = "mode",
        values_to = "minutes"
      ) |>
      mutate(
        mode = if_else(mode == "Train",
                       "SEPTA Train (Door-to-Door)",
                       "Direct Driving")
      )
    
    ggplot(fig1_data, aes(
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
        aes(xintercept = mercer_median_train_min * mult),
        linetype = "dashed",
        color    = "red"
      ) +
      xlim(0, 105 * mult) +
      scale_fill_manual(values = c(
        "SEPTA Train (Door-to-Door)" = "steelblue",
        "Direct Driving"             = "darkorange"
      )) +
      labs(
        x       = paste("Total", trip_label, "Commute Time (Minutes)"),
        y       = "Municipality",
        fill    = "Commute Mode",
        caption = "Sources: SEPTA GTFS (2026), NJGIN, OpenStreetMap"
      ) +
      theme_minimal() +
      theme(legend.position = "top")
    
  })
  
  output$fig_2 <- renderPlot({
    req(input$ticket_type)
    
    if (input$ticket_type == "pass") {
      train_label <- "SEPTA Train ($6.38 Monthly Pass + Feeder Drive)"
      fig2_data <- mercer_data |>
        mutate(Train = one_way_train_cost_pass, Drive = one_way_drive_cost)
    } else {
      train_label <- "SEPTA Train ($11.00 Ticket + Feeder Drive)"
      fig2_data <- mercer_data |>
        mutate(Train = one_way_train_cost_single, Drive = one_way_drive_cost)
    }
    
    fig2_data <- fig2_data |>
      select(town, Train, Drive) |>
      pivot_longer(
        cols      = c(Train, Drive),
        names_to  = "mode",
        values_to = "cost"
      ) |>
      mutate(
        mode = if_else(mode == "Train", train_label, "Direct Driving ($0.76/mi IRS Rate)")
      )
    
    ggplot(fig2_data, aes(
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
      scale_fill_manual(values = setNames(
        c("steelblue", "darkorange"),
        c(train_label, "Direct Driving ($0.76/mi IRS Rate)")
      )) +
      labs(
        x       = "Estimated One-Way Commute Cost ($ USD)",
        y       = "Municipality",
        fill    = "Commute Mode",
        caption = "Sources: IRS Standard Mileage Rate (2026), SEPTA Fares (2026), OpenStreetMap"
      ) +
      theme_minimal() +
      theme(legend.position = "top")
    
  })
  
  output$fig_3 <- renderPlot({
    
    selected_town <- filter(mercer_map, town == input$pick)
    
    ggplot(mercer_map) +
      geom_sf(aes(fill = total_train_commute_min), color = "white", linewidth = 0.7) +
      geom_sf_text(aes(label = short_label), size = 2.6, color = "#111111") +
      geom_sf(data = trenton_station, color = "red", size = 3) +
      geom_sf(data = selected_town, fill = NA, color = "red", linewidth = 1.5) +
      scale_fill_gradient(low = "#D6EAF8", high = "#1B4F72") +
      labs(
        fill    = "Train Commute (Min)",
        caption = "Sources: NJGIN Municipal Boundaries, SEPTA GTFS (2026), OpenStreetMap"
      ) +
      theme_void()
    
  })
  
}


# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)