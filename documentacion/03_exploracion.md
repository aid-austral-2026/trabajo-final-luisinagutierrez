La exploración se hace de forma interactiva en las pestañas de la aplicación. En el *Dashboard* se puede filtrar y hacer clic en los gráficos para ver los resultados en conjunto; en *Análisis univariado* y *Análisis bivariado* se pueden elegir las variables, y la pestaña *Correlaciones* resume la relación entre las variables numéricas. Esta sección resume lo que muestran.

### Medidas descriptivas

Cada registro es un servicio de un proveedor, y los montos son promedios por servicio en dólares.

| Variable | Media | Mediana | Desvío | Mín. | Máx. |
|---|---|---|---|---|---|
| Cantidad de servicios | 239,7 | 43,0 | 2.493,2 | 11 | 282.739 |
| Beneficiarios de Medicare | 89,8 | 32,0 | 1.109,6 | 11 | 190.306 |
| Monto permitido | 101,43 | 65,10 | 257,24 | 0,01 | 20.494,00 |
| Monto facturado | 354,55 | 146,00 | 1.062,61 | 0,01 | 62.694,00 |
| Monto pagado por Medicare | 77,36 | 47,02 | 199,72 | 0,01 | 16.067,30 |
| Pago sobre lo facturado (%) | 33,7 | 29,5 | 20,4 | 0,04 | 113,2 |

Todas las cantidades y los montos tienen distribuciones muy asimétricas a la derecha: la media supera ampliamente a la mediana y el máximo es cientos de veces mayor. Por ejemplo, la mitad de los registros tiene 43 servicios o menos, pero el 1 % más grande supera los 2.200. Por eso conviene mirar medianas y usar la escala logarítmica en los gráficos.

En cuanto a las categorías, el 95,7 % de los registros corresponde a personas individuales y el 4,3 % a organizaciones. Entre las personas hay más varones (66,6 % del total) que mujeres (29,1 %). El 61,6 % de los servicios se presta en consultorio y el 38,4 % en un centro o instalación. Solo el 6,2 % son medicamentos. Las especialidades más frecuentes son radiología diagnóstica (12,5 %), medicina interna (11,4 %) y medicina familiar (9,8 %), y las diez principales juntas reúnen el 58,5 % de los registros. Los estados con más registros son California (7,8 %), Florida (7,3 %), Texas (6,9 %) y Nueva York (6,4 %).

### Principales patrones

**Medicare paga solo una fracción de lo que se factura.** Los proveedores facturan en mediana USD 146 por servicio y Medicare paga USD 47. Ponderando por la cantidad de servicios, el pago medio es de USD 35,82 por servicio frente a un cargo medio de USD 136,81: Medicare paga el 26,2 % del cargo. En prácticamente todos los registros (99,99 %) el pago es menor que el cargo.

**La especialidad marca diferencias en el monto** (pestañas *Dashboard* y *Análisis bivariado*). La medicina de emergencias tiene la mediana de pago más alta (USD 79,9), seguida de oftalmología (57,4) y cardiología (53,6). En el otro extremo están fisioterapia (21,9) y radiología diagnóstica (27,7). La proporción del cargo que paga Medicare también cambia mucho: es de solo el 14,2 % en medicina de emergencias, frente a cerca del 35 % en medicina interna, medicina familiar, oftalmología y fisioterapia.

**El lugar del servicio importa.** En centros o instalaciones los montos son mayores (mediana de pago USD 58,9 y de cargo USD 235) que en consultorios (USD 38,1 y USD 105), pero Medicare cubre una proporción menor del cargo (20,3 % contra 31,5 %). Los consultorios, en cambio, concentran más servicios por registro (mediana de 51 contra 34).

**Los medicamentos son más baratos y se pagan mejor.** La mediana de pago es de USD 18,3 para los medicamentos y de USD 48,5 para el resto, pero Medicare cubre el 41,4 % del cargo en los medicamentos frente al 25,2 % en los demás servicios.

**Las organizaciones tienen montos menores y más servicios.** Las organizaciones (4,3 % de los registros) tienen una mediana de pago de USD 27,0 contra USD 47,6 de las personas individuales, y una mediana de 57 servicios contra 42.

**A más servicios, menor monto por servicio.** La mediana de pago baja de USD 53,4 en los registros con 11 a 20 servicios a USD 24,5 en los de más de 500, aunque la proporción del cargo que se paga sube (mediana de 26,6 % a 34,2 %).

**Entre estados hay diferencias moderadas.** Entre los estados con al menos 2.000 registros, la mediana del pago por servicio va de USD 36,5 en Tennessee a USD 54,1 en California. Michigan es el estado donde Medicare paga la mayor proporción del cargo (mediana de 36,0 %) y Georgia el que paga la menor (25,8 %).

**Correlaciones** (pestaña *Correlaciones*, de Spearman). El monto pagado casi coincide con el monto permitido (0,99) y se relaciona con el monto facturado (0,87). La cantidad de servicios y la de beneficiarios también se mueven juntas (0,89). Las cantidades casi no se relacionan con los montos (entre −0,17 y −0,03). Cuanto mayor es el monto facturado, menor es la proporción que paga Medicare (−0,34).

### Aspectos a tener en cuenta

- Cada registro es un servicio de un proveedor y no una persona atendida. Los montos son promedios por servicio, y los registros con muchos servicios pesan más en el total. Por eso los contadores del dashboard ponderan por la cantidad de servicios.
- Los datos son un extracto de 100.000 registros de origen y año no indicados, por lo que los resultados describen esta base y no necesariamente a todo Medicare.
- Pocos registros concentran valores enormes. Las medianas y la escala logarítmica evitan que esos valores distorsionen la lectura.
- La diferencia entre especialidades puede reflejar los tipos de servicio que presta cada una (por ejemplo, estudios o consultas) y no una diferencia de pago por la misma prestación. Son asociaciones y no efectos causales.
