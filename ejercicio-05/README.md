# Ejercicio 5: identificar componentes y roles

## Enunciado

Para cada uno de estos sistemas, dibuja en Mermaid o con Draw.io un diagrama con sus componentes e indica qué rol cumple cada uno y qué producto podría usarse:

Para cada diagrama, indica qué componentes deben ser accesibles desde Internet y cuáles no.

- Un sitio de documentación estático generado con Docusaurus y publicado en GitHub Pages.

```mermaid
flowchart LR
    U[Usuario / Navegador] -->|HTTPS| CDN[GitHub Pages CDN]
    CDN --> S[HTML, CSS, JS estáticos]
    Dev[Desarrollador] -->|git push| GH[Repositorio GitHub]
    GH -->|GitHub Actions| Build[Build Docusaurus]
    Build -->|artefacto estático| CDN
```

| Componente | Rol | Producto / tecnología | ¿Accesible desde Internet? |
| --- | --- | --- | --- |
| Navegador del usuario | Cliente que solicita y renderiza la página | Chrome, Firefox, Edge | Sí (es el cliente) |
| CDN de GitHub Pages | Sirve los archivos estáticos generados | GitHub Pages (CDN de GitHub) | Sí |
| Repositorio GitHub | Almacena el código fuente y dispara el build | GitHub | Sí (público o privado) |
| GitHub Actions | Genera el sitio estático con Docusaurus | GitHub Actions | No (se ejecuta en la infraestructura de GitHub; no se expone a usuarios) |
| Docusaurus | Generador de sitio estático | Docusaurus (Node.js) | No (herramienta de build, no servicio en ejecución) |
| Desarrollador | Autor del contenido y del código | — | No |

Explicación: Docusaurus genera un sitio estático en el momento del build. GitHub Actions ejecuta npm run build y publica el resultado en la rama gh-pages o en Pages. El usuario final solo consume HTML/CSS/JS desde el CDN de GitHub Pages. No hay servidor de aplicaciones ni base de datos en ejecución; el único componente accesible desde Internet es el CDN de GitHub Pages.

- Una tienda online con WordPress y WooCommerce alojada en un VPS.

``` mermaid
flowchart LR
    U[Usuario / Navegador] -->|HTTPS 443| N[Nginx / Apache]
    N -->|FastCGI| PHP[PHP-FPM]
    PHP --> DB[(MySQL / MariaDB)]
    PHP --> FS[/wp-content/ uploads, plugins/]
    Admin[Administrador] -->|HTTPS| N
```

| Componente | Rol | Producto / tecnología | ¿Accesible desde Internet? |
| --- | --- | --- | --- |
| Navegador del usuario | Cliente de la tienda | Chrome, Firefox, Edge | Sí (cliente) |
| Servidor web | Termina HTTPS, sirve estáticos y pasa PHP a PHP-FPM | Nginx o Apache | Sí (puerto 443) |
| PHP-FPM | Ejecuta WordPress y WooCommerce | PHP 8.x + PHP-FPM | No (solo accesible desde el servidor web en localhost o red interna) |
| Base de datos | Almacena productos, pedidos, usuarios | MySQL / MariaDB | No (solo accesible desde PHP-FPM en localhost) |
| Sistema de archivos | Almacena temas, plugins, imágenes subidas | Disco del VPS | No |
| Administrador | Gestiona la tienda | Navegador + wp-admin | Sí (a través del servidor web, con autenticación) |

Explicación: el VPS aloja todo el stack. Solo el servidor web (Nginx/Apache) está expuesto a Internet en los puertos 80/443. PHP-FPM y MySQL escuchan en localhost o en una red interna y no deben ser accesibles desde fuera. El administrador accede a /wp-admin a través del mismo servidor web.

- Una aplicación de reservas con un frontend en React, una API en Node.js y una base de datos PostgreSQL, que recibe mucho tráfico en momentos puntuales.

```mermaid
flowchart LR
    U[Usuario / Navegador] -->|HTTPS| CDN[CDN de estáticos React]
    U -->|HTTPS API| LB[Balanceador de carga / Proxy inverso]
    LB --> API1[API Node.js 1]
    LB --> API2[API Node.js 2]
    API1 --> DB[(PostgreSQL)]
    API2 --> DB
    API1 --> Cache[(Redis / caché opcional)]
    API2 --> Cache
```

| Componente | Rol | Producto / tecnología | ¿Accesible desde Internet? |
| --- | --- | --- | --- |
| Navegador del usuario | Ejecuta la SPA React y consume la API | Chrome, Firefox, Edge | Sí (cliente) |
| CDN de estáticos | Sirve el bundle de React | Cloudflare, AWS CloudFront, Netlify | Sí |
| Balanceador de carga / proxy inverso | Reparte el tráfico entre instancias de la API y termina TLS | Nginx, HAProxy, ALB | Sí (puerto 443) |
| API Node.js | Lógica de reservas, autenticación, validación | Node.js + Express/Fastify | No (solo accesible a través del balanceador) |
| PostgreSQL | Persistencia de reservas, usuarios, pistas | PostgreSQL 16 | No (solo accesible desde la API) |
| Redis / caché | Sesiones, caché de consultas | Redis | No |

Explicación: el frontend React se sirve como estático desde un CDN. La API Node.js se despliega en varias instancias detrás de un balanceador de carga para absorber los picos de tráfico (por ejemplo, las horas punta de reservas). PostgreSQL y Redis viven en una red privada y solo son accesibles desde las instancias de la API. Los únicos componentes expuestos a Internet son el CDN de estáticos y el balanceador/proxy inverso.
