# Ejercicio 4: cookies y sesiones

## Enunciado

- Con el contenedor httpbin del ejercicio 1, crea dos cookies distintas, guárdalas con `curl -c` y comprueba con `curl -b` que se envían en la siguiente petición.

![imagen de ejemplo](img/4.1.png)

- Abre en el navegador un sitio en el que hayas iniciado sesión y localiza, en las herramientas de desarrollo, la cookie de sesión y sus atributos (`HttpOnly`, `Secure`, `SameSite`). No compartas su valor.

![imagen de ejemplo](img/4.2.png)

- Explica por qué la cookie de sesión debe tener los atributos `HttpOnly` y `Secure`.

## ¿Por qué la cookie de sesión debe tener HttpOnly y Secure?

- **HttpOnly**: impide que la cookie sea accesible desde JavaScript (`document.cookie`). Si un atacante consigue inyectar un script en la página (XSS), no podrá leer el identificador de sesión ni enviarlo a un servidor externo. Sin `HttpOnly`, un XSS exitoso equivale a robar la sesión del usuario.

- **Secure**: obliga a que la cookie solo se envíe por conexiones HTTPS. Si la cookie se enviara por HTTP en claro, un atacante en la misma red (Wi-Fi pública, por ejemplo) podría interceptarla con un ataque de tipo *sniffing* y suplantar al usuario. Con `Secure`, el navegador nunca la manda por HTTP.
