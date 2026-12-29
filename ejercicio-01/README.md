# Ejercicio 1: anatomía de una petición

## Enunciado

Prepara un entorno con dos contenedores conectados a una misma red:

- **web**: un servidor Nginx que sirve su página de bienvenida, publicado en el puerto 8080 de la VM.
- **httpbin**: una aplicación de pruebas que responde con los datos de la petición recibida y que permite generar códigos de estado, redirecciones, cookies, etc. La imagen `mccutchen/go-httpbin` escucha en su puerto 8080; publícalo en el 8081 de la VM.

```bash
docker network create http-net
docker run -d --name web --network http-net -p 127.0.0.1:8080:80 nginx:alpine
docker run -d --name httpbin --network http-net -p 127.0.0.1:8081:8080 mccutchen/go-httpbin
```

![imagen de ejemplo](img/1.1.png)

Comprueba que curl -I ```http://localhost:8080 y curl -I http://localhost:8081``` responden 200 OK. Conserva este entorno para los ejercicios 2 y 4.

![imagen de ejemplo](img/1.2.png)

- Ejecuta curl -v ```http://localhost:8080/``` y señala en la salida la línea de petición, las cabeceras de la petición, la línea de estado, las cabeceras de la respuesta y el cuerpo.

![imagen de ejemplo](img/1.3.png)

- Envía la misma petición escrita a mano con printf y nc. Después, envíala sin la cabecera Host y explica la respuesta obtenida y por qué esa cabecera es imprescindible.

![imagen de ejemplo](img/1.4.png)

![imagen de ejemplo](img/1.5.png)

Sin Host, Nginx devuelve 400 Bad Request porque HTTP/1.1 exige esa cabecera para el virtual hosting.

- Compara la respuesta de curl -I y de curl -i para la misma URL. ¿Qué método usa cada una y qué diferencia hay en la respuesta?

![imagen de ejemplo](img/1.6.png)

curl -I usa método HEAD (solo cabeceras). curl -i usa GET (cabeceras + cuerpo).

- Para la URL ```https://tienda.ejemplo.com/buscar?q=libro%20antiguo&pag=2#resultados```, indica cada una de sus partes, el puerto que se usará y qué parte no llega al servidor.

En ```https://tienda.ejemplo.com/buscar?q=libro%20antiguo&pag=2#resultados```: esquema https, host tienda.ejemplo.com, puerto 443 (implícito), ruta /buscar, query q=libro%20antiguo&pag=2, fragmento #resultados (no llega al servidor).
