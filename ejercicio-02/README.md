# Ejercicio 2: catálogo de códigos de estado

## Enunciado

Con el entorno del ejercicio 1, provoca cada uno de estos códigos de estado y completa la tabla. Puedes consultar las rutas que ofrece httpbin abriendo `http://localhost:8081/`; para algunos códigos tendrás que actuar sobre el servidor Nginx (por ejemplo, creando archivos o carpetas dentro del contenedor web o enviando cabeceras concretas).

| Código | Orden que lo provoca | ¿Quién lo genera, Nginx o httpbin? | Qué significa en esta situación |
| --- | --- | --- | --- |
| **200** | `curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/` | Nginx | La página de bienvenida se sirve correctamente. |
| **301** | `curl -sI "http://localhost:8081/redirect-to?url=/get&status_code=301"` | httpbin | Redirección permanente; devuelve `Location: /get` para indicar el nuevo destino. |
| **304** | `curl -s -o /dev/null -w "%{http_code}\n" -H 'If-None-Match: "6b1061bb-380"' http://localhost:8080/` | Nginx | El recurso no ha cambiado desde la última petición (coincide el ETag); el cliente usa su copia en caché. |
| **401** | `curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8081/status/401` | httpbin | No autenticado: falta credencial o no es válida. |
| **403** | `docker exec web chmod 000 /usr/share/nginx/html/privado` + `curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/privado/` | Nginx | Prohibido: el servidor no tiene permisos para acceder al recurso. |
| **404** | `curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/no-existe` | Nginx | No encontrado: la ruta solicitada no existe. |
| **405** | `curl -s -o /dev/null -w "%{http_code}\n" -X DELETE http://localhost:8081/status/405` | httpbin | Método no permitido: la ruta no admite `DELETE`. |

![imagen de ejemplo](img/2.1.png)

Después, responde:

- ¿Qué diferencia hay entre un 401 y un 403?

El 401 Unauthorized indica que falta autenticación o que las credenciales no son válidas; el servidor espera que el cliente se autentique (por ejemplo con WWW-Authenticate). El 403 Forbidden indica que el servidor ha entendido la petición pero se niega a autorizarla; autenticarse no ayudaría porque el recurso está prohibido para ese usuario o en general. En resumen: 401 = "no sé quién eres", 403 = "sé quién eres pero no puedes pasar".

- ¿Por qué el navegador sigue una redirección 301 automáticamente y curl no? ¿Qué cabecera usa para saber adónde ir?

El navegador está diseñado para seguir redirecciones de forma transparente al usuario, para que la navegación no se rompa cuando una URL cambia. curl por defecto no sigue redirecciones porque su comportamiento es el de una herramienta de bajo nivel: muestra la respuesta tal cual la recibe, salvo que se le pase -L (--location). La cabecera que indica el destino es Location.

- ¿Qué ventaja tiene el 304 para el servidor y para el usuario?

El 304 Not Modified evita transferir de nuevo el cuerpo del recurso cuando el cliente ya tiene una copia válida en caché. Para el servidor supone menos ancho de banda, menos carga de CPU y menos trabajo de generación de contenido. Para el usuario supone una carga más rápida de la página y un menor consumo de datos, porque solo se intercambian cabeceras de validación (ETag, If-None-Match, Last-Modified, If-Modified-Since).
