# Diccionario resumido

Los nombres, tipos, nulabilidad y restricciones completos están en el [DDL](../sql/schema/01_schema.sql).

| Tabla | Grano o función |
|---|---|
| RecursoFuente | Una serie o producto fuente. |
| ArchivoFuente | Una incorporación versionada del archivo y su huella binaria. |
| Contaminante | Un código canónico de contaminante. |
| VariableFuente | Un encabezado original por archivo, con sus metadatos documentados. |
| VariableRAMA | Una variable RAMA por archivo y encabezado. |
| RegionICA | Una etiqueta de región por archivo ICA. |
| VariableICA | Un encabezado ICA asociado a una región del mismo archivo. |
| ValorRAMA | Un decimal diario por archivo y variable. |
| FilaICA | Una fila de origen por archivo e identificador; conserva fecha y hora literales. |
| ValorICA | Una posición de fila y variable, con valor decimal o NULL. |
| EdicionGeoestadistica | Una edición de referencia geográfica. |
| CapaGeoestadistica | Una capa por edición, con procedencia de archivo y ruta interna. |
| AreaEstatalEdicion | Un área estatal por edición, ligada a la capa. |
| AreaMunicipalEdicion | Un área municipal por edición y entidad, ligada a la capa. |
