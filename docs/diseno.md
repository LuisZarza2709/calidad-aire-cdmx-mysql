# Decisiones de diseño

- **Procedencia.** RecursoFuente identifica una serie y ArchivoFuente identifica cada incorporación. SHA-256 verifica los bytes. Las versiones y el archivo predecesor conservan trazabilidad.
- **Observaciones.** RAMA conserva observaciones diarias por archivo, fecha y variable. ICA separa fila de origen, variable regional y valor. La hora reportada admite 24. Un NULL conserva una posición reportada sin valor.
- **Localización.** Las áreas estatal y municipal referencian capas por edición. Las cinco regiones ICA carecen de delimitación suficiente para vincularlas a alcaldías. El archivo RAMA carece de estaciones y coordenadas.
- **Integridad.** Las claves compuestas mantienen archivo y edición en los vínculos correspondientes. La especialización total y excluyente, la completitud ICA y la procedencia también se revisaron durante la carga.
- **Geometrías.** La edición INEGI 2025 se preservó con las coordenadas proyectadas originales este/norte en EPSG:6372. El diagnóstico de CRS y geometrías se hizo sin reproyección.
