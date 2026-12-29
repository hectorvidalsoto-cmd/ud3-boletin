# Ejercicio 7: de la arquitectura lógica al despliegue

## Enunciado

Un club deportivo quiere una aplicación web para que sus socios reserven pistas. Tiene unos 600 socios, la mayoría de las reservas se hacen entre las 8 y las 10 de la noche, y el club no tiene personal técnico.

- Describe las capas lógicas de la aplicación y qué hace cada una.
- Propón un despliegue en niveles físicos y dibújalo en Mermaid.
- Elige entre monolito y microservicios y justifica la elección.
- Elige un modelo de renderizado (servidor, SPA, SSR o SSG) y explica qué implica para el despliegue.
- Explica cómo evitarías los problemas de CORS si frontend y API fueran componentes separados.

```mermaid
flowchart LR
    U[Socios / Navegador] -->|HTTPS 443| W[Nivel web: Nginx / Proxy inverso]
    W --> A[Nivel aplicación: App monolítica]
    A --> DB[(Nivel datos: PostgreSQL / MySQL)]
    A --> B[(Copias de seguridad)]
```

- Nivel 1 (borde): proxy inverso/Nginx con TLS y redirección HTTP→HTTPS.

- Nivel 2 (aplicación): un único servicio con la lógica de reservas.

- Nivel 3 (datos): base de datos relacional en red privada, no accesible desde Internet.

- Soporte: copias de seguridad periódicas y logs centralizados.

## Monolito vs microservicios

Elección: monolito.

Justificación:

Solo hay ~600 socios y un pico concentrado de 2 horas; la carga no justifica la complejidad operativa de microservicios.

El club no tiene personal técnico: un monolito es más fácil de desplegar, actualizar, monitorizar y recuperar.

Un solo repositorio, un solo despliegue y una sola base de datos reducen puntos de fallo y costes.

Si en el futuro crece, se puede extraer un servicio concreto sin rehacer todo.

## Modelo de renderizado

Elección: SSR (renderizado en servidor) o aplicación web tradicional con plantillas en servidor.

Implicaciones para el despliegue:

El servidor de aplicación genera el HTML en cada petición; no hace falta un CDN complejo ni un pipeline de build de SPA.

El despliegue se reduce a servidor web + app + base de datos.

Es más sencillo de mantener para personal no técnico y funciona bien con conexiones lentas.

Alternativa SSG no sirve porque las reservas son dinámicas; SPA añadiría complejidad de CORS, build y estado en cliente sin necesidad.

## CORS si frontend y API fueran separados

Para evitar problemas de CORS:

Servir frontend y API bajo el mismo dominio usando un proxy inverso (Nginx) que enrute / al frontend y /api/ a la API. Así el navegador ve mismo origen y no hay preflight.

Si deben estar en dominios distintos, configurar en la API la cabecera Access-Control-Allow-Origin con el origen exacto del frontend (no * si hay credenciales), Access-Control-Allow-Credentials: true, métodos y cabeceras permitidos, y responder a OPTIONS.

Usar cookies SameSite adecuadas y HTTPS en ambos.
