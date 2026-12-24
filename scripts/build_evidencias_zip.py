"""Empaquetador auditable de Evidencias_Taller_2_AWS.zip por módulos con índice y manifiesto SHA-256."""

import hashlib
import os
import re
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ZIP_PATH = os.path.join(ROOT, "informe", "Evidencias_Taller_2_AWS.zip")

# Mapa explícito (carpeta_en_zip -> lista de rutas relativas en taller-2-aws)
# Excluye estrictamente: credenciales, .pem, .env, backups_locales/*.sql,
# evidencias/originales/ y PDFs de terceros sin autorización de redistribución.
PACKAGE_MAP = {
    "M01_Infraestructura_Global": [
        "evidencias/publicables/M01_E01_infraestructura_global.png",
        "evidencias/publicables/M01_E02_recursos_regionales.png",
        "evidencias/publicables/M01_E03_s3_update_sha256.png",
        "modulos/M01_infraestructura_global/modulo_01_desarrollo.md",
        "modulos/M01_infraestructura_global/hoja_trabajo_01_intro_cloud.md",
        "modulos/M01_infraestructura_global/hoja_trabajo_02_uso_servicios.md",
        "modulos/M01_infraestructura_global/popayan_obs.json",
        "modulos/M01_infraestructura_global/popayan_obs_updated.json",
    ],
    "M02_Estructura_Nube": [
        "evidencias/publicables/M02_E01_regiones_az.png",
        "modulos/M02_estructura_nube/modulo_02_desarrollo.md",
    ],
    "M03_Consola_AWS": [
        "evidencias/publicables/M03_E01_consola_aws.png",
        "modulos/M03_consola/modulo_03_desarrollo.md",
    ],
    "M04_EC2_S3": [
        "evidencias/publicables/M04_E01_ec2_running.png",
        "evidencias/publicables/M04_E02_ec2_web.png",
        "evidencias/publicables/M04_E03_s3_config.png",
        "evidencias/publicables/M04_E04_s3_web.png",
        "modulos/M04_ec2_s3/modulo_04_desarrollo.md",
        "aplicaciones/s3-static-site/index.html",
    ],
    "M07_IAM": [
        "evidencias/publicables/M07_E01_iam_role.png",
        "evidencias/publicables/M07_E02_policy_validation.png",
        "modulos/M07_iam/modulo_07_desarrollo.md",
        "infraestructura/iam/taller2_readonly_policy.json",
        "infraestructura/iam/trust_policy_ec2.json",
    ],
    "M10_Bases_Datos": [
        "evidencias/publicables/M10_E01_rds.png",
        "evidencias/publicables/M10_E02_conectividad_privada.png",
        "evidencias/publicables/M10_E03_modelo_relacional.png",
        "evidencias/publicables/M10_E04_consultas_sql.png",
        "evidencias/publicables/M10_E05_persistencia.png",
        "evidencias/publicables/M10_E06_dynamodb.png",
        "evidencias/publicables/M10_E07_operaciones_nosql.png",
        "evidencias/publicables/M10_E08_query_ciudad_fecha.png",
        "evidencias/publicables/M10_E09_control_costos.png",
        "modulos/M10_bases_datos/modulo_10_desarrollo.md",
        "modulos/M10_bases_datos/schema_and_queries.sql",
        "modulos/M10_bases_datos/pon17_migracion_correctiva.sql",
        "modulos/M10_bases_datos/dynamodb_lab.sh",
        "modulos/M10_bases_datos/live_weather_snapshot.json",
        "modulos/M10_bases_datos/rds_schema.txt",
        "modulos/M10_bases_datos/rds_queries.txt",
        "modulos/M10_bases_datos/rds_persist.txt",
        "modulos/M10_bases_datos/rds_local_restore_verify.txt",
        "modulos/M10_bases_datos/rds_pon17_restore_verify.txt",
    ],
    "M12_Automatizacion": [
        "evidencias/publicables/M12_E01_plantilla_cfn.png",
        "evidencias/publicables/M12_E02_cfn_validate.png",
        "evidencias/publicables/M12_E03_create_complete.png",
        "evidencias/publicables/M12_E04_recursos_outputs.png",
        "evidencias/publicables/M12_E05_update_complete.png",
        "evidencias/publicables/M12_E06_delete_complete.png",
        "evidencias/publicables/M12_E07_eb_app.png",
        "evidencias/publicables/M12_E08_eb_entorno.png",
        "evidencias/publicables/M12_E09_eb_operativa.png",
        "evidencias/publicables/M12_E10_eb_v11.png",
        "evidencias/publicables/M12_E11_eb_logs.png",
        "evidencias/publicables/M12_E12_costos_creditos.png",
        "modulos/M12_automatizacion/modulo_12_desarrollo.md",
        "infraestructura/cloudformation/taller2-stack.yaml",
        "aplicaciones/eb-weather-lite/application.py",
        "aplicaciones/eb-weather-lite/requirements.txt",
    ],
}

SENSITIVE_PATTERNS = [
    re.compile(r"AKIA[0-9A-Z]{16}"),
    re.compile(r"BEGIN (RSA |OPENSSH )?PRIVATE KEY"),
    re.compile(r"arn:aws:[a-z0-9\-]+:[a-z0-9\-]*:\d{12}:"),
    re.compile(r"PGPASSWORD="),
]


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def build_zip() -> None:
    manifest_entries = []
    index_lines = [
        "# Índice de Evidencias — Taller 2 (Práctica de AWS)",
        "",
        "**Estudiante:** Ing. Leonardo Javier Bastidas Moreno  ",
        "**Programa:** Maestría en Computación para el Desarrollo de Aplicaciones Inteligentes — Universidad del Valle  ",
        "**Política de higiene:** todas las capturas incluidas corresponden a versiones saneadas; se excluyen credenciales, llaves privadas, respaldos SQL reales de bases de datos, capturas originales sin sanear y PDFs de terceros sin autorización de redistribución.",
        "",
        "| Carpeta / Módulo | Archivo | Tamaño (bytes) | SHA-256 |",
        "|---|---|---:|---|",
    ]

    files_to_write = []
    for folder, rel_paths in PACKAGE_MAP.items():
        for rel in rel_paths:
            abs_path = os.path.join(ROOT, rel)
            if not os.path.exists(abs_path):
                raise FileNotFoundError(f"Archivo faltante para ZIP: {rel}")
            with open(abs_path, "rb") as f:
                data = f.read()
            # Verificación de ausencia de secretos en archivos de texto
            if os.path.splitext(rel)[1].lower() in {".md", ".json", ".sql", ".sh", ".yaml", ".yml", ".py", ".txt", ".html"}:
                text = data.decode("utf-8", errors="replace")
                for pat in SENSITIVE_PATTERNS:
                    if pat.search(text):
                        raise ValueError(f"Patrón sensible detectado en {rel}: {pat.pattern}")
            arcname = f"{folder}/{os.path.basename(rel)}"
            digest = sha256_bytes(data)
            files_to_write.append((arcname, data))
            manifest_entries.append((digest, arcname))
            index_lines.append(f"| `{folder}` | `{os.path.basename(rel)}` | {len(data)} | `{digest}` |")

    index_bytes = ("\n".join(index_lines) + "\n").encode("utf-8")
    manifest_entries.append((sha256_bytes(index_bytes), "INDICE_EVIDENCIAS.md"))
    manifest_text = "\n".join(f"{digest}  {arcname}" for digest, arcname in sorted(manifest_entries, key=lambda x: x[1])) + "\n"
    manifest_bytes = manifest_text.encode("utf-8")

    with zipfile.ZipFile(ZIP_PATH, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for arcname, data in files_to_write:
            zf.writestr(arcname, data)
        zf.writestr("INDICE_EVIDENCIAS.md", index_bytes)
        zf.writestr("MANIFIESTO_SHA256.txt", manifest_bytes)

    with open(ZIP_PATH, "rb") as f:
        zip_hash = sha256_bytes(f.read())
    print(f"ZIP generado: {ZIP_PATH}")
    print(f"Archivos empaquetados: {len(files_to_write) + 2} (incluye INDICE_EVIDENCIAS.md y MANIFIESTO_SHA256.txt)")
    print(f"Tamaño ZIP: {os.path.getsize(ZIP_PATH)} bytes")
    print(f"SHA-256 ZIP: {zip_hash}")


if __name__ == "__main__":
    build_zip()
