"""Generadores de SELECT extraídos de los auditores académicos. Sin conexión."""

TEXTO = {"char", "varchar", "text", "tinytext", "mediumtext", "longtext"}
BINARIO = {"binary", "varbinary", "blob", "tinyblob", "mediumblob", "longblob"}
ESCALAR = {"tinyint", "smallint", "mediumint", "int", "bigint", "decimal",
           "float", "double", "date", "datetime", "timestamp", "time", "year"}
ESPACIAL = {"geometry", "point", "linestring", "polygon", "multipoint",
            "multilinestring", "multipolygon", "geometrycollection"}


def ident(nombre):
    if not isinstance(nombre, str) or not nombre or chr(0) in nombre:
        raise ValueError("Identificador de metadatos no válido")
    return chr(96) + nombre.replace(chr(96), chr(96) * 2) + chr(96)


def consulta_huerfanos(esquema, hija, padre, componentes):
    if not componentes:
        raise ValueError("Se requiere al menos un componente de la FK")
    tabla_hija = f"{ident(esquema)}.{ident(hija)}"
    tabla_padre = f"{ident(esquema)}.{ident(padre)}"
    completas = " AND ".join(f"h.{ident(origen)} IS NOT NULL" for origen, _ in componentes)
    iguales = " AND ".join(f"p.{ident(destino)} = h.{ident(origen)}"
                           for origen, destino in componentes)
    return (f"SELECT COUNT(*) AS huerfanos FROM {tabla_hija} AS h WHERE {completas} "
            f"AND NOT EXISTS (SELECT 1 FROM {tabla_padre} AS p WHERE {iguales})")


def igualdad(a, b, tipo):
    if tipo in ESPACIAL:
        return f"((ST_SRID({a}) <=> ST_SRID({b})) AND (ST_AsWKB({a}) <=> ST_AsWKB({b})))"
    if tipo in TEXTO:
        return f"(CAST({a} AS BINARY) <=> CAST({b} AS BINARY))"
    if tipo in ESCALAR | BINARIO:
        return f"({a} <=> {b})"
    raise ValueError(f"Tipo sin comparación exacta implementada: {tipo}")


def consultas_tabla(esquema_original, esquema_restaurado, tabla, pk, tipos):
    if not pk or esquema_original == esquema_restaurado:
        raise ValueError("Indique una PK y dos esquemas distintos")
    original, restaurada = (f"{ident(base)}.{ident(tabla)}"
                            for base in (esquema_original, esquema_restaurado))
    join = " AND ".join(igualdad(f"o.{ident(c)}", f"r.{ident(c)}", tipos[c]) for c in pk)
    # La PK es NOT NULL; una PK nula en el lado derecho indica ausencia en el join.
    primera = ident(pk[0])
    atributos = [c for c in tipos if c not in pk]
    flags = [
        f"(NOT {igualdad(f'o.{ident(c)}', f'r.{ident(c)}', tipos[c])}) AS d{i}"
        for i, c in enumerate(atributos)
    ]
    claves = ", ".join(f"{{lado}}.{ident(c)} AS k{i}" for i, c in enumerate(pk))
    coincide = (
        f"SELECT (r.{primera} IS NULL) AS falta, {claves.format(lado='o')}"
        + (", " + ", ".join(flags) if flags else "")
        + f" FROM {original} AS o LEFT JOIN {restaurada} AS r ON {join}"
    )
    adicional = (
        f"SELECT {claves.format(lado='r')} FROM {restaurada} AS r "
        f"LEFT JOIN {original} AS o ON {join} WHERE o.{primera} IS NULL"
    )
    return coincide, adicional, atributos
