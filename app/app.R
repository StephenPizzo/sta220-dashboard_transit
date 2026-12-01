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
mercer_map <- select(mercer_map, town, geometry)
mercer_map <- left_join(mercer_map, mercer_data, by = "town")


# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(
  
  titlePanel("Mercer County to Philadelphia Commute Dashboard"),
  p("For: Current or prospective Mercer County residents commuting to Philadelphia."),
  p("The decision: Which Mercer County municipality offers the fastest Philadelphia commute, and how does taking the SEPTA train compare to driving?"),
  
  selectInput(
    inputId = "pick",
    label = "Pick a Municipality to Highlight:",
    choices = mercer_data$town
  ),
  
  h3("Figure 1. Door-to-Door Morning Train Commute by Town"),
  plotOutput(outputId = "fig_1"),
  p("This chart shows total one-way morning commute time using the SEPTA Trenton Line (driving from town center to Trenton Transit Center + 10-minute parking buffer + 51-minute train ride to 30th Street Station). The highlighted bar shows your selected town, and the dashed red line marks the Mercer County median."),
  
  h3("Figure 2. Map of Door-to-Door Train Commute Across Mercer County"),
  plotOutput(outputId = "fig_2"),
  p("This map shows all 12 Mercer County municipalities shaded by their total door-to-door train commute time to Philadelphia (lighter blue = faster commute; darker blue = longer commute), with a red outline around your selected town."),
  
  h3("What this dashboard cannot tell you"),
  p("Driving times come from OpenStreetMap normal road speeds and do not capture peak I-95/I-76 rush-hour congestion, bridge tolls, or Center City parking costs. Additionally, the U.S. Census baseline reflects average commute times to all job destinations (including local Mercer County and NYC jobs), not Philadelphia commuters alone.")
  
)


# The Server (how the figures are made) ----------------------------------------------------------

server <- function(input, output) {
  
  output$fig_1 <- renderPlot({
    
    ggplot(mercer_data, aes(
      x = total_train_commute_min,
      y = reorder(town, -total_train_commute_min),
      fill = town == input$pick
    )) +
      geom_col() +
      geom_text(aes(label = total_train_commute_min), hjust = -0.2) +
      geom_vline(aes(xintercept = mercer_median_train_min), linetype = "dashed", color = "red") +
      xlim(0, 100) +
      labs(
        x = "Total One-Way Train Commute (Minutes)",
        y = "Municipality",
        fill = "Selected Town",
        caption = "Sources: SEPTA GTFS (2026), NJGIN, OpenStreetMap"
      ) +
      theme_minimal()
    
  })
  
  output$fig_2 <- renderPlot({
    
    selected_town <- filter(mercer_map, town == input$pick)
    
    ggplot(mercer_map) +
      geom_sf(aes(fill = total_train_commute_min), color = "white", linewidth = 0.6) +
      geom_sf(data = selected_town, fill = NA, color = "red", linewidth = 1.5) +
      labs(
        fill = "Train Commute (Min)",
        caption = "Sources: NJGIN Municipal Boundaries, SEPTA GTFS (2026), OpenStreetMap"
      ) +
      theme_void()
    
  })
  
}


# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)