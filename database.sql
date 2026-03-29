-- =============================================
-- BASE DE DATOS: SISTEMA DE VENTAS
-- Autor: Samuel Curay
-- Descripción: Sistema de gestión de ventas con
-- control de stock, procedimientos y triggers
-- =============================================

-- =====================
-- CREAR BASE DE DATOS
-- =====================
DROP DATABASE IF EXISTS sistema_ventas;
CREATE DATABASE sistema_ventas;
USE sistema_ventas;

-- =====================
-- TABLA: CLIENTES
-- =====================
CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    telefono VARCHAR(20)
);

-- =====================
-- TABLA: PRODUCTOS
-- =====================
CREATE TABLE productos (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL
);

-- =====================
-- TABLA: VENTAS
-- =====================
CREATE TABLE ventas (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    fecha DATETIME DEFAULT CURRENT_TIMESTAMP,
    total DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

-- =====================
-- TABLA: DETALLE_VENTAS
-- =====================
CREATE TABLE detalle_ventas (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_venta INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_venta) REFERENCES ventas(id_venta),
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
);

-- =====================
-- DATOS DE PRUEBA
-- =====================
INSERT INTO clientes (nombre, email, telefono) VALUES
('Juan Perez', 'juan@gmail.com', '0990000001'),
('Maria Lopez', 'maria@gmail.com', '0990000002');

INSERT INTO productos (nombre, precio, stock) VALUES
('Laptop', 800.00, 10),
('Mouse', 20.00, 50),
('Teclado', 30.00, 30);

-- =====================
-- PROCEDIMIENTO: REGISTRAR VENTA
-- =====================
DELIMITER //

CREATE PROCEDURE registrar_venta(
    IN p_id_cliente INT,
    IN p_id_producto INT,
    IN p_cantidad INT
)
BEGIN
    DECLARE v_precio DECIMAL(10,2);
    DECLARE v_subtotal DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_id_venta INT;

    -- Verificar stock disponible
    SELECT stock, precio INTO v_stock, v_precio
    FROM productos
    WHERE id_producto = p_id_producto;

    IF v_stock < p_cantidad THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock insuficiente';
    END IF;

    -- Calcular subtotal
    SET v_subtotal = v_precio * p_cantidad;

    -- Crear venta
    INSERT INTO ventas (id_cliente, total)
    VALUES (p_id_cliente, v_subtotal);

    SET v_id_venta = LAST_INSERT_ID();

    -- Insertar detalle
    INSERT INTO detalle_ventas (
        id_venta,
        id_producto,
        cantidad,
        precio_unitario,
        subtotal
    ) VALUES (
        v_id_venta,
        p_id_producto,
        p_cantidad,
        v_precio,
        v_subtotal
    );

END //

DELIMITER ;

-- =====================
-- TRIGGER: DESCONTAR STOCK
-- =====================
DELIMITER //

CREATE TRIGGER descontar_stock
AFTER INSERT ON detalle_ventas
FOR EACH ROW
BEGIN
    UPDATE productos
    SET stock = stock - NEW.cantidad
    WHERE id_producto = NEW.id_producto;
END //

DELIMITER ;

-- =====================
-- CONSULTAS DE REPORTE
-- =====================

-- Productos más vendidos
SELECT p.nombre, SUM(d.cantidad) AS total_vendidos
FROM detalle_ventas d
JOIN productos p ON d.id_producto = p.id_producto
GROUP BY p.nombre
ORDER BY total_vendidos DESC;

-- Total de ventas
SELECT SUM(total) AS total_ventas
FROM ventas;

-- Ventas por día
SELECT DATE(fecha) AS dia, SUM(total) AS total
FROM ventas
GROUP BY dia;