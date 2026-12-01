-- ============================================================================
-- PROYECTO: DATA WAREHOUSE DITEMED_DW (METODOLOGÍA KIMBALL)
-- ============================================================================

CREATE DATABASE DITEMED_DW;
GO

USE DITEMED_DW;
GO

-- ============================================================================
-- 1. CREACIÓN DE TABLAS DE DIMENSIONES
-- ============================================================================

CREATE TABLE DIM_PRODUCTO (
    idproducto_sk INT NOT NULL IDENTITY(1,1),
    idarticulo_nk INT,
    codigo_producto NVARCHAR(20),
    nombre_producto NVARCHAR(100),
    descripcion NVARCHAR(256),
    precio_compra_orig DECIMAL(11,3),
    precio_venta_orig DECIMAL(11,3),
    stock_minimo DECIMAL(11,3),
    categoria_nombre NVARCHAR(70),
    marca_descripcion NVARCHAR(150),
    unidad_medida NVARCHAR(150),
    unidad_codigo NVARCHAR(3),
    color NVARCHAR(100),
    talla NVARCHAR(100),
    condicion TINYINT,
    CONSTRAINT PK_DIM_PRODUCTO PRIMARY KEY (idproducto_sk)
);
GO

CREATE TABLE DIM_ENTIDAD (
    identidad_sk INT NOT NULL IDENTITY(1,1),
    idpersona_nk INT,
    tipo_entidad NVARCHAR(20),
    nombre_razon_social NVARCHAR(200),
    tipo_documento NVARCHAR(20),
    num_documento NVARCHAR(20),
    direccion NVARCHAR(200),
    telefono NVARCHAR(20),
    email NVARCHAR(50),
    fec_ingreso_origen DATE,
    CONSTRAINT PK_DIM_ENTIDAD PRIMARY KEY (identidad_sk)
);
GO

CREATE TABLE DIM_USUARIO (
    idusuario_sk INT NOT NULL IDENTITY(1,1),
    idusuario_nk INT,
    nombre_usuario NVARCHAR(100),
    num_documento NVARCHAR(20),
    cargo NVARCHAR(20),
    condicion TINYINT,
    CONSTRAINT PK_DIM_USUARIO PRIMARY KEY (idusuario_sk)
);
GO

CREATE TABLE DIM_ALMACEN (
    idalmacen_sk INT NOT NULL IDENTITY(1,1),
    idalmacen_nk INT,
    nombre_almacen NVARCHAR(150),
    codigo_almacen NVARCHAR(3),
    condicion TINYINT,
    CONSTRAINT PK_DIM_ALMACEN PRIMARY KEY (idalmacen_sk)
);
GO

CREATE TABLE DIM_TIEMPO (
    idtiempo_sk INT NOT NULL,
    fecha DATE,
    anio INT,
    mes INT,
    nombre_mes NVARCHAR(20),
    dia INT,
    dia_semana INT,
    nombre_dia NVARCHAR(20),
    trimestre INT,
    semestre INT,
    es_fin_de_semana BIT,
    CONSTRAINT PK_DIM_TIEMPO PRIMARY KEY (idtiempo_sk)
);
GO

-- ============================================================================
-- 2. CREACIÓN DE TABLAS DE HECHOS (ESQUEMA EN ESTRELLA)
-- ============================================================================

CREATE TABLE FACT_VENTAS (
    idventa_nk INT,
    iddetalle_venta_nk INT,
    idproducto_sk INT,
    idcliente_sk INT,
    idusuario_sk INT,
    idalmacen_sk INT,
    idtiempo_sk INT,
    idtiempo_venc_sk INT,
    tipo_comprobante NVARCHAR(20),
    serie_comprobante NVARCHAR(7),
    num_comprobante NVARCHAR(10),
    condicion_venta NVARCHAR(50),
    estado_venta NVARCHAR(20),
    cantidad_vendida INT,
    precio_venta_unitario DECIMAL(11,2),
    valor_unitario_sin_igv DECIMAL(10,6),
    descuento_aplicado DECIMAL(11,2),
    sub_item_total DECIMAL(10,2),
    igv_item_total DECIMAL(10,2),
    icbper_item_total DECIMAL(10,2),
    CONSTRAINT FK_FACT_VENTAS_PRODUCTO FOREIGN KEY (idproducto_sk) REFERENCES DIM_PRODUCTO (idproducto_sk),
    CONSTRAINT FK_FACT_VENTAS_CLIENTE FOREIGN KEY (idcliente_sk) REFERENCES DIM_ENTIDAD (identidad_sk),
    CONSTRAINT FK_FACT_VENTAS_USUARIO FOREIGN KEY (idusuario_sk) REFERENCES DIM_USUARIO (idusuario_sk),
    CONSTRAINT FK_FACT_VENTAS_ALMACEN FOREIGN KEY (idalmacen_sk) REFERENCES DIM_ALMACEN (idalmacen_sk),
    CONSTRAINT FK_FACT_VENTAS_TIEMPO FOREIGN KEY (idtiempo_sk) REFERENCES DIM_TIEMPO (idtiempo_sk),
    CONSTRAINT FK_FACT_VENTAS_TIEMPOV FOREIGN KEY (idtiempo_venc_sk) REFERENCES DIM_TIEMPO (idtiempo_sk)
);
GO

CREATE TABLE FACT_COMPRAS (
    idingreso_nk INT,
    iddetalle_ingreso_nk INT,
    idproducto_sk INT,
    idproveedor_sk INT,
    idusuario_sk INT,
    idalmacen_sk INT,
    idtiempo_sk INT,
    tipo_comprobante NVARCHAR(20),
    serie_comprobante NVARCHAR(7),
    num_comprobante NVARCHAR(10),
    estado_compra NVARCHAR(20),
    cantidad_comprada INT,
    precio_compra_unitario DECIMAL(11,2),
    monto_total_item AS (cantidad_comprada * precio_compra_unitario),
    CONSTRAINT FK_FACT_COMPRAS_PRODUCTO FOREIGN KEY (idproducto_sk) REFERENCES DIM_PRODUCTO (idproducto_sk),
    CONSTRAINT FK_FACT_COMPRAS_PROVEEDOR FOREIGN KEY (idproveedor_sk) REFERENCES DIM_ENTIDAD (identidad_sk),
    CONSTRAINT FK_FACT_COMPRAS_USUARIO FOREIGN KEY (idusuario_sk) REFERENCES DIM_USUARIO (idusuario_sk),
    CONSTRAINT FK_FACT_COMPRAS_ALMACEN FOREIGN KEY (idalmacen_sk) REFERENCES DIM_ALMACEN (idalmacen_sk),
    CONSTRAINT FK_FACT_COMPRAS_TIEMPO FOREIGN KEY (idtiempo_sk) REFERENCES DIM_TIEMPO (idtiempo_sk)
);
GO

-- ============================================================================
-- 3. CONSULTAS ANALÍTICAS (EXPLOTACIÓN DE DATOS - PREGUNTAS DE NEGOCIO)
-- ============================================================================

-- Pregunta 1: ¿Qué categoría de producto genera mayor ingreso?
SELECT
    dp.categoria_nombre,
    SUM(fv.cantidad_vendida) AS total_unidades,
    SUM(fv.sub_item_total) AS ingreso_total_soles,
    ROUND(SUM(fv.sub_item_total) * 100.0 / SUM(SUM(fv.sub_item_total)) OVER (), 2) AS participacion_pct,
    ROUND(AVG(fv.precio_venta_unitario), 2) AS precio_promedio
FROM FACT_VENTAS fv
JOIN DIM_PRODUCTO dp ON dp.idproducto_sk = fv.idproducto_sk
GROUP BY dp.categoria_nombre
ORDER BY ingreso_total_soles DESC;
GO

-- Drill-Down Pregunta 1: Top 5 productos de la categoría líder
SELECT TOP 5
    dp.nombre_producto,
    dp.marca_descripcion,
    SUM(fv.cantidad_vendida) AS unidades,
    SUM(fv.sub_item_total) AS ingreso_soles,
    fv.precio_venta_unitario AS precio_unit
FROM FACT_VENTAS fv
JOIN DIM_PRODUCTO dp ON dp.idproducto_sk = fv.idproducto_sk
WHERE dp.categoria_nombre = 'IMPLANTES Y PRÓTESIS'
GROUP BY dp.nombre_producto, dp.marca_descripcion, fv.precio_venta_unitario
ORDER BY ingreso_soles DESC;
GO

-- Pregunta 2: ¿Qué vendedor concentra mayor volumen de ventas?
SELECT
    du.nombre_usuario,
    du.cargo,
    COUNT(DISTINCT fv.idventa_nk) AS comprobantes,
    SUM(fv.cantidad_vendida) AS unidades,
    SUM(fv.sub_item_total) AS ventas_soles,
    ROUND(SUM(fv.sub_item_total) * 100.0 / SUM(SUM(fv.sub_item_total)) OVER (), 2) AS participacion_pct,
    ROUND(SUM(fv.sub_item_total) / NULLIF(COUNT(DISTINCT fv.idventa_nk), 0), 2) AS ticket_promedio
FROM FACT_VENTAS fv
JOIN DIM_USUARIO du ON du.idusuario_sk = fv.idusuario_sk
GROUP BY du.nombre_usuario, du.cargo
ORDER BY ventas_soles DESC;
GO

-- Slice mensual por vendedor (Pregunta 2)
SELECT
    du.nombre_usuario,
    dt.anio,
    dt.nombre_mes,
    COUNT(DISTINCT fv.idventa_nk) AS comprobantes,
    SUM(fv.sub_item_total) AS ventas_soles
FROM FACT_VENTAS fv
JOIN DIM_USUARIO du ON du.idusuario_sk = fv.idusuario_sk
JOIN DIM_TIEMPO dt ON dt.idtiempo_sk = fv.idtiempo_sk
GROUP BY du.nombre_usuario, dt.anio, dt.mes, dt.nombre_mes
ORDER BY dt.anio, dt.mes, ventas_soles DESC;
GO

-- Pregunta 3: ¿Qué productos tienen mayor margen bruto?
SELECT
    dp.nombre_producto,
    dp.categoria_nombre,
    dp.marca_descripcion,
    dp.precio_compra_orig AS costo_unit,
    dp.precio_venta_orig AS precio_venta,
    ROUND(dp.precio_venta_orig - dp.precio_compra_orig, 2) AS margen_unit_soles,
    ROUND((dp.precio_venta_orig - dp.precio_compra_orig) * 100.0 / dp.precio_venta_orig, 2) AS margen_pct,
    SUM(fv.cantidad_vendida) AS unidades_vendidas,
    ROUND(SUM(fv.sub_item_total - (fv.cantidad_vendida * dp.precio_compra_orig)), 2) AS margen_bruto_total
FROM FACT_VENTAS fv
JOIN DIM_PRODUCTO dp ON dp.idproducto_sk = fv.idproducto_sk
GROUP BY
    dp.nombre_producto, dp.categoria_nombre, dp.marca_descripcion,
    dp.precio_compra_orig, dp.precio_venta_orig
ORDER BY margen_bruto_total DESC;
GO

-- Resumen de margen por categoría (Pregunta 3)
SELECT
    dp.categoria_nombre,
    ROUND(AVG((dp.precio_venta_orig - dp.precio_compra_orig) * 100.0 / dp.precio_venta_orig), 2) AS margen_promedio_pct,
    ROUND(SUM(fv.sub_item_total - (fv.cantidad_vendida * dp.precio_compra_orig)), 2) AS margen_bruto_soles,
    SUM(fv.sub_item_total) AS ingresos_soles
FROM FACT_VENTAS fv
JOIN DIM_PRODUCTO dp ON dp.idproducto_sk = fv.idproducto_sk
GROUP BY dp.categoria_nombre
ORDER BY margen_bruto_soles DESC;
GO

-- Pregunta 4: ¿Cómo evoluciona la facturación y qué riesgo representa la venta al crédito?
SELECT
    dt.anio,
    dt.mes,
    dt.nombre_mes,
    fv.condicion_venta,
    COUNT(DISTINCT fv.idventa_nk) AS comprobantes,
    SUM(fv.cantidad_vendida) AS unidades,
    SUM(fv.sub_item_total) AS ventas_soles,
    SUM(fv.igv_item_total) AS igv_soles
FROM FACT_VENTAS fv
JOIN DIM_TIEMPO dt ON dt.idtiempo_sk = fv.idtiempo_sk
GROUP BY dt.anio, dt.mes, dt.nombre_mes, fv.condicion_venta
ORDER BY dt.anio, dt.mes, fv.condicion_venta;
GO

-- Cuentas por cobrar: detalle de créditos pendientes (Pregunta 4)
SELECT
    fv.idventa_nk AS nro_venta,
    de.nombre_razon_social AS cliente,
    du.nombre_usuario AS vendedor,
    fv.tipo_comprobante,
    fv.serie_comprobante + '-' + fv.num_comprobante AS comprobante,
    dt_e.fecha AS fecha_emision,
    fv.condicion_venta,
    dt_v.fecha AS fecha_vencimiento,
    DATEDIFF(DAY, GETDATE(), dt_v.fecha) AS dias_al_vencimiento,
    SUM(fv.sub_item_total) AS monto_por_cobrar
FROM FACT_VENTAS fv
JOIN DIM_TIEMPO dt_e ON dt_e.idtiempo_sk = fv.idtiempo_sk
JOIN DIM_TIEMPO dt_v ON dt_v.idtiempo_sk = fv.idtiempo_venc_sk
JOIN DIM_ENTIDAD de ON de.identidad_sk = fv.idcliente_sk
JOIN DIM_USUARIO du ON du.idusuario_sk = fv.idusuario_sk
WHERE fv.condicion_venta IN ('Crédito 30 Días', 'Crédito 60 Días')
  AND fv.estado_venta = 'EMITIDO'
GROUP BY
    fv.idventa_nk, de.nombre_razon_social, du.nombre_usuario,
    fv.tipo_comprobante, fv.serie_comprobante, fv.num_comprobante,
    dt_e.fecha, fv.condicion_venta, dt_v.fecha
ORDER BY fecha_vencimiento ASC;
GO

-- Riesgo crediticio consolidado por cliente (Pregunta 4)
SELECT
    de.nombre_razon_social AS cliente,
    COUNT(DISTINCT fv.idventa_nk) AS facturas_credito,
    SUM(fv.sub_item_total) AS total_por_cobrar,
    MIN(dt_v.fecha) AS proxima_fecha_cobro,
    MAX(dt_v.fecha) AS ultima_fecha_cobro
FROM FACT_VENTAS fv
JOIN DIM_ENTIDAD de ON de.identidad_sk = fv.idcliente_sk
JOIN DIM_TIEMPO dt_v ON dt_v.idtiempo_sk = fv.idtiempo_venc_sk
WHERE fv.condicion_venta IN ('Crédito 30 Días', 'Crédito 60 Días')
GROUP BY de.nombre_razon_social
ORDER BY total_por_cobrar DESC;
GO
