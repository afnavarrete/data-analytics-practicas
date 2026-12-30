# RetailPro | Proyecto Integrador – Analista de Datos

**De Excel a una base de datos relacional y un modelo de Business Intelligence**

**Autora:** Antonela Foresti · **Motor de base de datos:** SQL Server (SSMS)

## Descripción del proyecto

RetailPro es un proyecto integrador desarrollado como parte de la carrera de **Analista de Datos en Coderhouse**. Se construye módulo a módulo, con una pre-entrega por módulo, sobre un caso de negocio: una distribuidora de productos tecnológicos que busca pasar de planillas de Excel desordenadas a una base de datos relacional y a un entorno de análisis mediante Business Intelligence.

## El proyecto responde una pregunta de negocio:

## ¿Cómo se está desempeñando comercialmente RetailPro y qué factores podrían explicar las diferencias en las ventas entre regiones, períodos y categorías de productos?

Para llegar ahí, el repositorio documenta el camino completo: **definir el problema → diseñar el modelo de datos → crearlo en SQL Server → consultarlo → cruzar tablas → limpiar y transformar datos en Power BI → modelar con DAX → usar IA como co-piloto**.

## Objetivos

- Diseñar e implementar una base de datos relacional en SQL Server.
- Organizar la información comercial mediante tablas relacionadas.
- Desarrollar consultas SQL para responder preguntas de negocio.
- Aplicar diferentes tipos de JOIN para integrar información.
- Preparar y transformar datos mediante procesos ETL.
- Construir un modelo de datos para su análisis en Power BI.
- Diseñar un dashboard orientado al seguimiento de información comercial.

## Avance por pre-entrega

| # | Módulo | Entrega | Estado |
|---|--------|---------|--------|
| 1 | M1 | Brief del proyecto: problemática, pregunta principal, 15 preguntas de análisis, 4 KPIs y propuesta de dashboard | Entregada |
| 2 | M2 | Modelo relacional (diagrama ER) de 5 tablas, normalizado hasta 3NF | Entregada |
| 3 | M3 | `ventas_tech_db.sql`: DDL (tablas, PK, FK) y datos iniciales de `Ventas_Tech_DB` | Entregada |
| 4 | M4 | `m4_consultas_negocio.sql`: 4 consultas de negocio + 3 hallazgos | Entregada |
| 5 | M5 | `m5_preparacion.sql` y `m5_consultas_joins.sql`: JOINs y UNION ALL sobre el modelo | Entregada |
| 6 | M6 | Checkpoint **Pipeline ETL** en Power BI: `Pipeline_ETL_Foresti_Antonela.pbix` + informe de evidencia en PDF | Entregada |
| 7 | M7 | Boceto del dashboard RetailPro (PNG, elaborado en Canva) | Entregada |
| 8 | M8 | Modelo en estrella en Power BI: relaciones 1:N, tabla calendario y medidas DAX | Entregada |
| 9 | M9 | IA en el flujo del proyecto: optimización de una consulta SQL, hallazgos y este README, generado con IA y editado | Entregada |

## Herramientas y tecnologías

| Herramienta | Aplicación en el proyecto |
|---|---|
| SQL Server | Motor de base de datos relacional. |
| SQL Server Management Studio (SSMS) | Creación, administración y consulta de la base de datos. |
| SQL | Consultas, agregaciones, relaciones y análisis de datos. |
| Power BI | Modelado de datos y visualización de información. |
| Power Query | Preparación y transformación de datos mediante ETL. |
| Lenguaje M | Desarrollo de transformaciones en Power Query. |
| DAX | Desarrollo de medidas para el modelo de Power BI. |
| GitHub | Control de versiones y documentación del proyecto. |

## Estructura del repositorio

```text
data-analytics-practicas/
└── RetailPro/
    ├── README.md                           # este archivo
    ├── ventas_tech_db.sql                  # PE3: DDL + datos iniciales
    ├── m4_consultas_negocio.sql            # PE4: consultas de negocio
    ├── m5_preparacion.sql                  # PE5: datos de territorios
    ├── m5_consultas_joins.sql              # PE5: JOINs y UNION ALL
    ├── Pipeline_ETL_Foresti_Antonela.pbix  # PE6: pipeline ETL en Power BI
    └── Pipeline_ETL_Foresti_Antonela.pdf   # PE6: informe con la evidencia
```

## Modelo de datos

El diseño contempla cinco tablas relacionadas 1:N, con `ventas` como tabla central:

```text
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
| `ventas` | Hechos | id_venta (PK), id_cliente (FK), id_producto (FK), id_territorio (FK, se agrega con `m5_preparacion.sql`), cantidad, precio_unitario, fecha_venta |

**Decisiones de diseño**

- **3NF:** las categorías y los territorios viven en su propia tabla; `productos` y `ventas` solo guardan la clave foránea. Así cada dato se escribe en un único lugar.
- **Precios con `DECIMAL(10,2)`**, nunca `FLOAT`, para evitar diferencias de centavos al sumar.
- **No hay columna `total` en `ventas`:** el total se calcula como `cantidad * precio_unitario`.
- **Pre-entrega 3:** la base se implementó con 4 tablas y 25 registros según la consigna del módulo (categorias 4, clientes 5, productos 6, ventas 10). El diseño de la Pre-entrega 2 incluía columnas adicionales (por ejemplo `segmento`, `canal` y `costo`) que no forman parte de esa base. `territorios` se incorpora en la Pre-entrega 5.

## Desarrollo del proyecto

### 1. Creación de las tablas y carga de datos

**Archivo:** `ventas_tech_db.sql`

Trabaja sobre la base `Ventas_Tech_DB`, que se crea antes de ejecutar el script (ver «Cómo ejecutar los scripts SQL»). El script elimina las tablas si ya existen, las crea y carga 25 registros iniciales, por lo que es repetible.

Se implementan cuatro tablas:

- **categorias:** categorías de productos.
- **clientes:** datos de los clientes.
- **productos:** productos comercializados.
- **ventas:** registros de las operaciones comerciales.

Validación esperada: 4 categorías, 5 clientes, 6 productos y 10 ventas.

### 2. Consultas orientadas al negocio

**Archivo:** `m4_consultas_negocio.sql`

Cuatro consultas SQL para obtener información relevante para el análisis comercial. Se aplican:

- Funciones de agregación.
- GROUP BY.
- HAVING.
- CASE WHEN.
- WITH (Common Table Expressions).

### 3. Preparación de datos: territorios

**Archivo:** `m5_preparacion.sql`

Amplía la base creada en el paso anterior. Es repetible y no modifica los 25 registros originales. Realiza lo siguiente:

- Crea la tabla `territorios` con tres registros: Norte, Centro y Sur.
- Agrega la columna `id_territorio` a `ventas` (clave foránea hacia `territorios`) y asigna un territorio a cada una de las 10 ventas.
- Inserta un cliente (id 6) y un producto (id 7) de prueba, sin ventas, para las consultas de clientes y productos sin movimiento.

Validación esperada: 3 territorios, 6 clientes, 7 productos y 0 ventas sin territorio.

### 4. Consultas con JOIN

**Archivo:** `m5_consultas_joins.sql`

Requiere haber ejecutado antes `m5_preparacion.sql`. Contiene cuatro consultas:

- **INNER JOIN:** vista base que integra ventas, clientes, productos, categorías y territorios.
- **LEFT JOIN:** clientes registrados que nunca compraron.
- **LEFT JOIN:** productos del catálogo sin ventas.
- **UNION ALL:** consolidado de la facturación por tramo de fechas, conservando los registros duplicados.

## Pipeline ETL con Power Query y M

**Archivos:** `Pipeline_ETL_Foresti_Antonela.pbix` y `Pipeline_ETL_Foresti_Antonela.pdf`

Checkpoint del Módulo 6. Parte de un archivo Excel del curso (`Pipeline_ETL_Dataset.xlsx`, caso **TechStore**) que trae duplicados, nulos y tipos incorrectos a propósito. **No usa la base `Ventas_Tech_DB`**: el objetivo es practicar la limpieza de datos crudos y dejar un `.pbix` limpio y documentado, sobre el que se construye el modelo analítico.

**Qué hace el pipeline**

1. Conecta las 4 hojas (`clientes`, `productos`, `ventas`, `categorias`) entrando por *Transformar datos*.
2. Perfila la calidad (calidad, distribución y perfil de columna sobre todo el conjunto de datos).
3. Limpia: elimina filas vacías, quita duplicados por la columna de ID y resuelve cada nulo con una decisión justificada.
4. Estandariza: nomenclatura `Dim_` / `Fact_` y tipo de dato explícito en todas las columnas.
5. Enriquece `Fact_Ventas` con `nombre_producto` y `categoria` mediante un Merge (externa izquierda) con `Dim_Productos`.
6. Documenta la lógica en el Editor avanzado: pasos con nombre descriptivo y comentarios `//` que explican el porqué.

**Decisiones de calidad de datos**

| Caso | Decisión | Motivo |
|------|----------|--------|
| Filas vacías (formato de la hoja hasta la fila 999) | Quitar filas en blanco **antes** de deduplicar o imputar | Evita una fila nula basura o valores por defecto falsos |
| Duplicado en `clientes` (`id_cliente`) y en `productos` (`id_producto = 103`) | Quitar duplicados **solo por la columna de ID** | Garantiza PK única; en productos se hace antes del Merge para no multiplicar filas |
| `email` y `ciudad` nulos en clientes | Reemplazar por «Sin dato» | No son clave para el análisis; borrar el cliente dejaría ventas huérfanas |
| `precio` nulo en productos | Imputar con el promedio (414.09) y agregar la columna `precio_a_revisar` | Sin precio no se calcula el ingreso; el promedio no distorsiona como un 0 y la marca deja trazabilidad |
| `categoria` nula en productos | Reemplazar por «Sin datos» | No se inventa una categoría existente; la falta de dato queda visible |
| `stock = 0` y `activo = 0` | Se conserva | Es un valor legítimo (producto sin stock o inactivo), no un dato faltante |

**Resultado:** `Dim_Clientes` (11 filas), `Dim_Productos` (12), `Fact_Ventas` (50) y `Dim_Categorias` (4).

**Cómo abrirlo**

1. Instalar [Power BI Desktop](https://powerbi.microsoft.com/desktop/) (gratuito, solo Windows) y abrir el `.pbix`.
2. El archivo guarda la **ruta local** del Excel de origen. Si no existe en otra computadora, se actualiza desde **Inicio → Transformar datos → Configuración de origen de datos → Cambiar origen**.
3. Para ver la lógica M: **Transformar datos →** seleccionar una consulta **→ Inicio → Editor avanzado**.

## Modelo en Power BI y dashboard

Sobre el pipeline limpio se construye un modelo en estrella: `Fact_Ventas` conectada a sus dimensiones con relaciones 1:N de filtro único, una tabla calendario (`Dim_Fechas`) marcada como tabla de fechas y cinco medidas DAX en una tabla `_Medidas` (Total Ventas, Ventas Online, Ventas YTD, Ventas LY y % Crecimiento Anual). Además, se diseñó un boceto del dashboard (PNG) con los KPI en la zona superior.

**Objetivo:** organizar la información para facilitar su análisis y presentar los datos comerciales mediante visualizaciones orientadas al negocio.

## Cómo ejecutar los scripts SQL

### Requisitos previos

- Tener instalado Microsoft SQL Server.
- Tener instalado SQL Server Management Studio (SSMS).
- Contar con permisos para crear bases de datos.

### Pasos de ejecución

**Paso 1. Clonar o descargar el repositorio**

```bash
git clone https://github.com/afnavarrete/data-analytics-practicas.git
```

Los scripts están en la carpeta `RetailPro`.

**Paso 2. Conectarse desde SSMS**

Abrir SSMS y conectarse al servidor (`localhost` con Autenticación de Windows; si se usa la versión Express, `.\SQLEXPRESS`). Tildar «Certificado de servidor de confianza».

**Paso 3. Crear la base de datos (una sola vez)**

Abrir una nueva consulta, ejecutar el siguiente comando y seleccionar `Ventas_Tech_DB` en el desplegable de bases de datos:

```sql
CREATE DATABASE Ventas_Tech_DB;
```

**Paso 4. Crear las tablas y cargar los datos**

Abrir `ventas_tech_db.sql` y ejecutar el script completo con **F5**. Las consultas de validación del final deben devolver 4, 5, 6 y 10 filas.

**Paso 5. Ejecutar las consultas de negocio**

Abrir `m4_consultas_negocio.sql` y ejecutar las cuatro consultas.

**Paso 6. Ejecutar la preparación de datos**

Abrir `m5_preparacion.sql` y ejecutarlo. Debe devolver 3 territorios, 6 clientes, 7 productos y 0 ventas sin territorio.

**Paso 7. Ejecutar las consultas con JOIN**

Abrir `m5_consultas_joins.sql` y ejecutar las cuatro consultas.

> **Importante:** respetar el orden indicado. `m5_consultas_joins.sql` depende de `m5_preparacion.sql`, y todos los scripts dependen de que la base `Ventas_Tech_DB` exista.

## Aprendizajes y competencias aplicadas

Este proyecto integra conocimientos y habilidades vinculados con:

- Diseño y estructuración de bases de datos relacionales.
- Manipulación y consulta de datos con SQL Server.
- Integración de tablas mediante claves y relaciones.
- Análisis de información comercial.
- Preparación y transformación de datos mediante ETL.
- Uso de Power Query y lenguaje M.
- Modelado de datos y medidas DAX.
- Visualización de información mediante Power BI.
- Uso de IA como co-piloto, validando sus resultados contra los datos.
- Documentación y publicación de proyectos en GitHub.

## Autora

**Antonela Foresti**


Proyecto integrador desarrollado en el marco de la carrera de Analista de Datos – Coderhouse.

---

*RetailPro representa la integración de herramientas de bases de datos, transformación de información y Business Intelligence en un proyecto aplicado a un escenario de negocio.*
