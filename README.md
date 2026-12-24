# Taller 2 — Práctica de AWS (`lejabamo/taller-2-aws`)
## Monitor Climático de Colombia — Infraestructura y Servicios AWS

### 1. Identificación académica
- **Institución:** Universidad del Valle — Facultad de Ingeniería
- **Programa:** Maestría en Computación para el Desarrollo de Aplicaciones Inteligentes
- **Asignatura:** Computación Distribuida y Frameworks para Aplicaciones Inteligentes
- **Actividad:** Actividad 9 — Taller 2 (Práctica de AWS)
- **Estudiante:** Ing. Leonardo Javier Bastidas Moreno

### 2. Objetivos
1. Comprender y aplicar la infraestructura global de Amazon Web Services, sus modelos de servicio (IaaS, PaaS y SaaS) y los servicios centrales de la consola.
2. Implementar laboratorios reproducibles de servidores virtuales (Amazon EC2), alojamiento estático (Amazon S3), control de accesos de mínimo privilegio (AWS IAM), bases de datos relacionales y NoSQL (Amazon RDS PostgreSQL y Amazon DynamoDB) y automatización de despliegues (AWS CloudFormation y AWS Elastic Beanstalk).
3. Documentar de manera verificable la evolución arquitectónica del **Monitor Climático de Colombia** bajo control estricto de seguridad y costos.

### 3. Arquitectura
El repositorio diferencia explícitamente los componentes **integrados en vivo** en `us-east-2` (Ohio) de los **laboratorios independientes**:
- **Integrados en vivo:** portal web estático en Amazon S3 (`taller2-clima-web-lejabamo`) enlazado a la aplicación contenerizada en Amazon EC2 (`taller2-weather-ec2`), la cual consulta la API HTTPS de Open-Meteo y dispone de conectividad privada VPC (TCP 5432) hacia Amazon RDS PostgreSQL (`taller2-clima-pg`) mediante `taller2-rds-sg`.
- **Laboratorios independientes:** bucket privado S3 del Módulo 1 (`taller2-clima-us-east-2-lejabamo`), rol IAM de mínimo privilegio (`Taller2WeatherReadOnlyRole`, validado por simulación), tabla DynamoDB On-Demand (`taller2-clima-observaciones`), stack declarativo de CloudFormation (`taller2-cfn-demo`, eliminado tras verificar su ciclo completo) y aplicación PaaS en Elastic Beanstalk (`taller2-clima-eb-env`, modo `SingleInstance`).
- **Aislamiento del Taller 1:** la instancia `taller1-weather-ec2` (`http://18.116.235.9/health`) permanece activa e intacta.

### 4. Cobertura de los siete módulos
| Módulo | Contenido desarrollado | Artefactos principales |
|---|---|---|
| **Módulo 1** | Infraestructura global, 4 preguntas base, 2 hojas de trabajo y práctica S3 (`us-east-2`, SHA-256 sobre misma clave) | `modulos/M01_infraestructura_global/` |
| **Módulo 2** | Región, AZ, Edge Location, IaaS/PaaS/SaaS, escenario combinado y exploración de 1.237 tipos EC2 | `modulos/M02_estructura_nube/` |
| **Módulo 3** | Análisis de los 11 servicios AWS y caso empresarial oficial **BMW Group** (*Cloud Data Hub*) | `modulos/M03_consola/` |
| **Módulo 4** | Lab 4A EC2 (`taller2-weather-ec2`) y Lab 4B S3 Website (`taller2-clima-web-lejabamo`) | `modulos/M04_ec2_s3/`, `aplicaciones/s3-static-site/` |
| **Módulo 7** | Responsabilidad compartida, IAM vs. Security Groups y rol `Taller2WeatherReadOnlyRole` (Policy Simulator) | `modulos/M07_iam/`, `infraestructura/iam/` |
| **M10** | SQL vs. NoSQL, Lab 10A RDS PostgreSQL privado (28 pronósticos, `EXPLAIN`, restauración local) y Lab 10B DynamoDB | `modulos/M10_bases_datos/` |
| **M12** | Lab 12A CloudFormation (`validate`, `create`, `update`, `delete`) y Lab 12B Elastic Beanstalk (`v1.0 → v1.1 → rollback`) | `modulos/M12_automatizacion/`, `infraestructura/cloudformation/`, `aplicaciones/eb-weather-lite/` |

### 5. Instrucciones de reproducción
- **Plantilla CloudFormation:** validar con `aws cloudformation validate-template --template-body file://infraestructura/cloudformation/taller2-stack.yaml`.
- **Esquema SQL PostgreSQL:** ejecutar `psql -f modulos/M10_bases_datos/schema_and_queries.sql` sobre una instancia PostgreSQL 18 (o aplicar `pon17_migracion_correctiva.sql` sobre un respaldo previo).
- **Laboratorio DynamoDB:** ejecutar `bash modulos/M10_bases_datos/dynamodb_lab.sh` en AWS CloudShell (`us-east-2`).
- **Aplicación Elastic Beanstalk:** empaquetar `aplicaciones/eb-weather-lite/` (`application.py` y `requirements.txt`) para Python 3.12 / Amazon Linux 2023 en modo `SingleInstance`.

### 6. Recursos públicos de revisión (`us-east-2`)
| Componente | URL verificada | Estado |
|---|---|---|
| Sitio web estático S3 (Lab 4B) | http://taller2-clima-web-lejabamo.s3-website.us-east-2.amazonaws.com/ | `HTTP 200 OK` |
| Servicio web EC2 Taller 2 (Lab 4A) | http://3.142.124.252/ · http://3.142.124.252/health | `HTTP 200 OK` |
| Aplicación Elastic Beanstalk (Lab 12B) | http://taller2-clima-eb-env.eba-uipwirg3.us-east-2.elasticbeanstalk.com/ | `HTTP 200 OK` (`Green`) |
| Referencia Taller 1 (intacta) | http://18.116.235.9/health | `HTTP 200 OK` |

### 7. Evidencias y entregables
- `informe/Informe_Taller_2_Practica_AWS.pdf` — Informe institucional completo (20 páginas, plantilla Universidad del Valle).
- `informe/Informe_Taller_2_Practica_AWS.html` y `.md` — Fuentes sincronizadas del informe.
- `informe/Evidencias_Taller_2_AWS.zip` — Paquete modular (60 archivos) con capturas saneadas, scripts, políticas JSON, plantilla YAML, `INDICE_EVIDENCIAS.md` y `MANIFIESTO_SHA256.txt`.
- `evidencias/publicables/` — 32 capturas saneadas sin identificadores internos ni secretos.

### 8. Limitaciones documentadas
- La cuenta **AWS Free Plan** restringe la creación de recursos comerciales a `us-east-2` (Ohio), por lo que el aprovisionamiento en `us-east-1` quedó bloqueado por política del plan y documentado sin migrar a un plan de pago.
- Amazon Redshift se estudió únicamente de forma conceptual para preservar el presupuesto y los créditos disponibles ($140.00 USD, costo neto $0.00 USD).
- Se excluyen deliberadamente del repositorio público respaldos SQL reales, capturas originales sin sanear, credenciales, llaves `.pem` y documentos de terceros sin autorización de redistribución.

### 9. Referencias
- Amazon Web Services. (2025). *AWS Global Infrastructure: Regions and Availability Zones*. https://aws.amazon.com/about-aws/global-infrastructure/regions_az/
- Amazon Web Services. (2025). *BMW Group Case Study*. https://aws.amazon.com/solutions/case-studies/bmw-group-case-study/
- Amazon Web Services. (2025). *Amazon S3, EC2, IAM, RDS, DynamoDB, CloudFormation & Elastic Beanstalk Official Documentation*. https://docs.aws.amazon.com/
- Sanabria, J. (2023). *Introducción rápida a AWS — Computación Distribuida y Frameworks para Aplicaciones Inteligentes*. Universidad del Valle.
