# Actividad 9 — Taller 2: Práctica de Amazon Web Services (AWS)

**Universidad del Valle · Facultad de Ingeniería**  
**Programa:** Maestría en Computación para el Desarrollo de Aplicaciones Inteligentes  
**Asignatura:** Computación Distribuida y Frameworks para Aplicaciones Inteligentes  
**Estudiante:** Ing. Leonardo Javier Bastidas Moreno (`leonardo.bastidas@correounivalle.edu.co`)  
**Caso transversal:** Monitor Climático de Colombia — Infraestructura y Servicios AWS  
**Estado del documento:** Versión consolidada — Siete módulos obligatorios completados (M1, M2, M3, M4, M7, M10 y M12)  

---

## 1. Introducción y objetivos

Este documento presenta el desarrollo académico y práctico del Taller 2 (Actividad 9, 15 % de la evaluación del curso), enfocado en la comprensión y aplicación de los servicios fundamentales de Amazon Web Services (AWS). Como hilo conductor técnico se adopta la evolución arquitectónica del **Monitor Climático de Colombia** implementado en el Taller 1, diferenciando explícitamente entre servicios estudiados, configurados y efectivamente desplegados.

Esta primera entrega consolidada abarca los **Módulos 1, 2 y 3**: infraestructura global y comparación regional, estructuras de la nube (Región, Zona de Disponibilidad, Ubicación de Borde, modelos IaaS/PaaS/SaaS y caracterización de Amazon EC2), exploración de la consola de AWS, análisis de los once servicios fundamentales y estudio del caso empresarial oficial de **BMW Group**.

---

## 2. Alcance y metodología

El desarrollo combina tres fuentes complementarias: la guía institucional (*Introducción rápida a AWS*, 13 páginas), la descripción oficial de la actividad en Canvas y la documentación técnica vigente de AWS. Todas las prácticas se ejecutan sobre una cuenta en modalidad **AWS Free Plan** (con créditos promocionales activos) manteniendo intacta la instancia `taller1-weather-ec2` del Taller 1 y aplicando etiquetado `Project=Taller2-AWS` para trazabilidad y control de costos.

---

## 3. Módulo 1 — Infraestructura Global de AWS

### 3.1 Fundamentos de computación en la nube e inicio de AWS
- **Informática en la nube:** provisión bajo demanda de cómputo, almacenamiento, bases de datos y redes a través de Internet con facturación según consumo efectivo (*pay-as-you-go*).
- **Motivos de adopción empresarial:** sustitución de gasto de capital (CapEx) por gasto variable (OpEx), economías de escala, elasticidad sin estimación rígida de capacidad, rapidez de aprovisionamiento, menor carga operativa en centros de datos físicos y alcance global en minutos.
- **Tipos de servicios:** clasificación por modelo de servicio (**IaaS**, **PaaS**, **SaaS**) y por modelo de despliegue (nube pública, privada e híbrida).
- **Inicio de AWS:** lanzado comercialmente en **2006** con sus tres servicios fundacionales: **Amazon S3** (marzo de 2006), **Amazon SQS** (julio de 2006, con beta previa en 2004) y **Amazon EC2** (agosto de 2006).

### 3.2 Desarrollo de hojas de trabajo originales
Las dos hojas de trabajo enlazadas en la guía (`AICv1-ES-Worksheet-S01M01-01-IntroCloudComputing.pdf` y `AICv1-ES-Worksheet-S01M01-02-UsingCloudServices.pdf`) fueron descargadas desde el repositorio académico y resueltas íntegramente:
- **Hoja 1 (*Introducción a la informática en la nube*):** definiciones propias de nube, almacenamiento en la nube, AWS y servidor; seis beneficios empresariales; tabla descriptiva de **EC2, RDS, CloudFront y S3**; y análisis del impacto social de la nube (acceso tecnológico, servicios digitales y retos de soberanía de datos y ciberseguridad).
- **Hoja 2 (*Uso de los servicios en la nube*):** análisis de cuatro casos prácticos —*AnyCompany Lighting* (IoT Core, S3, SageMaker y Lambda), *Example Stock Corp.* (nube híbrida con VPC, Direct Connect/VPN, IAM, KMS, CloudTrail y EC2), *AnyCompany Gaming* (EC2/GameLift multirregión, DynamoDB Global Tables y CloudFront) y *Ejemplo Clothing Corp.* (S3/Beanstalk, RDS, Athena y QuickSight).

### 3.3 Comparación regional y práctica en Amazon S3 (`us-east-2` vs. `us-east-1`)
Se compararon las regiones **`us-east-2` (Ohio — 3 AZs)** y **`us-east-1` (Norte de Virginia — 6 AZs, sede de planos de control globales como IAM y Billing)**. Ambas presentan tarifas base equivalentes para S3 Standard (\$0.023/GB-mes) y EC2 `t3.micro` Linux (\$0.0104/h).

En la práctica real se creó el bucket privado **`taller2-clima-us-east-2-lejabamo`** en `us-east-2` con bloqueo de acceso público activo, cifrado SSE-S3 y etiqueta `Project=Taller2-AWS`, verificando creación (`popayan_obs.json`, 244 B), consulta de metadatos, actualización (`popayan_obs_updated.json`, 260 B) y descarga desde consola (**Figura 1B**). Al intentar crear un segundo bucket en `us-east-1`, AWS mostró la restricción real del **AWS Free Plan**, el cual asigna el proyecto a una única región comercial (`us-east-2`) salvo actualización a un plan de pago (**Figura 1A**). En cumplimiento del control de costos, no se cambió de plan y se documentó la limitación observada.

---

## 4. Módulo 2 — Estructura de la Nube y Amazon EC2

### 4.1 Región, Zona de Disponibilidad y Ubicación de Borde
Una **Región** agrupa centros de datos en un área geográfica aislada; una **Zona de Disponibilidad (AZ)** corresponde a uno o más centros de datos físicamente separados con energía y fibra redundante dentro de una región; y una **Ubicación de Borde (Edge Location)** acerca contenido en caché y resolución DNS (CloudFront, Route 53) al usuario final para reducir latencia (**Figura 2**).

### 4.2 Comparativa IaaS, PaaS y SaaS y escenario integrado
En el **Monitor Climático de Colombia**, los tres modelos conviven de forma complementaria: **IaaS** (`Amazon EC2` + `EBS`) aloja el contenedor Flask/Docker con control del sistema operativo; **PaaS** (`Amazon RDS` / `Elastic Beanstalk`) abstrae el mantenimiento del motor de base de datos o el despliegue web; y **SaaS** (`GitHub`, correo institucional y documentación colaborativa) soporta el ciclo de desarrollo sin administrar servidores propios.

### 4.3 Exploración real y selección de Amazon EC2
Al explorar el catálogo real de **EC2 → Tipos de instancia** en `us-east-2` (1.237 tipos disponibles, **Figura 3**), se contrastaron las familias de propósito general (`t3`, `t4g`, `m6i`), cómputo (`c6i`), memoria (`r6i`), almacenamiento (`i4i`) y aceleradas (`g5`). Para las cargas HTTP ligeras del Monitor Climático se justifica la familia **`t3.micro`** (2 vCPU *burstable*, 1 GiB RAM, `x86_64`, volumen `gp3` de 8 GiB dentro de VPC con Security Group restringido).

---

## 5. Módulo 3 — Consola de AWS, Servicios Fundamentales y Caso BMW Group

Se recorrió la Consola de Administración de AWS (**Figura 4**), clasificando y documentando los **once servicios exigidos** (Amazon S3, EC2, EBS, RDS, DynamoDB, Lambda, VPC, IAM, CloudTrail, CloudWatch y Redshift) junto con su caso de uso y aplicabilidad específica al Monitor Climático.

### Caso empresarial oficial: BMW Group (*Cloud Data Hub*)
Consultando la publicación oficial de AWS ([BMW Group Case Study](https://aws.amazon.com/solutions/case-studies/bmw-group-case-study/)), BMW Group migró su lago de datos local rígido hacia el **Cloud Data Hub (CDH)** sobre AWS bajo principios de *data mesh*, integrando **Amazon S3** (capas cruda, Parquet y semántica), **AWS Glue / Data Catalog**, **Amazon Athena**, **Amazon QuickSight**, **Amazon SageMaker** y **Amazon Bedrock**. Según la fuente oficial, la plataforma gestiona **más de 20 petabytes (PB)** de datos e ingiere **más de 100 terabytes (TB) diarios** procedentes de millones de vehículos conectados, eliminando silos entre divisiones globales. Su patrón arquitectónico —desacoplar almacenamiento en S3 del cómputo y priorizar servicios administrados— orienta el diseño evolutivo del Monitor Climático.

---

## 6. Módulo 4 — Servidores Virtuales (EC2) y Sitio Web Estático (S3)

- **Lab 4A (`taller2-weather-ec2`):** instancia independiente `t3.micro` (Ubuntu, `us-east-2a`, etiqueta `Project=Taller2-AWS`), grupo de seguridad `taller2-weather-sg` (SSH `22` restringido a IP administrativa `/32`, HTTP `80` en `0.0.0.0/0`), contenedor `weather-service-t2` reutilizando `leobas007/colombia-weather-service:1.0`. Verificado `HTTP 200 OK` en [http://3.142.124.252/](http://3.142.124.252/) y [http://3.142.124.252/health](http://3.142.124.252/health) (`hostname: e0658347d485`).
- **Lab 4B (`taller2-clima-web-lejabamo`):** bucket independiente con alojamiento web estático habilitado, política `PublicReadIndexOnly` acotada únicamente a `index.html` (sin desactivar bloqueo público global de la cuenta ni tocar el bucket privado del Módulo 1). Verificado `HTTP 200 OK` en [http://taller2-clima-web-lejabamo.s3-website.us-east-2.amazonaws.com/](http://taller2-clima-web-lejabamo.s3-website.us-east-2.amazonaws.com/).
- **Contraprueba S3 misma clave (`demo/popayan_sintetico.json`):** v1 SHA-256 `429c9bd5ebc51a552666a6dceb9732c42d3cc1f588512eb6ac25739c3d6f4382` → v2 SHA-256 `5f5c7a01676d13ac725688c327fe48096c14e5632dc053a52c3da75de2b42560` (datos sintéticos demostrativos).

## 7. Módulo 7 — Seguridad AWS IAM

- Documentado el Modelo de Responsabilidad Compartida, Users, Groups, Roles, políticas administradas/personalizadas, MFA, credenciales temporales (STS), principio de mínimo privilegio y tabla comparativa IAM vs. Security Groups (`modulos/M07_iam/modulo_07_desarrollo.md`).
- Creado `Taller2WeatherReadOnlyRole` con `Taller2WeatherReadOnlyPolicy` (lectura exclusiva `s3:GetObject` y `s3:ListBucket` sobre `demo/*` de `taller2-clima-us-east-2-lejabamo`, sin claves permanentes).
- **Simulación (`aws iam simulate-principal-policy`, contexto `us-east-2`):**
  1. `s3:GetObject` sobre `demo/popayan_sintetico.json` → `allowed`
  2. `s3:PutObject` sobre `demo/popayan_sintetico.json` → `implicitDeny`
  3. `s3:DeleteObject` sobre `demo/popayan_sintetico.json` → `implicitDeny`
  4. `s3:GetObject` sobre `taller2-clima-web-lejabamo/index.html` → `implicitDeny`

---

## 8. Módulo 10 — Bases de Datos en AWS (RDS PostgreSQL y DynamoDB)

- **Fundamentación (`T2-12`):** comparación técnica y económica de Amazon RDS, DynamoDB y Redshift (solo estudiado, no desplegado por costo) y dos escenarios de selección SQL vs. NoSQL sobre el Monitor Climático (`modulos/M10_bases_datos/modulo_10_desarrollo.md`).
- **Lab 10A — RDS PostgreSQL privado (`taller2-clima-pg`):** PostgreSQL 18.3, `db.t4g.micro`, Single-AZ (`us-east-2b`), 20 GiB `gp3`, `PubliclyAccessible=false`, backups=0, SG exclusivo `taller2-rds-sg` permitiendo TCP 5432 únicamente desde `taller2-weather-sg`. Esquema normalizado (`fuentes_datos`, `ciudades`, `observaciones_climaticas`), 28 pronósticos diarios reales de Open-Meteo (23–29 dic 2026; humedad/viento actuales diferenciados con `NULL` en días futuros en el script revisado), `SELECT`, `UPDATE` demostrativo (+0,1 mm Popayán), `JOIN`, `GROUP BY` (Santiago de Cali **24,47 °C**, Medellín 23,60 °C, Popayán 20,31 °C, Bogotá D.C. 16,63 °C), consulta por rango de fechas, `EXPLAIN` (`Bitmap Index Scan on idx_obs_fecha`), control de duplicados (`uq_obs_ciudad_fecha_fuente`), persistencia verificada por reconexión independiente y respaldo lógico `pg_dump` (SHA-256 `36d3f264...`) restaurado en PostgreSQL 18 local aislado (`1 fuente | 4 ciudades | 28 registros`).
- **Lab 10B — DynamoDB On-Demand (`taller2-clima-observaciones`):** `PAY_PER_REQUEST`, `PK`/`SK`, script idempotente (`dynamodb_lab.sh`) reproduciendo 4 ítems demostrativos, `GetItem`, `UpdateItem`, `Query` Popayán (`Count: 3`, sin `Scan`), `Query` Cali (`Count: 1`) y escritura condicional (`ConditionalCheckFailedException`).

## 9. Módulo 12 — Automatización de Despliegues (CloudFormation y Elastic Beanstalk)

- **Lab 12A — AWS CloudFormation (`taller2-cfn-demo`):** plantilla YAML `infraestructura/cloudformation/taller2-stack.yaml` (bucket S3 privado con SSE-S3, bloqueo público y ciclo de vida parametrizado, `Project=Taller2-AWS`). Ciclo completo verificado: `validate-template` → `CREATE_COMPLETE` → `UPDATE_COMPLETE` (`RetentionDays: 30→45`, `Lab-M12-Updated`) → `DELETE_COMPLETE`.
- **Lab 12B — AWS Elastic Beanstalk (`taller2-clima-eb` / `taller2-clima-eb-env`):** `SingleInstance`, `t3.micro`, Python 3.12 / AL2023, sin Load Balancer ni NAT Gateway, `Project=Taller2-AWS`. URL en vivo: [http://taller2-clima-eb-env.eba-uipwirg3.us-east-2.elasticbeanstalk.com/](http://taller2-clima-eb-env.eba-uipwirg3.us-east-2.elasticbeanstalk.com/) (`Green / Ready`). Verificado despliegue `v1.0` → actualización `v1.1` → **rollback `v1.0`** y auditoría de eventos.
- **Comparación arquitectónica:** EC2 directo vs. Elastic Beanstalk vs. CloudFormation (`modulos/M12_automatizacion/modulo_12_desarrollo.md`), aclarando que CloudFormation complementa tanto a EC2 como a Elastic Beanstalk.
- **Auditoría de créditos (`M12_E12`):** \$100.00 iniciales (`AWS Free Tier`) + \$20.00 (`Explore AWS: RDS`) + \$20.00 (`Explore AWS: DynamoDB`) = **\$140.00 USD disponibles**; costo neto a pagar \$0.00 USD.

---

## 10. Arquitectura Integrada y Diferenciación de Recursos

- **Componentes efectivamente integrados en vivo (`us-east-2`):** portal estático S3 (`taller2-clima-web-lejabamo`) enlazado al servicio web Docker en EC2 (`taller2-weather-ec2`, `3.142.124.252`), que consulta Open-Meteo API vía HTTPS y dispone de conectividad privada VPC (TCP 5432) hacia RDS PostgreSQL (`taller2-clima-pg`) mediante `taller2-rds-sg`.
- **Laboratorios independientes:** bucket privado M1 (`taller2-clima-us-east-2-lejabamo`), rol IAM (`Taller2WeatherReadOnlyRole` validado mediante Policy Simulator), tabla DynamoDB (`taller2-clima-observaciones`), stack CloudFormation (`taller2-cfn-demo`, eliminado con `DELETE_COMPLETE`), aplicación PaaS Elastic Beanstalk (`taller2-clima-eb-env`, `SingleInstance`) e instancia protegida del Taller 1 (`taller1-weather-ec2`, `18.116.235.9`, intacta).

## 11. Síntesis Técnica, Limitaciones y Lecciones Aprendidas

- **EC2 vs. Elastic Beanstalk:** EC2 brinda control completo del sistema operativo y contenedores a cambio de administración manual; Elastic Beanstalk abstrae el runtime Python 3.12 y agiliza despliegues versionados (`v1.0 → v1.1` en ~24 s) y *rollback* (~25 s).
- **Infraestructura como Código (IaC):** CloudFormation permite validación previa, parametrización y limpieza atómica (`DELETE_COMPLETE`) sin dejar recursos huérfanos.
- **RDS vs. DynamoDB:** RDS resuelve integridad relacional, `JOIN`, `GROUP BY` e índices B-tree; DynamoDB ofrece acceso sin servidor por clave compuesta (`PK`/`SK`) con `Query` sin `Scan` y escrituras condicionales.
- **Consolidación del respaldo lógico RDS:** el respaldo original (`36d3f264...`) se conservó intacto como registro de la ejecución inicial y, tras una migración transaccional en PostgreSQL 18 local aislado (4 registros actuales con humedad/viento y 24 pronósticos futuros en `NULL`), se generó un respaldo consolidado independiente (`180bf184...`) restaurado y validado en una base vacía.
- **IAM vs. Security Groups:** IAM gobierna permisos sobre APIs y recursos AWS; los Security Groups filtran tráfico de red por puerto y origen.
- **Restricciones del plan AWS y optimización:** el AWS Free Plan restringió el despliegue comercial a `us-east-2` (`us-east-1` bloqueado); se evitó todo recurso de alto costo (NAT Gateway, ALB, Multi-AZ y Redshift).

## 12. Verificación en Vivo, Inventario y Proyección de Costos (7 y 30 días)

- **Sitio web estático S3:** [http://taller2-clima-web-lejabamo.s3-website.us-east-2.amazonaws.com/](http://taller2-clima-web-lejabamo.s3-website.us-east-2.amazonaws.com/) (`HTTP 200 OK`)
- **EC2 Taller 2:** [http://3.142.124.252/](http://3.142.124.252/) · [http://3.142.124.252/health](http://3.142.124.252/health) (`HTTP 200 OK`)
- **Elastic Beanstalk:** [http://taller2-clima-eb-env.eba-uipwirg3.us-east-2.elasticbeanstalk.com/](http://taller2-clima-eb-env.eba-uipwirg3.us-east-2.elasticbeanstalk.com/) (`HTTP 200 OK`, `Green`)
- **Taller 1 (intacta):** [http://18.116.235.9/health](http://18.116.235.9/health) (`HTTP 200 OK`)
- **Proyección conjunta:** sin RDS \$8.26 USD (7 días) / \$35.31 USD (30 días); con RDS temporal \$11.48 USD (7 días) / \$49.13 USD (30 días). Todo cubierto por \$140.00 USD en créditos vigentes (costo neto \$0.00 USD).

## 13. Conclusiones y Referencias Bibliográficas

1. Se cubrieron integralmente los siete módulos exigidos, las dos hojas de trabajo originales, el análisis de los once servicios clave y el caso oficial de **BMW Group** (>20 PB, >100 TB/día).
2. Se mantuvo una arquitectura honesta diferenciando integraciones reales de laboratorios desacoplados y preservando intacta la infraestructura del Taller 1.
3. Las pruebas automatizadas de recálculo numérico (`24,47 °C` en Santiago de Cali), huellas SHA-256 y restauración local de PostgreSQL aseguraron consistencia y reproducibilidad verificable.
4. La aplicación de mínimo privilegio en IAM, segmentación de red y selección de configuraciones mínimas permitió ejecutar todo el taller con costo neto \$0.00 USD.

### Referencias

- Amazon Web Services. (2025). *Amazon DynamoDB Developer Guide: Core components and Query operations*. https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/HowItWorks.CoreComponents.html
- Amazon Web Services. (2025). *Amazon EC2 Instance Types*. https://aws.amazon.com/ec2/instance-types/
- Amazon Web Services. (2025). *Amazon RDS User Guide: Amazon RDS for PostgreSQL*. https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_PostgreSQL.html
- Amazon Web Services. (2025). *Amazon S3 User Guide: Hosting a static website using Amazon S3*. https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html
- Amazon Web Services. (2025). *AWS CloudFormation User Guide: Template anatomy and stack lifecycle*. https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/template-anatomy.html
- Amazon Web Services. (2025). *AWS Elastic Beanstalk Developer Guide: Deploying Python applications*. https://docs.aws.amazon.com/elasticbeanstalk/latest/dg/create-deploy-python-flask.html
- Amazon Web Services. (2025). *AWS Global Infrastructure: Regions and Availability Zones*. https://aws.amazon.com/about-aws/global-infrastructure/regions_az/
- Amazon Web Services. (2025). *AWS Identity and Access Management (IAM) User Guide: Security best practices in IAM*. https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html
- Amazon Web Services. (2025). *BMW Group Case Study: Building with the Agility Needed to Democratize Data Usage at Scale*. https://aws.amazon.com/solutions/case-studies/bmw-group-case-study/
- Amazon Web Services. (2025). *Overview of Amazon Web Services (AWS Whitepaper)*. https://docs.aws.amazon.com/whitepapers/latest/aws-overview/introduction.html
- Sanabria, J. (2023). *Introducción rápida a AWS — Computación Distribuida y Frameworks para Aplicaciones Inteligentes*. Universidad del Valle.
