"""
Lee los datos que imprime el ESP32 receptor por USB (serial) y los guarda
en PostgreSQL (humedales_db) cada 1 minuto: tabla lectura + detalle_lectura.

Instalación:
    pip install pyserial psycopg2-binary
"""

import time
from datetime import datetime

import psycopg2
import serial
from psycopg2.extras import Json

# ---------------- CONFIGURACIÓN ----------------
SERIAL_PORT = "COM12"
BAUD_RATE = 115200

DB_CONFIG = {
    "host": "localhost",
    "port": 5433,
    "dbname": "humedales_db",     # <- ahora la base del proyecto
    "user": "postgres",
    "password": "fernan007",
}

NODO_ID = 1                 # <- id del nodo que envía estos datos (tabla nodo)
INTERVALO_SEG = 60
MODO = "promedio"           # "promedio" | "ultimo"
MAX_BUFFER = 500
FACTOR_TDS = 0.64           # relación TDS = CE * 0.64
# -----------------------------------------------

CAMPOS = ("temperatura", "ph", "tds", "turbidez")

# código en tabla parametro, clave en la fila, unidad
PARAMETROS = (
    ("PH",            "ph",            "pH"),
    ("TEMPERATURA",   "temperatura",   "°C"),
    ("TDS",           "tds",           "ppm"),
    ("TURBIDEZ",      "turbidez",      None),
    ("CONDUCTIVIDAD", "conductividad", "uS/cm"),
)

SQL_LECTURA = """
    INSERT INTO lectura
        (lec_nod_id, lec_temperatura, lec_ph, lec_tds_ppm, lec_turbidez,
         lec_conductividad_us_cm, lec_payload_original)
    VALUES (%s, %s, %s, %s, %s, %s, %s)
    RETURNING lec_id
"""

SQL_DETALLE = """
    INSERT INTO detalle_lectura
        (det_lec_id, det_par_id, det_valor_num, det_unidad,
         det_valor_original, det_estado, det_num_muestras)
    SELECT %s, p.par_id, %s, %s, %s, 'valido', %s
    FROM parametro p
    WHERE p.par_codigo = %s
"""


def log(msg):
    print(f"[{datetime.now():%Y-%m-%d %H:%M:%S}] {msg}", flush=True)


def calcular_conductividad(tds):
    """CE (uS/cm) = TDS / 0.64. Devuelve None si no hay TDS."""
    if tds is None:
        return None
    return round(tds / FACTOR_TDS, 2)


def parsear_linea(linea):
    """Convierte 'DATA,temp,ph,tds,turb' en un dict. Devuelve None si no es válida."""
    if not linea.startswith("DATA,"):
        return None
    partes = linea.split(",")
    if len(partes) != 5:
        return None
    try:
        valores = [float(p) for p in partes[1:]]
    except ValueError:
        return None

    lectura = dict(zip(CAMPOS, valores))
    if lectura["temperatura"] <= -100:      # -127 = DS18B20 desconectado
        lectura["temperatura"] = None
    return lectura


def resumir(buffer):
    """Reduce el buffer a un dict (una fila) según MODO y agrega la conductividad."""
    if MODO == "ultimo":
        fila = {c: buffer[-1][c] for c in CAMPOS}
    else:
        fila = {}
        for c in CAMPOS:
            vals = [l[c] for l in buffer if l[c] is not None]
            fila[c] = round(sum(vals) / len(vals), 2) if vals else None

    fila["conductividad"] = calcular_conductividad(fila["tds"])
    return fila


def insertar(fila, n_muestras):
    conn = psycopg2.connect(**DB_CONFIG)
    try:
        with conn, conn.cursor() as cur:    # commit/rollback automático
            payload = dict(fila, muestras=n_muestras, modo=MODO)
            cur.execute(SQL_LECTURA, (
                NODO_ID,
                fila["temperatura"], fila["ph"], fila["tds"], fila["turbidez"],
                fila["conductividad"],
                Json(payload),
            ))
            lec_id = cur.fetchone()[0]

            for codigo, clave, unidad in PARAMETROS:
                valor = fila[clave]
                if valor is None:
                    continue
                cur.execute(SQL_DETALLE, (
                    lec_id, valor, unidad, str(valor), n_muestras, codigo,
                ))
        return lec_id
    finally:
        conn.close()


def abrir_serial():
    while True:
        try:
            s = serial.Serial(SERIAL_PORT, BAUD_RATE, timeout=1)
            log(f"Puerto serial {SERIAL_PORT} abierto.")
            return s
        except serial.SerialException as e:
            log(f"No se pudo abrir {SERIAL_PORT}: {e}. Reintentando en 5 s...")
            time.sleep(5)


def main():
    ser = abrir_serial()
    buffer = []
    ultimo_envio = time.monotonic()

    while True:
        try:
            linea = ser.readline().decode("utf-8", errors="ignore").strip()
        except serial.SerialException:
            log("Se perdió la conexión serial. Reconectando...")
            ser.close()
            ser = abrir_serial()
            continue

        if linea:
            lectura = parsear_linea(linea)
            if lectura:
                buffer.append(lectura)
                buffer = buffer[-MAX_BUFFER:]
                log(f"Recibido: {lectura}")

        if time.monotonic() - ultimo_envio >= INTERVALO_SEG:
            ultimo_envio = time.monotonic()
            if not buffer:
                log("Sin datos nuevos en este minuto, no se inserta nada.")
                continue

            fila = resumir(buffer)
            try:
                lec_id = insertar(fila, len(buffer))
                log(f"Insertado lec_id={lec_id} ({len(buffer)} lecturas, modo {MODO}): {fila}")
                buffer.clear()
            except Exception as e:
                log(f"Error al insertar en PostgreSQL: {e}")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        log("Detenido por el usuario.")