# Módulo 1 — Infraestructura Global de AWS

## 1. Respuestas a las preguntas institucionales (`Act_9_Intro_AWS.pdf`, p. 5)

### 1.1 ¿Qué es la informática en la nube?
La informática en la nube (*cloud computing*) es la entrega bajo demanda de recursos de tecnología de la información —como capacidad de cómputo, almacenamiento, bases de datos, redes y servicios de análisis— a través de Internet, bajo un modelo de precios de pago por uso (*pay-as-you-go*). En lugar de adquirir, alojar y mantener centros de datos físicos propios, las organizaciones aprovisionan infraestructura de forma programática y la ajustan según la demanda real de sus aplicaciones (Amazon Web Services, 2025).

### 1.2 ¿Por qué las empresas utilizan la computación en la nube?
De acuerdo con la documentación oficial de AWS (*Overview of Amazon Web Services* y *AWS Academy Cloud Foundations, Módulo 1*), seis factores explican su adopción empresarial:
1. **Sustitución de gasto de capital (CapEx) por gasto variable (OpEx):** se paga únicamente por los recursos efectivamente consumidos, evitando inversiones iniciales elevadas en servidores y centros de datos.
2. **Economías de escala:** la operación agregada de millones de clientes permite a los proveedores ofrecer precios por unidad menores a los de una infraestructura local equivalente.
3. **Eliminación de la estimación de capacidad:** se evita tanto el sobredimensionamiento (recursos ociosos) como el subdimensionamiento (caídas ante picos de carga) mediante escalado elástico.
4. **Mayor velocidad y agilidad:** nuevos entornos de cómputo se aprovisionan en minutos en lugar de semanas, reduciendo el costo y el tiempo de experimentación.
5. **Menor carga operativa en centros de datos:** los equipos técnicos concentran su esfuerzo en el producto y los clientes en lugar de administrar energía, refrigeración y hardware físico.
6. **Alcance global en minutos:** las aplicaciones pueden desplegarse en múltiples regiones geográficas con baja latencia para usuarios finales alrededor del mundo.

### 1.3 ¿Qué tipos de servicios en la nube existen?
Existen dos ejes principales de clasificación:
- **Por modelo de servicio:**
  - **IaaS (Infraestructura como Servicio):** provee bloques fundamentales de red, servidores virtuales y almacenamiento con alto control sobre el sistema operativo (ej. Amazon EC2, Amazon VPC, Amazon EBS).
  - **PaaS (Plataforma como Servicio):** abstrae la administración de la infraestructura subyacente para centrarse en el despliegue y la ejecución del código de la aplicación (ej. AWS Elastic Beanstalk, Amazon RDS).
  - **SaaS (Software como Servicio):** entrega una aplicación completa y administrada lista para el usuario final a través de la web (ej. correo corporativo, CRM en la nube, plataformas colaborativas).
- **Por modelo de despliegue:** nube pública (totalmente en el proveedor), nube privada / *on-premises* (infraestructura dedicada local) y nube híbrida (integración entre recursos locales y nube pública).

### 1.4 ¿En qué año comenzó AWS y con cuáles servicios?
Amazon Web Services (AWS) se lanzó comercialmente en **2006** (tras sus primeras APIs internas y el lanzamiento inicial de **Amazon SQS** en beta en 2004). Los tres servicios fundacionales que marcaron el inicio de AWS en 2006 fueron:
- **Amazon Simple Storage Service (Amazon S3)** — marzo de 2006 (almacenamiento de objetos).
- **Amazon Simple Queue Service (Amazon SQS)** — lanzamiento comercial en julio de 2006 (colas de mensajes distribuidas).
- **Amazon Elastic Compute Cloud (Amazon EC2)** — agosto de 2006 (servidores virtuales redimensionables en la nube).

---

## 2. Comparación de regiones: `us-east-2` (Ohio) vs. `us-east-1` (Norte de Virginia)

| Criterio | `us-east-2` — EE. UU. Este (Ohio) | `us-east-1` — EE. UU. Este (Norte de Virginia) |
|---|---|---|
| **Zonas de disponibilidad (AZ)** | **3 AZs** (`us-east-2a`, `us-east-2b`, `us-east-2c`) | **6 AZs** (`us-east-1a` a `us-east-1f`) |
| **Antigüedad y catálogo de servicios** | Región moderna (2016), excelente disponibilidad de servicios troncales | Región más antigua (2006) y con mayor catálogo de servicios y lanzamientos tempranos |
| **Servicios globales vinculados** | Consumidos desde el plano de control global | Aloja planos de control globales clave (IAM, Route 53, Billing, CloudFront) |
| **Latencia desde Colombia** | Baja-moderada hacia el centro/este de EE. UU. | Generalmente la menor latencia hacia la costa este de EE. UU. |
| **Costos base (S3 Standard / `t3.micro`)** | S3 Standard desde \$0.023/GB-mes; EC2 `t3.micro` Linux desde \$0.0104/h | S3 Standard desde \$0.023/GB-mes; EC2 `t3.micro` Linux desde \$0.0104/h |
| **Uso en el proyecto** | Región principal del Taller 1 y del Monitor Climático en Taller 2 | Región secundaria de réplica y validación multirregión en S3 |

---

## 3. Práctica multirregión (S3 privado con `Project=Taller2-AWS`)
- **Bucket región 1 (`us-east-2`, Ohio — VERIFICADO):** `taller2-clima-us-east-2-lejabamo` (bloqueo de acceso público ACTIVO en sus 4 subopciones, ACLs deshabilitadas, cifrado SSE-S3, etiqueta `Project=Taller2-AWS`).
  - **Creación:** carga de `popayan_obs.json` (`244.0 B`, `23 Dec 2026 4:23:30 PM -05`, clase `Estándar`).
  - **Consulta y actualización:** inspección de metadatos y carga de `popayan_obs_updated.json` (`260.0 B`, `23 Dec 2026 4:23:31 PM -05`).
  - **Recuperación:** descarga verificada de `popayan_obs.json` desde la consola S3 manteniendo el bloqueo de acceso público activo.
- **Restricción comprobada en segunda región (`us-east-1`, Norte de Virginia — BLOQUEO DE PLAN):** al intentar crear el segundo bucket en `us-east-1`, la consola de AWS mostró el aviso oficial del **AWS Free Plan**: *"La región Estados Unidos (Norte de Virginia) no está disponible. Su proyecto está asignado a Estados Unidos (Ohio) us-east-2. Para acceder a otras regiones comerciales de AWS, actualice primero su plan y luego active las funciones avanzadas"*. En cumplimiento de la regla de control de costos (`PON-02`), no se actualizó a un plan de pago y se documentó esta restricción con captura auténtica (`M01_E01_infraestructura_global.png`).

---

## 4. Hojas de trabajo originales (`PON-04` — COMPLETADAS)
Ambas hojas de trabajo fueron descargadas directamente desde los enlaces de Google Drive embebidos en `Act_9_Intro_AWS.pdf` (pág. 5) con la cuenta institucional de Universidad del Valle y desarrolladas íntegramente:
- `hoja_trabajo_01_intro_cloud.md` (sobre `AICv1-ES-Worksheet-S01M01-01-IntroCloudComputing.pdf`).
- `hoja_trabajo_02_uso_servicios.md` (sobre `AICv1-ES-Worksheet-S01M01-02-UsingCloudServices.pdf`).
