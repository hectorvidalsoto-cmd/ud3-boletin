# Ejercicio 8: elegir un modelo de despliegue

## Enunciado

Para cada escenario, elige un modelo de despliegue (local, IaaS, PaaS, SaaS...), indica un proveedor de ejemplo, qué responsabilidades asumirías tú y cuáles el proveedor, y justifica la elección:

- El portfolio estático de un diseñador gráfico.
- Una tienda online pequeña con tráfico estable, salvo en campañas como el Black Friday, en las que se multiplica por diez.
- Una aplicación de un centro de salud que guarda datos de pacientes.

Opcionalmente, estima el coste mensual de uno de los escenarios con la calculadora de precios de un proveedor cloud.

## Tabla comparativa

| Escenario | Modelo de despliegue | Proveedor de ejemplo | Responsabilidades del desarrollador / cliente | Responsabilidades del proveedor | Justificación |
| --- | --- | --- | --- | --- | --- |
| **Portfolio estático** | PaaS / Hosting estático (Serverless) | GitHub Pages, Netlify, Vercel | Crear el sitio, mantener el repositorio y el contenido | Alojamiento, CDN global, certificados TLS, alta disponibilidad | Es un sitio estático sin lógica de servidor ni base de datos. Un hosting estático es gratuito o muy barato, no requiere administración y ofrece HTTPS y CDN automáticos. |
| **Tienda online con picos de tráfico (x10 en Black Friday)** | IaaS con autoescalado o PaaS escalable | AWS (EC2 + Auto Scaling), DigitalOcean, Heroku / Render | Código de la tienda, configuración de la app, base de datos, reglas de escalado | Infraestructura base, red, centros de datos, balanceadores, disponibilidad física | El tráfico variable exige escalar horizontalmente de forma automática. IaaS/PaaS con autoescalado permite pasar de recursos mínimos el resto del año a capacidad extra en campañas sin comprar hardware permanente. |
| **Aplicación de centro de salud (datos de pacientes)** | IaaS privado / Nube con cumplimiento (o On-Premise híbrido) | AWS/Azure con región europea y BAA/RGPD, o servidor propio en el centro | Seguridad de la aplicación, cifrado de datos, control de accesos, cumplimiento RGPD, copias de seguridad | Infraestructura física, aislamiento de red, cumplimiento del proveedor, certificaciones | Los datos de salud son de categoría especial según el RGPD. Se requiere control estricto de dónde residen los datos, cifrado, auditoría y contratos de encargado del tratamiento. Un modelo con mayor control (IaaS privado o nube conforme) es preferible a un PaaS/SaaS genérico. |

## Justificación detallada

### 1. Portfolio estático

- **Modelo:** Hosting estático / PaaS.
- **Por qué:** no hay backend ni base de datos; el sitio son HTML, CSS, JS e imágenes. GitHub Pages o Netlify ofrecen despliegue desde Git, CDN y TLS gratis. El diseñador solo se preocupa del contenido.
- **Responsabilidades:** tú mantienes el repositorio y el contenido; el proveedor sirve los archivos, gestiona el CDN y los certificados.

### 2. Tienda online con picos de tráfico

- **Modelo:** IaaS con autoescalado (o PaaS escalable).
- **Por qué:** el tráfico se multiplica por diez en campañas concretas. Con autoescalado se paga por uso y se añaden instancias cuando sube la carga; el resto del año se mantiene una infraestructura mínima.
- **Responsabilidades:** tú gestionas la aplicación, la base de datos y las políticas de escalado; el proveedor aporta la infraestructura, red y balanceadores.
- **Alternativa:** PaaS (Render, Heroku) si se quiere simplificar la operación; IaaS (AWS) si se necesita control fino.

### 3. Centro de salud con datos de pacientes

- **Modelo:** IaaS privado o nube con cumplimiento normativo (RGPD).
- **Por qué:** los datos de salud son sensibles y de categoría especial. Hay que garantizar residencia en la UE, cifrado en tránsito y en reposo, control de accesos, auditoría y contratos de encargado del tratamiento.
- **Responsabilidades:** tú asumes la seguridad de la aplicación y el cumplimiento; el proveedor debe ofrecer garantías contractuales y técnicas (región, aislamiento, certificaciones).
- **Alternativa:** on-premise o híbrido si el centro prefiere mantener los datos en sus instalaciones.

## Coste estimado (opcional)

- **Portfolio estático:** 0 €/mes en GitHub Pages o Netlify (plan gratuito). Con dominio propio, ~10-15 €/año.
- **Tienda con autoescalado:** infraestructura mínima ~15-30 €/mes y picos de campaña según consumo (por ejemplo, 50-150 € adicionales durante el Black Friday).
- **Centro de salud:** coste variable según proveedor y requisitos de cumplimiento; suele requerir instancias dedicadas, backups cifrados y soporte, a partir de ~100-300 €/mes.
