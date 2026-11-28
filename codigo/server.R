server <- function(input, output, session) {
  datos_dash <- reactive({
    d <- datos
    for (col in filtros_cat) {
      elegidas <- input[[paste0("f_", col)]]
      if (length(elegidas) > 0) d <- d[d[[col]] %in% elegidas, ]
    }
    d
  })
  
  
  # Un clic en una barra, en un boxplot o en el mapa agrega esa categoría al filtro de su variable; si ya estaba elegida, la quita
  alternar_filtro <- function(col, valor) {
    id <- paste0("f_", col)
    actual <- input[[id]]
    nuevo <- if (valor %in% actual) setdiff(actual, valor) else
      c(actual, valor)
    updateSelectizeInput(session, id, selected = nuevo)
  }
  
  # Categoria clicada. Los graficos son horizontales y la primera categoría queda arriba, por eso las posiciones se cuentan desde abajo (rev).
  clic_a_nivel <- function(clic, niveles) {
    i <- round(clic$y)
    if (length(i) == 0 || is.na(i) || i < 1 || i > length(niveles)) {
      return(NULL)
    }
    rev(niveles)[i]
  }
  
  # Registra un clic sobre un gráfico: `n` es la cantidad de categorías que muestra ese gráfico
  observar_clic <- function(id_clic, col, n) {
    observeEvent(input[[id_clic]], {
      d <- datos_dash()
      req(nrow(d) > 0)
      v <- clic_a_nivel(input[[id_clic]], niveles_top(d, col, n))
      if (!is.null(v)) alternar_filtro(col, v)
    })
  }
  observar_clic("dash_esp_click", "especialidad", 10)
  observar_clic("dash_box_esp_click", "especialidad", 10)
  observar_clic("dash_estado_click", "estado", 10)
  observar_clic("dash_box_lugar_click", "lugar_servicio", 2)
  
  #--  
  observeEvent(input$dash_reset, {
    for (col in filtros_cat) {
      updateSelectizeInput(session, paste0("f_", col),
                           selected = character(0))
    }
  })
  
  output$kpi_n <- renderText(fmt_n(nrow(datos_dash())))
  output$kpi_prov <- renderText(fmt_n(n_distinct(datos_dash()$npi)))
  output$kpi_serv <- renderText({
    fmt_compacto(sum(datos_dash()$n_servicios))
  })
  output$kpi_pago <- renderText({
    d <- datos_dash()
    if (nrow(d) == 0) return("-")
    fmt(weighted.mean(d$monto_pagado, d$n_servicios), 2)
  })
  output$kpi_cargo <- renderText({
    d <- datos_dash()
    if (nrow(d) == 0) return("-")
    fmt(weighted.mean(d$monto_facturado, d$n_servicios), 2)
  })
  output$kpi_pct <- renderText({
    d <- datos_dash()
    if (nrow(d) == 0) return("-")
    fmt_pct(100 * sum(d$monto_pagado * d$n_servicios) /
              sum(d$monto_facturado * d$n_servicios))
  })
  
  
  # Gráficso
  output$dash_esp <- renderPlot({
    d <- datos_dash()
    req(nrow(d) > 0)
    grafico_barras_top(d, "especialidad", 10)
  })
  
  output$dash_box_esp <- renderPlot({
    d <- datos_dash()
    req(nrow(d) > 0)
    grafico_box(d, "especialidad", "monto_pagado", n = 10, log10 = TRUE)
  })
  
  output$dash_hist <- renderPlot({
    d <- datos_dash()
    req(nrow(d) > 1, input$dash_var)
    grafico_uni(d, input$dash_var, "hist",
                log10 = input$dash_var %in% vars_asimetricas, bins = 30)
  })
  
  output$dash_estado <- renderPlot({
    d <- datos_dash()
    req(nrow(d) > 0)
    grafico_barras_top(d, "estado", 10)
  })
  output$dash_box_lugar <- renderPlot({
    d <- datos_dash()
    req(nrow(d) > 0)
    grafico_box(d, "lugar_servicio", "monto_pagado", n = 2, log10 = TRUE)
  })
  
  #mapa
  datos_mapa <- reactive({
    d <- datos
    for (col in setdiff(filtros_cat, "estado")) {
      elegidas <- input[[paste0("f_", col)]]
      if (length(elegidas) > 0) d <- d[d[[col]] %in% elegidas, ]
    }
    d
  })
  
  resumen_estado <- reactive({
    datos_mapa() |>
      group_by(estado) |>
      summarise(
        registros = n(),
        pago = weighted.mean(monto_pagado, n_servicios),
        pct  = 100 * sum(monto_pagado * n_servicios) /
          sum(monto_facturado * n_servicios),
        .groups = "drop"
      )
  })
  output$mapa <- renderLeaflet({
    req(input$mapa_var)
    
    resumen <- resumen_estado() |>
      mutate(estado = as.character(estado))
    geo <- left_join(estados_geo, resumen, by = "estado")
    
    valores <- geo[[input$mapa_var]]
    valores[!is.finite(valores)] <- NA
    sel <- geo$estado %in% input$f_estado
    
    nombre_var <- c(registros = "Registros",
                    pago = "Pago medio (USD)",
                    pct = "% pagado")[[input$mapa_var]]
    
    dominio <- if (all(is.na(valores))) c(0, 1) else valores
    paleta <- colorNumeric("Blues", domain = dominio, na.color = "#e5e5e5")
    
    textos <- paste0(
      "<b>Estado:</b> ", geo$nombre,
      "<br><b>", nombre_var, ":</b> ",
      ifelse(is.na(valores), "sin datos",
             format(round(valores, 1), big.mark = ".", decimal.mark = ",",
                    trim = TRUE))
    )
    
    mapa <- leaflet(geo, options = leafletOptions(minZoom = 3)) |>
      setView(lng = -96, lat = 38, zoom = 4) |>
      addPolygons(
        layerId = geo$estado,
        fillColor = paleta(valores),
        fillOpacity = 0.85,
        color = ifelse(sel, "#dd8a3a", "white"),
        weight = ifelse(sel, 3, 1),
        label = lapply(textos, HTML),
        highlightOptions = highlightOptions(weight = 3, color = "#1f3a5f",
                                            bringToFront = TRUE))
    
    if (!all(is.na(valores))) {
      mapa <- mapa |>
        addLegend("bottomright", pal = paleta, values = valores,
                  title = nombre_var, na.label = "Sin datos")
    }
    mapa
  })
  observeEvent(input$mapa_shape_click, {
    alternar_filtro("estado", input$mapa_shape_click$id)
  })
  
  # tabla
  output$tabla_datos <- renderDT({
    datatable(datos, filter = "top", rownames = FALSE,
              options = list(pageLength = 10, scrollX = TRUE))
  })
  
  
  #univariado
  output$uni_opciones <- renderUI({
    if (input$uni_var %in% vars_num) {
      tagList(
        radioButtons("uni_tipo", "Gráfico:",
                     choices = c("Histograma" = "hist", "Boxplot" = "box")),
        checkboxInput("uni_log", "Escala logarítmica",
                      value = input$uni_var %in% vars_asimetricas),
        conditionalPanel(
          "input.uni_tipo == 'hist'",
          sliderInput("uni_bins", "Cantidad de intervalos:",
                      min = 5, max = 60, value = 30, step = 1)
        )
      )
    } else {
      radioButtons("uni_tipo", "Mostrar:",
                   choices = c("Cantidad" = "n", "Porcentaje" = "prop"))
    }
  })
  
  uni_tipo <- reactive({
    tipo <- input$uni_tipo
    validas <- if (input$uni_var %in% vars_num) c("hist", "box") else
      c("n", "prop")
    if (is.null(tipo) || !tipo %in% validas) validas[1] else tipo
  })
  
  output$uni_titulo <- renderText({
    nombre <- etiqueta(input$uni_var)
    tipo <- if (input$uni_var %in% vars_num) {
      if (uni_tipo() == "hist") "Histograma" else "Boxplot"
    } else {
      "Gráfico de barras"
    }
    paste0(tipo, ": ", nombre)
  })
  
  output$graf_uni <- renderPlot({
    grafico_uni(datos, input$uni_var, uni_tipo(),
                log10 = isTRUE(input$uni_log),
                bins = if (is.null(input$uni_bins)) 30 else input$uni_bins)
  })
  
  output$tabla_uni <- renderDT({
    datatable(tabla_uni(datos, input$uni_var), rownames = FALSE,
              options = list(dom = "tp", pageLength = 15))
  })
  #bivariaod
  output$bi_log <- renderUI({
    checkboxInput("bi_log", "Escala logarítmica",
                  value = input$bi_num %in% vars_asimetricas)
  })
  output$bi_titulo <- renderText({
    paste0("Boxplot: ", etiqueta(input$bi_num), " según ",
           tolower(etiqueta(input$bi_cat)))
  })
  
  output$graf_bi <- renderPlot({
    grafico_box(datos, input$bi_cat, input$bi_num, n = input$bi_n,
                log10 = isTRUE(input$bi_log), ordenar = input$bi_orden,
                base_size = 14)
  })
  
  output$tabla_bi <- renderDT({
    datatable(tabla_bi(datos, input$bi_cat, input$bi_num, input$bi_n),
              rownames = FALSE, options = list(dom = "t", pageLength = 15))
  })
  
  #matriz de correlaciones
  output$graf_cor <- renderPlot({
    matriz <- cor(select(datos, all_of(unname(vars_num))),
                  method = "spearman")
    colnames(matriz) <- rownames(matriz) <- names(vars_num)
    as.data.frame(matriz) |>
      tibble::rownames_to_column("v1") |>
      pivot_longer(-v1, names_to = "v2", values_to = "r") |>
      mutate(v1 = factor(v1, levels = names(vars_num)),
             v2 = factor(v2, levels = rev(names(vars_num)))) |>
      ggplot(aes(v1, v2, fill = r)) +
      geom_tile(colour = "white") +
      geom_text(aes(label = sprintf("%.2f", r), colour = abs(r) > 0.7),
                size = 4, show.legend = FALSE) +
      scale_colour_manual(values = c("TRUE" = "white", "FALSE" = "#2b3a4a")) +
      scale_fill_gradient2(low = "#b5651d", mid = "white", high = "#1f3a5f",
                           limits = c(-1, 1)) +
      scale_x_discrete(labels = scales::label_wrap(14)) +
      scale_y_discrete(labels = scales::label_wrap(22)) +
      labs(x = NULL, y = NULL, fill = "r") +
      tema_app(12) +
      theme(panel.grid = element_blank())
  })
}