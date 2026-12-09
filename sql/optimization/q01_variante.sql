-- Proyecto Final — Administración de Bases de Datos · Fase 6.
-- Q01-A | Evaluar el rango con ix_f09 sin combinar índices.
SELECT v.fecha_reportada, v.encabezado_original, v.valor_reportado, vf.unidad_documentada
FROM ValorRAMA AS v FORCE INDEX FOR JOIN (ix_f09)
JOIN VariableFuente AS vf
  ON vf.archivo_id = v.archivo_id AND vf.encabezado_original = v.encabezado_original
WHERE v.archivo_id = %(archivo_rama)s
  AND v.encabezado_original = %(encabezado)s
  AND v.fecha_reportada >= %(inicio_rama)s AND v.fecha_reportada < %(fin_rama)s
ORDER BY v.fecha_reportada, v.encabezado_original;
