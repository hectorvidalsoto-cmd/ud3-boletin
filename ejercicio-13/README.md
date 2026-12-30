# Ejercicio 13: despliegue en tres niveles

## Enunciado

El objetivo es implantar una aplicación web en tres niveles a partir de una especificación propia, probarla y documentarla. La aplicación es un catálogo de productos en PHP que lee los datos de una base de datos MySQL.

### Material de partida

Estructura del proyecto:

```text
ejercicio-13/
├── compose.yaml
├── .env.example
├── .gitignore
├── docs/
│   └── especificacion.md
├── nginx/
│   └── default.conf
├── php/
│   └── Dockerfile
├── db/
│   └── init.sql
├── public/
│   ├── index.php
│   └── css/estilos.css
└── pruebas.sh
```

public/index.php: lee la configuración de la base de datos de variables de entorno y muestra los productos.

```php
<?php
$dsn = sprintf('mysql:host=%s;dbname=%s;charset=utf8mb4', getenv('DB_HOST'), getenv('DB_NAME'));

try {
    $pdo = new PDO($dsn, getenv('DB_USER'), getenv('DB_PASSWORD'));
    $productos = $pdo->query('SELECT nombre, precio FROM productos ORDER BY nombre')->fetchAll(PDO::FETCH_ASSOC);
} catch (PDOException $e) {
    error_log($e->getMessage());
    http_response_code(500);
    exit('<h1>No se puede conectar con la base de datos</h1>');
}
?>
<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <title>Catálogo</title>
  <link rel="stylesheet" href="/css/estilos.css">
</head>
<body>
  <h1>Catálogo de productos</h1>
  <ul>
    <?php foreach ($productos as $p): ?>
      <li><?= htmlspecialchars($p['nombre']) ?>: <?= number_format($p['precio'], 2, ',', '.') ?> €</li>
    <?php endforeach; ?>
  </ul>
</body>
</html>
```

db/init.sql: crea la tabla y los datos iniciales.

```sql
SET NAMES utf8mb4;

CREATE TABLE productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio DECIMAL(8,2) NOT NULL
);

INSERT INTO productos (nombre, precio) VALUES
    ('Teclado mecánico', 59.90),
    ('Ratón inalámbrico', 24.50),
    ('Monitor de 27 pulgadas', 219.00);
```

php/Dockerfile: la imagen oficial de PHP-FPM no incluye la extensión para conectarse a MySQL, así que hay que construir una imagen propia que la añada:

```dockerfile
FROM php:8.4-fpm-alpine
RUN docker-php-ext-install pdo_mysql
```

docker-php-ext-install es una utilidad de la imagen oficial que compila e instala extensiones de PHP.

docs/especificacion.md: plantilla de la especificación de despliegue.

## Especificación de despliegue: <nombre de la aplicación>

### 1. Descripción

Aplicación web que muestra un catálogo de productos leídos de una base de datos MySQL. La usan clientes internos para consultar el catálogo. Versión 1.0.

### 2. Arquitectura

```mermaid
flowchart LR
  U[Navegador del usuario] -->|HTTP 8080| W[Nginx web]
  W -->|FastCGI 9000| P[PHP-FPM]
  P -->|MySQL 3306| DB[(MySQL 8.4)]
```

### 3. Componentes

| Componente | Imagen y versión | Puerto interno | Publicado | Redes | Volúmenes | Configuración |
| --- | --- | --- | --- | --- | --- | --- |
| web | nginx:stable-alpine | 80 | 127.0.0.1:8080 | default | `./public:/var/www/html:ro`, `./nginx/default.conf:/etc/nginx/conf.d/default.conf:ro` | `nginx/default.conf` |
| php | build `./php` (php:8.4-fpm-alpine + pdo_mysql) | 9000 | No | default | `./public:/var/www/html:ro` | Variables `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` |
| db | mysql:8.4 | 3306 | No | default | `db_data:/var/lib/mysql`, `./db/init.sql:/docker-entrypoint-initdb.d/init.sql:ro` | Variables `MYSQL_ROOT_PASSWORD`, `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD` + healthcheck |

### 4. Recursos y dependencias

- **Infraestructura:** VM Ubuntu con Docker y Docker Compose. Disco suficiente para las imágenes y el volumen de datos.
- **Dominio:** no aplica en entorno local; acceso por `http://localhost:8080`.
- **Dependencias de la aplicación:** Nginx, PHP-FPM 8.4 con extensión `pdo_mysql`, MySQL 8.4.
- **Servicios externos:** ninguno.
- **Persistencia:** volumen con nombre `db_data` para los datos de MySQL.

### 5. Configuración y secretos

Variables de entorno definidas en `.env` (no se sube al repositorio):

- `DB_NAME`: nombre de la base de datos.
- `DB_USER`: usuario de la aplicación (no root).
- `DB_PASSWORD`: contraseña del usuario de la aplicación.
- `DB_ROOT_PASSWORD`: contraseña del usuario root de MySQL.

Se incluye `.env.example` con valores de ejemplo. Las contraseñas reales se configuran en `.env` local y `.env` está en `.gitignore`.

### 6. Requisitos y criterios de aceptación

Requisitos funcionales

- **RF1:** `GET /` devuelve 200 y muestra los productos del catálogo.
  - Comprobación: `curl -s http://localhost:8080/ | grep "Teclado mecánico"`.
- **RF2:** `/css/estilos.css` devuelve 200 con `Content-Type: text/css`.
  - Comprobación: `curl -I http://localhost:8080/css/estilos.css`.
- **RF3:** una ruta inexistente devuelve 404.
  - Comprobación: `curl -I http://localhost:8080/no-existe`.
- **RF4:** los datos persisten tras `docker compose down` y `docker compose up -d`.
  - Comprobación: `curl -s http://localhost:8080/` tras recrear.

Requisitos no funcionales

- **RNF1:** todos los servicios tienen `restart: unless-stopped`.
- **RNF2:** `db` tiene healthcheck y `php` depende de que `db` esté healthy.
- **RNF3:** si `php` se detiene, Nginx devuelve 502 pero sigue sirviendo los estáticos; si `db` se detiene, `/` devuelve 500 y el detalle aparece en el log de `php`.

### 7. Procedimiento de despliegue

1. `cp .env.example .env` y editar las contraseñas en `.env`.
2. `docker compose up -d --build`.
3. Esperar a que `db` pase a `healthy` (`docker compose ps`).
4. Ejecutar `./pruebas.sh`.

### 8. Pruebas

![imagen de ejemplo](img/13.1.png)
![imagen de ejemplo](img/13.2.png)
![imagen de ejemplo](img/13.3.png)
![imagen de ejemplo](img/13.4.png)
![imagen de ejemplo](img/13.5.png)

### 9. Operación

Logs, copias de seguridad, actualización y vuelta atrás.

Tareas
Especificación. Antes de escribir la configuración, completa en docs/especificacion.md los apartados de descripción, arquitectura (diagrama Mermaid), componentes, recursos, configuración y secretos, y al menos cuatro requisitos funcionales y tres no funcionales con su criterio de aceptación.

Despliegue. Escribe compose.yaml y nginx/default.conf para que:

- web (Nginx) sea el único servicio que publica un puerto, en 127.0.0.1:8080, sirva los estáticos y envíe los .php a PHP-FPM.

- php se construya con php/Dockerfile y reciba la configuración de la base de datos (DB_HOST, DB_NAME, DB_USER, DB_PASSWORD) como variables de entorno.

- db (MySQL 8.4) guarde sus datos en un volumen con nombre, se inicialice con db/init.sql montado en /docker-entrypoint-initdb.d/, cree un usuario propio para la aplicación (no root) y tenga una comprobación de salud de la que dependa php.

- Todas las contraseñas se tomen de un archivo .env, que no se sube al repositorio; sube en su lugar .env.example.

- Los servicios tengan una política de reinicio.

Pruebas. Escribe pruebas.sh, partiendo del script del ejercicio 12, para comprobar los criterios de aceptación de la especificación y ejecútalo. Además, demuestra que:

- Los datos sobreviven a docker compose down y docker compose up -d.

- Si se detiene php, Nginx responde 502 pero sigue sirviendo los estáticos.

- Si se detiene db, la aplicación responde 500 con el mensaje de error, y el detalle aparece en el log de php.

Documentación. Completa la especificación con el procedimiento de despliegue paso a paso, el resultado de las pruebas, la operación y las incidencias encontradas y cómo las resolviste.
