create index idx_facturas_cliente  on facturas (id_cliente);
create index idx_ofertas_tienda    on ofertas (id_tienda);
create index idx_ofertas_categoria on ofertas (id_categoria);
create index idx_tiendas_ciudad    on tiendas (id_pais, id_ciudad);
create index idx_categorias_padre  on categorias (id_padre);
create index idx_detfac_catalogo   on det_facturas (id_pais, id_articulo, fechainicio);
create index idx_telefono_tienda   on telefonos (id_tienda);
create index idx_telefono_cliente  on telefonos (id_cliente);



DROP INDEX idx_facturas_cliente;
DROP INDEX idx_ofertas_tienda;
DROP INDEX idx_ofertas_categoria;
DROP INDEX idx_tiendas_ciudad;
DROP INDEX idx_categorias_padre;
DROP INDEX idx_detfac_catalogo;
DROP INDEX idx_telefono_tienda;
DROP INDEX idx_telefono_cliente;




