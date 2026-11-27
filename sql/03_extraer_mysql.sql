-- EXTRAER (MySQL): copia los datos de chrono_oltp a chrono_stg
-- Cada bloque vacía la tabla de staging y la vuelve a llenar.
-- No se copian nombres ni correos (datos personales): el dashboard no los necesita.

TRUNCATE TABLE chrono_stg.stg_marcas;
INSERT INTO chrono_stg.stg_marcas (id_marca, nombre, pais)
SELECT id_marca, nombre, pais
FROM chrono_oltp.marcas;

TRUNCATE TABLE chrono_stg.stg_vendedores;
INSERT INTO chrono_stg.stg_vendedores (id_vendedor, tipo_vendedor, pais)
SELECT id_vendedor, tipo_vendedor, pais
FROM chrono_oltp.vendedores;

TRUNCATE TABLE chrono_stg.stg_compradores;
INSERT INTO chrono_stg.stg_compradores (id_comprador, pais)
SELECT id_comprador, pais
FROM chrono_oltp.compradores;

TRUNCATE TABLE chrono_stg.stg_anuncios;
INSERT INTO chrono_stg.stg_anuncios (id_anuncio, id_vendedor, id_marca, modelo, condicion, precio_eur, estado)
SELECT id_anuncio, id_vendedor, id_marca, modelo, condicion, precio_eur, estado
FROM chrono_oltp.anuncios;

TRUNCATE TABLE chrono_stg.stg_pedidos;
INSERT INTO chrono_stg.stg_pedidos (id_pedido, id_anuncio, id_comprador, fecha_pedido, total_eur, comision_eur, estado)
SELECT id_pedido, id_anuncio, id_comprador, fecha_pedido, total_eur, comision_eur, estado
FROM chrono_oltp.pedidos;