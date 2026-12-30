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
