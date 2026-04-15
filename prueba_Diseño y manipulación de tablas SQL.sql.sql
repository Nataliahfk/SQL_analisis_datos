-- =====================================================
-- PRUEBA: Diseño y manipulación de tablas SQL
-- Autor: Natalia Andrea Hermosilla Fuentes
-- Fecha: 15-04-2026
-- Descripción: Script completo que demuestra creación de tablas,
-- restricciones, consultas JOIN, agregaciones, subconsultas,
-- y operaciones DML (INSERT, UPDATE, DELETE)
-- =====================================================

-- =====================================================
-- SECCIÓN 1: LIMPIEZA INICIAL
-- =====================================================
-- Se eliminan las tablas si ya existen para evitar conflictos
-- al ejecutar el script múltiples veces

DROP TABLE IF EXISTS ventas;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS sucursales;
DROP TABLE IF EXISTS clientes;

-- =====================================================
-- SECCIÓN 2: CREACIÓN DE TABLAS (ESTRUCTURA)
-- =====================================================

-- Tabla de clientes: almacena información de los compradores
CREATE TABLE clientes (
    id_cliente INT PRIMARY KEY,  -- Identificador único del cliente
    nombre TEXT,                  -- Nombre completo
    correo TEXT,                  -- Correo electrónico
    ciudad TEXT                   -- Ciudad de residencia
);

-- Tabla de productos: catálogo de productos disponibles
CREATE TABLE productos (
    id_producto INT PRIMARY KEY,  -- Identificador único del producto
    nombre_producto TEXT,         -- Nombre del producto
    categoria TEXT,               -- Categoría (ej: Tecnología, Accesorios)
    precio NUMERIC                -- Precio unitario
);

-- Tabla de sucursales: puntos de venta físicos y online
CREATE TABLE sucursales (
    id_sucursal INT PRIMARY KEY,  -- Identificador único de la sucursal
    nombre_sucursal TEXT,         -- Nombre de la tienda
    ciudad TEXT                   -- Ciudad donde se ubica
);

-- Tabla de ventas: registro de transacciones
-- Incluye claves foráneas para mantener integridad referencial
CREATE TABLE ventas (
    id_venta INT PRIMARY KEY,     -- Identificador único de la venta
    id_cliente INT,               -- Referencia al cliente (FK)
    id_producto INT,              -- Referencia al producto (FK)
    id_sucursal INT,              -- Referencia a la sucursal (FK)
    fecha DATE,                   -- Fecha de la transacción
    cantidad INT,                 -- Número de unidades vendidas
    total NUMERIC,                -- Monto total de la venta
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto),
    FOREIGN KEY (id_sucursal) REFERENCES sucursales(id_sucursal)
);

-- =====================================================
-- SECCIÓN 3: INSERCIÓN DE DATOS DE EJEMPLO
-- =====================================================

-- Se cargan 3 clientes de prueba
INSERT INTO clientes VALUES
(1, 'Camila Rojas', 'camila@mail.com', 'Valparaíso'),
(2, 'Luis Pérez', 'luis@mail.com', 'Santiago'),
(3, 'Daniela Soto', 'daniela@mail.com', 'Concepción');

-- Se cargan 3 productos del catálogo
INSERT INTO productos VALUES
(1, 'Notebook Lenovo', 'Tecnología', 550000),
(2, 'Mouse Inalámbrico', 'Accesorios', 15000),
(3, 'Teclado Mecánico', 'Accesorios', 45000);

-- Se cargan 3 sucursales (2 físicas + 1 online)
INSERT INTO sucursales VALUES
(1, 'Tienda Centro', 'Santiago'),
(2, 'Tienda Online', 'Internet'),
(3, 'Tienda Valpo', 'Valparaíso');

-- Se cargan 4 ventas de ejemplo
-- Los IDs de cliente, producto y sucursal ya existen (integridad referencial)
INSERT INTO ventas VALUES
(1, 1, 1, 2, '2024-06-21', 1, 550000),  -- Camila compra Notebook en Tienda Online
(2, 2, 2, 1, '2024-06-22', 2, 30000),   -- Luis compra 2 Mouses en Tienda Centro
(3, 3, 3, 3, '2024-06-23', 1, 45000),   -- Daniela compra Teclado en Tienda Valpo
(4, 1, 2, 2, '2024-07-01', 1, 15000);   -- Camila compra Mouse en Tienda Online

-- =====================================================
-- SECCIÓN 4: CONSULTAS CON JOIN
-- =====================================================

-- a) Ventas en julio con cliente, producto y tienda
-- Filtra por mes 7 (julio) usando EXTRACT
SELECT c.nombre AS cliente,
	   p.nombre_producto AS producto,
	   s.nombre_sucursal AS tienda
FROM ventas v
JOIN clientes c ON v.id_cliente = c.id_cliente
JOIN productos p ON v.id_producto = p.id_producto
JOIN sucursales s ON v.id_sucursal = s.id_sucursal
WHERE EXTRACT(MONTH FROM v.fecha) =7;

-- b) Total de ventas por ciudad de tienda
-- Agrupa por ciudad y suma el total de cada venta
SELECT s.ciudad,
	   SUM(v.total) AS total_ventas
FROM ventas v
JOIN sucursales s ON v.id_sucursal = s.id_sucursal
GROUP BY s.ciudad;

-- =====================================================
-- SECCIÓN 5: AGREGACIONES Y HAVING
-- =====================================================

-- a) Productos con más de 1 unidad vendida
-- HAVING filtra después de la agregación (SUM)
SELECT p.nombre_producto,
	   SUM(v.cantidad) AS cantidad_total
FROM ventas v
JOIN productos p ON v.id_producto = p.id_producto
GROUP BY p.nombre_producto
HAVING SUM(v.cantidad) >1;

-- b) Ventas por sucursal y promedio de total vendido
-- Muestra cantidad de ventas y ticket promedio por tienda
SELECT s.nombre_sucursal,
	   COUNT(v.id_venta) AS cantidad_ventas,
	   AVG(v.total) AS promedio_total
FROM ventas v
JOIN sucursales s ON v.id_sucursal = s.id_sucursal
GROUP BY s.nombre_sucursal;

-- =====================================================
-- SECCIÓN 6: SUBCONSULTAS
-- =====================================================

-- a) Clientes con compras mayores al promedio general
-- La subconsulta calcula el promedio de todas las ventas
SELECT DISTINCT c.nombre
FROM ventas v
JOIN clientes c ON v.id_cliente = c.id_cliente
WHERE v.total > (SELECT AVG(total) FROM ventas);

-- b) Producto más caro vendido
-- La subconsulta obtiene el id_producto de la venta de mayor total
SELECT p.nombre_producto
FROM productos p
WHERE p.id_producto = (
	  SELECT v.id_producto
	  FROM ventas v
	  ORDER BY v.total DESC
	  LIMIT 1
);

-- =====================================================
-- SECCIÓN 7: TABLA CON RESTRICCIONES AVANZADAS
-- =====================================================

-- 1. Crear estructura de tabla con restricciones
-- Se aplican: SERIAL (autoincremental), NOT NULL, UNIQUE, CHECK, DEFAULT
CREATE TABLE proveedores_capacitaciones (
	id_proveedor SERIAL PRIMARY KEY, -- clave primaria autoincremental--
	razon_social TEXT NOT NULL, -- razón social obligatoria--
	rut TEXT UNIQUE NOT NULL,  -- rut único y obligatorio
	categoria TEXT CHECK (categoria IN ('Interno','Externo')), -- uso de restricción de la categoría
	estado BOOLEAN DEFAULT TRUE -- estado con valor por defacto TRUE
);


-- 2. Insertar y validar registros
-- Insertar 4 proveedores válidos
INSERT INTO proveedores_capacitaciones (razon_social, rut, categoria)
VALUES ('Capacitaciones del Sur Ltda.', '76543210-1', 'Interno'),
       ('Centro de Formación Andina S.A.', '87654321-2', 'Externo'),
       ('Consultora Educativa Norte Ltda.', '65432109-3', 'Interno'),
       ('Instituto Tecnológico del Pacífico', '54321098-4', 'Externo');


-- Inserción errónea por categoría no válida --
INSERT INTO proveedores_capacitaciones (razon_social, rut, categoria)
VALUES ('Formación Empresarial Chile', '12345678-9', 'Freelance');
-- ERROR:  el nuevo registro para la relación «proveedores_capacitaciones» viola la restricción «check» «proveedores_capacitaciones_categoria_check»--


-- Inserción errónea por RUT duplicado --
INSERT INTO proveedores_capacitaciones (razon_social, rut, categoria)
VALUES ('Empresa Duplicada', '76543210-1', 'Interno');
-- ERROR:  llave duplicada viola restricción de unicidad «proveedores_capacitaciones_rut_key» DETALLE:  Ya existe la llave (rut)=(76543210-1).--


-- 3. Actualización de la información --
-- Cambiar la categoría de un proveedor de 'Interno' a 'Externo'
UPDATE proveedores_capacitaciones
SET categoria = 'Externo'
WHERE rut = '76543210-1'; -- Capacitaciones del Sur Ltda. pasa de Interno a Externo


-- Cambiar el estado de otro proveedor a FALSE
UPDATE proveedores_capacitaciones
SET estado = FALSE
WHERE rut = '65432109-3'; -- Consultora Educativa Norte Ltda. queda con estado FALSE


-- 4. Eliminar registros con condiciones
DELETE FROM proveedores_capacitaciones
WHERE estado = FALSE;
-- Observación: se elimina Consultora Educativa Norte Ltda. al tener estado FALSE,
-- aplicando WHERE para filtrar y evitar eliminar todos los registros de la tabla por error.