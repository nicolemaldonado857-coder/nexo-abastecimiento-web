-- Sistema de Base de Datos: Nexo Abastecimiento & Compras C.A.
-- Autora: Nicole Maldonado | Asignatura: Computación

CREATE DATABASE IF NOT EXISTS nexo_abastecimiento;
USE nexo_abastecimiento;

-- Tabla: Proveedores homologados
CREATE TABLE proveedores (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    razon_social VARCHAR(100) NOT NULL,
    rif VARCHAR(15) NOT NULL UNIQUE,
    correo VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    estado_homologacion VARCHAR(20) DEFAULT 'Activo'
);

-- Tabla: Inventario de insumos y productos
CREATE TABLE productos (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    codigo_sku VARCHAR(20) NOT NULL UNIQUE,
    descripcion VARCHAR(120) NOT NULL,
    stock_actual INT NOT NULL DEFAULT 0,
    punto_reorden INT NOT NULL DEFAULT 10,
    costo_unitario_usd DECIMAL(10, 2) NOT NULL,
    id_proveedor INT NOT NULL,
    FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor)
);

-- Tabla: Órdenes de compra emitidas
CREATE TABLE ordenes_compra (
    id_orden INT AUTO_INCREMENT PRIMARY KEY,
    fecha_emision DATE NOT NULL,
    id_proveedor INT NOT NULL,
    monto_total_usd DECIMAL(12, 2) NOT NULL,
    estado VARCHAR(25) DEFAULT 'Aprobada',
    FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor)
);

-- Tabla: Solicitudes de crédito comercial (vinculada al formulario web)
CREATE TABLE solicitudes_credito (
    id_solicitud INT AUTO_INCREMENT PRIMARY KEY,
    razon_social VARCHAR(100) NOT NULL,
    rif VARCHAR(15) NOT NULL,
    tipo_contribuyente VARCHAR(30) NOT NULL,
    sector_economico VARCHAR(40) NOT NULL,
    contacto_nombre VARCHAR(80) NOT NULL,
    correo_corporativo VARCHAR(100) NOT NULL,
    monto_solicitado_usd DECIMAL(12, 2) NOT NULL,
    plazo_dias INT NOT NULL,
    estado_evaluacion VARCHAR(25) DEFAULT 'En Revisión',
    fecha_solicitud DATE NOT NULL
);

-- Inserción de datos de prueba: Proveedores
INSERT INTO proveedores (razon_social, rif, correo, telefono, estado_homologacion) VALUES
('Suministros Industriales del Centro C.A.', 'J-30451289-1', 'ventas@sicentro.com', '+58 241-8112233', 'Activo'),
('Empaques y Embalajes Carabobo S.A.', 'J-40129874-5', 'pedidos@empaquescarabobo.com', '+58 241-8223344', 'Activo'),
('Logística y Repuestos Nacionales C.A.', 'J-31998412-0', 'contacto@logirepuestos.com', '+58 241-8334455', 'En Auditoría');

-- Inserción de datos de prueba: Productos
INSERT INTO productos (codigo_sku, descripcion, stock_actual, punto_reorden, costo_unitario_usd, id_proveedor) VALUES
('INS-001', 'Paleta de madera estándar 120x100 cm', 45, 30, 18.50, 2),
('INS-002', 'Rollo de film stretch industrial 50 cm', 12, 20, 14.00, 2),
('INS-003', 'Guantes de seguridad recubiertos (Caja x 12)', 8, 15, 22.75, 1),
('INS-004', 'Etiquetas térmicas adhesivas (Rollo x 1000)', 60, 25, 9.80, 1);

-- Inserción de datos de prueba: Órdenes de compra
INSERT INTO ordenes_compra (fecha_emision, id_proveedor, monto_total_usd, estado) VALUES
('2026-11-10', 1, 1450.00, 'Recibida'),
('2026-11-24', 2, 2180.50, 'En Tránsito'),
('2026-12-05', 1, 890.00, 'Aprobada');

-- Inserción de datos de prueba: Solicitudes de crédito
INSERT INTO solicitudes_credito (
    razon_social, rif, tipo_contribuyente, sector_economico,
    contacto_nombre, correo_corporativo, monto_solicitado_usd,
    plazo_dias, estado_evaluacion, fecha_solicitud
) VALUES
('Distribuidora Los Guayos C.A.', 'J-40887123-2', 'Especial', 'Comercio', 'Carlos Méndez', 'compras@distlosguayos.com', 8500.00, 30, 'Aprobada', '2026-11-15'),
('Alimentos del Lago S.A.', 'J-31224567-8', 'Ordinario', 'Alimentos', 'María Fernanda Silva', 'procura@alimentoslago.com', 12000.00, 45, 'En Revisión', '2026-12-02');

-- Consultas administrativas de control

-- 1. Alerta de inventario: productos por debajo del punto de reorden
SELECT codigo_sku, descripcion, stock_actual, punto_reorden
FROM productos
WHERE stock_actual <= punto_reorden;

-- 2. Relación de órdenes de compra con datos del proveedor
SELECT o.id_orden, o.fecha_emision, p.razon_social, o.monto_total_usd, o.estado
FROM ordenes_compra o
INNER JOIN proveedores p ON o.id_proveedor = p.id_proveedor
ORDER BY o.fecha_emision DESC;

-- 3. Solicitudes de crédito pendientes por evaluar
SELECT razon_social, rif, monto_solicitado_usd, plazo_dias, fecha_solicitud
FROM solicitudes_credito
WHERE estado_evaluacion = 'En Revisión';