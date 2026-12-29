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
conf/default.conf:
```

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

Levanta el proyecto y comprueba que responden /, /css/estilos.css, /hola.php y /api/get. A continuación:

1. Muestra con los logs de web y php qué peticiones atiende solo Nginx y cuáles llegan a PHP-FPM.

2. Provoca un 502 deteniendo PHP-FPM y otro con un proxy_pass a un puerto en el que api no escucha. Para cada uno, copia la línea del log de errores de Nginx y explica la causa.

3. Provoca un 504 y explica la línea del log correspondiente. Pista: httpbin tiene la ruta /delay/N, que tarda N segundos en responder; combínala con la directiva proxy_read_timeout.

4. Monta la carpeta public solo en el contenedor de Nginx (quítala del de PHP-FPM) y pide hola.php. Explica la respuesta obtenida y la línea del log de PHP-FPM.

5. Explica qué ocurre si se elimina el bloque location ~ \.php$ y por qué es un problema de seguridad grave.

Deja el proyecto en su estado inicial antes de pasar al siguiente ejercicio.
