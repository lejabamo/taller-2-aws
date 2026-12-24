# Módulo 3 — Consola de AWS, Servicios Fundamentales y Caso BMW Group

## 1. Descripción y aplicabilidad de los once servicios solicitados (`Act_9_Intro_AWS.pdf`, p. 7)

| # | Servicio AWS | Categoría | Descripción y propósito | Caso de uso general | Aplicabilidad al Monitor Climático |
|---|---|---|---|---|---|
| 1 | **Amazon S3** | Almacenamiento | Almacenamiento de objetos escalable con alta durabilidad (99,999999999 %) y acceso HTTP/S. | Lagos de datos, respaldos, alojamiento de sitios web estáticos y artefactos. | Alojamiento del sitio web estático (Lab 4B) y archivo de observaciones JSON multirregión (M1). |
| 2 | **Amazon EC2** | Cómputo | Servidores virtuales redimensionables en la nube con control completo del sistema operativo. | Ejecución de aplicaciones web, APIs, contenedores y procesos personalizados. | Ejecución del contenedor Flask/Gunicorn en Taller 1 y servicio web independiente en Lab 4A. |
| 3 | **Amazon EBS** | Almacenamiento | Volúmenes de almacenamiento en bloques persistentes para instancias EC2. | Discos de sistema operativo, bases de datos en EC2 y almacenamiento transaccional. | Volumen raíz `gp3` de 8 GiB para el sistema Ubuntu y las capas de Docker en EC2. |
| 4 | **Amazon RDS** | Bases de datos | Servicio administrado de bases de datos relacionales (PostgreSQL, MySQL, MariaDB, Oracle, SQL Server). | Aplicaciones transaccionales que requieren SQL, integridad referencial y respaldos automatizados. | Persistencia relacional de ciudades y series históricas meteorológicas en Lab 10A (PostgreSQL). |
| 5 | **Amazon DynamoDB** | Bases de datos | Base de datos NoSQL clave-valor y documental completamente administrada con latencia de milisegundos. | Sesiones de usuario, telemetría IoT, catálogos de alto volumen y lecturas por clave. | Registro y consulta rápida de observaciones climáticas por ciudad y marca temporal en Lab 10B. |
| 6 | **AWS Lambda** | Cómputo serverless | Ejecución de código orientado a eventos sin aprovisionar ni administrar servidores. | Procesamiento automático ante cargas en S3, APIs ligeras, tareas programadas. | Candidato para ingesta periódica automática desde Open-Meteo hacia S3 o DynamoDB. |
| 7 | **Amazon VPC** | Redes | Red virtual lógica y aislada dentro de AWS con control de subredes, tablas de rutas y firewalls. | Aislamiento de entornos productivos, separación de capas públicas y privadas. | Red virtual que aloja las instancias EC2 y restringe el acceso a bases de datos RDS. |
| 8 | **AWS IAM** | Seguridad | Gestión centralizada de identidades (usuarios, grupos, roles) y políticas de permisos granulares. | Control de acceso por mínimo privilegio entre personas, servicios y aplicaciones. | Rol de solo lectura sobre el bucket S3 del Monitor Climático sin usar credenciales raíz (M7). |
| 9 | **AWS CloudTrail** | Gobernanza y auditoría | Registro continuo de llamadas a las APIs de AWS y eventos de actividad de la cuenta. | Auditoría de seguridad, trazabilidad de cambios de configuración y cumplimiento normativo. | Trazabilidad de creación/modificación de recursos `Project=Taller2-AWS` *(servicio estudiado)*. |
| 10 | **Amazon CloudWatch** | Observabilidad | Recolección y monitoreo de métricas operativas, registros (*logs*) y alarmas automatizadas. | Supervisión de CPU en EC2, alertas de consumo y diagnóstico de errores en producción. | Monitoreo de uso de CPU/red en EC2 y registro de eventos de aplicación *(servicio estudiado)*. |
| 11 | **Amazon Redshift** | Analítica / Data Warehouse | Almacén de datos columnar a escala de petabytes para consultas analíticas SQL masivas (OLAP). | Inteligencia de negocios, agregaciones históricas sobre grandes volúmenes corporativos. | Analítica climatológica plurianual a gran escala *(solo estudiado; excluido de despliegue por costo)*. |

---

## 2. Estudio de caso empresarial oficial: BMW Group

**Fuente primaria consultada:** Amazon Web Services — *BMW Group Case Study: Building with the Agility Needed to Democratize Data Usage at Scale* ([https://aws.amazon.com/solutions/case-studies/bmw-group-case-study/](https://aws.amazon.com/solutions/case-studies/bmw-group-case-study/)).

### 2.1 Problema empresarial y situación inicial
BMW Group necesitaba centralizar y aprovechar datos provenientes de millones de vehículos conectados, manufactura y operaciones comerciales alrededor del mundo. Su infraestructura de lago de datos local (*on-premises*) presentaba rigidez para escalar ante el crecimiento continuo de telemetría vehicular y generaba silos entre unidades de negocio, dificultando que analistas y equipos de dominio accedieran con agilidad a los datos para tomar decisiones e innovar.

### 2.2 Servicios AWS utilizados y solución implementada
BMW Group migró y evolucionó su plataforma hacia el **Cloud Data Hub (CDH)** sobre AWS, estructurado como una arquitectura nativa en la nube inspirada en principios de *data mesh* (donde distintos dominios actúan como proveedores y consumidores internos de productos de datos):
- **Amazon S3:** capa central de almacenamiento del lago de datos, separada en capas lógicas (datos crudos/fuente, datos preparados en formato Parquet y capa semántica).
- **AWS Glue y AWS Glue Data Catalog:** catálogo unificado de metadatos, definición de tablas y orquestación de procesos ETL sin servidores.
- **Amazon Athena y Amazon QuickSight:** consultas analíticas *serverless* y tableros de inteligencia de negocios distribuidos a divisiones globales.
- **Amazon SageMaker y Amazon Bedrock:** democratización de capacidades de *machine learning* e inteligencia artificial generativa para que expertos de dominio puedan entrenar modelos y consultar grandes volúmenes de datos sin depender exclusivamente de especialistas en infraestructura.

### 2.3 Resultados documentados por AWS
De acuerdo con la documentación oficial publicada por AWS sobre el *Cloud Data Hub* de BMW Group:
- La plataforma gestiona **más de 20 petabytes (PB)** de datos empresariales y procesa una ingesta promedio de **más de 100 terabytes (TB) diarios**, incluyendo telemetría y diagnósticos provenientes de millones de vehículos conectados.
- La separación por dominios y la disponibilidad de herramientas administradas redujeron los silos internos, habilitando a miles de usuarios internos (ingenieros de datos, analistas y científicos de datos) para publicar y consumir conjuntos de datos de forma gobernada.
- El uso de servicios administrados y *serverless* aceleró la entrega de analítica en tiempo cercano al real y casos de uso de conducción asistida, eficiencia operativa y experiencia en el vehículo.

*(Nota de rigor: no se incluyen porcentajes de ahorro ni métricas adicionales no respaldadas por la fuente oficial consultada).*

### 2.4 Aplicabilidad al Monitor Climático de Colombia
Aunque a una escala académica mucho menor, el patrón arquitectónico de BMW Group aporta tres lecciones directamente aplicables al **Monitor Climático de Colombia**:
1. **Desacoplar almacenamiento y cómputo:** almacenar observaciones históricas crudas y procesadas en **Amazon S3** independientemente de las instancias **EC2** que sirven la aplicación web.
2. **Separar cargas operativas y analíticas:** combinar almacenamiento rápido para consultas puntuales (**RDS/DynamoDB**) con almacenamiento de objetos (**S3**) preparado para análisis futuro.
3. **Priorizar servicios administrados:** delegar la gestión de infraestructura repetitiva (como el almacenamiento en S3 o las bases de datos administradas) para concentrar el esfuerzo en la calidad de los datos y los modelos de análisis.
