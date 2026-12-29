# Ejercicio 6: nombres locales y cabecera Host

## Enunciado

- Añade a `/etc/hosts` de la VM los nombres `tienda.local` y `blog.local` apuntando a `127.0.0.1` y compruébalo con `getent hosts`.

![imagen de ejemplo](img/6.1.png)

- Arranca un contenedor de Nginx publicado en el puerto 8080 de la VM y pide la página con cada nombre. Muestra, con `curl -v`, que las dos peticiones llegan al mismo servidor con una cabecera `Host` distinta.

![imagen de ejemplo](img/6.2.png)

- Haz la misma petición con `curl --resolve`, sin usar `/etc/hosts`, para un nombre que no hayas añadido.

![imagen de ejemplo](img/6.3.png)

- Explica qué ocurriría si intentaras usar esos nombres desde el navegador del equipo anfitrión y qué tendrías que hacer para que funcionasen.

![imagen de ejemplo](img/6.4.png)

- Elimina las líneas añadidas a `/etc/hosts`.
