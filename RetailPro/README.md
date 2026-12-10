# RetailPro · Proyecto integrador de Análisis de Datos

Proyecto integrador de la carrera **Analista de Datos (Coderhouse)**. Se construye módulo a módulo, una pre-entrega por módulo, sobre un caso de negocio: **RetailPro**, una distribuidora de productos tecnológicos que necesita pasar de planillas de Excel desordenadas a una base de datos relacional y, más adelante, a un dashboard de Business Intelligence.

**Autora:** Antonela Foresti · **Motor de base de datos:** SQL Server (SSMS)

---

## ¿Qué hace este proyecto?

Responde una pregunta de negocio:

> ¿Cómo se está desempeñando comercialmente RetailPro y qué factores podrían explicar las diferencias en las ventas entre regiones, períodos y categorías de productos?

Para llegar ahí, el repositorio documenta el camino completo: **definir el problema → diseñar el modelo de datos → crearlo en SQL Server → consultarlo → cruzar tablas** (y, en los próximos módulos, conectarlo a Power BI).

## Avance por pre-entrega

| # | Módulo | Entrega | Estado |
|---|--------|---------|--------|
| 1 | M1 | Brief del proyecto: problemática, pregunta principal, 15 preguntas de análisis, 4 KPIs y propuesta de dashboard | Entregada |
| 2 | M2 | Modelo relacional (diagrama ER) de 5 tablas, normalizado hasta 3NF | Entregada |
| 3 | M3 | `ventas_tech_db.sql`: DDL (tablas, PK, FK) y datos iniciales de `Ventas_Tech_DB` | Entregada |
| 4 | M4 | `m4_consultas_negocio.sql`: 4 consultas de negocio + 3 hallazgos | Entregada |
| 5 | M5 | `m5_consultas_joins.sql`: JOINs y UNION ALL sobre el modelo | En desarrollo |

## Modelo de datos

El diseño conceptual (PE2) contempla cinco tablas relacionadas 1:N, con `ventas` como tabla central:

```
clientes ──< ventas >── productos >── categorias
                │
            territorios
```

| Tabla | Rol | Columnas principales |
|-------|-----|----------------------|
| `clientes` | Dimensión | id_cliente (PK), nombre, email, ciudad, fecha_registro |
| `categorias` | Dimensión | id_categoria (PK), nombre_categoria, descripcion |
| `productos` | Dimensión | id_producto (PK), nombre_producto, id_categoria (FK), precio, stock, activo |
| `territorios` | Dimensión | id_territorio (PK), region, pais, zona |
| `ventas` | Hechos | id_venta (PK), id_cliente (FK), id_producto (FK), cantidad, precio_unitario, fecha_venta |

**Decisiones de diseño**

- **3NF:** las categorías y los territorios viven en su propia tabla; `productos` y `ventas` solo guardan la clave foránea. Así cada dato se escribe en un único lugar.
- **Precios con `DECIMAL(10,2)`**, nunca `FLOAT`, para evitar diferencias de centavos al sumar.
- **No hay columna `total` en `ventas`:** el total se calcula como `cantidad * precio_unitario`.
- **Pre-entrega 3:** la base se implementó con 4 tablas y 25 registros según la consigna (categorias 4, clientes 5, productos 6, ventas 10). `territorios` se incorpora en la Pre-entrega 5.

## Cómo correrlo

**Requisitos:** SQL Server y SQL Server Management Studio (SSMS).

1. Abrí SSMS y conectate al servidor (`localhost`, Autenticación de Windows; si usás Express, `.\SQLEXPRESS`). Tildá *Certificado de servidor de confianza*.
2. Creá la base (una sola vez):
   ```sql
   CREATE DATABASE Ventas_Tech_DB;
   ```
3. Seleccioná `Ventas_Tech_DB` en el desplegable de bases de datos.
4. Ejecutá los scripts **en este orden**, con **Archivo → Abrir → Archivo** y luego **F5**:

   | Orden | Script | Qué hace | Resultado esperado |
   |-------|--------|----------|--------------------|
   | 1 | `ventas_tech_db.sql` | Borra, crea y carga las 4 tablas base | Validación: 4, 5, 6 y 10 filas |
   | 2 | `m5_preparacion.sql` | Agrega `territorios` (Norte, Centro, Sur) | 3 filas en `territorios` |
   | 3 | `m4_consultas_negocio.sql` | 4 consultas de negocio sobre `ventas` | Ver hallazgos al final del archivo |
   | 4 | `m5_consultas_joins.sql` | JOINs y UNION ALL *(en desarrollo)* | — |

El script del paso 1 es **repetible**: empieza con `DROP TABLE IF EXISTS` en orden inverso a las dependencias, así que se puede correr todas las veces que haga falta sin errores.

## Estructura del repositorio

```
data-analytics-practicas/
└── RetailPro/
    ├── ventas_tech_db.sql          # PE3: DDL + datos iniciales
    ├── m4_consultas_negocio.sql    # PE4: consultas de negocio
    ├── m5_preparacion.sql          # PE5: datos de territorios
    └── m5_consultas_joins.sql      # PE5: JOINs y UNION ALL
```

## Qué se practica en cada script

- **M3 · `ventas_tech_db.sql`**: `CREATE TABLE`, tipos de datos, `PRIMARY KEY`, `FOREIGN KEY`, `INSERT`, orden de carga respetando dependencias.
- **M4 · `m4_consultas_negocio.sql`**: `SUM`, `COUNT`, `AVG`, `GROUP BY`, `HAVING`, `ORDER BY`, `TOP`, `MONTH()`, `CASE WHEN` y `WITH` (CTE).
- **M5 · `m5_consultas_joins.sql`**: `INNER JOIN`, `LEFT JOIN ... IS NULL` y `UNION ALL`.

## Próximos pasos

- Conectar Power BI a `Ventas_Tech_DB`, limpiar con Power Query y construir el modelo con medidas DAX (KPIs: ventas totales, variación por región, ticket promedio y margen bruto).
- Armar el dashboard *RetailPro — Análisis de ventas por región*.

---

*Proyecto con fines educativos. Los datos son de ejemplo.*
