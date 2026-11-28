#Variables
vars_num <- c(
  "Cantidad de servicios" = "n_servicios",
  "Beneficiarios de Medicare" = "n_beneficiarios",
  "Monto permitido (USD)" = "monto_permitido",
  "Monto facturado (USD)" = "monto_facturado",
  "Monto pagado por Medicare (USD)" = "monto_pagado",
  "Pago sobre lo facturado (%)" = "pago_pct_facturado"
)

vars_cat <- c(
  "Especialidad" = "especialidad",
  "Estado" = "estado",
  "Lugar del servicio" = "lugar_servicio",
  "Tipo de entidad" = "tipo_entidad",
  "Género del proveedor" = "genero",
  "Servicio de tipo medicamento" = "medicamento",
  "Participa en Medicare" = "participa_medicare",
  "Volumen de servicios" = "volumen_cat"
)


#se aplica una escala log porque hay variables que tiene pocos valores grandes
vars_asimetricas <- setdiff(unname(vars_num), "pago_pct_facturado")

vars_todas <- list("Numéricas" = vars_num, "Categóricas" = vars_cat)

filtros_cat <- c(
  "Especialidad" = "especialidad",
  "Estado" = "estado",
  "Lugar del servicio" = "lugar_servicio",
  "Tipo de entidad" = "tipo_entidad"
)


#Gama de colores para el proyecto
color_principal <- "#1f3a5f"   
color_secundario <- "#4c78a8"  
color_resaltar <- "#dd8a3a"    
tema_app <- function(base_size = 13) {
  theme_minimal(base_size = base_size) +
    theme(
      text = element_text(colour = "#2b3a4a"),
      panel.grid.minor = element_blank()
    )
}


#Definicion de la configuracion de los numeros
# Coma para los decimales y punto para los miles (por ejemplo, 1.234,5)
fmt <- function(x, dec = 1) {
  format(round(x, dec), nsmall = dec, big.mark = ".", decimal.mark = ",",
         trim = TRUE)
}

fmt_n <- function(x) {
  format(x, big.mark = ".", decimal.mark = ",", trim = TRUE)
}
fmt_pct <- function(x, dec = 1) {
  paste0(fmt(x, dec), " %")
}
# Cantidades grandes en millones
fmt_compacto <- function(x) {
  if (x >= 1e6) paste(fmt(x / 1e6, 1), "M") else fmt_n(round(x))
}

ejes_miles <- scales::label_comma(big.mark = ".", decimal.mark = ",",
                                  drop0trailing = TRUE)

etiqueta <- function(var) {
  todas <- c(vars_num, vars_cat)
  names(todas)[todas == var]
}

#seleccion multiple
filtro_multi <- function(col, titulo) {
  selectizeInput(paste0("f_", col), titulo, choices = levels(datos[[col]]),
                 multiple = TRUE, options = list(placeholder = "Todos"))
}

kpi <- function(titulo, id, acento = FALSE) {
  clase <- if (acento) "kpi kpi-acento" else "kpi"
  div(class = clase,
      div(class = "kpi-titulo", titulo),
      div(class = "kpi-valor", textOutput(id, inline = TRUE)))
}


#Categorisa
niveles_top <- function(d, var, n = 10) {
  frecuencias <- sort(table(d[[var]]), decreasing = TRUE)
  names(frecuencias)[seq_len(min(n, length(frecuencias)))]
}



#Graficas
# Barras horizontales con la cantidad de registros de las categorías más frecuentes
grafico_barras_top <- function(d, var, n = 10, base_size = 13) {
  niv <- niveles_top(d, var, n)
  tabla <- data.frame(
    grupo = factor(niv, levels = rev(niv)),
    registros = as.numeric(table(d[[var]])[niv])
  )
  
  ggplot(tabla, aes(x = grupo, y = registros)) +
    geom_col(fill = color_principal, width = 0.7) +
    geom_text(aes(label = fmt_n(registros)), hjust = -0.1, size = 3.6) +
    scale_y_continuous(labels = ejes_miles,
                       expand = expansion(mult = c(0, 0.18))) +
    scale_x_discrete(labels = scales::label_wrap(22)) +
    coord_flip() +
    labs(x = NULL, y = "Registros") +
    tema_app(base_size) +
    theme(panel.grid.major.y = element_blank())
}

#Boxplots
grafico_box <- function(d, cat, num, n = 10, log10 = FALSE, ordenar = FALSE, base_size = 13) {
  niv <- niveles_top(d, cat, n)
  d$grupo <- as.character(d[[cat]])
  d$valor <- d[[num]]
  d <- d[d$grupo %in% niv, ]
  if (ordenar) {
    d$grupo <- reorder(d$grupo, d$valor, FUN = median)
  } else {
    d$grupo <- factor(d$grupo, levels = rev(niv))
  }
  p <- ggplot(d, aes(x = grupo, y = valor)) +
    geom_boxplot(fill = color_resaltar, alpha = 0.85, colour = "#7a4a14", outlier.size = 0.6, outlier.alpha = 0.35) +
    scale_x_discrete(labels = scales::label_wrap(22)) +
    coord_flip() +
    labs(x = NULL, y = etiqueta(num)) +
    tema_app(base_size) +
    theme(panel.grid.major.y = element_blank())
  
  # Escala
  if (log10) {
    p <- p + scale_y_log10(labels = ejes_miles)
  } else {
    p <- p + scale_y_continuous(labels = ejes_miles)
  }
  p
}
grafico_uni <- function(d, var, tipo, log10 = FALSE, bins = 30, n_top = 15) {
  etq <- etiqueta(var)
  
#Variable numerica
  if (var %in% vars_num) {
    d$valor <- d[[var]]
    
    if (tipo == "hist") {
      p <- ggplot(d, aes(x = valor)) +
        geom_histogram(bins = bins, colour = "white", fill = color_secundario) +
        scale_y_continuous(labels = ejes_miles) +
        labs(x = etq, y = "Registros")
      if (log10) {
        p <- p + scale_x_log10(labels = ejes_miles)
      } else {
        p <- p + scale_x_continuous(labels = ejes_miles)
      }
    } else { 
      p <- ggplot(d, aes(x = "", y = valor)) +
        geom_boxplot(fill = color_resaltar, alpha = 0.85, colour = "#7a4a14",
                     width = 0.4, outlier.size = 0.6, outlier.alpha = 0.35) +
        coord_flip() +
        labs(x = NULL, y = etq)
      if (log10) {
        p <- p + scale_y_log10(labels = ejes_miles)
      } else {
        p <- p + scale_y_continuous(labels = ejes_miles)
      }
    }
    return(p + tema_app(14))
  }
  
#Variable categorica
  niv <- niveles_top(d, var, n_top)
  tabla <- data.frame(grupo = niv,
                      registros = as.numeric(table(d[[var]])[niv]))

  if (is.ordered(d[[var]])) niv <- levels(d[[var]])
  tabla$grupo <- factor(tabla$grupo, levels = niv)
  
  if (tipo == "prop") {
    tabla$valor <- tabla$registros / nrow(d)
    tabla$texto <- scales::percent(tabla$valor, accuracy = 0.1)
    escala_y <- scales::percent
    nombre_y <- "Porcentaje"
  } else {
    tabla$valor <- tabla$registros
    tabla$texto <- fmt_n(tabla$registros)
    escala_y <- ejes_miles
    nombre_y <- "Registros"
  }
  
  ggplot(tabla, aes(x = grupo, y = valor)) +
    geom_col(fill = color_principal, width = 0.7) +
    geom_text(aes(label = texto), vjust = -0.4, size = 3.8) +
    scale_y_continuous(labels = escala_y,
                       expand = expansion(mult = c(0, 0.1))) +
    scale_x_discrete(labels = scales::label_wrap(16)) +
    labs(x = etq, y = nombre_y) +
    tema_app(14) +
    theme(panel.grid.major.x = element_blank())
}


#Tablas resumen 
tabla_uni <- function(d, var) {
  if (var %in% vars_num) {
    x <- d[[var]]
    return(data.frame(
      n = length(x),
      Media = round(mean(x), 2),
      Mediana = round(median(x), 2),
      `Desvío` = round(sd(x), 2),
      `Mín.` = round(min(x), 2),
      Q1 = round(unname(quantile(x, 0.25)), 2),
      Q3 = round(unname(quantile(x, 0.75)), 2),
      `Máx.` = round(max(x), 2),
      check.names = FALSE
    ))
  }
  
  tabla <- as.data.frame(table(d[[var]]), stringsAsFactors = FALSE)
  names(tabla) <- c("Categoría", "Registros")
  tabla <- tabla[order(tabla$Registros, decreasing = TRUE), ]
  tabla$`% del total` <- round(100 * tabla$Registros / sum(tabla$Registros), 1)
  tabla
}

# Bivariado
tabla_bi <- function(d, cat, num, n = 10) {
  niv <- niveles_top(d, cat, n)
  d$grupo <- as.character(d[[cat]])
  d$valor <- d[[num]]
  d <- d[d$grupo %in% niv, ]
  
  d |>
    group_by(Categoría = grupo) |>
    summarise(
      Registros = length(valor),
      Media = round(mean(valor), 2),
      Mediana = round(median(valor), 2),
      Q1 = round(unname(quantile(valor, 0.25)), 2),
      Q3 = round(unname(quantile(valor, 0.75)), 2),
      .groups = "drop"
    ) |>
    arrange(desc(Mediana))
}