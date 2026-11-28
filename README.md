# Trabajo Final

Repo con el enunciado y los materiales para la entrega final en **Análisis Inteligente de Datos**.

# Servicios médicos y pagos de Medicare

Trabajo Práctico Final de Análisis Inteligente de Datos, [COMPLETAR: universidad y año]. Autora: Luisina Gutierrez.

**¿Cuánto factura y cuánto paga Medicare por cada servicio médico, y cómo varía según la especialidad, el lugar donde se presta el servicio, el estado del proveedor y otras características de los proveedores?**

Aplicación Shiny que explora de forma descriptiva los servicios prestados por profesionales y organizaciones de salud a personas aseguradas por Medicare, el seguro público de salud de Estados Unidos. El trabajo **no** busca detectar fraude: un valor extremo o llamativo no implica que haya una irregularidad.

## Cómo ejecutar la app

Desde una copia local del repositorio, con la raíz como directorio de trabajo:

```r
shiny::runApp()
```
Paquetes necesarios:

```r
install.packages(c(
  "shiny", "bslib", "readr", "dplyr", "tibble", "DT", "leaflet"
))
```

## Contenido de la app

| Pestaña | Qué muestra |
|---|---|
| **Dashboard** | Contadores, gráficos por especialidad, estado y lugar del servicio, histograma y mapa por estado. Se filtra desde el panel lateral o haciendo clic en las barras, los boxplots y el mapa |
| **Información general** | Las etapas del trabajo: selección, limpieza, exploración y comunicación |
| **Datos** | Tabla que se puede filtrar y ordenar |
| **Análisis univariado** | Gráfico y medidas resumen de la variable elegida |
| **Análisis bivariado** | Comparación de una variable numérica entre las categorías de una variable categórica |
| **Correlaciones** | Matriz de correlaciones de Spearman |

El mapa dibuja los 48 estados contiguos y Washington D. C. Alaska, Hawái. 
Nota: territorios no se representan en el mapa, pero sí se cuentan en los contadores, los gráficos y la tabla.

## Estructura del repositorio

```
.
├── app.R                          # Punto de entrada de la app
├── codigo/
│   ├── 02_limpieza.R              # Lectura, limpieza, controles de calidad y variables nuevas
│   ├── funciones.R                # Funciones auxiliares
│   ├── server.R                   # Lógica del servidor
│   └── ui.R                       # Interfaz de usuario
├── documentacion/
│   ├── 01_seleccion.md            # Problema en estudio y datos
│   ├── 02_limpieza.md             # Decisiones de limpieza
│   ├── 03_exploracion.md          # Exploración
│   └── 04_comunicacion.md         # Comunicación
└── data/
    ├── datos_crudos/
    │   └── Healthcare_Providers.csv   # Datos originales, sin modificar
    └── datos_limpios/
        ├── datos_limpios.rds          # Base limpia
        └── controles_calidad.csv      # Resultado de los controles
```

## Datos

El archivo `Healthcare_Providers.csv` tiene 100.000 registros y 27 variables. Cada fila es un servicio (código HCPCS) prestado por un proveedor en un tipo de lugar (consultorio o centro).

El archivo no indica el año de los datos ni cómo se seleccionaron los registros, por lo que no se sabe si representan al total de los servicios de Medicare.

## Fuente de los datos
Base de datos obtenida desde kaggle https://www.kaggle.com/datasets/tamilsel/healthcare-providers-data