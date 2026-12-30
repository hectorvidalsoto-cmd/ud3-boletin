#!/usr/bin/env bash
BASE="http://localhost:8080"
fallos=0

comprobar() {
    local ruta="$1" esperado="$2"
    local codigo tiempo
    # Un solo curl para obtener código y tiempo
    read codigo tiempo < <(curl -s -o /dev/null -w "%{http_code} %{time_total}" "$BASE$ruta")
    if [ "$codigo" = "$esperado" ]; then
        echo "OK     $ruta -> $codigo (${tiempo}s)"
    else
        echo "FALLO  $ruta -> $codigo (se esperaba $esperado, ${tiempo}s)"
        fallos=$((fallos + 1))
    fi
}

comprobar "/"                200
comprobar "/css/estilos.css" 200
comprobar "/hola.php"        200
comprobar "/no-existe"       404
comprobar "/api/get"         200

# Content-Type de estilos.css
ct=$(curl -sI "$BASE/css/estilos.css" | grep -i '^content-type' | tr -d '\r')
if echo "$ct" | grep -qi "text/css"; then
    echo "OK     Content-Type -> $ct"
else
    echo "FALLO  Content-Type -> $ct"
    fallos=$((fallos + 1))
fi

# Contenido de hola.php
if curl -s "$BASE/hola.php" | grep -q "Hola desde PHP"; then
    echo "OK     hola.php contiene el texto"
else
    echo "FALLO  hola.php no contiene el texto"
    fallos=$((fallos + 1))
fi

echo "Pruebas con fallos: $fallos"
exit "$fallos"
