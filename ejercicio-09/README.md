# Ejercicio 9: configurar un sitio en Nginx

## Enunciado

Crea un proyecto `~/ud3-sitio` con esta estructura:
text
ud3-sitio/
├── compose.yaml
├── conf/
│   └── default.conf
└── public/
    ├── index.html
    └── css/estilos.css

![imagen de ejemplo](img/9.1.png)

![imagen de ejemplo](img/9.2.png)

![imagen de ejemplo](img/9.3.png)

![imagen de ejemplo](img/9.4.png)

![imagen de ejemplo](img/9.5.png)

public/index.html es una página HTML sencilla que enlaza la hoja de estilos /css/estilos.css.

compose.yaml define un servicio web con la imagen nginx:stable-alpine, publicado en 127.0.0.1:8080, que monta en solo lectura public en /usr/share/nginx/html y conf en /etc/nginx/conf.d.

conf/default.conf parte de esta configuración:

```bash
server {
    listen 80;
    server_name localhost;

    root /usr/share/nginx/html;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

Levanta el servicio y comprueba que la página se sirve. A continuación:

- Añade una segunda página (contacto.html) y una imagen, y comprueba con curl -I el tipo MIME con que se sirve cada archivo.

![imagen de ejemplo](img/9.6.png)

![imagen de ejemplo](img/9.7.png)

![imagen de ejemplo](img/9.8.png)

![imagen de ejemplo](img/9.9.png)

- Añade a la configuración una redirección permanente de /contactar a /contacto.html y una cabecera propia con tu nombre. Comprueba ambas con curl -I.

![imagen de ejemplo](img/9.10.png)

- Introduce un error de sintaxis, muestra la salida de nginx -t y explica qué ocurriría si reiniciaras el contenedor con esa configuración. Corrígelo y recarga.

![imagen de ejemplo](img/9.1q.png)

- Haz varias peticiones (correctas, a páginas inexistentes y a la redirección) y explica cada campo de dos líneas del log de acceso.
