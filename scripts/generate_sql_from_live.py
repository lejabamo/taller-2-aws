"""Genera modulos/M10_bases_datos/schema_and_queries.sql a partir de datos reales Open-Meteo."""

import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SNAP = os.path.join(ROOT, "modulos/M10_bases_datos/live_weather_snapshot.json")
OUT = os.path.join(ROOT, "modulos/M10_bases_datos/schema_and_queries.sql")

with open(SNAP, encoding="utf-8-sig") as f:
    cities = json.load(f)

lines = [
    "-- Taller 2 AWS — Módulo 10 (Laboratorio 10A: Amazon RDS PostgreSQL privado)",
    "-- Procedencia de datos: Open-Meteo API consultada vía http://3.142.124.252/api/weather/<ciudad> (2026-12-23)",
    "",
    "DROP TABLE IF EXISTS observaciones_climaticas;",
    "DROP TABLE IF EXISTS ciudades;",
    "DROP TABLE IF EXISTS fuentes_datos;",
    "",
    "CREATE TABLE fuentes_datos (",
    "    fuente_id SERIAL PRIMARY KEY,",
    "    codigo VARCHAR(40) NOT NULL UNIQUE,",
    "    nombre VARCHAR(100) NOT NULL,",
    "    tipo VARCHAR(30) NOT NULL CHECK (tipo IN ('API_PUBLICA', 'ESTACION_LOCAL', 'SINTETICO')),",
    "    url_referencia TEXT NOT NULL,",
    "    creado_en TIMESTAMPTZ NOT NULL DEFAULT NOW()",
    ");",
    "",
    "CREATE TABLE ciudades (",
    "    ciudad_id SERIAL PRIMARY KEY,",
    "    codigo VARCHAR(30) NOT NULL UNIQUE,",
    "    nombre VARCHAR(80) NOT NULL,",
    "    departamento VARCHAR(80) NOT NULL,",
    "    latitud NUMERIC(7,4) NOT NULL,",
    "    longitud NUMERIC(7,4) NOT NULL,",
    "    altitud_m INTEGER NOT NULL CHECK (altitud_m >= 0)",
    ");",
    "",
    "CREATE TABLE observaciones_climaticas (",
    "    observacion_id SERIAL PRIMARY KEY,",
    "    ciudad_id INTEGER NOT NULL REFERENCES ciudades(ciudad_id) ON DELETE RESTRICT,",
    "    fuente_id INTEGER NOT NULL REFERENCES fuentes_datos(fuente_id) ON DELETE RESTRICT,",
    "    fecha_observacion DATE NOT NULL,",
    "    temp_min_c NUMERIC(4,1) NOT NULL,",
    "    temp_avg_c NUMERIC(4,1) NOT NULL,",
    "    temp_max_c NUMERIC(4,1) NOT NULL,",
    "    precipitacion_mm NUMERIC(5,1) NOT NULL CHECK (precipitacion_mm >= 0),",
    "    humedad_pct SMALLINT CHECK (humedad_pct BETWEEN 0 AND 100),",
    "    viento_kmh NUMERIC(5,1) CHECK (viento_kmh >= 0),",
    "    actualizado_en TIMESTAMPTZ NOT NULL DEFAULT NOW(),",
    "    CONSTRAINT chk_rango_temp CHECK (temp_min_c <= temp_avg_c AND temp_avg_c <= temp_max_c),",
    "    CONSTRAINT uq_obs_ciudad_fecha_fuente UNIQUE (ciudad_id, fecha_observacion, fuente_id)",
    ");",
    "",
    "CREATE INDEX idx_obs_ciudad_fecha ON observaciones_climaticas (ciudad_id, fecha_observacion);",
    "CREATE INDEX idx_obs_fecha ON observaciones_climaticas (fecha_observacion);",
    "",
    "-- Inserción de fuente oficial Open-Meteo",
    "INSERT INTO fuentes_datos (codigo, nombre, tipo, url_referencia)",
    "VALUES ('open-meteo-live', 'Open-Meteo Forecast API', 'API_PUBLICA', 'https://api.open-meteo.com/v1/forecast');",
    "",
    "-- Inserción de ciudades colombianas",
]

for c in cities:
    lines.append(
        f"INSERT INTO ciudades (codigo, nombre, departamento, latitud, longitud, altitud_m) "
        f"VALUES ('{c['city_key']}', '{c['city']}', '{c['department']}', "
        f"{c['coordinates']['lat']}, {c['coordinates']['lon']}, {c['altitude_m']});"
    )

lines.append("")
lines.append("-- Inserción de pronósticos diarios reales de Open-Meteo (4 ciudades x 7 días = 28 registros, 2026-12-23 a 2026-12-29)")
lines.append("-- Nota semántica (PON-14): humedad_pct y viento_kmh corresponden a la medición actual del 2026-12-23; en los días futuros de pronóstico se registra NULL para no replicar mediciones instantáneas.")
for c in cities:
    cur = c["current"]
    for idx, row in enumerate(c["daily"]):
        hum_val = str(cur["humidity_pct"]) if idx == 0 else "NULL"
        wind_val = str(cur["wind_kmh"]) if idx == 0 else "NULL"
        lines.append(
            f"INSERT INTO observaciones_climaticas "
            f"(ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) "
            f"SELECT ci.ciudad_id, f.fuente_id, DATE '{row['date']}', {row['temp_min_c']}, {row['temp_avg_c']}, "
            f"{row['temp_max_c']}, {row['precipitation_mm']}, {hum_val}, {wind_val} "
            f"FROM ciudades ci, fuentes_datos f WHERE ci.codigo = '{c['city_key']}' AND f.codigo = 'open-meteo-live';"
        )

lines.extend([
    "",
    "-- 1. Inspección del esquema (tablas, restricciones e índices)",
    "\\dt",
    "\\d observaciones_climaticas",
    "",
    "-- 2. SELECT básico",
    "SELECT ciudad_id, codigo, nombre, departamento, altitud_m FROM ciudades ORDER BY nombre;",
    "",
    "-- 3. UPDATE controlado sobre una observación y verificación",
    "UPDATE observaciones_climaticas",
    "SET precipitacion_mm = precipitacion_mm + 0.1, actualizado_en = NOW()",
    "WHERE ciudad_id = (SELECT ciudad_id FROM ciudades WHERE codigo = 'popayan')",
    "  AND fecha_observacion = DATE '2026-12-23';",
    "",
    "-- 4. JOIN + GROUP BY: temperatura promedio, mínima, máxima y lluvia acumulada por ciudad",
    "SELECT c.nombre AS ciudad, c.departamento, f.codigo AS fuente,",
    "       COUNT(*) AS dias,",
    "       ROUND(AVG(o.temp_avg_c), 2) AS temp_promedio_c,",
    "       MIN(o.temp_min_c) AS min_c,",
    "       MAX(o.temp_max_c) AS max_c,",
    "       SUM(o.precipitacion_mm) AS lluvia_total_mm",
    "FROM observaciones_climaticas o",
    "JOIN ciudades c ON c.ciudad_id = o.ciudad_id",
    "JOIN fuentes_datos f ON f.fuente_id = o.fuente_id",
    "GROUP BY c.nombre, c.departamento, f.codigo",
    "ORDER BY temp_promedio_c DESC;",
    "",
    "-- 5. Consulta por rango de fechas (2026-12-23 a 2026-12-26)",
    "SELECT c.nombre AS ciudad, o.fecha_observacion, o.temp_min_c, o.temp_avg_c, o.temp_max_c, o.precipitacion_mm",
    "FROM observaciones_climaticas o",
    "JOIN ciudades c ON c.ciudad_id = o.ciudad_id",
    "WHERE o.fecha_observacion BETWEEN DATE '2026-12-23' AND DATE '2026-12-26'",
    "ORDER BY o.fecha_observacion, c.nombre;",
    "",
    "-- 6. Plan de ejecución (EXPLAIN) de consulta representativa",
    "EXPLAIN SELECT c.nombre, ROUND(AVG(o.temp_avg_c), 2) AS avg_c",
    "FROM observaciones_climaticas o",
    "JOIN ciudades c ON c.ciudad_id = o.ciudad_id",
    "WHERE o.fecha_observacion BETWEEN DATE '2026-12-23' AND DATE '2026-12-26'",
    "GROUP BY c.nombre;",
])

with open(OUT, "w", encoding="utf-8") as f:
    f.write("\n".join(lines) + "\n")
print("Generated:", OUT, f"({len(lines)} lines)")
