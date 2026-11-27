-- Crea las dos bases nuevas: staging (copia de las fuentes) y data mart (para el dashboard)
CREATE DATABASE IF NOT EXISTS chrono_stg;
CREATE DATABASE IF NOT EXISTS chrono_dm;

-- ============ STAGING: copia de lo que viene de MySQL y de MongoDB ============
USE chrono_stg;

CREATE TABLE IF NOT EXISTS stg_marcas (
    id_marca INT,
    nombre   VARCHAR(80),
    pais     VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS stg_vendedores (
    id_vendedor   INT,
    tipo_vendedor VARCHAR(20),
    pais          VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS stg_compradores (
    id_comprador INT,
    pais         VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS stg_anuncios (
    id_anuncio  INT,
    id_vendedor INT,
    id_marca    INT,
    modelo      VARCHAR(120),
    condicion   VARCHAR(20),
    precio_eur  DECIMAL(12,2),
    estado      VARCHAR(15)
);

CREATE TABLE IF NOT EXISTS stg_pedidos (
    id_pedido    INT,
    id_anuncio   INT,
    id_comprador INT,
    fecha_pedido TIMESTAMP NULL,
    total_eur    DECIMAL(12,2),
    comision_eur DECIMAL(12,2),
    estado       VARCHAR(20)
);

-- Vienen de MongoDB
CREATE TABLE IF NOT EXISTS stg_resenas (
    id_vendedor  INT,
    id_comprador INT,
    calificacion INT,
    fecha        DATE
);

CREATE TABLE IF NOT EXISTS stg_detalle_anuncios (
    id_anuncio    INT,
    movimiento    VARCHAR(20),
    material_caja VARCHAR(20),
    diametro_mm   INT,
    anio          INT
);

-- ============ DATA MART: modelo estrella (1 tabla de hechos y 3 dimensiones) ============
USE chrono_dm;

CREATE TABLE IF NOT EXISTS dim_comprador (
    id_comprador INT PRIMARY KEY,
    pais         VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS dim_vendedor (
    id_vendedor           INT PRIMARY KEY,
    tipo_vendedor         VARCHAR(20),
    pais                  VARCHAR(50),
    calificacion_promedio DECIMAL(3,2),
    total_resenas         INT
);

CREATE TABLE IF NOT EXISTS dim_anuncio (
    id_anuncio    INT PRIMARY KEY,
    marca         VARCHAR(80),
    modelo        VARCHAR(120),
    condicion     VARCHAR(20),
    precio_eur    DECIMAL(12,2),
    movimiento    VARCHAR(20),
    material_caja VARCHAR(20),
    anio          INT
);

CREATE TABLE IF NOT EXISTS fact_pedidos (
    id_pedido    INT PRIMARY KEY,
    id_anuncio   INT,
    id_comprador INT,
    id_vendedor  INT,
    fecha_pedido DATE,
    total_eur    DECIMAL(12,2),
    comision_eur DECIMAL(12,2),
    estado       VARCHAR(20)
);