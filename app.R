library(shiny)
library(bslib)
library(markdown)
library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)
library(DT)
library(scales)

# Mapas
library(sf)
library(leaflet)
library(spData)
library(htmltools)

datos <- readRDS("data/datos_limpios/datos_limpios.rds")

data(us_states)

estados_geo <- spData::us_states |>
  st_transform(4326) |>
  mutate(estado = as.character(NAME), nombre = estado) |>
  select(estado, nombre)

source("codigo/02_limpieza.R", encoding = "UTF-8")
source("codigo/funciones.R", encoding = "UTF-8", local = TRUE)
source("codigo/ui.R", encoding = "UTF-8", local = TRUE)
source("codigo/server.R", encoding = "UTF-8", local = TRUE)

shinyApp(ui, server)