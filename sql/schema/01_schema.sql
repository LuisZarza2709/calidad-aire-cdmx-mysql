-- Ejecutar en una instancia local de pruebas. El esquema debe ser nuevo.
CREATE DATABASE `calidad_aire_demo`
    DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- Proyecto Final — Administración de Bases de Datos. Copia definitiva para revisión.
CREATE TABLE `calidad_aire_demo`.RecursoFuente (
    recurso_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    familia_fuente VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    editor VARCHAR(255) NULL,
    titulo VARCHAR(255) NOT NULL,
    url_publicacion TEXT NULL,
    PRIMARY KEY (recurso_id),
    CONSTRAINT C1 CHECK (CAST(familia_fuente AS BINARY) IN (_binary'RAMA', _binary'ICA', _binary'INEGI'))
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.ArchivoFuente (
    archivo_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    recurso_id BIGINT UNSIGNED NOT NULL,
    archivo_predecesor_id BIGINT UNSIGNED NULL,
    nombre_original VARCHAR(255) NOT NULL,
    sha256 BINARY(32) NOT NULL,
    origen_descarga TEXT NULL,
    fecha_obtencion DATE NULL,
    version_publicada VARCHAR(120) NULL,
    PRIMARY KEY (archivo_id),
    UNIQUE KEY U1 (recurso_id, archivo_id),
    KEY ix_f02 (recurso_id, archivo_predecesor_id),
    CONSTRAINT F01 FOREIGN KEY (recurso_id)
        REFERENCES `calidad_aire_demo`.RecursoFuente (recurso_id),
    CONSTRAINT F02 FOREIGN KEY (recurso_id, archivo_predecesor_id)
        REFERENCES `calidad_aire_demo`.ArchivoFuente (recurso_id, archivo_id)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.Contaminante (
    contaminante_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo_canonico VARBINARY(16) NOT NULL,
    nombre_canonico VARCHAR(128) NOT NULL,
    PRIMARY KEY (contaminante_id),
    UNIQUE KEY CA1 (codigo_canonico)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.VariableFuente (
    archivo_id BIGINT UNSIGNED NOT NULL,
    encabezado_original VARBINARY(128) NOT NULL,
    contaminante_id BIGINT UNSIGNED NOT NULL,
    unidad_documentada VARCHAR(128) NULL,
    metodo_documentado TEXT NULL,
    referencia_documental TEXT NULL,
    PRIMARY KEY (archivo_id, encabezado_original),
    KEY ix_f04 (contaminante_id),
    CONSTRAINT F03 FOREIGN KEY (archivo_id)
        REFERENCES `calidad_aire_demo`.ArchivoFuente (archivo_id),
    CONSTRAINT F04 FOREIGN KEY (contaminante_id)
        REFERENCES `calidad_aire_demo`.Contaminante (contaminante_id)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.VariableRAMA (
    archivo_id BIGINT UNSIGNED NOT NULL,
    encabezado_original VARBINARY(128) NOT NULL,
    PRIMARY KEY (archivo_id, encabezado_original),
    CONSTRAINT F05 FOREIGN KEY (archivo_id, encabezado_original)
        REFERENCES `calidad_aire_demo`.VariableFuente (archivo_id, encabezado_original)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.RegionICA (
    archivo_id BIGINT UNSIGNED NOT NULL,
    etiqueta_region VARBINARY(64) NOT NULL,
    PRIMARY KEY (archivo_id, etiqueta_region),
    CONSTRAINT F06 FOREIGN KEY (archivo_id)
        REFERENCES `calidad_aire_demo`.ArchivoFuente (archivo_id)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.VariableICA (
    archivo_id BIGINT UNSIGNED NOT NULL,
    encabezado_original VARBINARY(128) NOT NULL,
    etiqueta_region VARBINARY(64) NOT NULL,
    PRIMARY KEY (archivo_id, encabezado_original),
    KEY ix_f08 (archivo_id, etiqueta_region),
    CONSTRAINT F07 FOREIGN KEY (archivo_id, encabezado_original)
        REFERENCES `calidad_aire_demo`.VariableFuente (archivo_id, encabezado_original),
    CONSTRAINT F08 FOREIGN KEY (archivo_id, etiqueta_region)
        REFERENCES `calidad_aire_demo`.RegionICA (archivo_id, etiqueta_region)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.ValorRAMA (
    archivo_id BIGINT UNSIGNED NOT NULL,
    fecha_reportada DATE NOT NULL,
    encabezado_original VARBINARY(128) NOT NULL,
    valor_reportado DECIMAL(20,17) NOT NULL,
    PRIMARY KEY (archivo_id, fecha_reportada, encabezado_original),
    KEY ix_f09 (archivo_id, encabezado_original),
    CONSTRAINT F09 FOREIGN KEY (archivo_id, encabezado_original)
        REFERENCES `calidad_aire_demo`.VariableRAMA (archivo_id, encabezado_original)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.FilaICA (
    archivo_id BIGINT UNSIGNED NOT NULL,
    id_original VARBINARY(32) NOT NULL,
    fecha_literal VARCHAR(19) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    hora_reportada TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (archivo_id, id_original),
    UNIQUE KEY CA2 (archivo_id, fecha_literal, hora_reportada),
    CONSTRAINT F10 FOREIGN KEY (archivo_id)
        REFERENCES `calidad_aire_demo`.ArchivoFuente (archivo_id),
    CONSTRAINT C2 CHECK (hora_reportada BETWEEN 1 AND 24)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.ValorICA (
    archivo_id BIGINT UNSIGNED NOT NULL,
    id_original VARBINARY(32) NOT NULL,
    encabezado_original VARBINARY(128) NOT NULL,
    valor_reportado DECIMAL(3,0) NULL,
    PRIMARY KEY (archivo_id, id_original, encabezado_original),
    KEY ix_f12 (archivo_id, encabezado_original),
    CONSTRAINT F11 FOREIGN KEY (archivo_id, id_original)
        REFERENCES `calidad_aire_demo`.FilaICA (archivo_id, id_original),
    CONSTRAINT F12 FOREIGN KEY (archivo_id, encabezado_original)
        REFERENCES `calidad_aire_demo`.VariableICA (archivo_id, encabezado_original)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.EdicionGeoestadistica (
    edicion_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    denominacion VARCHAR(255) NOT NULL,
    fecha_referencia DATE NULL,
    revision_publicada VARCHAR(120) NULL,
    PRIMARY KEY (edicion_id)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.CapaGeoestadistica (
    capa_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    edicion_id BIGINT UNSIGNED NOT NULL,
    nivel VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    archivo_id BIGINT UNSIGNED NOT NULL,
    ruta_miembro VARBINARY(512) NOT NULL,
    definicion_crs_origen TEXT NOT NULL,
    PRIMARY KEY (capa_id),
    UNIQUE KEY U2 (edicion_id, capa_id),
    UNIQUE KEY CA3 (archivo_id, ruta_miembro),
    CONSTRAINT F13 FOREIGN KEY (edicion_id)
        REFERENCES `calidad_aire_demo`.EdicionGeoestadistica (edicion_id),
    CONSTRAINT F14 FOREIGN KEY (archivo_id)
        REFERENCES `calidad_aire_demo`.ArchivoFuente (archivo_id),
    CONSTRAINT C3 CHECK (CAST(nivel AS BINARY) IN (_binary'estatal', _binary'municipal'))
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.AreaEstatalEdicion (
    edicion_id BIGINT UNSIGNED NOT NULL,
    cve_ent CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    capa_id BIGINT UNSIGNED NOT NULL,
    nombre_geografico VARCHAR(255) NOT NULL,
    geometria_original GEOMETRY NOT NULL,
    PRIMARY KEY (edicion_id, cve_ent),
    KEY ix_f16 (edicion_id, capa_id),
    CONSTRAINT F15 FOREIGN KEY (edicion_id)
        REFERENCES `calidad_aire_demo`.EdicionGeoestadistica (edicion_id),
    CONSTRAINT F16 FOREIGN KEY (edicion_id, capa_id)
        REFERENCES `calidad_aire_demo`.CapaGeoestadistica (edicion_id, capa_id)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE `calidad_aire_demo`.AreaMunicipalEdicion (
    edicion_id BIGINT UNSIGNED NOT NULL,
    cve_ent CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    cve_mun CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    capa_id BIGINT UNSIGNED NOT NULL,
    nombre_geografico VARCHAR(255) NOT NULL,
    geometria_original GEOMETRY NOT NULL,
    PRIMARY KEY (edicion_id, cve_ent, cve_mun),
    KEY ix_f17 (edicion_id, capa_id),
    CONSTRAINT F17 FOREIGN KEY (edicion_id, capa_id)
        REFERENCES `calidad_aire_demo`.CapaGeoestadistica (edicion_id, capa_id),
    CONSTRAINT F18 FOREIGN KEY (edicion_id, cve_ent)
        REFERENCES `calidad_aire_demo`.AreaEstatalEdicion (edicion_id, cve_ent)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
