-- =====================================================
-- Consulta 1: Resumen ejecutivo mensual
-- Propósito: ver por mes el total facturado, la cantidad
-- de pedidos y el ticket promedio.
-- =====================================================
SELECT
    MONTH(fecha_venta)                  AS mes,
    SUM(cantidad * precio_unitario)     AS total_facturado,
    COUNT(*)                            AS cantidad_pedidos,
    AVG(cantidad * precio_unitario)     AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

-- =====================================================
-- Consulta 2: Ranking de productos (Top 5)
-- Propósito: ver qué productos generan más facturación
-- y cuántas unidades se vendieron de cada uno.
-- =====================================================
SELECT TOP 5
    id_producto,
    SUM(cantidad)                       AS unidades_vendidas,
    SUM(cantidad * precio_unitario)     AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

-- =====================================================
-- Consulta 3: Clientes recurrentes
-- Propósito: identificar clientes con más de un pedido
-- y cuánto gastó cada uno.
-- =====================================================
SELECT
    id_cliente,
    COUNT(*)                            AS cantidad_pedidos,
    SUM(cantidad * precio_unitario)     AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

-- =====================================================
-- Consulta 4: Productos por encima / por debajo del promedio
-- Propósito: clasificar cada producto según si su facturación
-- supera el promedio de facturación por producto.
-- =====================================================
WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM facturacion_por_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM facturacion_por_producto
ORDER BY total_facturado DESC;


-- =====================================================
-- HALLAZGOS (datos de marzo 2024)
-- 1. Concentración de productos: el producto 1 genera 3600 de los
--    6444 facturados (55,9 %) y, junto con el producto 3, suman el
--    76,8 %. Son los únicos dos que superan el promedio por producto
--    (1074). Acción: priorizar stock y promociones en estos dos
--    productos, y revisar la dependencia: si fallan, cae casi toda
--    la facturación.
-- 2. Mucho volumen, poca facturación: el producto 2 es el más
--    vendido en unidades (13 de 29, 44,8 %) pero aporta solo 364
--    (5,6 % de la facturación). Acción: evaluar subir su precio o
--    usarlo como producto de entrada para ofrecer venta cruzada
--    con productos de mayor valor.
-- 3. Clientes concentrados: los 5 clientes compraron más de una
--    vez (100 % recurrentes), pero los clientes 1 y 5 explican el
--    73,6 % de lo facturado (4740 de 6444) y el cliente 1 solo el
--    41,0 %. Acción: armar un plan de fidelización para estos dos
--    clientes y ofrecer a los otros tres productos de mayor valor
--    para que aumenten su ticket.
-- =====================================================