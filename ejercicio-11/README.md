# Ejercicio 11: proxy inverso a una aplicación propia

## Enunciado

Añade al proyecto del ejercicio 10 una aplicación en Python (Flask) que cuenta las visitas y las guarda en Redis. Crea la carpeta `contador` con estos dos archivos:

`contador/app.py`:

```python
from flask import Flask, request
from redis import Redis

app = Flask(__name__)
redis = Redis(host="redis", port=6379)

@app.route("/")
def index():
    visitas = redis.incr("visitas")
    ip = request.headers.get("X-Forwarded-For", "no recibida")
    return f"<h1>Visitas: {visitas}</h1><p>X-Forwarded-For: {ip}</p>"
```

![imagen de ejmplo](img/11.1.png)

contador/Dockerfile:

```dockerfile
FROM python:3.13-slim
WORKDIR /app
RUN pip install --no-cache-dir flask redis
COPY app.py .
CMD ["flask", "--app", "app", "run", "--host", "0.0.0.0", "--port", "5000"]
```

![imagen de ejmplo](img/11.2.png)

Añade a compose.yaml un servicio contador, construido a partir de esa carpeta, y un servicio redis con la imagen redis:alpine. Publica la aplicación a través de Nginx en la ruta /contador/, sin publicar el puerto de la aplicación ni el de Redis. Comprueba que el contador aumenta en cada petición y que la aplicación recibe la IP del cliente en la cabecera X-Forwarded-For.

![imagen de ejmplo](img/11.3.png)
![imagen de ejmplo](img/11.4.png)
![imagen de ejmplo](img/11.5.png)
![imagen de ejmplo](img/11.6.png)
