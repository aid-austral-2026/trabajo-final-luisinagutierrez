### Cómo se comunican los resultados

Los resultados se presentan en esta aplicación **Shiny**. La comunicación se apoya en tres decisiones:

- **Resumen simultáneo y navegable:** la pestaña *Dashboard* reúne en una sola pantalla seis contadores (registros, proveedores, servicios, pago medio por servicio, cargo medio por servicio y porcentaje del cargo que paga Medicare) y cinco gráficos: barras, un histograma y boxplots. Hay solo cuatro filtros a la izquierda y también se puede hacer clic en las barras y en los boxplots para ir acotando la selección. Los contadores y los gráficos se actualizan juntos, de lo general a lo específico.
- **Interactividad:** las pestañas de análisis univariado y bivariado permiten elegir las variables. El análisis univariado muestra barras, histograma o boxplot según el tipo de variable, y el bivariado compara una variable numérica entre las categorías de otra mediante boxplots. En ambos se puede usar escala logarítmica, necesaria porque los montos son muy asimétricos.
- **Reproducibilidad y transparencia:** el código está separado en scripts (`01_limpieza.R`, `funciones.R`, `ui.R`, `server.R`), la base limpia se genera automáticamente a partir de los datos crudos si todavía no existe, y la fuente, los controles de calidad y las limitaciones del análisis están documentados en esta sección.

### Conclusiones

En esta base, Medicare paga en promedio alrededor de la cuarta parte de lo que los proveedores facturan por servicio (26,2 %), y esa proporción baja cuanto mayor es el cargo. Los montos y la proporción pagada dependen sobre todo del **tipo de servicio y del lugar donde se presta**: la medicina de emergencias y los servicios en centros o instalaciones tienen los montos más altos pero la menor cobertura del cargo, mientras que los medicamentos y las especialidades como medicina interna, medicina familiar y fisioterapia tienen montos más bajos y mayor proporción pagada. Entre estados las diferencias son moderadas.

Estas conclusiones deben leerse con cautela: los registros son servicios y no personas, los montos son promedios por servicio, los datos son observaciones, por lo que describen asociaciones y no efectos causales.
