-- Taller 2 AWS — Módulo 10 (Laboratorio 10A: Amazon RDS PostgreSQL privado)
-- Procedencia de datos: Open-Meteo API consultada vía http://3.142.124.252/api/weather/<ciudad> (2026-12-23)

DROP TABLE IF EXISTS observaciones_climaticas;
DROP TABLE IF EXISTS ciudades;
DROP TABLE IF EXISTS fuentes_datos;

CREATE TABLE fuentes_datos (
    fuente_id SERIAL PRIMARY KEY,
    codigo VARCHAR(40) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    tipo VARCHAR(30) NOT NULL CHECK (tipo IN ('API_PUBLICA', 'ESTACION_LOCAL', 'SINTETICO')),
    url_referencia TEXT NOT NULL,
    creado_en TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE ciudades (
    ciudad_id SERIAL PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(80) NOT NULL,
    departamento VARCHAR(80) NOT NULL,
    latitud NUMERIC(7,4) NOT NULL,
    longitud NUMERIC(7,4) NOT NULL,
    altitud_m INTEGER NOT NULL CHECK (altitud_m >= 0)
);

CREATE TABLE observaciones_climaticas (
    observacion_id SERIAL PRIMARY KEY,
    ciudad_id INTEGER NOT NULL REFERENCES ciudades(ciudad_id) ON DELETE RESTRICT,
    fuente_id INTEGER NOT NULL REFERENCES fuentes_datos(fuente_id) ON DELETE RESTRICT,
    fecha_observacion DATE NOT NULL,
    temp_min_c NUMERIC(4,1) NOT NULL,
    temp_avg_c NUMERIC(4,1) NOT NULL,
    temp_max_c NUMERIC(4,1) NOT NULL,
    precipitacion_mm NUMERIC(5,1) NOT NULL CHECK (precipitacion_mm >= 0),
    humedad_pct SMALLINT CHECK (humedad_pct BETWEEN 0 AND 100),
    viento_kmh NUMERIC(5,1) CHECK (viento_kmh >= 0),
    actualizado_en TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_rango_temp CHECK (temp_min_c <= temp_avg_c AND temp_avg_c <= temp_max_c),
    CONSTRAINT uq_obs_ciudad_fecha_fuente UNIQUE (ciudad_id, fecha_observacion, fuente_id)
);

CREATE INDEX idx_obs_ciudad_fecha ON observaciones_climaticas (ciudad_id, fecha_observacion);
CREATE INDEX idx_obs_fecha ON observaciones_climaticas (fecha_observacion);

-- Inserción de fuente oficial Open-Meteo
INSERT INTO fuentes_datos (codigo, nombre, tipo, url_referencia)
VALUES ('open-meteo-live', 'Open-Meteo Forecast API', 'API_PUBLICA', 'https://api.open-meteo.com/v1/forecast');

-- Inserción de ciudades colombianas
INSERT INTO ciudades (codigo, nombre, departamento, latitud, longitud, altitud_m) VALUES ('popayan', 'Popayán', 'Cauca', 2.4448, -76.6147, 1760);
INSERT INTO ciudades (codigo, nombre, departamento, latitud, longitud, altitud_m) VALUES ('cali', 'Santiago de Cali', 'Valle del Cauca', 3.4516, -76.532, 1018);
INSERT INTO ciudades (codigo, nombre, departamento, latitud, longitud, altitud_m) VALUES ('bogota', 'Bogotá D.C.', 'Cundinamarca', 4.711, -74.0721, 2625);
INSERT INTO ciudades (codigo, nombre, departamento, latitud, longitud, altitud_m) VALUES ('medellin', 'Medellín', 'Antioquia', 6.2442, -75.5812, 1495);

-- Inserción de pronósticos diarios reales de Open-Meteo (4 ciudades x 7 días = 28 registros, 2026-12-23 a 2026-12-29)
-- Nota semántica (PON-14): humedad_pct y viento_kmh corresponden a la medición actual del 2026-12-23; en los días futuros de pronóstico se registra NULL para no replicar mediciones instantáneas.
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-23', 13.9, 19.8, 25.7, 1.2, 78, 6.0 FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'popayan' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-24', 14.4, 20.4, 26.5, 0.9, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'popayan' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-25', 15.1, 20.1, 25.1, 17.5, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'popayan' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-26', 16.1, 20.0, 23.9, 12.5, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'popayan' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-27', 14.4, 20.3, 26.2, 4.7, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'popayan' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-28', 16.3, 21.0, 25.7, 15.2, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'popayan' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-29', 16.2, 20.6, 25.0, 13.5, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'popayan' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-23', 21.2, 25.5, 29.8, 0.9, 71, 2.9 FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'cali' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-24', 21.4, 25.8, 30.2, 0.6, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'cali' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-25', 20.8, 24.6, 28.5, 6.8, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'cali' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-26', 20.0, 23.6, 27.3, 19.2, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'cali' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-27', 20.7, 24.8, 28.9, 10.5, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'cali' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-28', 20.3, 23.5, 26.7, 12.4, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'cali' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-29', 20.4, 23.5, 26.6, 3.5, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'cali' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-23', 9.9, 16.2, 22.5, 0.2, 61, 8.6 FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'bogota' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-24', 9.5, 16.1, 22.7, 0.1, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'bogota' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-25', 8.9, 16.1, 23.4, 0.2, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'bogota' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-26', 11.4, 17.0, 22.6, 3.2, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'bogota' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-27', 12.9, 17.4, 21.8, 2.4, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'bogota' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-28', 11.7, 16.9, 22.0, 3.0, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'bogota' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-29', 11.5, 16.7, 21.9, 8.8, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'bogota' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-23', 18.0, 23.7, 29.4, 0.0, 67, 6.1 FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'medellin' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-24', 18.0, 24.4, 30.7, 0.0, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'medellin' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-25', 18.5, 23.6, 28.8, 3.4, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'medellin' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-26', 17.3, 23.6, 29.8, 0.3, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'medellin' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-27', 18.4, 23.9, 29.3, 4.2, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'medellin' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-28', 18.2, 22.9, 27.6, 4.5, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'medellin' AND f.codigo = 'open-meteo-live';
INSERT INTO observaciones_climaticas (ciudad_id, fuente_id, fecha_observacion, temp_min_c, temp_avg_c, temp_max_c, precipitacion_mm, humedad_pct, viento_kmh) SELECT ci.ciudad_id, f.fuente_id, DATE '2026-12-29', 18.0, 23.1, 28.3, 7.2, NULL, NULL FROM ciudades ci, fuentes_datos f WHERE ci.codigo = 'medellin' AND f.codigo = 'open-meteo-live';

-- 1. Inspección del esquema (tablas, restricciones e índices)
\dt
\d observaciones_climaticas

-- 2. SELECT básico
SELECT ciudad_id, codigo, nombre, departamento, altitud_m FROM ciudades ORDER BY nombre;

-- 3. UPDATE controlado sobre una observación y verificación
UPDATE observaciones_climaticas
SET precipitacion_mm = precipitacion_mm + 0.1, actualizado_en = NOW()
WHERE ciudad_id = (SELECT ciudad_id FROM ciudades WHERE codigo = 'popayan')
  AND fecha_observacion = DATE '2026-12-23';

-- 4. JOIN + GROUP BY: temperatura promedio, mínima, máxima y lluvia acumulada por ciudad
SELECT c.nombre AS ciudad, c.departamento, f.codigo AS fuente,
       COUNT(*) AS dias,
       ROUND(AVG(o.temp_avg_c), 2) AS temp_promedio_c,
       MIN(o.temp_min_c) AS min_c,
       MAX(o.temp_max_c) AS max_c,
       SUM(o.precipitacion_mm) AS lluvia_total_mm
FROM observaciones_climaticas o
JOIN ciudades c ON c.ciudad_id = o.ciudad_id
JOIN fuentes_datos f ON f.fuente_id = o.fuente_id
GROUP BY c.nombre, c.departamento, f.codigo
ORDER BY temp_promedio_c DESC;

-- 5. Consulta por rango de fechas (2026-12-23 a 2026-12-26)
SELECT c.nombre AS ciudad, o.fecha_observacion, o.temp_min_c, o.temp_avg_c, o.temp_max_c, o.precipitacion_mm
FROM observaciones_climaticas o
JOIN ciudades c ON c.ciudad_id = o.ciudad_id
WHERE o.fecha_observacion BETWEEN DATE '2026-12-23' AND DATE '2026-12-26'
ORDER BY o.fecha_observacion, c.nombre;

-- 6. Plan de ejecución (EXPLAIN) de consulta representativa
EXPLAIN SELECT c.nombre, ROUND(AVG(o.temp_avg_c), 2) AS avg_c
FROM observaciones_climaticas o
JOIN ciudades c ON c.ciudad_id = o.ciudad_id
WHERE o.fecha_observacion BETWEEN DATE '2026-12-23' AND DATE '2026-12-26'
GROUP BY c.nombre;
