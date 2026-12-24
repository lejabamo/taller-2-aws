# Módulo 7 — Seguridad en la Nube y AWS IAM

## 1. Modelo de Responsabilidad Compartida de AWS
En AWS la seguridad se divide en dos capas complementarias:
- **Seguridad *de* la nube (responsabilidad de AWS):** protección de la infraestructura física (centros de datos, energía, refrigeración, control de acceso físico), hardware de cómputo/almacenamiento/red y capa de virtualización (hipervisor y servicios administrados subyacentes).
- **Seguridad *en* la nube (responsabilidad del cliente):** protección de los datos del cliente, cifrado en tránsito y en reposo, configuración de redes virtuales (VPC, Security Groups, NACLs), parches del sistema operativo invitado en EC2, gestión de identidades y permisos en **AWS IAM** y administración de claves/secretos.

---

## 2. Identidades, políticas y controles en AWS IAM

| Concepto | Definición y propósito | Buenas prácticas recomendadas |
|---|---|---|
| **IAM User (Usuario)** | Identidad persistente con credenciales propias asociada a una persona o proceso específico dentro de la cuenta. | Evitar la cuenta raíz para tareas rutinarias; otorgar permisos vía grupos, nunca directamente a cada usuario. |
| **IAM Group (Grupo)** | Colección lógica de usuarios IAM que comparten un mismo conjunto de políticas de permisos (ej. Administradores, Operadores, Lectores). | Estandarizar roles operativos por función y simplificar auditorías de acceso. |
| **IAM Role (Rol)** | Identidad sin credenciales permanentes de largo plazo que puede ser asumida temporalmente por servicios AWS (EC2, Lambda), usuarios o identidades federadas. | Preferir siempre roles con credenciales temporales (STS) frente a claves de acceso estáticas embebidas en código. |
| **Políticas administradas y personalizadas** | Documentos JSON que declaran `Effect` (`Allow`/`Deny`), `Action`, `Resource` y opcionalmente `Condition`. Existen políticas administradas por AWS y políticas personalizadas por el cliente (*Customer Managed*). | Usar políticas personalizadas acotadas a recursos concretos (ARN específico) en lugar de comodines amplios (`*`). |
| **MFA (Autenticación Multifactor)** | Segundo factor de verificación (aplicación TOTP o llave de hardware) adicional a la contraseña. | Obligatoria para la cuenta raíz y usuarios con privilegios administrativos. |
| **Credenciales temporales (AWS STS)** | Tokens de acceso con vigencia limitada emitidos dinámicamente al asumir un rol IAM. | Eliminan el riesgo de filtración de claves estáticas en repositorios Git o variables de entorno permanentes. |
| **Principio de mínimo privilegio** | Conceder únicamente las acciones estrictamente necesarias sobre los recursos exactos y durante el tiempo requerido. | Denegar implícitamente cualquier acción no listada; validar periódicamente con *IAM Policy Simulator* e *IAM Access Analyzer*. |

---

## 3. Diferencias entre AWS IAM y Security Groups

| Criterio | AWS IAM | Amazon EC2 Security Groups |
|---|---|---|
| **Capa de control** | Plano de control y APIs de AWS (autorización de identidad sobre recursos y servicios). | Plano de red en Amazon VPC (firewall virtual con estado a nivel de interfaz de red ENI/instancia). |
| **Qué evalúa** | Quién solicita (Principal), qué acción de API (`s3:GetObject`, `ec2:RunInstances`), sobre qué ARN y bajo qué condiciones. | Protocolo (TCP/UDP/ICMP), puerto origen/destino (22, 80, 443) y rango CIDR o grupo de seguridad origen/destino. |
| **Reglas de denegación** | Soporta `Allow`, denegación implícita por defecto y `Deny` explícito (que siempre prevalece). | Solo admite reglas de permiso (`Allow`); todo tráfico no permitido queda bloqueado implícitamente. |
| **Ejemplo en el Monitor Climático** | `Taller2WeatherReadOnlyRole` solo permite `s3:GetObject` sobre `demo/*` del bucket privado. | `taller2-weather-sg` permite `TCP 22` solo desde `<IP-admin>/32` y `TCP 80` desde `0.0.0.0/0`. |

---

## 4. Diseño del laboratorio IAM (`T2-11`)
- **Rol creado:** `Taller2WeatherReadOnlyRole` (etiqueta `Project=Taller2-AWS`, política de confianza `ec2.amazonaws.com`).
- **Política personalizada:** `Taller2WeatherReadOnlyPolicy` (`infraestructura/iam/taller2_readonly_policy.json`), limitando `s3:GetObject` únicamente a `arn:aws:s3:::taller2-clima-us-east-2-lejabamo/demo/*` y `s3:ListBucket` condicionado al prefijo `demo/*`.
- **Matriz de contrapruebas (IAM Policy Simulator — sin operaciones destructivas reales):**
  1. `s3:GetObject` sobre `arn:aws:s3:::taller2-clima-us-east-2-lejabamo/demo/popayan_sintetico.json` → **ALLOW**
  2. `s3:PutObject` sobre `arn:aws:s3:::taller2-clima-us-east-2-lejabamo/demo/popayan_sintetico.json` → **DENY (implicitDeny)**
  3. `s3:DeleteObject` sobre `arn:aws:s3:::taller2-clima-us-east-2-lejabamo/demo/popayan_sintetico.json` → **DENY (implicitDeny)**
  4. `s3:GetObject` sobre `arn:aws:s3:::taller2-clima-web-lejabamo/index.html` (recurso ajeno al prefijo autorizado) → **DENY (implicitDeny)**
