-- =====================================================================
-- m5_consultas_joins.sql
-- Pre-entrega 5 - RetailPro: Consultas con JOINs y UNION ALL
-- Motor utilizado: SQL Server (SSMS)
-- REQUISITO: ejecutar antes ventas_tech_db.sql (PE3) y
--            m5_preparacion.sql (agrega territorios y datos de prueba).
-- =====================================================================

USE Ventas_Tech_DB;
GO

-- === CONSULTA 1: Vista base del proyecto (INNER JOIN) ===
-- Propósito: cruzar ventas con clientes, productos, categorías y
-- territorios en una sola tabla. Es la fuente de datos principal
-- para el dashboard de Power BI.
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre                       AS cliente,
    p.nombre_producto              AS producto,
    cat.nombre_categoria           AS categoria,
    t.region                       AS region,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas AS v
INNER JOIN clientes   AS c   ON v.id_cliente   = c.id_cliente
INNER JOIN productos  AS p   ON v.id_producto  = p.id_producto
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
INNER JOIN territorios AS t  ON v.id_territorio = t.id_territorio
ORDER BY v.id_venta;
-- Hallazgo: Las 10 ventas cruzaron completas (total 6.444). Centro lidera con 3.004 (46,6 %),
-- seguido de Norte con 2.550 (39,6 %) y Sur con 890 (13,8 %). Norte y Sur tienen 3 ventas cada
-- una, pero Norte factura casi 3 veces más porque concentra los productos de ticket alto
-- (laptop y monitores): hay oportunidad de impulsar esos productos en Sur.


-- === CONSULTA 2: Clientes sin ventas (LEFT JOIN) ===
-- Propósito: detectar clientes registrados que nunca compraron,
-- para que el área de CRM los contacte.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.nombre;
-- Hallazgo: 1 de los 6 clientes registrados (16,7 %) nunca compró: Sofía Díaz, registrada el
-- 18/03/2024, después de la última venta del período (15/03). Los otros 5 clientes
-- compraron 2 veces cada uno. Para CRM: conviene enviarle una campaña de primera compra
-- (cliente de prueba cargado en m5_preparacion.sql).


-- === CONSULTA 3: Productos sin ventas (LEFT JOIN) ===
-- Propósito: identificar productos del catálogo sin ninguna venta
-- registrada, para que el área de Producto decida qué hacer con ellos.
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos AS p
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas AS v ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL
ORDER BY p.nombre_producto;
-- Hallazgo: 1 de los 7 productos del catálogo (14,3 %) no registra ventas: Webcam Full HD
-- (Accesorios, precio 60,00, con 25 unidades en stock). Los otros 6 productos vendieron al
-- menos una vez. Para Producto: evaluar una promoción o mayor visibilidad antes de seguir
-- acumulando stock inmovilizado.


-- === CONSULTA 4: Consolidado por origen (UNION ALL) ===
-- Propósito: comparar la facturación de dos tramos del período
-- (5 al 10 y 11 al 15 de marzo) en una sola tabla. La columna origen
-- se crea como valor fijo dentro de cada SELECT.
SELECT
    origen,
    SUM(total) AS total_origen,
    COUNT(*)   AS cantidad_ventas
FROM (
    SELECT fecha_venta,
           cantidad * precio_unitario AS total,
           'Del 05 al 10 de marzo' AS origen
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-05' AND '2024-03-10'

    UNION ALL

    SELECT fecha_venta,
           cantidad * precio_unitario AS total,
           'Del 11 al 15 de marzo' AS origen
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-11' AND '2024-03-15'
) AS consolidado
GROUP BY origen
ORDER BY origen;
-- Hallazgo: Cada tramo tiene 5 ventas, pero el primero factura 3.620 (56,2 %) y el segundo
-- 2.824 (43,8 %); juntos suman 6.444, igual que el total de la PE4, así que UNION ALL no perdió
-- ni duplicó ventas. El ticket promedio baja de 724 a 564,8: la segunda mitad del período
-- vendió menos valor por operación y conviene revisar si faltó rotación de productos caros.