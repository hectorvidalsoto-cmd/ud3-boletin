#!/usr/bin/env bash
BASE="http://localhost:8080"
fallos=0

comprobar() {
    local ruta="$1" esperado="$2"
    local codigo
    codigo=$(curl -s -o /dev/null -w "%{http_code}" "$BASE$ruta")
    if [ "$codigo" = "$esperado" ]; then
        echo "OK     $ruta -> $codigo"
    else
        echo "FALLO  $ruta -> $codigo (se esperaba $esperado)"
        fallos=$((fallos + 1))
    fi
}

comprobar "/"            200
comprobar "/css/estilos.css" 200
comprobar "/no-existe"   404

# Contenido del catálogo
if curl -s "$BASE/" | grep -q "Teclado mecánico"; then
    echo "OK     catálogo muestra productos"
else
    echo "FALLO  catálogo sin productos"
    fallos=$((fallos + 1))
fi

echo "Pruebas con fallos: $fallos"
exit "$fallos"
