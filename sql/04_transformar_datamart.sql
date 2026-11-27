-- TRANSFORMAR Y CARGAR: lleva los datos de chrono_stg al data mart (chrono_dm)
-- Cada bloque vacía la tabla del data mart y la vuelve a llenar.

-- 1) Dimensión comprador: copia directa
TRUNCATE TABLE chrono_dm.dim_comprador;
INSERT INTO chrono_dm.dim_comprador (id_comprador, pais)
SELECT id_comprador, pais
FROM chrono_stg.stg_compradores;

-- 2) Dimensión vendedor: se agrega la calificación promedio que viene de MongoDB (reseñas)
--    LEFT JOIN: los vendedores sin reseñas también aparecen (con calificación vacía)
TRUNCATE TABLE chrono_dm.dim_vendedor;
INSERT INTO chrono_dm.dim_vendedor (id_vendedor, tipo_vendedor, pais, calificacion_promedio, total_resenas)
SELECT v.id_vendedor, v.tipo_vendedor, v.pais,
       ROUND(AVG(r.calificacion), 2),
       COUNT(r.calificacion)
FROM chrono_stg.stg_vendedores v
LEFT JOIN chrono_stg.stg_resenas r ON r.id_vendedor = v.id_vendedor
GROUP BY v.id_vendedor, v.tipo_vendedor, v.pais;

-- 3) Dimensión anuncio: se une la marca (MySQL) con la ficha técnica (MongoDB)
TRUNCATE TABLE chrono_dm.dim_anuncio;
INSERT INTO chrono_dm.dim_anuncio (id_anuncio, marca, modelo, condicion, precio_eur, movimiento, material_caja, anio)
SELECT a.id_anuncio, m.nombre, a.modelo, a.condicion, a.precio_eur,
       d.movimiento, d.material_caja, d.anio
FROM chrono_stg.stg_anuncios a
JOIN chrono_stg.stg_marcas m ON m.id_marca = a.id_marca
LEFT JOIN chrono_stg.stg_detalle_anuncios d ON d.id_anuncio = a.id_anuncio;

-- 4) Tabla de hechos: cada pedido, con el vendedor del anuncio y solo la fecha (sin hora)
TRUNCATE TABLE chrono_dm.fact_pedidos;
INSERT INTO chrono_dm.fact_pedidos (id_pedido, id_anuncio, id_comprador, id_vendedor, fecha_pedido, total_eur, comision_eur, estado)
SELECT p.id_pedido, p.id_anuncio, p.id_comprador, a.id_vendedor,
       DATE(p.fecha_pedido), p.total_eur, p.comision_eur, p.estado
FROM chrono_stg.stg_pedidos p
JOIN chrono_stg.stg_anuncios a ON a.id_anuncio = p.id_anuncio;