# Evidencia histórica saneada

| Verificación | Resultado |
|---|---|
| Diseño y carga | 14 tablas InnoDB, 18 FK, 68 595 registros. |
| Pruebas funcionales | 43 casos conformes: 3 positivos y 40 rechazos esperados. |
| Restauración auditada | 68 595 filas idénticas por clave y atributos, cero faltantes, adicionales, modificadas y huérfanas. |
| Q04 original vs. Q04-C | Mediana 258.44 → 100.91 ms; P95 427.52 → 284.58 ms. |
| Concurrencia | 12 corridas, 9 927 consultas completadas en ventana. Tres repeticiones de 10 conexiones simultáneas durante 30 s. |

Los CSV conservan solo columnas necesarias de las corridas originales. El experimento Q04 incluyó cinco calentamientos por versión excluidos de las 30 muestras medidas por versión. Las cuatro variantes devolvieron los mismos 30 grupos. Se conserva el máximo de Q04-C, 1 018.18 ms. Los JSON representan costos estimados y los TREE tiempos instrumentados. La latencia del cliente en nanosegundos está en [q04_latencia.csv](q04_latencia.csv). Las mediciones corresponden al laboratorio del proyecto.

La comparación local combinó inventario, conteos, detección de huérfanos y comparación por PK, con igualdad segura para NULL y cotejo de SRID y WKB cuando correspondía. El CSV [restauracion.csv](restauracion.csv) conserva el resultado por tabla. Los conteos aislados comprueban cantidades. [Concurrencia](concurrencia.csv).
