-- =====================================================================
-- m5_preparacion.sql
-- Preparación de Ventas_Tech_DB para la Pre-entrega 5 (RetailPro)
-- Motor utilizado: SQL Server (SSMS)
-- Requisito: haber ejecutado antes ventas_tech_db.sql (Pre-entrega 3)
-- Este script NO modifica los 25 registros originales de la PE3.
-- Es repetible: se puede correr varias veces sin errores.
-- =====================================================================

USE Ventas_Tech_DB;
GO

-- === SECCIÓN 1: LIMPIEZA (para que el script sea repetible) ===
DELETE FROM clientes WHERE id_cliente = 6;
DELETE FROM productos WHERE id_producto = 7;

IF COL_LENGTH('ventas', 'id_territorio') IS NOT NULL
BEGIN
    ALTER TABLE ventas DROP CONSTRAINT IF EXISTS fk_ventas_territorios;
    ALTER TABLE ventas DROP COLUMN id_territorio;
END

DROP TABLE IF EXISTS territorios;
GO

-- === SECCIÓN 2: CREAR LA TABLA TERRITORIOS ===
CREATE TABLE territorios (
    id_territorio INT PRIMARY KEY,
    region        VARCHAR(50) NOT NULL,
    pais          VARCHAR(50) NOT NULL,
    zona          VARCHAR(50)
);

INSERT INTO territorios (id_territorio, region, pais, zona) VALUES
(1, 'Norte',  'Argentina', 'Noroeste'),
(2, 'Centro', 'Argentina', 'Pampeana'),
(3, 'Sur',    'Argentina', 'Patagonia');
GO

-- === SECCIÓN 3: AGREGAR id_territorio A VENTAS ===
-- Permite NULL porque las ventas ya cargadas todavía no tienen territorio
ALTER TABLE ventas ADD id_territorio INT NULL;
GO

ALTER TABLE ventas
ADD CONSTRAINT fk_ventas_territorios
FOREIGN KEY (id_territorio) REFERENCES territorios(id_territorio);
GO

-- === SECCIÓN 4: ASIGNAR UN TERRITORIO A CADA VENTA ===
UPDATE ventas SET id_territorio = 2 WHERE id_venta IN (1, 2, 4, 8);  -- Centro
UPDATE ventas SET id_territorio = 1 WHERE id_venta IN (3, 7, 10);    -- Norte
UPDATE ventas SET id_territorio = 3 WHERE id_venta IN (5, 6, 9);     -- Sur
GO

-- === SECCIÓN 5: DATOS DE PRUEBA (sin ventas) PARA LAS CONSULTAS 2 Y 3 ===
INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro)
VALUES (6, 'Sofía Díaz', 'sofia@mail.com', 'Salta', '2024-03-18');

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo)
VALUES (7, 'Webcam Full HD', 2, 60.00, 25, 1);
GO

-- === SECCIÓN 6: VALIDACIÓN ===
SELECT * FROM territorios;                                        -- esperado: 3 filas
SELECT COUNT(*) AS clientes_total FROM clientes;                  -- esperado: 6
SELECT COUNT(*) AS productos_total FROM productos;                -- esperado: 7
SELECT COUNT(*) AS ventas_sin_territorio
FROM ventas WHERE id_territorio IS NULL;                          -- esperado: 0
GO