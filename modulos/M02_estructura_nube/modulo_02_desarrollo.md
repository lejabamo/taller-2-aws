# Módulo 2 — Estructuras de la Nube y Amazon EC2

## 1. Componentes de la infraestructura global de AWS

| Componente | Definición técnica | Propósito arquitectónico |
|---|---|---|
| **Región (Region)** | Área geográfica física independiente donde AWS agrupa múltiples centros de datos aislados de otras regiones (ej. `us-east-2`, `us-east-1`). | Cumplimiento normativo (residencia de datos), reducción de latencia geográfica y aislamiento de fallos a gran escala. |
| **Zona de disponibilidad (AZ)** | Uno o más centros de datos discretos dentro de una región, con energía, refrigeración y conectividad física redundantes e independientes, interconectados por fibra metropolitana dedicada de baja latencia. | Alta disponibilidad y tolerancia a fallos dentro de una misma región mediante replicación síncrona o distribución de instancias. |
| **Ubicación de borde (Edge Location)** | Punto de presencia de la red global de entrega de contenido (Amazon CloudFront, AWS Shield, Route 53, Lambda@Edge) cercano a los usuarios finales. | Almacenamiento en caché de contenido estático/dinámico y resolución DNS con mínima latencia, descargando el tráfico del servidor de origen. |

---

## 2. Comparativa de modelos de servicio: IaaS, PaaS y SaaS

| Dimensión | IaaS (Infraestructura) | PaaS (Plataforma) | SaaS (Software) |
|---|---|---|---|
| **Qué gestiona el proveedor** | Hardware físico, virtualización, red base y almacenamiento físico. | Infraestructura + sistema operativo, parches, runtime y escalado de plataforma. | Toda la pila técnica, incluida la aplicación y sus datos operativos. |
| **Qué gestiona el cliente** | Sistema operativo invitado, parches, middleware, contenedores, aplicación y datos. | Código de la aplicación y su configuración de despliegue. | Configuración funcional, usuarios finales y uso del software. |
| **Nivel de control vs. esfuerzo operativo** | Máximo control / mayor esfuerzo administrativo. | Equilibrio entre agilidad y control de aplicación. | Mínimo esfuerzo operativo / menor personalización de infraestructura. |
| **Ejemplos AWS / industria** | Amazon EC2, Amazon VPC, Amazon EBS, Compute Engine, Azure VMs. | AWS Elastic Beanstalk, Amazon RDS, Heroku, Google App Engine. | Microsoft 365, Google Workspace, Salesforce, Canvas LMS, GitHub (web). |

### Escenario combinado IaaS + PaaS + SaaS (Monitor Climático de Colombia)
Una organización ambiental que opera el **Monitor Climático de Colombia** combina los tres modelos en un mismo flujo:
1. **IaaS (Amazon EC2 + EBS):** aloja el contenedor Docker del servicio Python/Flask y procesos de ingesta personalizados que requieren control directo del sistema operativo Linux y librerías específicas.
2. **PaaS (Amazon RDS / AWS Elastic Beanstalk):** administra el motor relacional PostgreSQL (parches, respaldos y almacenamiento) o el ciclo de despliegue web sin gestionar manualmente el servidor subyacente.
3. **SaaS (GitHub, correo corporativo y herramientas colaborativas):** soporta el control de versiones del equipo, la documentación colaborativa y la notificación a analistas sin desplegar servidores propios para dichas funciones.

---

## 3. Caracterización técnica de Amazon EC2

### 3.1 Beneficios principales
- Capacidad de cómputo elástica y redimensionable en minutos.
- Control completo sobre el sistema operativo, paquetes, contenedores y reglas de red.
- Integración nativa con IAM, VPC, Security Groups, EBS, S3 y CloudWatch.
- Flexibilidad de modelos de compra: *On-Demand*, *Savings Plans*, *Reserved Instances* y *Spot Instances*.

### 3.2 Familias de instancias y criterios de selección

| Familia | Enfoque principal | Ejemplos | Cuándo seleccionarla |
|---|---|---|---|
| **Propósito general** | Equilibrio entre CPU, memoria y red | `t3`, `t4g`, `m6i`, `m7g` | Servicios web, APIs REST, microservicios, entornos de prueba y cargas variables (como el Monitor Climático). |
| **Optimizadas para cómputo** | Alta relación vCPU/memoria | `c6i`, `c7g` | Procesamiento por lotes, modelado numérico intensivo, inferencia de ML en CPU. |
| **Optimizadas para memoria** | Grandes volúmenes de RAM | `r6i`, `x2idn` | Bases de datos en memoria, cachés distribuidos, analítica de conjuntos grandes. |
| **Cómputo acelerado** | GPUs o aceleradores dedicados | `g5`, `p4d`, `inf2` | Entrenamiento e inferencia de modelos profundos, procesamiento gráfico. |
| **Optimizadas para almacenamiento** | Alto rendimiento de E/S secuencial/aleatoria | `i4i`, `d3` | Bases de datos NoSQL de alto volumen, almacenes de datos distribuidos locales. |

### 3.3 Almacenamiento y conectividad en EC2
- **Amazon EBS (Elastic Block Store):** almacenamiento en bloques persistente conectado por red (volúmenes `gp3` SSD de propósito general, `io2` de alto rendimiento, `st1`/`sc1` magnéticos). Persiste independientemente del reinicio de la instancia.
- **Instance Store:** almacenamiento efímero conectado físicamente al host; útil para cachés o datos temporales que se pierden al detener o terminar la instancia.
- **Amazon EFS / S3:** sistema de archivos compartido NFS (EFS) y almacenamiento de objetos desacoplado vía HTTPS (S3).
- **Conectividad:** despliegue dentro de una **Amazon VPC** (subredes públicas/privadas), control de tráfico a nivel de instancia mediante **Security Groups** (con estado) y a nivel de subred mediante **Network ACLs**, acceso administrativo mediante par de claves SSH o *AWS Systems Manager Session Manager*.

### 3.4 Justificación tecnológica para el Monitor Climático de Colombia
Para el servicio web Flask contenerizado del Monitor Climático, la instancia **`t3.micro`** (2 vCPU con capacidad de ráfaga *burstable*, 1 GiB de RAM, arquitectura `x86_64`, volumen raíz 8 GiB `gp3` en `us-east-2`) ofrece un balance adecuado entre costo mínimo y rendimiento suficiente para atender solicitudes HTTP ligeras y consultas a la API externa Open-Meteo sin sobredimensionar recursos.
