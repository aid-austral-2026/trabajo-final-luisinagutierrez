### Problema en estudio

Medicare es el seguro público de salud de Estados Unidos. Cuando un profesional o una organización de salud presta un servicio a una persona asegurada, factura un cargo y Medicare paga un monto que suele ser bastante menor. Entender cuánto se factura, cuánto se paga y cómo cambia esa relación permite describir cómo funciona el sistema de pagos.

La pregunta que guía este trabajo es: **¿cuánto factura y cuánto paga Medicare por cada servicio médico, y cómo varía según la especialidad, el lugar donde se presta el servicio, el estado donde está el proveedor y otras características de los proveedores?**

Una aclaración sobre el alcance: la descripción con la que circula esta base propone usarla para detectar anomalías vinculadas al fraude en salud. Este trabajo **no** tiene ese objetivo. Es una exploración descriptiva, y un valor extremo o llamativo no implica que haya una irregularidad.

### Fuente de los datos

La estructura de la base (identificador de cada proveedor, códigos de servicio HCPCS y montos promedio por servicio) corresponde a los datos públicos *Medicare Provider Utilization and Payment Data: Physician and Other Supplier*, que publican los Centros de Servicios de Medicare y Medicaid de Estados Unidos (CMS).

El archivo usado (`Healthcare_Providers.csv`, en `data/crudos/`) contiene 100.000 registros. Para este trabajo se conservan los 99.994 cuyo código de país es Estados Unidos (`US`), que incluye sus territorios y las fuerzas armadas; se excluyen 6 registros de Alemania, Japón y Turquía. El archivo no indica el año de los datos ni cómo se seleccionaron esos registros, por lo que no se sabe si representan al total de los servicios de Medicare.

La documentación que acompaña a la base define cada variable, pero describe algunas con otros nombres que los del archivo, y no define el *monto estandarizado*. Por eso, donde la definición no está disponible, no se le asigna una interepretación propia.

### Tipo de información disponible

Cada fila es un servicio (código HCPCS) prestado por un proveedor en un tipo de lugar (consultorio o centro). Hay 27 variables originales, que se pueden agrupar de la siguiente manera:

- **Proveedor:** identificador (NPI), nombre, domicilio, tipo (persona individual u organización), género, credenciales, especialidad, estado y si participa en Medicare.
- **Servicio:** código y descripción del servicio, lugar donde se presta (consultorio o centro) e indicador de si el servicio es un medicamento.
- **Cantidades:** cantidad de servicios, cantidad de beneficiarios de Medicare y cantidad de servicios por beneficiario y día.
- **Montos (en dólares, promedio por servicio):** monto permitido por Medicare, monto facturado por el proveedor, monto pagado por Medicare y monto estandarizado.

### Cómo leer las variables

En base a la explicación de la base de datos se obtiene:

- **Monto pagado:** es lo que Medicare paga *después* de descontar el deducible y el coseguro. Por eso suele ser menor que el monto permitido, que es el máximo que Medicare reconoce por el servicio.
- **Monto facturado:** es lo que el proveedor cobra o presenta por el servicio. No es lo que se termina pagando.
- **Cantidad de servicios:** la unidad con que se cuenta puede variar de un servicio a otro (una consulta, una sesión, una dosis). Por eso se compara con cuidado y los promedios se ponderan por esta cantidad.
- **Lugar del servicio:** "centro o instalación" es un hospital u otro centro; "consultorio" es lo que la fuente llama *non-facility*, que en general es un consultorio, pero puede incluir otros tipos de lugar.
- **Género y credenciales:** para las organizaciones la fuente los deja en blanco, porque solo se registran para personas individuales.
- **Estado:** viene como abreviatura postal (50 estados y Washington D. C.). Se usan además códigos para territorios (Puerto Rico, Guam, etc.), fuerzas armadas, desconocido y proveedores fuera de Estados Unidos (estos últimos se excluyen con el filtro por país).
- **Indicador de medicamento:** señala si el código del servicio figura en la lista de precios de medicamentos de la Parte B de Medicare.