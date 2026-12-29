# Ejercicio 3: análisis de sitios web reales

## Enunciado

Elige tres sitios web reales de tipos distintos (por ejemplo, un periódico, una administración pública y una tienda online). Para cada uno, con las herramientas de desarrollo del navegador y `curl -sI`:

- Versión de HTTP que se usa (http/1.1, h2 o h3).
- Servidor o CDN que responde, según la cabecera `Server` u otras cabeceras.
- Número de peticiones y tamaño total transferido al cargar la página, con y sin caché.
- Presencia de las cabeceras de seguridad `Strict-Transport-Security` y `Content-Security-Policy`.
- Datos del certificado: autoridad que lo emite y fecha de caducidad.

![imagen de ejemplo](img/3.1.png)

![imagen de ejemplo](img/3.2.png)

![imagen de ejemplo](img/3.3.png)

## Tabla comparativa

| Sitio | HTTP | Servidor/CDN | Peticiones (sin/con caché) | Tamaño (sin/con caché) | HSTS | CSP | Certificado (emisor / caducidad) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **elpais.com** | HTTP/2 | Varnish v4 (`Via: 1.1 varnish`) + Apache/2.4.6 (CentOS) | *(anotar DevTools)* | 848 bytes vía `curl` (redir. 301→403) | No | No | Let's Encrypt (YR2) / caduca 02-Mar-2027 |
| **sede.administracionespublicas.gob.es** | HTTP/1.1 (301) | No expone cabecera `Server` | *(anotar DevTools)* | 40.224 bytes vía `curl` (200) | No | No | DigiCert Inc (GeoTrust TLS RSA CA G1) / caduca 26-Ene-2027 |
| **amazon.es** | HTTP/2 | `Server` genérico + `X-Cache: NotCacheable from child` (CDN) | *(anotar DevTools)* | 3.789 bytes vía `curl` (503) | Sí (`max-age=47474747; includeSubDomains; preload`) | No expuesta en cabecera inicial | DigiCert Inc (GeoTrust TLS RSA CA G1) / caduca 01-Jul-2027 |
