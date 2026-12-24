# Módulo 12 — Automatización de Despliegues (CloudFormation y Elastic Beanstalk)

## 1. Infraestructura como Código (IaC) y AWS CloudFormation
**AWS CloudFormation** permite describir, validar, versionar, aprovisionar, actualizar y eliminar recursos de AWS de manera declarativa mediante plantillas YAML o JSON organizadas en *stacks*. Su ciclo de vida auditable (`CREATE_IN_PROGRESS` → `CREATE_COMPLETE` → `UPDATE_COMPLETE` → `DELETE_COMPLETE`) reduce errores manuales, asegura reproducibilidad entre entornos y habilita limpieza completa de recursos temporales sin dejar activos huérfanos.

## 2. Despliegue administrado con AWS Elastic Beanstalk
**AWS Elastic Beanstalk** es un servicio de plataforma como servicio (PaaS) que automatiza la puesta en producción de aplicaciones web (Python, Docker, Java, Node.js, etc.), encargándose del aprovisionamiento de capacidad, despliegue de versiones, monitoreo de salud y *rollback* controlado, mientras el desarrollador se concentra en el código fuente.

## 3. Comparación arquitectónica: EC2 directo vs. Elastic Beanstalk vs. CloudFormation

| Dimensión | Amazon EC2 (administrado directamente) | AWS Elastic Beanstalk (PaaS) | AWS CloudFormation (IaC) |
|---|---|---|---|
| **Nivel de abstracción** | Bajo (IaaS): servidor virtual con acceso completo al SO. | Medio-alto (PaaS): abstrae servidor, runtime y despliegue de app. | Transversal (IaC): orquesta declarativamente cualquier recurso AWS. |
| **Responsabilidad operativa** | El equipo instala SO/paquetes, Docker, parches, logs y monitoreo. | AWS gestiona runtime, parches de plataforma, health checks y versiones. | El equipo diseña y versiona la plantilla; AWS ejecuta el motor de cambios. |
| **Aprovisionamiento** | Manual (consola/CLI) o mediante *User Data* / scripts imperativos. | Automatizado por entorno a partir del paquete de código fuente. | Declarativo por *stack* con resolución automática de dependencias. |
| **Control de infraestructura** | Total sobre SO, red, puertos y procesos. | Control acotado (personalizable vía `.ebextensions`, con menor libertad directa). | Granular sobre propiedades de red, IAM, S3, RDS, EC2 y Beanstalk. |
| **Escalabilidad** | Manual salvo configuración explícita de Auto Scaling y ALB. | Integrada (entorno *Single Instance* o *Load Balanced* con Auto Scaling). | Define políticas y grupos de Auto Scaling de forma reproducible. |
| **Reproducibilidad** | Baja si se configura manualmente; mejora con Docker + scripts. | Alta para despliegues de aplicación versionados (v1.0 → v1.1 → rollback). | Muy alta: una misma plantilla recrea entornos idénticos con parámetros. |
| **Mantenimiento** | Mayor esfuerzo operativo continuo. | Reducido en plataforma; enfocado en la aplicación. | Cambios auditados mediante *Change Sets* y control de versiones Git. |
| **Costos** | Pago por instancia EC2, EBS, IPv4 pública y transferencia. | Servicio sin cargo adicional; se pagan los recursos subyacentes (EC2, EBS, S3, ALB si aplica). | Servicio sin cargo adicional para recursos AWS; se pagan solo los recursos creados. |

> **Aclaración arquitectónica:** AWS CloudFormation no compite con EC2 ni con Elastic Beanstalk; es la capa de **Infraestructura como Código (IaC)** que puede aprovisionar y complementar tanto instancias EC2 administradas directamente como entornos de Elastic Beanstalk, S3, IAM y bases de datos.
