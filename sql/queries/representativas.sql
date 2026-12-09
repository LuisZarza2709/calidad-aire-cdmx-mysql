-- Proyecto Final — Administración de Bases de Datos. Fase 6.
-- Plantillas SELECT para MySQL Connector/Python. Parámetros en 02_Parametros_Linea_Base.json.

-- Q01 | Serie diaria RAMA
SELECT v.fecha_reportada, v.encabezado_original, v.valor_reportado, vf.unidad_documentada
FROM ValorRAMA AS v
JOIN VariableFuente AS vf
  ON vf.archivo_id = v.archivo_id AND vf.encabezado_original = v.encabezado_original
WHERE v.archivo_id = %(archivo_rama)s
  AND v.encabezado_original = %(encabezado)s
  AND v.fecha_reportada >= %(inicio_rama)s AND v.fecha_reportada < %(fin_rama)s
ORDER BY v.fecha_reportada, v.encabezado_original;

-- Q02 | Resumen mensual de observaciones diarias RAMA
SELECT EXTRACT(YEAR_MONTH FROM v.fecha_reportada) AS anio_mes,
       c.codigo_canonico, v.encabezado_original,
       COUNT(*) AS observaciones, MIN(v.valor_reportado) AS minimo_reportado,
       MAX(v.valor_reportado) AS maximo_reportado
FROM ValorRAMA AS v
JOIN VariableFuente AS vf
  ON vf.archivo_id = v.archivo_id AND vf.encabezado_original = v.encabezado_original
JOIN Contaminante AS c ON c.contaminante_id = vf.contaminante_id
WHERE v.archivo_id = %(archivo_rama)s AND c.codigo_canonico = %(codigo)s
  AND v.fecha_reportada >= %(inicio_rama)s AND v.fecha_reportada < %(fin_rama)s
GROUP BY anio_mes, c.codigo_canonico, v.encabezado_original
ORDER BY anio_mes, c.codigo_canonico, v.encabezado_original;

-- Q03 | Perfil horario ICA por región y fecha literal
SELECT f.fecha_literal, f.hora_reportada, i.etiqueta_region,
       v.encabezado_original, v.valor_reportado
FROM FilaICA AS f
JOIN ValorICA AS v ON v.archivo_id = f.archivo_id AND v.id_original = f.id_original
JOIN VariableICA AS i
  ON i.archivo_id = v.archivo_id AND i.encabezado_original = v.encabezado_original
WHERE f.archivo_id = %(archivo_ica)s AND f.fecha_literal = %(fecha_literal)s
  AND i.etiqueta_region = %(region)s
ORDER BY f.hora_reportada, v.encabezado_original;

-- Q04 | Disponibilidad ICA por región y variable
SELECT i.etiqueta_region, v.encabezado_original, COUNT(*) AS posiciones,
       COUNT(v.valor_reportado) AS valores_presentes,
       COUNT(*) - COUNT(v.valor_reportado) AS valores_nulos
FROM FilaICA AS f
JOIN ValorICA AS v ON v.archivo_id = f.archivo_id AND v.id_original = f.id_original
JOIN VariableICA AS i
  ON i.archivo_id = v.archivo_id AND i.encabezado_original = v.encabezado_original
WHERE f.archivo_id = %(archivo_ica)s
  AND f.fecha_literal >= %(inicio_literal)s AND f.fecha_literal < %(fin_literal)s
GROUP BY i.etiqueta_region, v.encabezado_original
ORDER BY i.etiqueta_region, v.encabezado_original;

-- Q05 | Municipios y procedencia de la capa
SELECT e.edicion_id, e.denominacion, m.cve_ent, a.nombre_geografico AS entidad,
       m.cve_mun, m.nombre_geografico AS municipio, c.capa_id, c.nivel,
       f.archivo_id, f.nombre_original, c.ruta_miembro
FROM AreaMunicipalEdicion AS m
JOIN AreaEstatalEdicion AS a ON a.edicion_id = m.edicion_id AND a.cve_ent = m.cve_ent
JOIN EdicionGeoestadistica AS e ON e.edicion_id = m.edicion_id
JOIN CapaGeoestadistica AS c ON c.edicion_id = m.edicion_id AND c.capa_id = m.capa_id
JOIN ArchivoFuente AS f ON f.archivo_id = c.archivo_id
WHERE m.edicion_id = %(edicion)s AND m.cve_ent = %(entidad)s
ORDER BY m.cve_ent, m.cve_mun;
