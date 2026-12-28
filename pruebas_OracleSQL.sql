-- vista
select * from vista_inventario order by id_producto;

-- procedimiento
variable rc refcursor
exec consultar_ventas_cliente(1,:rc)
print rc

-- triggers
select total from ventas where id_venta=1;

insert into detalle_venta(id_venta,id_producto,cantidad,precio_unitario) values (1,5,2,25);
select total from ventas where id_venta=1;

update detalle_venta set cantidad=4 where id_detalle=(select max(id_detalle) from detalle_venta);
select total from ventas where id_venta=1;

delete from detalle_venta where id_detalle=(select max(id_detalle) from detalle_venta);
select total from ventas where id_venta=1;

-- restricciones
insert into productos(id_categoria,id_proveedor,nombre,precio) values (1,1,'Prueba',-1);
insert into productos(id_categoria,id_proveedor,nombre,precio,estado) values (1,1,'Prueba',1,'OTRO');
insert into clientes(nombre,cedula) values ('Prueba','0000000001');
insert into ventas(id_cliente) values (999);

-- deshacer los cambios de las pruebas
rollback;