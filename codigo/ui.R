ui <- page_navbar(
  title = "Servicios médicos y pagos de Medicare",
  theme = bs_theme(version = 5, bootswatch = "flatly",
                   primary = "#1f3a5f", secondary = "#6c7a89"),
  fillable = FALSE,
  header = tags$style(HTML("
    .kpi { background: #fff; border: 1px solid #dde3ea;
           border-left: 4px solid #1f3a5f; border-radius: 6px;
           padding: 12px 16px; height: 100%; }
    .kpi-acento { border-left-color: #dd8a3a; }
    .kpi-titulo { font-size: .75rem; text-transform: uppercase;
                  letter-spacing: .05em; color: #6c7a89; }
    .kpi-valor { font-size: 1.7rem; font-weight: 600; color: #1f3a5f;
                 line-height: 1.25; }
    .clic-plot img { cursor: pointer; }
    nav.navbar { --bslib-navbar-inverse-bg: #1f3a5f;
                 --bslib-navbar-default-bg: #1f3a5f; }
    nav.navbar .nav > li.active > a, nav.navbar .nav-link.active {
      color: #ffffff !important; font-weight: 600;
      border-bottom: 2px solid #dd8a3a !important; }
  ")),
  
  #dashboard
  nav_panel(
    "Dashboard",
    layout_sidebar(
      fillable = FALSE,
      sidebar = sidebar(
        width = 300,
        h5("Filtros"),
        filtro_multi("especialidad", "Especialidad"),
        filtro_multi("estado", "Estado"),
        filtro_multi("lugar_servicio", "Lugar del servicio"),
        filtro_multi("tipo_entidad", "Tipo de entidad"),
        actionButton("dash_reset", "Limpiar filtros",
                     icon = icon("rotate-left"),
                     class = "btn-outline-secondary w-100"),
        p(class = "text-muted small mt-3",
          "También se filtra haciendo clic en las barras, en los boxplots",
          "y en el mapa.",
          "Un nuevo clic sobre la misma categoría quita el filtro.")
      ),
      
      # Contadores
      layout_columns(
        col_widths = c(2, 2, 2, 2, 2, 2),
        fill = FALSE,
        kpi("Registros", "kpi_n"),
        kpi("Proveedores", "kpi_prov"),
        kpi("Servicios", "kpi_serv"),
        kpi("Pago medio por servicio (USD)", "kpi_pago", acento = TRUE),
        kpi("Cargo medio por servicio (USD)", "kpi_cargo", acento = TRUE),
        kpi("% del cargo que paga Medicare", "kpi_pct", acento = TRUE)
      ),
      
      # Graficso
      layout_columns(
        col_widths = c(6, 6),
        card(card_header("Registros por especialidad"),
             div(class = "clic-plot",
                 plotOutput("dash_esp", height = 330,
                            click = "dash_esp_click"))),
        card(card_header("Monto pagado por Medicare según especialidad"),
             div(class = "clic-plot",
                 plotOutput("dash_box_esp", height = 330,
                            click = "dash_box_esp_click")))
      ),
      
      
      # Estado y lugar del servicio
      layout_columns(
        col_widths = c(6, 6),
        card(card_header("Registros por estado (los 10 principales)"),
             div(class = "clic-plot",
                 plotOutput("dash_estado", height = 330,
                            click = "dash_estado_click"))),
        card(card_header("Monto pagado según lugar del servicio"),
             div(class = "clic-plot",
                 plotOutput("dash_box_lugar", height = 330,
                            click = "dash_box_lugar_click")))
      ),
      
      # Histograma
      card(
        card_header(
          class = "d-flex justify-content-between align-items-center clic-plot",
          "Distribución de:",
          selectInput("dash_var", NULL, width = "280px",
                      choices = vars_num, selected = "monto_pagado")
        ),
        plotOutput("dash_hist", height = 350)
      ),
      
      # Mapa
      card(
        card_header(
          class = "d-flex justify-content-between align-items-center",
          "Mapa por estado (clic para filtrar)",
          selectInput("mapa_var", NULL, width = "280px",
                      choices = c("Cantidad de registros" = "registros",
                                  "Pago medio por servicio (USD)" = "pago",
                                  "% del cargo que paga Medicare" = "pct"))
        ),
        leafletOutput("mapa", height = 450)
      )
    )
  ),
  
  #Etapas 
  nav_panel(
    "Información general",
    navset_card_pill(
      nav_panel("1. Selección",
                includeMarkdown("documentacion/01_seleccion.md")),
      nav_panel("2. Limpieza",
                includeMarkdown("documentacion/02_limpieza.md")),
      nav_panel("3. Exploración",
                includeMarkdown("documentacion/03_exploracion.md")),
      nav_panel("4. Comunicación",
                includeMarkdown("documentacion/04_comunicacion.md"))
    )
  ),
  
  #--
  nav_panel(
    "Datos",
    card(
      card_header("Tabla de datos (se puede filtrar y ordenar)"),
      DTOutput("tabla_datos")
    )
  ),
  
  #univariado
  nav_panel(
    "Análisis univariado",
    layout_sidebar(
      sidebar = sidebar(
        width = 300,
        selectInput("uni_var", "Variable:", choices = vars_todas,
                    selected = "monto_pagado"),
        uiOutput("uni_opciones")
      ),
      card(card_header(textOutput("uni_titulo")),
           plotOutput("graf_uni", height = 430)),
      card(card_header("Medidas resumen"), DTOutput("tabla_uni"))
    )
  ),
  
  #bivariado
  nav_panel(
    "Análisis bivariado",
    layout_sidebar(
      sidebar = sidebar(
        width = 300,
        selectInput("bi_cat", "Variable categórica:", choices = vars_cat,
                    selected = "especialidad"),
        selectInput("bi_num", "Variable numérica:", choices = vars_num,
                    selected = "monto_pagado"),
        sliderInput("bi_n", "Cantidad de categorías a mostrar:",
                    min = 2, max = 15, value = 10, step = 1),
        checkboxInput("bi_orden", "Ordenar por mediana", value = TRUE),
        uiOutput("bi_log")
      ),
      card(card_header(textOutput("bi_titulo")),
           plotOutput("graf_bi", height = 480)),
      card(card_header("Resumen por categoría"), DTOutput("tabla_bi"))
    )
  ),
  
  #--
  nav_panel(
    "Correlaciones",
    card(
      card_header("Matriz de correlaciones de Spearman"),
      plotOutput("graf_cor", height = 520),
      p(class = "text-muted small",
        "Se usa la correlación de Spearman (basada en rangos) porque las",
        "cantidades y los montos son muy asimétricos.")
    )
  ),
  
  nav_spacer(),
  nav_item(tags$span(class = "navbar-text small",
                     "TPF - Análisis Inteligente de Datos - Luisina Gutierrez"))
)