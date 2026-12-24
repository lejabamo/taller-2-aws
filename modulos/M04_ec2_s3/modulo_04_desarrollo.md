# Módulo 4 — Servidores Virtuales (Amazon EC2) y Sitio Web Estático (Amazon S3)

## 1. Laboratorio 4A — Instancia EC2 independiente (`taller2-weather-ec2`)

### 1.1 Configuración desplegada (`us-east-2`, `Project=Taller2-AWS`)
- **Instancia:** `taller2-weather-ec2`, tipo `t3.micro`, sistema operativo Ubuntu Server 24.04 LTS, Zona de Disponibilidad `us-east-2a`, volumen raíz 8 GiB `gp3`, etiqueta `Project=Taller2-AWS`.
- **Grupo de seguridad independiente (`taller2-weather-sg`):**
  - Entrada `TCP 22 (SSH)` restringida únicamente a la IP administrativa autorizada (`/32`).
  - Entrada `TCP 80 (HTTP)` abierta a `0.0.0.0/0` exclusivamente para la demostración pública del servicio web.
  - Salida permitida para consultas HTTPS a Open-Meteo y descarga de imagen Docker.
- **Aislamiento del Taller 1:** la instancia `taller1-weather-ec2` (IP pública `18.116.235.9`, `us-east-2c`) y su grupo `launch-wizard-1` permanecieron intactos y activos en todo momento.

### 1.2 Despliegue y verificación
Se reutilizó la imagen pública `leobas007/colombia-weather-service:1.0` (sin modificar el repositorio ni la infraestructura del Taller 1), instalando `docker.io` vía SSH y levantando el contenedor `weather-service-t2` con mapeo `-p 80:5000`:
- **URL pública:** `http://3.142.124.252/` (`http://ec2-3-142-124-252.us-east-2.compute.amazonaws.com/`) → `HTTP 200 OK`
- **Endpoint `/health`:** `http://3.142.124.252/health` → `{"hostname":"e0658347d485","service":"colombia-weather-service","status":"ok","version":"1.0.0"}`
- **Logs del servicio (`docker logs weather-service-t2`):** `Starting gunicorn 23.0.0`, `Listening at: http://0.0.0.0:5000`, `Using worker: gthread`, `Booting worker with pid: 7` y `pid: 8`.

---

## 2. Laboratorio 4B — Sitio Web Estático Independiente en Amazon S3

### 2.1 Configuración desplegada (`taller2-clima-web-lejabamo`)
- **Bucket independiente:** `taller2-clima-web-lejabamo` en `us-east-2`, etiqueta `Project=Taller2-AWS`.
- **Aislamiento de seguridad:** no se modificó el bucket privado del Módulo 1 (`taller2-clima-us-east-2-lejabamo`) ni se desactivaron las protecciones globales de acceso público a nivel de cuenta. Únicamente a nivel de este bucket estático se habilitó la política de lectura pública (`PublicReadIndexOnly`) acotada estrictamente al objeto `arn:aws:s3:::taller2-clima-web-lejabamo/index.html` (`s3:GetObject`).
- **Contenido desplegado (`aplicaciones/s3-static-site/index.html`):** portal institucional responsivo con presentación del Monitor Climático de Colombia, diagrama de flujo de capas, descripción de servicios AWS empleados y enlaces directos a `http://3.142.124.252/`, `/health` y `/api/weather/popayan`.
- **URL pública S3 Website Endpoint:** `http://taller2-clima-web-lejabamo.s3-website.us-east-2.amazonaws.com/` → `HTTP/1.1 200 OK` (`Server: AmazonS3`).
