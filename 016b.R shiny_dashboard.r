# Install packages if needed
# install.packages(c("shiny", "shinydashboard", "plotly", "dplyr", "readr"))

library(shiny)
library(shinydashboard)
library(plotly)
library(dplyr)
library(readr)

# --- Load NOAA Global Temp dataset ---
df <- read_csv("https://datahub.io/core/global-temp/r/annual.csv")

# Create Decade variable
df <- df %>%
  mutate(Decade = floor(Year / 10) * 10)

# --- UI ---
ui <- dashboardPage(
  dashboardHeader(title = "🌍 Climate Dashboard"),
  
  # Sidebar with filters
  dashboardSidebar(
    sidebarMenu(
      menuItem("Filters", tabName = "filters", icon = icon("sliders-h")),
      selectInput("source", "Select Source(s):", 
                  choices = unique(df$Source), 
                  selected = unique(df$Source), 
                  multiple = TRUE),
      selectInput("decade", "Select Decade(s):", 
                  choices = sort(unique(df$Decade)), 
                  selected = sort(unique(df$Decade)), 
                  multiple = TRUE),
      menuItem("Trends", tabName = "trends", icon = icon("line-chart")),
      menuItem("Distribution", tabName = "distribution", icon = icon("bar-chart"))
    )
  ),
  
  # Dashboard body
  dashboardBody(
    fluidRow(
      # Stat cards
      valueBoxOutput("mean_val", width = 4),
      valueBoxOutput("min_val", width = 4),
      valueBoxOutput("max_val", width = 4)
    ),
    tabItems(
      # Trends tab
      tabItem(tabName = "trends",
              fluidRow(
                box(width = 12, plotlyOutput("trend_plot", height = "500px"))
              )
      ),
      # Distribution tab
      tabItem(tabName = "distribution",
              fluidRow(
                box(width = 12, plotlyOutput("box_plot", height = "500px"))
              )
      )
    )
  )
)

# --- Server ---
server <- function(input, output) {
  
  # Reactive dataset
  filtered <- reactive({
    df %>%
      filter(Source %in% input$source, Decade %in% input$decade)
  })
  
  # Stat cards
  output$mean_val <- renderValueBox({
    valueBox(
      sprintf("%.3f", mean(filtered()$Mean, na.rm = TRUE)),
      "📊 Mean",
      icon = icon("chart-line"),
      color = "blue"
    )
  })
  output$min_val <- renderValueBox({
    valueBox(
      sprintf("%.3f", min(filtered()$Mean, na.rm = TRUE)),
      "⬇️ Min",
      icon = icon("arrow-down"),
      color = "green"
    )
  })
  output$max_val <- renderValueBox({
    valueBox(
      sprintf("%.3f", max(filtered()$Mean, na.rm = TRUE)),
      "⬆️ Max",
      icon = icon("arrow-up"),
      color = "red"
    )
  })
  
  # Line plot
  output$trend_plot <- renderPlotly({
    plot_ly(filtered(), x = ~Year, y = ~Mean, color = ~Source, 
            type = "scatter", mode = "lines+markers") %>%
      layout(title = "Annual Temperature Anomalies")
  })
  
  # Boxplot
  output$box_plot <- renderPlotly({
    plot_ly(filtered(), x = ~Source, y = ~Mean, color = ~Source,
            type = "box", boxpoints = "all", jitter = 0.4, pointpos = -1.8) %>%
      layout(title = "Distribution of Anomalies by Source")
  })
}

# --- Run App ---
shinyApp(ui, server)
