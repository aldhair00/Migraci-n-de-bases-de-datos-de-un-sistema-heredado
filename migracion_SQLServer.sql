create database inventario_legacy collate Latin1_General_100_CI_AI;
go
use inventario_legacy;
go

-- tablas
create table categorias(
    id_categoria int identity(1,1) primary key,
    nombre nvarchar(100) not null unique,
    descripcion nvarchar(max)
);

create table proveedores(
    id_proveedor int identity(1,1) primary key,
    nombre nvarchar(150) not null,
    telefono nvarchar(20),
    correo nvarchar(100)
);

create table clientes(
    id_cliente int identity(1,1) primary key,
    nombre nvarchar(150) not null,
    cedula nvarchar(10),
    correo nvarchar(100),
    activo bit not null default 1
);

create table productos(
    id_producto int identity(1,1) primary key,
    id_categoria int not null foreign key references categorias(id_categoria),
    id_proveedor int not null foreign key references proveedores(id_proveedor),
    nombre nvarchar(150) not null,
    precio decimal(10,2) not null check(precio>=0),
    stock int not null default 0 check(stock>=0),
    estado nvarchar(8) not null default 'ACTIVO' check(estado in ('ACTIVO','INACTIVO')),
    fecha_registro datetime2(0) default sysdatetime()
);

create table ventas(
    id_venta int identity(1,1) primary key,
    id_cliente int not null foreign key references clientes(id_cliente),
    fecha datetime2(0) default sysdatetime(),
    total decimal(12,2) not null default 0
);

create table detalle_venta(
    id_detalle int identity(1,1) primary key,
    id_venta int not null foreign key references ventas(id_venta),
    id_producto int not null foreign key references productos(id_producto),
    cantidad int not null check(cantidad>0),
    precio_unitario decimal(10,2) not null check(precio_unitario>=0),
    subtotal as cast(cantidad*precio_unitario as decimal(12,2)) persisted
);

-- indices
create unique index uq_clientes_cedula on clientes(cedula) where cedula is not null;
create index idx_producto_nombre on productos(nombre);
create index idx_venta_fecha on ventas(fecha);
create index idx_producto_categoria on productos(id_categoria);
create index idx_producto_proveedor on productos(id_proveedor);
create index idx_venta_cliente on ventas(id_cliente);
create index idx_detalle_venta on detalle_venta(id_venta);
create index idx_detalle_producto on detalle_venta(id_producto);

-- datos
insert into categorias(nombre,descripcion) values
(N'Computación','Equipos'),
(N'Periféricos','Accesorios'),
('Redes','Conectividad'),
('Almacenamiento','Discos'),
('Oficina','Suministros');

insert into proveedores(nombre,telefono,correo) values
('Proveedor Andino','0990000001','p1@example.com'),
(N'Tecnología Costa','0990000002','p2@example.com'),
('Red Digital','0990000003','p3@example.com'),
('Discos Ecuador','0990000004','p4@example.com'),
('Oficina Central','0990000005',null);

insert into clientes(nombre,cedula,correo,activo) values
('Cliente 01','0000000001','cliente1@example.com',1),
('Cliente 02','0000000002','cliente2@example.com',1),
('Cliente 03','0000000003','cliente3@example.com',1),
('Cliente 04','0000000004','cliente4@example.com',1),
('Cliente 05','0000000005','cliente5@example.com',1),
('Cliente 06','0000000006','cliente6@example.com',1),
('Cliente 07','0000000007','cliente7@example.com',1),
('Cliente 08','0000000008','cliente8@example.com',1),
('Cliente 09','0000000009','cliente9@example.com',1),
('Cliente 10','0000000010','cliente10@example.com',0);

insert into productos(id_categoria,id_proveedor,nombre,precio,stock,estado) values
(1,1,'Laptop',650,30,'ACTIVO'),
(1,1,'Monitor',150,31,'ACTIVO'),
(1,1,'Mini PC',350,32,'ACTIVO'),
(1,1,'Tablet',220,33,'ACTIVO'),
(2,2,'Teclado',25,34,'ACTIVO'),
(2,2,N'Ratón',15,35,'ACTIVO'),
(2,2,N'Cámara web',40,36,'ACTIVO'),
(2,2,N'Audífonos',35,37,'ACTIVO'),
(3,3,'Router',60,38,'ACTIVO'),
(3,3,'Switch',45,39,'ACTIVO'),
(3,3,'Cable de red',5,40,'ACTIVO'),
(3,3,'Adaptador WiFi',20,41,'ACTIVO'),
(4,4,'SSD 500 GB',55,42,'ACTIVO'),
(4,4,'SSD 1 TB',90,43,'ACTIVO'),
(4,4,'Disco externo',75,44,'ACTIVO'),
(4,4,'Memoria USB',12,45,'ACTIVO'),
(5,5,'Papel A4',6,46,'ACTIVO'),
(5,5,'Grapadora',8,47,'ACTIVO'),
(5,5,'Calculadora',18,48,'ACTIVO'),
(5,5,'Carpeta',3,49,'INACTIVO');

insert into ventas(id_cliente,fecha) values
(1,'2026-12-01 10:00:00'),
(2,'2026-12-02 10:00:00'),
(3,'2026-12-03 10:00:00'),
(4,'2026-12-04 10:00:00'),
(5,'2026-12-05 10:00:00'),
(6,'2026-12-06 10:00:00'),
(7,'2026-12-07 10:00:00'),
(8,'2026-12-08 10:00:00'),
(9,'2026-12-09 10:00:00'),
(10,'2026-12-10 10:00:00');

insert into detalle_venta(id_venta,id_producto,cantidad,precio_unitario) values
(1,1,1,650),
(2,2,2,150),
(3,3,3,350),
(4,4,1,220),
(5,5,2,25),
(6,6,3,15),
(7,7,1,40),
(8,8,2,35),
(9,9,3,60),
(10,10,1,45),
(1,11,2,5),
(2,12,3,20),
(3,13,1,55),
(4,14,2,90),
(5,15,3,75),
(6,16,1,12),
(7,17,2,6),
(8,18,3,8),
(9,19,1,18),
(10,20,2,3),
(1,1,3,650),
(2,2,1,150),
(3,3,2,350),
(4,4,3,220),
(5,5,1,25);

-- total de cada venta
update ventas set total=(select coalesce(sum(d.subtotal),0) from detalle_venta d where d.id_venta=ventas.id_venta);
go

create view vista_inventario as
select p.id_producto,p.nombre,c.nombre as categoria,p.stock,p.precio,p.stock*p.precio as valor
from productos p
join categorias c on p.id_categoria=c.id_categoria;
go

create procedure consultar_ventas_cliente @p_cliente int
as
begin
    select * from ventas where id_cliente=@p_cliente order by fecha;
end;
go

-- triggers
create trigger trg_detalle_insert on detalle_venta after insert
as
begin
    update v set total=v.total+i.suma
    from ventas v
    join (select id_venta,sum(subtotal) as suma from inserted group by id_venta) i on i.id_venta=v.id_venta;
end;
go

create trigger trg_detalle_delete on detalle_venta after delete
as
begin
    update v set total=v.total-d.suma
    from ventas v
    join (select id_venta,sum(subtotal) as suma from deleted group by id_venta) d on d.id_venta=v.id_venta;
end;
go

create trigger trg_detalle_update on detalle_venta after update
as
begin
    update v set total=v.total-d.suma
    from ventas v
    join (select id_venta,sum(subtotal) as suma from deleted group by id_venta) d on d.id_venta=v.id_venta;

    update v set total=v.total+i.suma
    from ventas v
    join (select id_venta,sum(subtotal) as suma from inserted group by id_venta) i on i.id_venta=v.id_venta;
end;
go