El script `codigo/02_limpieza.R` lee los datos crudos (`data/datos_crudos/`), los controla, corrige los problemas encontrados, los ordena, agrega algunas variables y guarda la versión limpia en `data/datos_limpios/`.

### Conclusión: los datos necesitaron algunas correcciones

Se detectaron con controles explícitos, que el script ejecuta cada vez y cuyo resultado se guarda en `data/datos_limpios/controles_calidad.csv`.

| Problema | Qué se encontró | Qué se hizo |
|---|---|---|
| **Números leídos como texto** | Las 7 columnas de cantidades y montos traían comas como separador de miles (por ejemplo, "1,234"), en 12.961 celdas. Con esas comas R no puede calcular | Se convirtieron a número, interpretando la coma como separador de miles |
| **Categorías escritas de distintas formas** | Las credenciales aparecen como "M.D.", "MD", "M.D" y "MD " (1.854 grafías distintas) | Se unificaron quitando puntos, espacios y comas, y pasando a mayúscula: quedaron 1.145 grafías en 47.650 registros corregidos |
| **Estados como abreviaturas** | El estado venía como código de dos letras (TX, CA, NY), difícil de leer en los filtros y gráficos, y con códigos especiales (AA, AE, AP) | Se reemplazaron por el nombre completo (Texas, California, New York). Los códigos especiales recibieron un nombre descriptivo, por ejemplo "Fuerzas Armadas (Europa)" |
| **Especialidades en inglés** | Las 90 especialidades venían con su nombre original en inglés | Se tradujeron todas al español. La original se conserva en `provider_type` |
| **Códigos postales dañados** | Perdieron los ceros iniciales: tienen entre 3 y 11 dígitos en 9.065 registros | Se eliminó la columna, porque no se puede reconstruir con certeza y no es necesaria para el análisis |
| **Registros fuera de Estados Unidos** | 6 registros con código de país de Alemania, Japón o Turquía | Se eliminaron al inicio del script, antes de los demás controles. Se conservan los territorios estadounidenses y las fuerzas armadas |
| **Campos vacíos** | Género vacío en 4.254 registros y credencial vacía en 7.209 | Ver la sección siguiente: la mayoría no son datos perdidos, sino campos que no aplican |
| **Registros duplicados** | Filas completamente iguales y filas con el mismo proveedor, servicio y lugar | 0 en ambos casos |
| **Valores imposibles** | Cantidades o montos menores o iguales a 0 | 0 casos |


- **Organizaciones (4.254 registros): no aplica.** Un hospital, un laboratorio o una clínica no es una persona, por lo que no tiene género ni credencial profesional. La fuente los deja en blanco a propósito. No se perdió información: el campo no corresponde a ese tipo de proveedor. Por eso se indicó **"No aplica"**, y no se imputó ni se eliminó nada. Lo mismo vale para el género: todos los vacíos son organizaciones.
- **Personas individuales sin credencial (2.955 registros, el 3 % de las personas): no hay manera de saber por qué.** Puede ser que la tengan y no se informó, o que no tengan una credencial para informar. **Estos casos se conservaron tal como vienen, sin dato**, y no se imputaron ni se eliminaron. Motivos:
    - La credencial es una variable descriptiva y no entra en ningún cálculo de montos ni de pagos, por lo que dejarla sin dato no afecta los resultados principales.
    - Eliminar esos registros haría perder información de pagos que sí está completa. Además, la falta no parece completamente aleatoria: es más frecuente en enfermería (8 %), fisioterapia (10 %) y terapia ocupacional (14 %), y en mujeres (5 %) que en varones (2 %).
    - Imputar corre el riesgo de inventar un título. En una prueba exploratoria, reemplazar el vacío con la credencial más frecuente de cada especialidad acertó en general el 83 % de las veces, pero solo el 21 % en enfermería de práctica avanzada, que es donde más faltan.

### Observaciones que se revisaron y se conservaron

Algunos datos llaman la atención, pero no son errores comprobables. Por eso se **conservaron sin modificar** y se dejaron registrados como observaciones en la tabla de controles:

- **369 registros tienen un pago promedio mayor que el monto permitido**, y **7 tienen un pago mayor que el monto facturado**. Lo habitual es lo contrario, pero la fuente no explica cómo se calculan esos promedios y las diferencias son pocas (0,4 % de los registros).
- **279 registros tienen más de 10.000 servicios.** Son valores extremos, pero posibles: corresponden a proveedores que facturan una enorme cantidad de servicios simples. Por eso la aplicación ofrece escala logarítmica para verlos junto con el resto. Un valor extremo no es por sí solo una señal de irregularidad.
- **31 registros corresponden a proveedores que no participan en Medicare.**
- Cada proveedor aparece en varias filas (89.504 proveedores distintos en 99.994 registros), porque presta varios servicios. Esto es esperable y no es una duplicación.
- **El mapa del tablero dibuja los 48 estados contiguos y Washington D. C.** Alaska, Hawái y los territorios no se dibujan, pero sí se cuentan en los contadores, los gráficos y la tabla.

### Orden y variables nuevas

- Se descartaron las columnas con datos personales o sin valor para el análisis: nombre, apellido, domicilio, ciudad, código postal, inicial del segundo nombre, el índice original y el país (que se usa solo para el filtro). La base conserva 18 de las 27 columnas originales (con nombres más cortos) y suma 3 variables nuevas.
- Las variables de texto se convirtieron en factores, con etiquetas en español. El estado y la especialidad quedan ordenados de más a menos registros.
- Se crearon tres variables. `especialidad` traduce al español las 90 especialidades. Si apareciera una sin traducción, se conserva con su nombre original. La especialidad original se conserva en `provider_type`.
- Las otras dos son:
    - `pago_pct_facturado`: porcentaje del monto facturado que paga Medicare (monto pagado dividido por monto facturado).
    - `volumen_cat`: agrupa la cantidad de servicios en 11 a 20, 21 a 50, 51 a 100, 101 a 500 y más de 500.

La base resultante tiene 99.994 registros (de los 100.000 originales) y 21 columnas.