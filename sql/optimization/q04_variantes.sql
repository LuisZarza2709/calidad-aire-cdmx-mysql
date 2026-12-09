-- Proyecto Final — Administración de Bases de Datos. Fase 6.
-- Candidatas Q04. Usar los mismos parámetros tipados de Q04 de la línea base.

-- Q04-A | Evaluar el índice CA2 para acceder a filaica
SELECT i.etiqueta_region, v.encabezado_original, COUNT(*) AS posiciones,
       COUNT(v.valor_reportado) AS valores_presentes,
       COUNT(*) - COUNT(v.valor_reportado) AS valores_nulos
FROM FilaICA AS f FORCE INDEX FOR JOIN (CA2)
JOIN ValorICA AS v ON v.archivo_id = f.archivo_id AND v.id_original = f.id_original
JOIN VariableICA AS i
  ON i.archivo_id = v.archivo_id AND i.encabezado_original = v.encabezado_original
WHERE f.archivo_id = %(archivo_ica)s
  AND f.fecha_literal >= %(inicio_literal)s AND f.fecha_literal < %(fin_literal)s
GROUP BY i.etiqueta_region, v.encabezado_original
ORDER BY i.etiqueta_region, v.encabezado_original;

-- Q04-B | Orden de unión FilaICA, ValorICA, VariableICA
SELECT i.etiqueta_region, v.encabezado_original, COUNT(*) AS posiciones,
       COUNT(v.valor_reportado) AS valores_presentes,
       COUNT(*) - COUNT(v.valor_reportado) AS valores_nulos
FROM FilaICA AS f
STRAIGHT_JOIN valorica AS v
  ON v.archivo_id = f.archivo_id AND v.id_original = f.id_original
STRAIGHT_JOIN variableica AS i
  ON i.archivo_id = v.archivo_id AND i.encabezado_original = v.encabezado_original
WHERE f.archivo_id = %(archivo_ica)s
  AND f.fecha_literal >= %(inicio_literal)s AND f.fecha_literal < %(fin_literal)s
GROUP BY i.etiqueta_region, v.encabezado_original
ORDER BY i.etiqueta_region, v.encabezado_original;

-- Q04-C | Agregar por variable antes de obtener la etiqueta regional
SELECT i.etiqueta_region, a.encabezado_original, a.posiciones, a.valores_presentes,
       a.posiciones - a.valores_presentes AS valores_nulos
FROM (
    SELECT v.archivo_id, v.encabezado_original, COUNT(*) AS posiciones,
           COUNT(v.valor_reportado) AS valores_presentes
    FROM FilaICA AS f
    JOIN ValorICA AS v ON v.archivo_id = f.archivo_id AND v.id_original = f.id_original
    WHERE f.archivo_id = %(archivo_ica)s
      AND f.fecha_literal >= %(inicio_literal)s AND f.fecha_literal < %(fin_literal)s
    GROUP BY v.archivo_id, v.encabezado_original
) AS a
JOIN VariableICA AS i
  ON i.archivo_id = a.archivo_id AND i.encabezado_original = a.encabezado_original
ORDER BY i.etiqueta_region, a.encabezado_original;
