# Hoja de Trabajo 2 — Actividad: Uso de los Servicios en la Nube
**Documento original:** `AICv1-ES-Worksheet-S01M01-02-UsingCloudServices.pdf` (3 páginas)  
**Estudiante:** Ing. Leonardo Javier Bastidas Moreno  

---

## Caso 1 — AnyCompany Lighting (Página 1)
*Empresa que integra machine learning en iluminación inteligente para hogares, oficinas y edificios con el fin de aprender patrones de comportamiento humano y ahorrar energía.*

| Esta empresa necesita... | Con los servicios en la nube, podría... |
|---|---|
| Entrenar y desplegar modelos de aprendizaje automático a partir de datos de sensores de ocupación, escalar la conectividad de dispositivos de iluminación en múltiples inmuebles y acelerar la salida al mercado sin adquirir clústeres de GPU propios. | Utilizar **AWS** combinando **AWS IoT Core** para recibir telemetría segura de las luminarias, **Amazon S3** para almacenar datos históricos de uso, **Amazon SageMaker** para entrenar y versionar los modelos de *machine learning*, y **AWS Lambda** para ejecutar reglas automatizadas de encendido y ahorro energético bajo pago por uso. |

---

## Caso 2 — Example Stock Corp. (Página 1)
*Empresa grande de transacciones bursátiles que conserva gran parte de sus datos en servidores privados locales por seguridad, pero busca ampliar su capacidad informática en la nube con mayor flexibilidad y agilidad.*

| Esta empresa necesita... | Con los servicios en la nube, podría... |
|---|---|
| Mantener el resguardo local de sus datos más sensibles cumpliendo altos estándares de seguridad y fiabilidad, mientras amplía su capacidad de procesamiento bajo demanda para picos de transacciones y análisis financiero. | Adoptar una arquitectura de **nube híbrida sobre AWS** mediante **Amazon VPC** y **AWS Direct Connect** (o VPN cifrada) para conectar de forma privada su centro de datos con la nube, aplicando controles granulares con **AWS IAM**, cifrado con **AWS KMS**, auditoría con **AWS CloudTrail** y cómputo elástico en **Amazon EC2** según los picos del mercado. |

---

## Caso 3 — AnyCompany Gaming (Página 2)
*Empresa de videojuegos sin infraestructura local que lanzará un videojuego multijugador global y requiere muy baja latencia y escalado mundial.*

| Esta empresa necesita... | Con los servicios en la nube, podría... |
|---|---|
| Desplegar servidores de juego y acceso a datos con mínima latencia en múltiples regiones del mundo, soportar picos impredecibles de jugadores concurrentes y operar 100 % en la nube sin hardware propio. | Utilizar **AWS** desplegando servidores dedicados con **Amazon EC2** (o **Amazon GameLift**) en varias regiones cercanas a los jugadores, **Amazon DynamoDB** (con tablas globales) para perfiles y sesiones en milisegundos, y **Amazon CloudFront** sobre ubicaciones de borde para distribuir actualizaciones y activos estáticos globalmente con baja latencia. |

---

## Caso 4 — Ejemplo Clothing Corp. (Página 2)
*Pequeña tienda de ropa que inicia operaciones y desea alojar su sitio web, registrar clientes y compras, y analizar patrones de datos para mejorar su marketing y producción.*

| Esta empresa necesita... | Con los servicios en la nube, podría... |
|---|---|
| Poner en marcha rápidamente un sitio web de comercio electrónico con baja inversión inicial, almacenar de forma segura el catálogo, clientes y ventas, y analizar tendencias de compra para orientar promociones e inventario. | Empezar en **AWS** alojando el sitio estático/catálogo en **Amazon S3** (o la aplicación web en **AWS Elastic Beanstalk** / **Amazon EC2**), gestionando clientes y pedidos en **Amazon RDS**, y utilizando servicios administrados de analítica como **Amazon Athena** y **Amazon QuickSight** sobre datos exportados a S3 para identificar patrones de demanda sin mantener servidores de análisis propios. |
