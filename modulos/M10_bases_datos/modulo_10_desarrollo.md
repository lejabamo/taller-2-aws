# Módulo 10 — Bases de Datos en AWS (RDS, DynamoDB y Redshift)

## 1. Fundamentación conceptual: SQL, NoSQL y analítica en la nube

### 1.1 Bases de datos relacionales (SQL) vs. no relacionales (NoSQL)
- **Bases de datos relacionales (SQL):** organizan los datos en tablas con esquema rígido, claves primarias y foráneas, integridad referencial y transacciones **ACID** (*Atomicity, Consistency, Isolation, Durability*). Sobresalen en consultas relacionales complejas (`JOIN`, `GROUP BY`, agregaciones) y relaciones bien definidas entre entidades.
- **Bases de datos no relacionales (NoSQL):** emplean modelos flexibles (clave-valor, documental, columnar o grafos) optimizados para patrones de acceso conocidos a alta velocidad y gran escala horizontal, permitiendo elegir entre consistencia eventual o fuertemente consistente por lectura.

### 1.2 Servicios administrados de bases de datos en AWS

| Servicio | Paradigma | Motor / Modelo | Escalabilidad | Consistencia y disponibilidad | Caso ideal |
|---|---|---|---|---|---|
| **Amazon RDS** | Relacional (OLTP) | PostgreSQL, MySQL, MariaDB, Oracle, SQL Server | Vertical (clase de instancia) y horizontal en lecturas (Read Replicas) | ACID estricto; alta disponibilidad opcional vía Multi-AZ | Sistemas transaccionales, catálogos normalizados y reportes SQL relacionales. |
| **Amazon DynamoDB** | NoSQL clave-valor / documental | Tablas con clave de partición (`PK`) y ordenamiento (`SK`) | Horizontal automática transparente (On-Demand o aprovisionada) | Lecturas con consistencia eventual o fuerte; replicación automática multi-AZ | Telemetría IoT, sesiones, consultas rápidas por clave/rango temporal. |
| **Amazon Redshift** | Almacén de datos analítico (OLAP) | Almacenamiento columnar masivamente paralelo (MPP) | Horizontal por nodos o Redshift Serverless | Optimizado para agregaciones históricas masivas (petabytes) | Inteligencia de negocios y analítica plurianual *(solo estudiado; no desplegado por costo)*. |

### 1.3 Escalabilidad vertical vs. horizontal y comparación económica
- **Escalabilidad vertical (*scale up*):** incrementa vCPU y RAM de un mismo servidor (ej. cambiar RDS de `db.t4g.micro` a `db.t4g.medium`); simple pero con techo físico y posible ventana de reinicio.
- **Escalabilidad horizontal (*scale out*):** distribuye particiones y carga entre múltiples nodos (nativa en DynamoDB).
- **Comparación económica en laboratorio:**
  - **RDS PostgreSQL (`db.t4g.micro` Single-AZ, 20 GiB `gp3`, sin acceso público):** ~\$0.016/h de cómputo + ~\$0.115/GB-mes de almacenamiento (~2,30 USD/mes si permanece activo 24/7; < \$0.06 en sesión de laboratorio de 2–3 h). Cobra por hora encendida aunque no reciba consultas.
  - **DynamoDB (`PAY_PER_REQUEST` / On-Demand):** cobra únicamente por solicitudes de lectura/escritura (\$1.25 por millón de WRU / \$0.25 por millón de RRU) y almacenamiento (\$0.25/GB-mes). Para cargas académicas (< 100 ítems) el costo es prácticamente \$0.00 USD.
  - **Amazon Redshift:** requiere nodos dedicados o RPU Serverless con costo horario significativamente mayor; se descarta su despliegue en este laboratorio por control presupuestal.

---

## 2. Dos escenarios concretos de decisión SQL vs. NoSQL (Monitor Climático de Colombia)

### Escenario 1 — Catálogo geográfico, auditoría de fuentes y reportes estadísticos (Decisión: **SQL — Amazon RDS PostgreSQL**)
- **Necesidad:** administrar el maestro de ciudades (departamento, altitud, coordenadas), el registro de proveedores meteorológicos (`fuentes_datos`) y las observaciones históricas con integridad referencial, evitando observaciones duplicadas para una misma ciudad/fecha/fuente y permitiendo consultas analíticas ad-hoc (`JOIN`, `GROUP BY`, promedios por departamento y rangos de fecha).
- **Justificación:** el modelo normalizado en tres tablas con claves foráneas, restricciones `CHECK`/`UNIQUE` y soporte nativo de `JOIN` y `EXPLAIN` hace que **Amazon RDS PostgreSQL** sea la opción más limpia y mantenible.

### Escenario 2 — Ingesta de alta frecuencia de telemetría por ciudad y consulta inmediata por ventana temporal (Decisión: **NoSQL — Amazon DynamoDB**)
- **Necesidad:** recibir lecturas periódicas cada minuto desde estaciones o llamadas programadas a Open-Meteo y responder en milisegundos consultas del tipo *"últimas lecturas de Popayán entre fecha A y fecha B"* sin pagar por servidores ociosos en horas de baja demanda.
- **Justificación:** modelando la clave compuesta `PK = CIUDAD#<NOMBRE>` y `SK = FECHA#<YYYY-MM-DD>`, **Amazon DynamoDB** resuelve la consulta mediante `Query` directa sobre una sola partición (evitando `Scan`), ofrece escritura condicional atómica contra duplicados y escala horizontalmente bajo demanda con costo proporcional al uso real.
