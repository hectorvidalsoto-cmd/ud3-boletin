# Ejercicio 12: ampliar las pruebas automáticas

## Enunciado

Con el proyecto del ejercicio 10 en marcha, guarda este script como `pruebas.sh`. Comprueba que cada URL devuelve el código de estado esperado y termina con un código de salida igual al número de fallos:

![imagen de ejmplo](img/12.1.png)

```bash
#!/usr/bin/env bash
# pruebas.sh: comprueba que cada URL devuelve el código de estado esperado

BASE="http://localhost:8080"
fallos=0

comprobar() {
    local ruta="$1"
    local esperado="$2"
    local codigo
    codigo=$(curl -s -o /dev/null -w "%{http_code}" "$BASE$ruta")
    if [ "$codigo" = "$esperado" ]; then
        echo "OK     $ruta -> $codigo"
    else
        echo "FALLO  $ruta -> $codigo (se esperaba $esperado)"
        fallos=$((fallos + 1))
    fi
}

comprobar "/"                 200
comprobar "/css/estilos.css"  200
comprobar "/hola.php"         200
comprobar "/no-existe"        404
comprobar "/api/get"          200

echo "Pruebas con fallos: $fallos"
exit "$fallos"
```

![imagen de ejemplo](img/12.2.png)
Amplía el script para que, además del código de estado:

- Compruebe que /css/estilos.css se sirve con Content-Type: text/css.

- Compruebe que la respuesta de /hola.php contiene el texto Hola desde PHP.

- Muestre el tiempo de respuesta de cada petición (pista: curl -w "%{time_total}").

![imagen de ejemplo](img/12.3.png)
