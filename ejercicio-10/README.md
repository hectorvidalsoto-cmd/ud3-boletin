# Ejercicio 10: diagnosticar errores de un despliegue

## Enunciado

Crea un proyecto `~/ud3-app` con tres servicios: Nginx como servidor web, PHP-FPM como servidor de aplicaciones y httpbin como aplicación con su propio servidor HTTP. Conserva este proyecto para los ejercicios 11 y 12.

ud3-app/
├── compose.yaml
├── conf/
│   └── default.conf
└── public/
    ├── index.html
    ├── hola.php
    └── css/estilos.css
public/hola.php:

php

```bash
<?php
echo "<h1>Hola desde PHP " . PHP_VERSION . "</h1>";
echo "<p>Hora del servidor: " . date('H:i:s') . "</p>";
```

![imagen de ejemplo](img/10.3.png)

compose.yaml:

```yaml
services:
  web:
    image: nginx:stable-alpine
    ports:
      - "127.0.0.1:8080:80"
    volumes:
      - ./public:/var/www/html:ro
      - ./conf:/etc/nginx/conf.d:ro
    depends_on:
      - php
      - api

  php:
    image: php:8.4-fpm-alpine
    volumes:
      - ./public:/var/www/html:ro

  api:
    image: mccutchen/go-httpbin
```

![imagen de ejemplo](img/10.1.png)

conf/default.conf:

```nginx
server {
    listen 80;
    server_name localhost;

    root /var/www/html;
    index index.php index.html;

    location / {
        try_files $uri $uri/ =404;
    }

    location ~ \.php$ {
        try_files $uri =404;
        fastcgi_pass php:9000;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
    }

    location /api/ {
        proxy_pass http://api:8080/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

![imagen de ejemplo](img/10.2.png)

![imagen de ejemplo](img/10.4.png)

![imagen de ejemplo](img/10.5.png)

Levanta el proyecto y comprueba que responden /, /css/estilos.css, /hola.php y /api/get. A continuación:

1. Muestra con los logs de web y php qué peticiones atiende solo Nginx y cuáles llegan a PHP-FPM.
![imagen de ejemplo](img/10.6.png)
![imagen de ejemplo](img/10.7.png)
![imagen de ejemplo](img/10.8.png)
![imagen de ejemplo](img/10.9.png)

2. Provoca un 502 deteniendo PHP-FPM y otro con un proxy_pass a un puerto en el que api no escucha. Para cada uno, copia la línea del log de errores de Nginx y explica la causa.
![imagen de ejemplo](img/10.10.png)
al hacer `docker compose stop php`, el contenedor de PHP-FPM deja de existir en la red y su IP (`172.20.0.3`) queda inalcanzable. Nginx intenta conectar con `fastcgi://172.20.0.3:9000` y recibe `113: Host is unreachable`, por lo que devuelve `502 Bad Gateway` al cliente. La línea del log de `web` es:
  `connect() failed (113: Host is unreachable) while connecting to upstream, ... upstream: "fastcgi://172.20.0.3:9000"`
![imagen de ejemplo](img/10.11.png)

3. Provoca un 504 y explica la línea del log correspondiente. Pista: httpbin tiene la ruta /delay/N, que tarda N segundos en responder; combínala con la directiva proxy_read_timeout.
![imagen de ejemplo](img/10.12.png)
![imagen de ejemplo](img/10.13.png)
Causa: httpbin tarda 10 segundos en responder (/delay/10), pero Nginx corta a los 2 segundos (proxy_read_timeout 2s).

4. Monta la carpeta public solo en el contenedor de Nginx (quítala del de PHP-FPM) y pide hola.php. Explica la respuesta obtenida y la línea del log de PHP-FPM.
![imagen de ejemplo](img/10.14.png)
![imagen de ejemplo](img/10.15.png)
Nginx pasa SCRIPT_FILENAME=/var/www/html/hola.php a PHP-FPM, pero PHP-FPM no tiene el volumen montado y no encuentra el archivo. Nginx devuelve 404 porque try_files $uri =404 no lo encuentra en su propio volumen (o porque PHP-FPM responde con error). El log de PHP-FPM muestra que no puede abrir el script.

5. Explica qué ocurre si se elimina el bloque location ~ \.php$ y por qué es un problema de seguridad grave.

Si se elimina el bloque location ~ \.php$:

- Nginx ya no envía los .php a PHP-FPM; los trata como archivos estáticos y los sirve tal cual.

- El navegador recibiría el código fuente PHP en texto plano (```<?php echo ... ?>```), no el resultado de ejecutarlo.

- Es un problema de seguridad grave porque expone código fuente, credenciales de base de datos, claves API, lógica interna y posibles vulnerabilidades. Cualquiera podría descargar el código de la aplicación.

Deja el proyecto en su estado inicial antes de pasar al siguiente ejercicio.
