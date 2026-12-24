-- Migración correctiva transaccional (consolidación semántica de pronósticos)
-- Conserva humedad_pct y viento_kmh únicamente en la fecha de extracción actual (2026-12-23)
-- y asigna NULL a las 24 fechas futuras de pronóstico (2026-12-24 a 2026-12-29),
-- alineando el respaldo lógico con el esquema consolidado sin modificar la instancia RDS.

BEGIN;

UPDATE public.observaciones_climaticas
SET humedad_pct = NULL,
    viento_kmh = NULL,
    actualizado_en = now()
WHERE fecha_observacion > DATE '2026-12-23';

COMMIT;
