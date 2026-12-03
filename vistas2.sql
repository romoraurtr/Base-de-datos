
CREATE OR REPLACE VIEW productos_disenadores (producto, nombredisenador) AS
SELECT p.nombre, d.nombre ||' '|| d.apellido NOMBREDISENADOR FROM productos p, pro_dis pd, disenadores d WHERE p.id_articulo = pd.id_articulo AND pd.id_disenador = d.id_disenador;


CREATE OR REPLACE VIEW catalogo_vigente (producto,pais) AS
SELECT p.nombre PRODUCTO , pa.nombrepais PAIS FROM productos p, paises pa, catalogo_productos c WHERE c.fechafin IS NULL AND c.id_articulo=p.id_articulo AND c.id_pais=pa.paisno;


CREATE OR REPLACE VIEW tiendas_completo (id_tienda, direccion, ciudad, pais, impuesto, fecha_apertura) AS
SELECT t.id_tienda, t.direccion DIRECCION, c.nombre NOMBRECIUDAD , pa.nombrepais NOMBREPAIS, c.impuesto IMPUESTO, t.fechaapertura FECHAPERTURA FROM tiendas t, ciudades c, paises pa WHERE t.id_pais = c.id_pais AND t.id_ciudad = c.id_ciudad AND c.id_pais = pa.paisno;


CREATE OR REPLACE VIEW productos_categoria (producto, categoria) AS
SELECT p.nombre PRODUCTO, c.nombre CATEGORIA FROM productos p, categorias c, prod_cat pro WHERE p.id_articulo=pro.id_articulo AND c.id_categorias= pro.id_categorias;

DROP VIEW OFERTAS_VIGENTES; 

CREATE OR REPLACE VIEW ofertas_vigentes (id_oferta, descuento, id_tienda, nombre_pais, fecha_inicio, fecha_fin) AS
SELECT o.id_oferta OFERTA, o.descuento DESCUENTO, o.id_tienda TIENDA, p.nombrepais PAIS, o.fechainicio, o.fechafinal FROM paises p, tiendas t, ofertas o WHERE p.paisno = t.id_pais AND t.id_tienda = o.id_tienda AND (o.fechafinal IS NULL);

CREATE OR REPLACE VIEW ofertas_no_vigentes (id_oferta, descuento, id_tienda, nombre_pais, fecha_inicio, fecha_fin) AS
SELECT o.id_oferta OFERTA, o.descuento DESCUENTO, o.id_tienda TIENDA, p.nombrepais PAIS, o.fechainicio, o.fechafinal FROM paises p, tiendas t, ofertas o WHERE p.paisno = t.id_pais AND t.id_tienda = o.id_tienda AND (o.fechafinal IS NOT NULL);


CREATE OR REPLACE VIEW clientes_con_hijos (cliente, apellido, nombre_hijo, genero, fecha_nacimiento) AS
SELECT c.nombre NOMBRE, c.apellido || ' ' || c.segundoapellido APELLIDO, h.nombre HIJO, h.genero, h.fechanacimiento FROM clientes c, hijos h WHERE c.id_cliente = h.id_cliente;


CREATE OR REPLACE VIEW telefonos_tiendas (pais, ciudad, direccion_tienda, cod_inter, cod_area, numero) AS
SELECT pa.nombrepais PAIS, ci.nombre CIUDAD, t.direccion, tel.codinter, tel.codarea, tel.numero FROM telefonos tel, tiendas t, ciudades ci, paises pa WHERE tel.id_tienda = t.id_tienda AND t.id_pais = ci.id_pais AND t.id_ciudad = ci.id_ciudad AND ci.id_pais = pa.paisno;
 




SELECT * FROM productos_disenadores;
SELECT * FROM catalogo_vigente;
SELECT * FROM tiendas_completo;
SELECT * FROM productos_categoria;
SELECT * FROM ofertas_vigentes;
SELECT * FROM ofertas_no_vigentes;
SELECT * FROM clientes_con_hijos;
SELECT * FROM telefonos_tiendas;



