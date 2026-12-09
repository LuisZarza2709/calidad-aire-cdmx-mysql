"""Extracto portable del simulador académico. Valida CSV y precisión decimal."""
from collections import Counter
from csv import DictReader
from decimal import Decimal
import re

def exigir(condicion, detalle):
    if not condicion:
        raise ValueError(detalle)


def leer_csv(ruta, encabezados):
    archivo = ruta.name
    with ruta.open(encoding="utf-8-sig", newline="") as flujo:
        lector = DictReader(flujo)
        exigir(lector.fieldnames is not None and Counter(lector.fieldnames) == Counter(encabezados),
               f"{archivo}: encabezados distintos de los documentados o repetidos.")
        for fila in lector:
            ubicacion = f"{archivo}:{lector.line_num}"
            exigir(None not in fila and None not in fila.values(), f"{ubicacion}: ancho de fila incorrecto.")
            yield ubicacion, fila


def decimal_exacto(literal, escala, contexto):
    exigir(re.fullmatch(r"-?[0-9]+(?:\.[0-9]+)?" if escala else r"-?[0-9]+", literal),
           f"{contexto}: literal numérico fuera del formato.")
    valor = Decimal(literal)
    unidad = Decimal(1).scaleb(-escala)
    exigir(abs(valor) < 1000 and valor == valor.quantize(unidad),
           f"{contexto}: no cabe en DECIMAL({3 + escala},{escala}) sin redondeo.")
    return valor.quantize(unidad)
