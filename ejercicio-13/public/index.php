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
