CREATE TABLE paises (
    paisno NUMBER(3) PRIMARY KEY,
    nombrepais VARCHAR2(20) NOT NULL,
    continente VARCHAR2(30) NOT NULL,
    catolico VARCHAR2(2) CHECK (catolico IN ('Si', 'No')),
    ue VARCHAR2(2) CHECK (ue IN ('Si', 'No'))
);


CREATE TABLE productos (
    id_articulo NUMBER(20) PRIMARY KEY,
    nombre VARCHAR2(30) NOT NULL UNIQUE,
    caracteristicas VARCHAR2(200) NOT NULL,
    instruccionesuso VARCHAR2(200) NOT NULL,
    montaje VARCHAR2(2) NOT NULL CHECK (montaje IN ('Si','No'))
);

CREATE TABLE disenadores (
    id_disenador NUMBER(10) PRIMARY KEY,
    nombre VARCHAR2(20) NOT NULL,
    apellido VARCHAR2(20) NOT NULL
);

CREATE TABLE clientes (
    id_cliente NUMBER(15) PRIMARY KEY,
    nombre VARCHAR2(15) NOT NULL,
    apellido VARCHAR2(15) NOT NULL,
    segundoapellido VARCHAR2(15) NOT NULL,
    docidentidad VARCHAR2(10) NOT NULL UNIQUE,
    segundonombre VARCHAR2(15)
);

CREATE TABLE categorias (
    id_categorias NUMBER(10) PRIMARY KEY,
    nombre VARCHAR2(60) NOT NULL UNIQUE,
    nivel NUMBER(1) NOT NULL CHECK (nivel IN (1,2)),
    id_padre NUMBER(10),
    descripcion VARCHAR2(100),
    ninos VARCHAR2(2) CHECK (ninos IN ('Si', 'No')),
    CONSTRAINT fk_categorias FOREIGN KEY (id_padre) REFERENCES categorias(id_categorias)
);

CREATE TABLE ciudades (
    id_pais NUMBER(3) NOT NULL,
    id_ciudad NUMBER(4) NOT NULL,
    nombre VARCHAR2(30) NOT NULL,
    impuesto NUMBER(4,2) NOT NULL,
    CONSTRAINT pk_ciudad PRIMARY KEY (id_pais, id_ciudad),
    CONSTRAINT fk_ciudad FOREIGN KEY (id_pais) REFERENCES paises(paisno)
);

CREATE TABLE horarios (
    id_pais NUMBER(3) NOT NULL,
    dia VARCHAR2(2) NOT NULL CHECK (dia IN ('Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sa', 'Do')),
    horainicio DATE NOT NULL,
    horafinal DATE NOT NULL,
    CONSTRAINT pk_horario PRIMARY KEY (id_pais, dia),
    CONSTRAINT fk_pais FOREIGN KEY (id_pais) REFERENCES paises(paisno) ON DELETE CASCADE
);

CREATE TABLE hijos (
    id_cliente NUMBER(15) NOT NULL,
    id_hijo NUMBER(15) NOT NULL,
    nombre VARCHAR2(15) NOT NULL,
    apellido VARCHAR2(15) NOT NULL,
    genero VARCHAR2(1) NOT NULL CHECK (genero IN ('M','F')),
    fechanacimiento DATE NOT NULL,
    CONSTRAINT pk_hijo PRIMARY KEY (id_cliente, id_hijo),
    CONSTRAINT fk_hijo FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente) ON DELETE CASCADE
);

CREATE TABLE afiliados (
    id_cliente NUMBER(15) NOT NULL,
    numeroafiliado NUMBER(15) NOT NULL,
    fechafiliacion DATE NOT NULL,
    CONSTRAINT pk_afiliado PRIMARY KEY (id_cliente, numeroafiliado),
    CONSTRAINT fk_afiliado FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

CREATE TABLE tiendas (
    id_tienda NUMBER(2) PRIMARY KEY,
    direccion VARCHAR2(60) NOT NULL,
    fechaapertura DATE NOT NULL,
    estiloarquitectonico VARCHAR2(30) NOT NULL,
    tamanometros NUMBER(10) NOT NULL,
    cantidadpasillos NUMBER(2) NOT NULL,
    areasdenino VARCHAR2(120) NOT NULL,
    tamanoalmacen NUMBER(10) NOT NULL,
    id_ciudad NUMBER(4) NOT NULL,
    id_pais NUMBER(3) NOT NULL,
    descripcion VARCHAR2(60),
    CONSTRAINT fk_tienda FOREIGN KEY (id_pais, id_ciudad) REFERENCES ciudades(id_pais, id_ciudad)
);

CREATE TABLE catalogo_productos (
    id_pais NUMBER(3) NOT NULL,
    id_articulo NUMBER(20) NOT NULL,
    fechainicio DATE NOT NULL,
    precioeuro NUMBER(10,2) NOT NULL,
    fechafin DATE,
    CONSTRAINT pk_catalogo PRIMARY KEY (id_pais, id_articulo, fechainicio),
    CONSTRAINT fk1_catalogo FOREIGN KEY (id_pais) REFERENCES paises(paisno),
    CONSTRAINT fk2_catalogo FOREIGN KEY (id_articulo) REFERENCES productos(id_articulo)
);

CREATE TABLE pro_dis (
    id_articulo NUMBER(20) NOT NULL,
    id_disenador NUMBER(10) NOT NULL,
    CONSTRAINT pk_pro_dis PRIMARY KEY (id_articulo, id_disenador),
    CONSTRAINT fk1_pro_dis FOREIGN KEY (id_articulo) REFERENCES productos(id_articulo) ON DELETE CASCADE,
    CONSTRAINT fk2_pro_dis FOREIGN KEY (id_disenador) REFERENCES disenadores(id_disenador) ON DELETE CASCADE
);

CREATE TABLE prod_cat (
    id_articulo NUMBER(20) NOT NULL,
    id_categorias NUMBER(10) NOT NULL,
    CONSTRAINT pk_prod_cat PRIMARY KEY (id_articulo, id_categorias),
    CONSTRAINT fk1_prod_cat FOREIGN KEY (id_articulo) REFERENCES productos(id_articulo) ON DELETE CASCADE,
    CONSTRAINT fk2_prod_cat FOREIGN KEY (id_categorias) REFERENCES categorias(id_categorias) ON DELETE CASCADE
);

CREATE TABLE productos_relacionados (
    id_articulo NUMBER(20) NOT NULL,
    id_articulo_rel NUMBER(20) NOT NULL,
    tipo VARCHAR2(20) NOT NULL CHECK (tipo IN ('similar','complemento')),
    CONSTRAINT pk_productos_relacionados PRIMARY KEY (id_articulo, id_articulo_rel),
    CONSTRAINT fk1_pro_rel FOREIGN KEY (id_articulo) REFERENCES productos(id_articulo) ON DELETE CASCADE,
    CONSTRAINT fk2_pro_rel FOREIGN KEY (id_articulo_rel) REFERENCES productos(id_articulo) ON DELETE CASCADE,
    CONSTRAINT no_mismo_pro CHECK (id_articulo != id_articulo_rel)
);

CREATE TABLE categoria_relacionadas (
    id_categoria NUMBER(10) NOT NULL,
    id_categoria_rel NUMBER(10) NOT NULL,
    CONSTRAINT pk_cat_rel PRIMARY KEY (id_categoria, id_categoria_rel),
    CONSTRAINT fk1_cat_rel FOREIGN KEY (id_categoria) REFERENCES categorias(id_categorias) ON DELETE CASCADE,
    CONSTRAINT fk2_cat_rel FOREIGN KEY (id_categoria_rel) REFERENCES categorias(id_categorias) ON DELETE CASCADE,
    CONSTRAINT no_misma_categoria CHECK (id_categoria != id_categoria_rel)
);

CREATE TABLE caja_tiendas (
    id_tienda NUMBER(2) NOT NULL,
    numero_caja NUMBER(2) NOT NULL CHECK (numero_caja BETWEEN 1 AND 20),
    tipo VARCHAR2(15) NOT NULL CHECK (tipo IN ('rapida', 'preferencial', 'normal')),
    CONSTRAINT pk_caja PRIMARY KEY (id_tienda, numero_caja),
    CONSTRAINT fk_caja FOREIGN KEY (id_tienda) REFERENCES tiendas(id_tienda)
);

CREATE TABLE telefonos (
    codinter NUMBER(5) NOT NULL,
    codarea NUMBER(5) NOT NULL,
    numero NUMBER(15) NOT NULL,
    id_tienda NUMBER(2),
    id_cliente NUMBER(15),
    CONSTRAINT pk_telefono PRIMARY KEY (codinter, codarea, numero),
    CONSTRAINT fk1_telefono FOREIGN KEY (id_tienda) REFERENCES tiendas(id_tienda),
    CONSTRAINT fk2_telefono FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    CONSTRAINT chk_arco_telefono CHECK ((id_tienda IS NOT NULL AND id_cliente IS NULL) OR (id_tienda IS NULL AND id_cliente IS NOT NULL))
);

CREATE TABLE pagosanuales (
    id_cliente NUMBER(15) NOT NULL,
    numeroafiliado NUMBER(15) NOT NULL,
    ano DATE NOT NULL,
    CONSTRAINT pk_pagoanual PRIMARY KEY (id_cliente, numeroafiliado, ano),
    CONSTRAINT fk_pagoanual FOREIGN KEY (id_cliente, numeroafiliado) REFERENCES afiliados(id_cliente, numeroafiliado) ON DELETE CASCADE
);

CREATE TABLE ofertas (
    id_oferta NUMBER(15) PRIMARY KEY,
    fechainicio DATE NOT NULL,
    descuento NUMBER(3) NOT NULL CHECK (descuento BETWEEN 1 AND 100),
    id_tienda NUMBER(2),
    id_categoria NUMBER(10),
    fechafinal DATE,
    CONSTRAINT fk1_oferta FOREIGN KEY (id_tienda) REFERENCES tiendas(id_tienda),
    CONSTRAINT fk2_oferta FOREIGN KEY (id_categoria) REFERENCES categorias(id_categorias)
);

CREATE TABLE facturas (
    numerofactura NUMBER(20) NOT NULL,
    id_tienda NUMBER(2) NOT NULL,
    numero_caja NUMBER(2) NOT NULL,
    id_cliente NUMBER(15) NOT NULL,
    fechahora DATE NOT NULL,
    totaleuro NUMBER(10,2) NOT NULL,
    transporte VARCHAR2(2) CHECK (transporte IN ('Si', 'No')),
    CONSTRAINT pk_factura PRIMARY KEY (numerofactura, id_tienda, numero_caja),
    CONSTRAINT fk1_factura FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    CONSTRAINT fk2_factura FOREIGN KEY (id_tienda, numero_caja) REFERENCES caja_tiendas(id_tienda, numero_caja)
);

CREATE TABLE det_facturas (
    id_tienda NUMBER(2) NOT NULL,
    numerofactura NUMBER(20) NOT NULL,
    numero_caja NUMBER(2) NOT NULL,
    id_det_fac NUMBER(10) NOT NULL,
    id_pais NUMBER(3) NOT NULL,
    id_articulo NUMBER(20) NOT NULL,
    fechainicio DATE NOT NULL,
    cantidad NUMBER(20) NOT NULL,
    CONSTRAINT pk_det PRIMARY KEY (id_tienda, numerofactura, numero_caja, id_det_fac),
    CONSTRAINT fk1_det FOREIGN KEY (id_pais, id_articulo, fechainicio) REFERENCES catalogo_productos(id_pais, id_articulo, fechainicio),
    CONSTRAINT fk2_det FOREIGN KEY (numerofactura, id_tienda, numero_caja) REFERENCES facturas(numerofactura, id_tienda, numero_caja) ON DELETE CASCADE
);







