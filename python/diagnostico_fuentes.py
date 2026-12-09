"""Perfila los tres originales de la Fase 2 sin escribir archivos."""

from argparse import ArgumentParser
from collections import Counter
import csv
from datetime import date
from decimal import Decimal, InvalidOperation
from pathlib import Path
import re
from statistics import quantiles
import sys
from zipfile import ZipFile

import geopandas as gpd
from pyproj import CRS, __proj_version__, __version__ as version_pyproj

ORIGINALES = Path.cwd() / "data" / "local"


def leer_csv(nombre):
    with (ORIGINALES / nombre).open(encoding="utf-8-sig", newline="") as archivo:
        lector = csv.DictReader(archivo)
        filas = list(lector)
        if not filas or any(None in fila or None in fila.values() for fila in filas):
            raise ValueError(f"{nombre}: archivo vacío o filas de ancho irregular")
        return lector.fieldnames, filas


def perfil_temporal(filas, campo, formato, inicio=None, fin=None):
    fechas = Counter()
    invalidas = Counter()
    for fila in filas:
        literal = fila[campo]
        try:
            # Se valida el formato observado. La fecha derivada sirve para contar días.
            if not re.fullmatch(formato, literal):
                raise ValueError(literal)
            fechas[date.fromisoformat(literal[:10])] += 1
        except ValueError:
            invalidas[literal] += 1
    print(f"Filas: {len(filas)}. Fechas inválidas: {dict(invalidas)}")
    if not fechas:
        raise ValueError(f"{campo}: sin fechas válidas")
    primera, ultima = min(fechas), max(fechas)
    inicio, fin = inicio or primera, fin or ultima
    dias = {date.fromordinal(n) for n in range(inicio.toordinal(), fin.toordinal() + 1)}
    por_mes = Counter(str(dia)[:7] for dia in fechas)
    print(f"Fechas distintas: {len(fechas)}. Extremos: {primera} a {ultima}")
    print(f"Días sin registros en {inicio} a {fin}: {len(dias - fechas.keys())}")
    print("Fechas por mes:", dict(sorted(por_mes.items())))
    print("Distribución de filas por día:", dict(Counter(fechas.values())))
    return fechas


def perfil_clave(filas, *campos):
    claves = Counter(tuple(fila[campo] for campo in campos) for fila in filas)
    vacias = sum(n for clave, n in claves.items() if any(not v.strip() for v in clave))
    repetidas = sum(n > 1 for n in claves.values())
    print(f"Clave {campos}: {vacias} filas con clave vacía, {repetidas} grupos repetidos")


def perfil_valores(filas, campos):
    faltantes = 0
    print('| Variable | Mínimo | Máximo | Numéricas finitas | Vacías | No finitas o no numéricas | Ceros | Negativas | Bajo cerca | Sobre cerca |')
    print('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|')
    for campo in campos:
        numeros = []
        vacios, invalidos = 0, 0
        for fila in filas:
            literal = fila[campo]
            if not literal.strip():
                vacios += 1
                continue
            try:
                numero = Decimal(literal)
                if not numero.is_finite():
                    raise InvalidOperation
                numeros.append(numero)
            except InvalidOperation:
                invalidos += 1
        faltantes += vacios
        minimo = min(numeros, default='—')
        maximo = max(numeros, default='—')
        ceros = numeros.count(0)
        negativas = sum(n < 0 for n in numeros)
        bajos, altos = '—', '—'
        if len(numeros) >= 4:
            q1, _, q3 = quantiles(numeros, method='inclusive')
            margen = Decimal('1.5') * (q3 - q1)
            bajos = sum(n < q1 - margen for n in numeros)
            altos = sum(n > q3 + margen for n in numeros)
        celdas = (campo, minimo, maximo, len(numeros), vacios, invalidos,
                  ceros, negativas, bajos, altos)
        print('| ' + ' | '.join(map(str, celdas)) + ' |')
    print(f"Celdas vacías en las variables de valores: {faltantes}")


def perfil_csv():
    fecha_iso = r"[0-9]{4}-[0-9]{2}-[0-9]{2}"
    columnas, rama = leer_csv("RAMA.csv")
    print("\nRAMA")
    dias_rama = perfil_temporal(rama, "fecha", fecha_iso)
    perfil_clave(rama, "fecha")
    perfil_valores(rama, [campo for campo in columnas if campo != "fecha"])

    columnas, ica = leer_csv("Indice_Calidad_Aire_2022.csv")
    print("\nICA 2022")
    dias_ica = perfil_temporal(
        ica, "Fecha", fecha_iso + r"T00:00:00", date(2022, 1, 1), date(2022, 12, 31)
    )
    perfil_clave(ica, "_id")
    perfil_clave(ica, "Fecha", "Hora")
    horas_esperadas = {str(hora) for hora in range(1, 25)}
    horas_por_fecha = {}
    for fila in ica:
        horas_por_fecha.setdefault(fila["Fecha"], set()).add(fila["Hora"])
    print("Valores literales de Hora:", dict(sorted(Counter(f["Hora"] for f in ica).items())))
    print("Fechas con conjunto de horas diferente de 1–24:",
          sum(horas != horas_esperadas for horas in horas_por_fecha.values()))
    valores_ica = [campo for campo in columnas if campo not in {"_id", "Fecha", "Hora"}]
    perfil_valores(ica, valores_ica)
    comunes = sorted(dias_rama.keys() & dias_ica.keys())
    pares = sum(dias_rama[dia] * dias_ica[dia] for dia in comunes)
    print(f"\nFechas compartidas: {len(comunes)}")
    print(", ".join(map(str, comunes)))
    print(f"Pares de filas en un cruce hipotético por día: {pares}")
    print(f"Posiciones ICA región–contaminante en esos pares: {pares * len(valores_ica)}")


def revisar_crs(ruta):
    with ZipFile(ruta) as paquete:
        print(f"\nINEGI: {len(paquete.namelist())} entradas")
        texto = paquete.read("metadatos/mg_2025_09.txt").decode("cp1252")
        for linea in texto.splitlines():
            if any(marca in linea for marca in (
                "1.1 T", "1.9 Edici", "2.1.1 Fecha de referencia", "9.5 Fecha",
                "Conforme de Lambert", "CVEGEO:"
            )):
                print(linea.strip())
        crs_por_capa = {}
        for nombre in paquete.namelist():
            if nombre.lower().endswith(".prj"):
                wkt = paquete.read(nombre).decode("utf-8-sig")
                epsg_declarado = wkt.rstrip().endswith('AUTHORITY["EPSG","6372"]]')
                crs_por_capa[Path(nombre).stem] = CRS.from_wkt(wkt), epsg_declarado, wkt
        referencia = crs_por_capa["09ent"][0]
        epsg = CRS.from_epsg(6372)
        firmas = {}
        for capa, (crs, epsg_declarado, wkt) in sorted(crs_por_capa.items()):
            proyectado = crs.source_crs if crs.is_bound else crs
            conversion = proyectado.coordinate_operation
            parametros = {(p.code, p.value, p.unit_conversion_factor) for p in conversion.params}
            parametros_epsg = {(p.code, p.value, p.unit_conversion_factor)
                               for p in epsg.coordinate_operation.params}
            coincide = conversion.method_code == epsg.coordinate_operation.method_code
            firmas.setdefault(wkt, []).append(capa)
            print(f"{capa}: CRS={crs.name}, EPSG:6372 declarado={epsg_declarado}, "
                  f"autoridad={crs.to_authority()}, autoridad del proyectado={proyectado.to_authority()}, "
                  f"igual a 09ent={crs.equals(referencia)}, "
                  f"método y parámetros EPSG:6372={coincide and parametros == parametros_epsg}, "
                  f"base geodésica equivalente a EPSG:6365={proyectado.geodetic_crs.equals(epsg.geodetic_crs, ignore_axis_order=True)}, "
                  f"proyectado equivalente a 6372 sin orden de ejes={proyectado.equals(epsg, ignore_axis_order=True)}")
        for wkt, miembros in firmas.items():
            print('WKT de ' + ', '.join(miembros) + ': ' + wkt)
        print('Ejes del registro EPSG:6372:', [(a.direction, a.unit_name) for a in epsg.axis_info])


def perfil_geografico():
    ruta = ORIGINALES / "INEGI_CDMX.zip"
    carpeta = "conjunto_de_datos"
    revisar_crs(ruta)

    capas = {}
    for capa, patron in (("09ent", r"[0-9]{2}"), ("09mun", r"[0-9]{5}")):
        datos = gpd.read_file(f"zip://{ruta.as_posix()}!{carpeta}/{capa}.shp")
        capas[capa] = datos
        claves = datos["CVEGEO"].astype("string")
        componentes = datos["CVE_ENT"].astype("string")
        if capa == "09mun":
            componentes = componentes + datos["CVE_MUN"].astype("string")
        print(f"{capa}: {len(datos)} elementos, clave nula={claves.isna().sum()}, "
              f"duplicadas adicionales={claves.duplicated().sum()}, "
              f"formato inesperado={(~claves.str.fullmatch(patron, na=False)).sum()}, "
              f"diferencias contra componentes={(~claves.eq(componentes).fillna(False)).sum()}")
        print(f"Geometrías: {datos.geom_type.value_counts().to_dict()}, "
              f"vacías={datos.is_empty.sum()}, inválidas o ausentes={(~datos.is_valid).sum()}")
        print("Claves:", ", ".join(sorted(claves.dropna())))
    municipios = capas["09mun"]["CVE_ENT"]
    print("Áreas municipales sin entidad por CVE_ENT:",
          (~municipios.isin(capas["09ent"]["CVE_ENT"])).sum())


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--complementario', action='store_true',
                        help='Solo rangos numéricos y comparación de archivos PRJ')
    opciones = parser.parse_args()
    try:
        if opciones.complementario:
            print(f'Python {sys.version.split()[0]} ({sys.executable}); '
                  f'pyproj {version_pyproj}; PROJ {__proj_version__}')
            for nombre, identificadores in (
                ('RAMA.csv', {'fecha'}),
                ('Indice_Calidad_Aire_2022.csv', {'_id', 'Fecha', 'Hora'}),
            ):
                print(f'\n{nombre}')
                columnas, filas = leer_csv(nombre)
                perfil_valores(filas, [c for c in columnas if c not in identificadores])
            revisar_crs(ORIGINALES / 'INEGI_CDMX.zip')
        else:
            perfil_csv()
            perfil_geografico()
    except (OSError, ValueError, KeyError) as error:
        raise SystemExit(f"Diagnóstico incompleto: {error}") from error
