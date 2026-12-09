# Calidad del aire en CDMX · MySQL

Proyecto académico de Administración de Bases de Datos desarrollado en equipo en la Universidad Nacional Autónoma de México (UNAM), FES Acatlán, durante 2026. Integra series RAMA e ICA con una referencia geográfica INEGI para consultar disponibilidad de datos, conservar su procedencia y verificar que un respaldo recupera los registros.

**14 tablas InnoDB · 68 595 registros · 18 claves foráneas · 43 casos de integridad conformes**

## Qué revisar en cinco minutos

1. [Modelo E/R](docs/modelo.svg), [decisiones de diseño](docs/diseno.md) y [diccionario](docs/diccionario.md).
2. [Cinco consultas SQL](sql/queries/representativas.sql) y [comparación de Q04](results/README.md).
3. [Resultados de restauración, integridad y concurrencia](results/README.md).

## Arquitectura y fuentes

RAMA conserva series diarias. ICA conserva filas horarias y posiciones por variable y región. Las capas INEGI se referencian por edición. El catálogo de procedencia registra archivos y versiones. El modelo mantiene NULL, hora 24 y claves geográficas con ceros iniciales. [RAMA](https://datos.cdmx.gob.mx/es/dataset/red-automatica-de-monitoreo-atmosferico) · [ICA](https://www.datos.cdmx.gob.mx/es/dataset/indice-de-calidad-del-aire) · [Marco Geoestadístico](https://www.inegi.org.mx/programas/mg/default.html)

![Modelo entidad-relación](docs/modelo.svg)

Entorno histórico: MySQL 8.0.41 e InnoDB, MySQL Workbench, SQL, Python 3.12.5, MySQL Connector/Python, PowerShell, GeoPandas, pyproj y Shapely. Los extractos de Python seleccionados pueden inspeccionarse localmente sin conectar a una base.

## Ejemplo SQL y rendimiento

Q04 mide disponibilidad de valores por región y variable. En cada grupo, `COUNT(*)` cuenta posiciones y `COUNT(valor_reportado)` cuenta valores presentes. La diferencia conserva los NULL como categoría de disponibilidad.

```sql
COUNT(*) AS posiciones,
COUNT(v.valor_reportado) AS valores_presentes,
COUNT(*) - COUNT(v.valor_reportado) AS valores_nulos
```

Q04-C agrega por archivo y variable antes de incorporar la etiqueta regional. Las versiones devolvieron los mismos 30 grupos. Las cifras corresponden a la misma corrida de laboratorio, con 30 muestras por versión.

| Variante | Mediana | P95 |
|---|---:|---:|
| Q04 original | 258.44 ms | 427.52 ms |
| **Q04-C** | **100.91 ms (−60.95 %)** | 284.58 ms (−33.43 %) |

Se analizaron cinco consultas con EXPLAIN y EXPLAIN ANALYZE. Q01 tuvo un resultado mixto y se mantuvo junto con Q02, Q03 y Q05. [Variantes](sql/optimization/q04_variantes.sql) · [Planes y muestras](results/README.md)

## Validación y recuperación

La carga se concilió por tabla. La batería de integridad cerró con **43 casos conformes**. La restauración local se cotejó por PK con **68 595 filas idénticas y cero huérfanos**. El laboratorio completó **9 927 consultas en 12 corridas**, con tres repeticiones de diez sesiones simultáneas. Las mediciones reflejan ese entorno y esa carga.

## Demostración local

**Verificada el 9 de diciembre de 2026.** En MySQL 8.0.41, sobre un esquema nuevo en una instancia temporal aislada, Q04 y Q04-C devolvieron el mismo grupo: 2 posiciones, 1 valor presente y 1 NULL.

1. Abra MySQL Workbench y conéctese a una instancia local de pruebas MySQL 8.0.41. Use una cuenta autorizada para crear el esquema de demostración.
2. Ejecute [01_schema.sql](sql/schema/01_schema.sql). El esquema `calidad_aire_demo` debe ser nuevo. Si existe, deténgase.
3. Ejecute [02_ica_sintetico.sql](sql/demo/02_ica_sintetico.sql) una sola vez. Q04 y Q04-C deben devolver un grupo con **2 posiciones, 1 valor presente y 1 NULL**. Los datos son inventados. Sirven para ilustrar equivalencia, no para reproducir las latencias históricas.

Los [parámetros históricos](sql/queries/parametros_historicos.json) acompañan las plantillas de consulta con marcadores de Connector/Python. La demostración materializa los de Q04 en SQL para Workbench. Los [extractos de Python](python/) de carga y auditoría son funciones de validación y generación de SELECT, sin configuración de servidor. El diagnóstico completo requiere instalar [las dependencias geográficas](requirements.txt) y colocar, cuando se disponga de ellos, los tres insumos originales en `data/local/` desde la raíz. Ejecutar `python python/diagnostico_fuentes.py --complementario` desde allí. Véase [reproducción y procedencia](docs/reproducibilidad.md).

## Participación individual y créditos

Participé en el diseño relacional y las decisiones sobre estructura y relaciones. Desarrollé y modifiqué consultas SQL, analicé planes de ejecución y ejecuté y validé scripts Python de procesamiento, carga y comprobación. También participé en la administración y las pruebas de respaldo, restauración e integridad.

El diseño, código y resultados forman parte de un trabajo en equipo. Las cifras y comparaciones de este repositorio se atribuyen al proyecto colectivo. [Permisos y atribución pendientes](docs/publicacion.md).

## Estructura

- [sql/](sql/) · Esquema, consultas, optimización y demostración sintética.
- [python/](python/) · Diagnóstico y extractos portables.
- [docs/](docs/) · Modelo, diccionario, decisiones y condiciones de publicación.
- [results/](results/) · Planes, muestras y resúmenes saneados.
