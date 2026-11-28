library(readr)
library(dplyr)
library(tibble)

ruta_crudos <- "data/datos_crudos/Healthcare_Providers.csv"
dir_salida <- "data/datos_limpios"
dir.create(dir_salida, showWarnings = FALSE, recursive = TRUE)

crudos <- read_csv(ruta_crudos, col_types = cols(.default = col_character()),
                   na = c("", "NA"), progress = FALSE)

# Se conservan solo los registros de Estados Unidos (incluye sus territorios).
# Se filtra al principio para que los controles y los datos usen la misma base.
n_antes_filtro <- nrow(crudos)
crudos <- crudos |>
  filter(`Country Code of the Provider` == "US")
n_fuera_eeuu <- n_antes_filtro - nrow(crudos)

cols_numericas <- c(
  "Number of Services", "Number of Medicare Beneficiaries",
  "Number of Distinct Medicare Beneficiary/Per Day Services",
  "Average Medicare Allowed Amount", "Average Submitted Charge Amount",
  "Average Medicare Payment Amount", "Average Medicare Standardized Amount"
)

n_comas <- sum(vapply(crudos[cols_numericas],
                      \(x) sum(grepl(",", x, fixed = TRUE)), numeric(1)))

credencial_norm <- toupper(gsub("[^A-Za-z0-9]", "", crudos$`Credentials of the Provider`))
credencial_norm[credencial_norm == ""] <- NA
n_credenciales_distintas <- n_distinct(crudos$`Credentials of the Provider`,na.rm = TRUE)
n_credenciales_unificadas <- n_distinct(credencial_norm, na.rm = TRUE)
n_credenciales_cambiadas <- sum( !is.na(crudos$`Credentials of the Provider`) & crudos$`Credentials of the Provider` != credencial_norm,na.rm = TRUE)

cod_postal <- sum(!nchar(crudos$`Zip Code of the Provider`) %in% c(5, 9))

especialidades <- c(
  "Diagnostic Radiology" = "Radiología diagnóstica",
  "Internal Medicine" = "Medicina interna",
  "Family Practice" = "Medicina familiar",
  "Nurse Practitioner" = "Enfermería de práctica avanzada",
  "Cardiology" = "Cardiología",
  "Physician Assistant" = "Asistente médico",
  "Orthopedic Surgery" = "Cirugía ortopédica",
  "Physical Therapist in Private Practice" = "Fisioterapia",
  "Ophthalmology" = "Oftalmología",
  "Emergency Medicine" = "Medicina de emergencias",
  "Anesthesiology" = "Anestesiología",
  "Podiatry" = "Podología",
  "Dermatology" = "Dermatología",
  "Gastroenterology" = "Gastroenterología",
  "Urology" = "Urología",
  "Hematology-Oncology" = "Hematología y oncología",
  "General Surgery" = "Cirugía general",
  "Optometry" = "Optometría",
  "Pathology" = "Patología",
  "Pulmonary Disease" = "Neumonología",
  "Neurology" = "Neurología",
  "Clinical Laboratory" = "Laboratorio clínico",
  "Mass Immunizer Roster Biller" = "Vacunación masiva (facturador)",
  "Certified Registered Nurse Anesthetist (CRNA)" = "Enfermería anestesista certificada",
  "Nephrology" = "Nefrología",
  "Obstetrics & Gynecology" = "Obstetricia y ginecología",
  "Otolaryngology" = "Otorrinolaringología",
  "Psychiatry" = "Psiquiatría",
  "Physical Medicine and Rehabilitation" = "Medicina física y rehabilitación",
  "Radiation Oncology" = "Oncología radioterápica",
  "Interventional Cardiology" = "Cardiología intervencionista",
  "Rheumatology" = "Reumatología",
  "Vascular Surgery" = "Cirugía vascular",
  "Clinical Cardiac Electrophysiology" = "Electrofisiología cardíaca clínica",
  "Medical Oncology" = "Oncología clínica",
  "Endocrinology" = "Endocrinología",
  "Ambulatory Surgical Center" = "Centro de cirugía ambulatoria",
  "Centralized Flu" = "Vacunación antigripal centralizada",
  "Chiropractic" = "Quiropraxia",
  "Neurosurgery" = "Neurocirugía",
  "General Practice" = "Medicina general",
  "Interventional Radiology" = "Radiología intervencionista",
  "Infectious Disease" = "Infectología",
  "Psychologist, Clinical" = "Psicología clínica",
  "Interventional Pain Management" = "Tratamiento intervencionista del dolor",
  "Pain Management" = "Tratamiento del dolor",
  "Ambulance Service Provider" = "Servicio de ambulancia",
  "Hospitalist" = "Medicina hospitalaria",
  "Independent Diagnostic Testing Facility (IDTF)" = "Centro de diagnóstico independiente",
  "Allergy/ Immunology" = "Alergia e inmunología",
  "Licensed Clinical Social Worker" = "Trabajo social clínico",
  "Occupational Therapist in Private Practice" = "Terapia ocupacional",
  "Critical Care (Intensivists)" = "Terapia intensiva",
  "Hand Surgery" = "Cirugía de la mano",
  "Plastic and Reconstructive Surgery" = "Cirugía plástica y reconstructiva",
  "Audiologist" = "Audiología",
  "Geriatric Medicine" = "Geriatría",
  "Thoracic Surgery" = "Cirugía torácica",
  "Cardiac Surgery" = "Cirugía cardíaca",
  "Colorectal Surgery (Proctology)" = "Cirugía colorrectal (proctología)",
  "Sports Medicine" = "Medicina del deporte",
  "Pediatric Medicine" = "Pediatría",
  "Hematology" = "Hematología",
  "Nuclear Medicine" = "Medicina nuclear",
  "Gynecological Oncology" = "Oncología ginecológica",
  "Portable X-Ray Supplier" = "Servicio de radiografía portátil",
  "Hospice and Palliative Care" = "Cuidados paliativos",
  "Certified Clinical Nurse Specialist" = "Enfermería clínica especializada",
  "Surgical Oncology" = "Cirugía oncológica",
  "Anesthesiology Assistant" = "Asistente de anestesiología",
  "Osteopathic Manipulative Medicine" = "Medicina manipulativa osteopática",
  "Registered Dietitian or Nutrition Professional" = "Nutrición y dietética",
  "Undefined Physician type" = "Tipo de médico no definido",
  "All Other Suppliers" = "Otros proveedores (categoría de origen)",
  "Oral Surgery (Dentist only)" = "Cirugía bucal (odontólogos)",
  "Sleep Medicine" = "Medicina del sueño",
  "Speech Language Pathologist" = "Fonoaudiología",
  "Preventive Medicine" = "Medicina preventiva",
  "Maxillofacial Surgery" = "Cirugía maxilofacial",
  "Geriatric Psychiatry" = "Psiquiatría geriátrica",
  "Public Health or Welfare Agency" = "Organismo de salud pública o bienestar",
  "Neuropsychiatry" = "Neuropsiquiatría",
  "Addiction Medicine" = "Medicina de las adicciones",
  "Peripheral Vascular Disease" = "Enfermedad vascular periférica",
  "Clinic or Group Practice" = "Clínica o consultorio grupal",
  "Certified Nurse Midwife" = "Partería certificada",
  "Radiation Therapy Center" = "Centro de radioterapia",
  "Mammography Center" = "Centro de mamografía",
  "Pharmacy" = "Farmacia",
  "Advanced Heart Failure and Transplant Cardiology" = "Cardiología de insuficiencia cardíaca avanzada y trasplante"
)

nombres_estado <- c(
  setNames(state.name, state.abb),
  "DC" = "District of Columbia",
  "PR" = "Puerto Rico",
  "GU" = "Guam",
  "VI" = "Islas Vírgenes de EE. UU.",
  "AS" = "Samoa Americana",
  "MP" = "Islas Marianas del Norte",
  "AA" = "Fuerzas Armadas (Centro y Sudamérica)",
  "AE" = "Fuerzas Armadas (Europa)",
  "AP" = "Fuerzas Armadas (Pacífico)",
  "XX" = "Desconocido",
  "ZZ" = "Fuera de EE. UU."
)

datos <- crudos |>
  transmute(
    npi = `National Provider Identifier`,
    tipo_entidad = factor(`Entity Type of the Provider`,
                          c("I", "O"), c("Individual", "Organización")),
    # Las organizaciones no tienen género: se indica como "No aplica"
    genero = factor(`Gender of the Provider`, c("F", "M"),
                    c("Mujer", "Varón")),
    credencial = credencial_norm,
    provider_type = `Provider Type`,
    # Si apareciera un tipo sin traducción, se conserva el nombre original
    especialidad = coalesce(unname(especialidades[`Provider Type`]),
                            `Provider Type`),
    estado = coalesce(unname(nombres_estado[`State Code of the Provider`]),
                      `State Code of the Provider`),
    participa_medicare = factor(`Medicare Participation Indicator`,
                                c("Y", "N"), c("Sí", "No")),
    lugar_servicio = factor(`Place of Service`, c("O", "F"),
                            c("Consultorio", "Centro o instalación")),
    hcpcs_codigo = `HCPCS Code`,
    hcpcs_descripcion = `HCPCS Description`,
    medicamento = factor(`HCPCS Drug Indicator`, c("N", "Y"),
                         c("No", "Sí")),
    n_servicios = parse_number(`Number of Services`),
    n_beneficiarios = parse_number(`Number of Medicare Beneficiaries`),
    n_servicios_dia = parse_number(
      `Number of Distinct Medicare Beneficiary/Per Day Services`
    ),
    monto_permitido = parse_number(`Average Medicare Allowed Amount`),
    monto_facturado = parse_number(`Average Submitted Charge Amount`),
    monto_pagado = parse_number(`Average Medicare Payment Amount`),
    monto_estandarizado = parse_number(`Average Medicare Standardized Amount`)
  )

datos <- datos |>
  mutate(
    genero = factor(genero, levels = c(levels(genero), "No aplica")),
    genero = replace(genero, is.na(genero), "No aplica"),
    estado = factor(estado, levels = names(sort(table(estado),
                                                decreasing = TRUE))),
    especialidad = factor(especialidad,
                          levels = names(sort(table(especialidad),
                                              decreasing = TRUE)))
  )

# Variables nuevas
datos <- datos |>
  mutate(
    # Qué porcentaje de lo facturado paga Medicare en promedio por servicio
    pago_pct_facturado = 100 * monto_pagado / monto_facturado,
    volumen_cat = cut(
      n_servicios,
      breaks = c(-Inf, 20, 50, 100, 500, Inf),
      labels = c("11 a 20", "21 a 50", "51 a 100", "101 a 500",
                 "Más de 500"),
      ordered_result = TRUE
    )
  )

#Controles
controles <- tribble(
  ~control, ~tipo, ~casos,
  "Celdas numéricas con coma de miles (corregidas)", "Corrección",
  n_comas,
  sprintf("Credenciales con puntos o espacios unificadas (de %s a %s grafías)",
          format(n_credenciales_distintas, big.mark = ".", decimal.mark = ","),
          format(n_credenciales_unificadas, big.mark = ".", decimal.mark = ",")),
  "Corrección", n_credenciales_cambiadas,
  "Códigos postales con ceros iniciales perdidos (se eliminó la columna)",
  "Corrección", cod_postal,
  "Estados con abreviatura reemplazada por el nombre completo",
  "Corrección", sum(crudos$`State Code of the Provider` %in% names(nombres_estado)),
  "Códigos de estado sin nombre asignado (se conservaron como venían)",
  "Control",
  sum(!is.na(crudos$`State Code of the Provider`) &
        !crudos$`State Code of the Provider` %in% names(nombres_estado)),
  "Valores faltantes en variables numéricas", "Control",
  sum(is.na(select(datos, where(is.numeric)))),
  "Filas duplicadas", "Control", sum(duplicated(crudos)),
  "Filas con el mismo proveedor, servicio y lugar", "Control",
  sum(duplicated(select(datos, npi, hcpcs_codigo, lugar_servicio))),
  "Valores menores o iguales a 0 en cantidades y montos", "Control",
  sum(select(datos, n_servicios:monto_estandarizado) <= 0),
  "Género faltante (todas son organizaciones)", "Observación",
  sum(crudos$`Gender of the Provider` %in% NA),
  "Credencial faltante", "Observación", sum(is.na(credencial_norm)),
  "Pago promedio mayor que el monto permitido", "Observación",
  sum(datos$monto_pagado > datos$monto_permitido + 1e-6),
  "Pago promedio mayor que el monto facturado", "Observación",
  sum(datos$monto_pagado > datos$monto_facturado),
  "Registros fuera de Estados Unidos (eliminados)", "Corrección",
  n_fuera_eeuu,
  "Proveedores que no participan en Medicare", "Observación",
  sum(datos$participa_medicare == "No"),
  "Registros con más de 10.000 servicios", "Observación",
  sum(datos$n_servicios > 10000)
)

#---

saveRDS(datos, file.path(dir_salida, "datos_limpios.rds"))
write_csv(controles, file.path(dir_salida, "controles_calidad.csv"))

if (isTRUE(getOption("mostrar_controles", TRUE))) {
  cat("Filas:", nrow(datos), "- Columnas:", ncol(datos), "\n")
  print(controles, n = Inf)
}