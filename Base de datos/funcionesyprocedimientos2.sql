-- ==========================================
-- FUNCIONES
-- ==========================================

create or replace function conversion_dolares(
    monto_euros in catalogo_productos.precioeuro%type)
return number is
    tasa number := 1.12;     -- dolares por cada euro
    dolares number;
begin
    -- Convierte a dolares
    dolares := round(monto_euros * tasa, 2);
    return dolares;
end;
/

create or replace function edad_hijo( 
    cliente in hijos.id_cliente%type, 
    hijo in hijos.id_hijo%type) 
return number is 
    fecha_nacimiento hijos.fechanacimiento%type; 
    edad number; 
begin 
    -- Obtiene la fecha de nacimiento 
    select fechanacimiento into fecha_nacimiento
    from hijos 
    where id_cliente = cliente and id_hijo = hijo; 
    
    -- Calcula su edad 
    edad := trunc(months_between(sysdate, fecha_nacimiento) / 12); 
    return edad; 
end; 
/

create or replace function afiliacion_vigente(
    cliente in clientes.id_cliente%type)
return varchar2 is 
    existe number; 
    pago number; 
    resultado varchar2(1); 
begin 
    -- Verifica que el cliente se haya afiliado alguna vez  
    select count(*) into existe 
    from afiliados 
    where id_cliente = cliente; 
    
    if existe = 0 then 
        resultado := 'N'; 
    else 
        -- Verifica que tenga el pago anual actual 
        select count(*) into pago
        from pagosanuales 
        where id_cliente = cliente 
          and extract(year from ano) = extract(year from sysdate);

        if pago > 0 then 
            resultado := 'S';
        else 
            resultado := 'N'; 
        end if; 
    end if; 
    
    return resultado; 
end; 
/

create or replace function calcular_impuesto(
    tienda in tiendas.id_tienda%type, 
    monto in number)
return number is 
    impuesto ciudades.impuesto%type; 
    total number; 
begin   
    -- Obtiene el impuesto de la ciudad donde esta la tienda
    select c.impuesto into impuesto
    from tiendas t, ciudades c
    where t.id_pais = c.id_pais
      and t.id_ciudad = c.id_ciudad
      and t.id_tienda = tienda; 
    
    -- Aplica el impuesto 
    total := round(monto + (monto * impuesto / 100), 2);
    return total;
end;
/

create or replace function calcular_descuento(
    articulo in productos.id_articulo%type, 
    tienda in tiendas.id_tienda%type)
return number is 
    descuento_total number := 0; 
begin 
    -- Suma ofertas generales, de tienda, de la categoria del producto o de su categoria padre (sin duplicar)
    select nvl(sum(o.descuento), 0) into descuento_total
    from ofertas o
    where (o.id_tienda is null or o.id_tienda = tienda)
      and trunc(o.fechainicio) <= trunc(sysdate)
      and (o.fechafinal is null or trunc(o.fechafinal) >= trunc(sysdate))
      and (
          o.id_categoria is null
          or o.id_categoria in (
              select pc.id_categorias
              from prod_cat pc
              where pc.id_articulo = articulo
          )
          or o.id_categoria in (
              select c.id_padre
              from prod_cat pc, categorias c
              where pc.id_articulo = articulo
                and pc.id_categorias = c.id_categorias
                and c.id_padre is not null
          )
      );

    return descuento_total; 
end; 
/

create or replace function recargo_transporte(
    monto in number, 
    transporte in facturas.transporte%type) 
return number is 
    total number; 
begin 
    -- Aplica el 5% de recargo si pidio transporte
    if transporte = 'Si' then
        total := round(monto * 1.05, 2);
    else
        total := monto;
    end if;
    return total;
end;
/

create or replace function descuento_infantil(
    cliente in clientes.id_cliente%type, 
    tienda in tiendas.id_tienda%type, 
    articulo in productos.id_articulo%type)
return number is 
    hijo number; 
    ninos number; 
    pais paises.nombrepais%type; 
    resultado number := 0; 
begin 
    -- Condicion 1: afiliado con el pago del año al dia
    if afiliacion_vigente(cliente) = 'S' then 
        -- Condicion 2: tiene al menos un hijo entre 2 y 6 años
        select count(*) into hijo 
        from hijos 
        where id_cliente = cliente 
          and edad_hijo(id_cliente, id_hijo) between 2 and 6; 
            
        -- Condicion 3: la tienda esta en Francia o Alemania
        select p.nombrepais into pais 
        from tiendas t, paises p
        where t.id_pais = p.paisno and t.id_tienda = tienda; 
       
        -- Condicion 4: el producto es de una categoria de niños
        select count(*) into ninos 
        from prod_cat pc, categorias c 
        where pc.id_categorias = c.id_categorias
          and pc.id_articulo = articulo
          and c.ninos = 'Si';
        
        if hijo > 0 and pais in ('Francia', 'Alemania') and ninos > 0 then 
            resultado := 30; 
        end if; 
    end if; 
    return resultado; 
end;
/

create or replace function calcular_descuento_total( 
    articulo in productos.id_articulo%type, 
    cliente in clientes.id_cliente%type, 
    tienda in tiendas.id_tienda%type)
return number is 
    porcentaje_ofertas number; 
    porcentaje_afiliado number; 
    porcentaje_infantil number; 
    porcentaje_total number; 
begin 
    -- 1. Ofertas vigentes de la tienda y generales
    porcentaje_ofertas := calcular_descuento(articulo, tienda); 
    
    -- 2. 5% si es afiliado con el pago del año al dia
    if afiliacion_vigente(cliente) = 'S' then 
        porcentaje_afiliado := 5;
    else 
        porcentaje_afiliado := 0; 
    end if; 
    
    -- 3. 30% del programa de clientes especiales 
    porcentaje_infantil := descuento_infantil(cliente, tienda, articulo);
    
    -- Descuento total con tope de 100%
    porcentaje_total := porcentaje_ofertas + porcentaje_afiliado + porcentaje_infantil; 
    if porcentaje_total > 100 then
        porcentaje_total := 100;
    end if;

    return porcentaje_total; 
end; 
/

create or replace function tienda_abierta( 
    tienda in tiendas.id_tienda%type, 
    fecha in date)
return varchar2 is 
    existe number; 
    pais tiendas.id_pais%type; 
    catolico paises.catolico%type; 
    v_dia horarios.dia%type;
    hora_inicio horarios.horainicio%type; 
    hora_final horarios.horafinal%type; 
    resultado varchar2(1); 
begin 
    -- Obtiene si el pais de la tienda es catolico 
    select t.id_pais, p.catolico into pais, catolico
    from tiendas t, paises p
    where t.id_pais = p.paisno and t.id_tienda = tienda;
    
    -- Obtiene el dia de la semana (0 = lunes ... 6 = domingo)
    v_dia := case trunc(fecha) - trunc(fecha, 'IW')
                when 0 then 'Lu'
                when 1 then 'Ma'
                when 2 then 'Mi'
                when 3 then 'Ju'
                when 4 then 'Vi'
                when 5 then 'Sa'
                else 'Do'
             end;

    -- Cierra el 1 de enero en todos los paises y el 25 de diciembre en paises catolicos
    if to_char(fecha, 'DD/MM') = '01/01'
       or (catolico = 'Si' and to_char(fecha, 'DD/MM') = '25/12') then
        resultado := 'N'; 
    -- El domingo solo abre si es el primero o el ultimo del mes
    elsif v_dia = 'Do' 
       and extract(day from fecha) > 7
       and extract(month from fecha + 7) = extract(month from fecha) then
        resultado := 'N'; 
    -- Busca el horario del pais para ese dia 
    else 
        select count(*) into existe
        from horarios 
        where id_pais = pais and dia = v_dia;
        
        if existe = 0 then 
            resultado := 'N'; 
        else 
            select horainicio, horafinal into hora_inicio, hora_final 
            from horarios 
            where id_pais = pais and dia = v_dia; 
            
            if to_char(fecha, 'HH24:MI') >= to_char(hora_inicio, 'HH24:MI')
               and to_char(fecha, 'HH24:MI') < to_char(hora_final, 'HH24:MI') then
                resultado := 'S';
            else
                resultado := 'N'; 
            end if; 
        end if; 
    end if; 
    return resultado; 
end; 
/

-- ==========================================
-- PROCEDIMIENTOS
-- ==========================================

create or replace procedure afiliar_cliente(
    cliente in clientes.id_cliente%type, 
    tienda in tiendas.id_tienda%type) is 
    ue paises.ue%type;
    existe number; 
    numero_afiliado afiliados.numeroafiliado%type; 
begin
    -- Verifica que la tienda existe 
    select count(*) into existe 
    from tiendas 
    where id_tienda = tienda; 
    
    if existe = 0 then 
        raise_application_error(-20030, 'La tienda no existe'); 
    end if; 
    
    -- Verifica que el cliente existe 
    select count(*) into existe
    from clientes 
    where id_cliente = cliente;
    
    if existe = 0 then 
        raise_application_error(-20031, 'El cliente no existe'); 
    end if;
    
    -- Verifica que no esta afiliado 
    select count(*) into existe 
    from afiliados 
    where id_cliente = cliente;
    
    if existe > 0 then 
        raise_application_error(-20032, 'El cliente ya esta afiliado'); 
    end if; 
    
    -- Verifica que la tienda esta en un pais de la UE 
    select p.ue into ue 
    from tiendas t, paises p 
    where t.id_pais = p.paisno and t.id_tienda = tienda; 
    
    if ue <> 'Si' then 
        raise_application_error(-20033, 'La aplicacion solo esta disponible en paises de la UE'); 
    end if; 
    
    -- Registra la afiliacion 
    numero_afiliado := numeroafiliado.nextval; 
    insert into afiliados values (cliente, numero_afiliado, trunc(sysdate)); 
    
    -- Registra el primer pago anual 
    insert into pagosanuales values (cliente, numero_afiliado, trunc(sysdate, 'YYYY')); 
    
    commit; 
end afiliar_cliente; 
/

create or replace procedure renovar_afiliacion(
    numero_afiliado in afiliados.numeroafiliado%type) is 
    existe number; 
    cliente afiliados.id_cliente%type; 
begin 
    -- Verifica que el cliente afiliado existe 
    select count(*) into existe 
    from afiliados 
    where numeroafiliado = numero_afiliado; 
    
    if existe = 0 then 
        raise_application_error(-20034, 'El cliente afiliado no existe'); 
    end if; 
    
    -- Obtiene el cliente
    select id_cliente into cliente
    from afiliados
    where numeroafiliado = numero_afiliado;
    
    -- Verifica que no haya pagado el año actual 
    select count(*) into existe 
    from pagosanuales
    where numeroafiliado = numero_afiliado
      and extract(year from ano) = extract(year from sysdate); 
    
    if existe > 0 then 
        raise_application_error(-20035, 'El pago de este año ya fue registrado');
    end if; 
    
    -- Registra el pago anual del año actual
    insert into pagosanuales values (cliente, numero_afiliado, trunc(sysdate, 'YYYY')); 
    commit;
end renovar_afiliacion;
/

create or replace procedure generar_factura(
    tienda in tiendas.id_tienda%type, 
    caja in caja_tiendas.numero_caja%type, 
    cliente in clientes.id_cliente%type, 
    transporte in facturas.transporte%type) is 
    numero_factura facturas.numerofactura%type;  
begin 
    -- Si la tienda esta cerrada no se factura 
    if tienda_abierta(tienda, sysdate) = 'N' then 
        raise_application_error(-20110, 'La tienda esta cerrada'); 
    end if; 

    -- Registra el encabezado con total 0 (se actualiza al agregar productos)
    numero_factura := numerofactura.nextval; 
    
    insert into facturas 
    values (numero_factura, tienda, caja, cliente, sysdate, 0, transporte); 
    commit; 
end generar_factura; 
/

create or replace procedure agregar_detalle( 
    tienda in tiendas.id_tienda%type, 
    caja in caja_tiendas.numero_caja%type, 
    articulo in productos.id_articulo%type, 
    cantidad in det_facturas.cantidad%type) is 
    numero_factura facturas.numerofactura%type; 
    cliente facturas.id_cliente%type; 
    transporte facturas.transporte%type; 
    pais tiendas.id_pais%type; 
    fecha_inicio catalogo_productos.fechainicio%type; 
    detalle det_facturas.id_det_fac%type; 
    subtotal number; 
    total number; 
begin 
    -- La factura actual de la caja es la ultima que se genero
    select max(numerofactura) into numero_factura 
    from facturas 
    where id_tienda = tienda and numero_caja = caja; 
    
    -- Datos de la factura 
    select id_cliente, transporte 
    into cliente, transporte
    from facturas 
    where numerofactura = numero_factura
      and id_tienda = tienda
      and numero_caja = caja; 
    
    -- Pais de la tienda 
    select id_pais into pais
    from tiendas 
    where id_tienda = tienda; 
    
    -- Verifica que el producto tenga precio vigente en el catalogo del pais
    select fechainicio into fecha_inicio 
    from catalogo_productos 
    where id_pais = pais
      and id_articulo = articulo
      and fechafin is null; 
    
    -- Numero de la linea dentro de la factura (1, 2, 3...)
    select nvl(max(id_det_fac), 0) + 1 into detalle
    from det_facturas 
    where numerofactura = numero_factura
      and id_tienda = tienda
      and numero_caja = caja; 
    
    -- Registra el detalle 
    insert into det_facturas 
    values (tienda, numero_factura, caja, detalle, pais, articulo, fecha_inicio, cantidad); 
   
    -- Recalcula el subtotal con todos los productos de la factura y sus descuentos
    select sum(round(cp.precioeuro * d.cantidad * (1 - calcular_descuento_total(d.id_articulo, cliente, d.id_tienda) / 100), 2)) 
    into subtotal 
    from det_facturas d, catalogo_productos cp
    where d.id_pais = cp.id_pais 
      and d.id_articulo = cp.id_articulo
      and d.fechainicio = cp.fechainicio
      and d.numerofactura = numero_factura
      and d.id_tienda = tienda 
      and d.numero_caja = caja; 
    
    -- Aplica recargo de transporte y luego el impuesto
    total := recargo_transporte(subtotal, transporte); 
    total := calcular_impuesto(tienda, total); 
    
    -- Guarda el total actualizado
    update facturas 
    set totaleuro = total 
    where numerofactura = numero_factura
      and id_tienda = tienda
      and numero_caja = caja; 
    
    commit; 
end agregar_detalle; 
/

create or replace procedure mantenimiento_catalogo(
    articulo in productos.id_articulo%type, 
    pais in paises.paisno%type, 
    precio in catalogo_productos.precioeuro%type,
    accion in varchar2) is 
begin 
    -- AGREGAR: agrega el producto al catalogo del pais
    if upper(accion) = 'AGREGAR' then 
        insert into catalogo_productos 
        values (pais, articulo, trunc(sysdate), precio, null); 
        
    -- MODIFICAR: si ya se creo hoy actualiza su precio; si es anterior, cierra y registra el nuevo
    elsif upper(accion) = 'MODIFICAR' then 
        update catalogo_productos
        set precioeuro = precio
        where id_articulo = articulo
          and id_pais = pais
          and fechainicio = trunc(sysdate)
          and fechafin is null;

        if sql%rowcount = 0 then
            update catalogo_productos 
            set fechafin = trunc(sysdate) - 1 
            where id_articulo = articulo and id_pais = pais and fechafin is null; 
            
            insert into catalogo_productos 
            values (pais, articulo, trunc(sysdate), precio, null); 
        end if;
        
    -- ELIMINAR: cierra el precio actual sin registrar otro 
    elsif upper(accion) = 'ELIMINAR' then 
        update catalogo_productos 
        set fechafin = trunc(sysdate)
        where id_articulo = articulo and id_pais = pais and fechafin is null; 
    end if; 
    commit; 
end mantenimiento_catalogo; 
/

create or replace procedure mantenimiento_oferta(
    tienda in ofertas.id_tienda%type,
    categoria in ofertas.id_categoria%type, 
    porcentaje in ofertas.descuento%type, 
    fecha_inicio in ofertas.fechainicio%type, 
    fecha_final in ofertas.fechafinal%type, 
    accion in varchar2) is 
    fecha_cierre date; 
begin 
    -- REGISTRAR: registra una nueva oferta
    if upper(accion) = 'REGISTRAR' then 
        insert into ofertas
        values (id_oferta.nextval, trunc(fecha_inicio), porcentaje, tienda, categoria, trunc(fecha_final));  
        
    -- ELIMINAR: cierra la oferta 
    elsif upper(accion) = 'ELIMINAR' then 
        -- Si no se indica fecha final, se cierra hoy
        fecha_cierre := nvl(trunc(fecha_final), trunc(sysdate));
        
        update ofertas
        set fechafinal = fecha_cierre
        where nvl(id_tienda, 0) = nvl(tienda, 0)
          and nvl(id_categoria, 0) = nvl(categoria, 0)
          and fechainicio <= fecha_cierre
          and (fechafinal is null or fechafinal > fecha_cierre);
    end if; 
    commit; 
end mantenimiento_oferta; 
/


-- ==========================================
-- PRUEBAS (ejecutar despues de compilar todo)
-- ==========================================

-- Afiliacion vigente
SELECT * FROM clientes WHERE afiliacion_vigente(id_cliente) = 'S';

-- Tienda abierta
SELECT tienda_abierta(10, to_date('25/12/2026 15:00','DD/MM/YYYY HH24:MI')) FROM dual; -- N, feriado
SELECT tienda_abierta(2,  to_date('06/12/2026 12:00','DD/MM/YYYY HH24:MI')) FROM dual; -- S, primer domingo
SELECT tienda_abierta(2,  to_date('13/12/2026 12:00','DD/MM/YYYY HH24:MI')) FROM dual; -- N, domingo intermedio

-- Afiliar cliente
EXECUTE afiliar_cliente(11, 10);
-- Casos de error:
-- EXECUTE afiliar_cliente(11, 10);  -- El cliente ya esta afiliado
-- EXECUTE afiliar_cliente(99, 1);   -- El cliente no existe
-- EXECUTE afiliar_cliente(12, 50);  -- La tienda no existe

-- Renovar afiliacion (ajusta el 2 al numeroafiliado que genero tu secuencia)
INSERT INTO afiliados VALUES (7, numeroafiliado.nextval, to_date('15/03/2025','DD/MM/YYYY'));
COMMIT;
EXECUTE renovar_afiliacion(2);
-- Casos de error:
-- EXECUTE renovar_afiliacion(2);    -- El pago de este año ya fue registrado
-- EXECUTE renovar_afiliacion(999);  -- El cliente afiliado no existe

-- Facturacion (verifica primero que tiendas estan abiertas hoy)
SELECT id_tienda, tienda_abierta(id_tienda, sysdate) abierta FROM tiendas;
EXECUTE generar_factura(5, 1, 10, 'Si');
EXECUTE agregar_detalle(5, 1, 300412351, 2);
EXECUTE agregar_detalle(5, 1, 40365371, 1);

-- Mantenimiento de catalogo
EXECUTE mantenimiento_catalogo(80263832, 3, 52.00, 'AGREGAR');
EXECUTE mantenimiento_catalogo(300412351, 2, 17.50, 'MODIFICAR');
EXECUTE mantenimiento_catalogo(40104270, 6, NULL, 'ELIMINAR');

-- Mantenimiento de ofertas
EXECUTE mantenimiento_oferta(10, 9, NULL, NULL, NULL, 'ELIMINAR');    -- cierra la de categoria 9 en tienda 10
EXECUTE mantenimiento_oferta(10, 9, 20, sysdate, NULL, 'REGISTRAR');  -- categoria 9 solo en la tienda 10
EXECUTE mantenimiento_oferta(NULL, 9, 20, sysdate, NULL, 'REGISTRAR');-- categoria 9 en todas las tiendas
EXECUTE mantenimiento_oferta(10, NULL, 20, sysdate, NULL, 'REGISTRAR');-- todo en la tienda 10