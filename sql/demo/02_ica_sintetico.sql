-- Datos inventados para una comprobación semántica, sin valor ambiental.
USE `calidad_aire_demo`;
START TRANSACTION;
INSERT INTO RecursoFuente (recurso_id, familia_fuente, titulo)
VALUES (1, 'ICA', 'Demostración sintética');
INSERT INTO ArchivoFuente (archivo_id, recurso_id, nombre_original, sha256)
VALUES (2, 1, 'fixture_ica', UNHEX(SHA2('fixture_ica', 256)));
INSERT INTO Contaminante (contaminante_id, codigo_canonico, nombre_canonico)
VALUES (1, _binary'CO', 'Monóxido de carbono');
INSERT INTO VariableFuente (archivo_id, encabezado_original, contaminante_id)
VALUES (2, _binary'CO_demo', 1);
INSERT INTO RegionICA (archivo_id, etiqueta_region)
VALUES (2, _binary'Demo');
INSERT INTO VariableICA (archivo_id, encabezado_original, etiqueta_region)
VALUES (2, _binary'CO_demo', _binary'Demo');
INSERT INTO FilaICA (archivo_id, id_original, fecha_literal, hora_reportada)
VALUES (2, _binary'a', '2022-01-01T00:00:00', 1),
       (2, _binary'b', '2022-01-01T00:00:00', 24);
INSERT INTO ValorICA (archivo_id, id_original, encabezado_original, valor_reportado)
VALUES (2, _binary'a', _binary'CO_demo', 42), (2, _binary'b', _binary'CO_demo', NULL);
COMMIT;

-- Q04 · resultado esperado: 2 posiciones, 1 presente, 1 NULL
SELECT i.etiqueta_region, v.encabezado_original, COUNT(*) AS posiciones,
       COUNT(v.valor_reportado) AS valores_presentes,
       COUNT(*) - COUNT(v.valor_reportado) AS valores_nulos
FROM FilaICA AS f
JOIN ValorICA AS v ON v.archivo_id = f.archivo_id AND v.id_original = f.id_original
JOIN VariableICA AS i
  ON i.archivo_id = v.archivo_id AND i.encabezado_original = v.encabezado_original
WHERE f.archivo_id = 2
  AND f.fecha_literal >= '2022-01-01T00:00:00' AND f.fecha_literal < '2023-01-01T00:00:00'
GROUP BY i.etiqueta_region, v.encabezado_original
ORDER BY i.etiqueta_region, v.encabezado_original;

-- Q04-C · resultado esperado: 2 posiciones, 1 presente, 1 NULL
SELECT i.etiqueta_region, a.encabezado_original, a.posiciones, a.valores_presentes,
       a.posiciones - a.valores_presentes AS valores_nulos
FROM (
    SELECT v.archivo_id, v.encabezado_original, COUNT(*) AS posiciones,
           COUNT(v.valor_reportado) AS valores_presentes
    FROM FilaICA AS f
    JOIN ValorICA AS v ON v.archivo_id = f.archivo_id AND v.id_original = f.id_original
    WHERE f.archivo_id = 2
      AND f.fecha_literal >= '2022-01-01T00:00:00' AND f.fecha_literal < '2023-01-01T00:00:00'
    GROUP BY v.archivo_id, v.encabezado_original
) AS a
JOIN VariableICA AS i
  ON i.archivo_id = a.archivo_id AND i.encabezado_original = a.encabezado_original
ORDER BY i.etiqueta_region, a.encabezado_original;
