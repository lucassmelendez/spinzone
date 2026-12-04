-- Demo data, loaded once on the first start of the database container,
-- right after init.sql. Everything here is fictitious.
-- Passwords are stored in plain text because that is how the apps compare
-- them today: use these accounts for local development only.

INSERT INTO producto (nombre, descripcion, precio, marca, peso, stock, categoria_id) VALUES
    ('Paleta Butterfly Timo Boll ALC', 'Paleta de competición con madera Arylate Carbon, control y velocidad para juego ofensivo.', 129990, 'Butterfly', '90 g', 12, 1),
    ('Paleta Stiga Pro Carbon', 'Paleta profesional con 5 capas de madera y 2 de carbono, ideal para jugadores avanzados.', 99990, 'Stiga', '88 g', 8, 1),
    ('Paleta DHS Hurricane Hao', 'Paleta de entrenamiento avanzado con núcleo de madera y mango anatómico.', 74990, 'DHS', '86 g', 15, 1),
    ('Paleta Joola Rosskopf Classic', 'Paleta para nivel intermedio, equilibrio entre control y potencia.', 39990, 'Joola', '85 g', 20, 1),
    ('Paleta Donic Level 500', 'Paleta ensamblada para clubes y principiantes avanzados.', 24990, 'Donic', '82 g', 30, 1),
    ('Bolso Butterfly Kaban', 'Bolso deportivo con compartimento para paletas, zapatillas y ropa.', 34990, 'Butterfly', '650 g', 10, 2),
    ('Mochila Stiga Sport', 'Mochila ligera con espacio para dos paletas y accesorios.', 27990, 'Stiga', '480 g', 14, 2),
    ('Estuche Joola Duo Cuadrado', 'Estuche rígido para dos paletas con compartimento para pelotas.', 14990, 'Joola', '220 g', 25, 2),
    ('Pelotas Butterfly 3 Estrellas (x3)', 'Pelotas homologadas ITTF de 40+ mm para competición.', 12990, 'Butterfly', '8 g', 60, 3),
    ('Pelotas Nittaku Premium (x3)', 'Pelotas de plástico de alta durabilidad, tres estrellas.', 14990, 'Nittaku', '8 g', 45, 3),
    ('Pelotas Donic Elite (x6)', 'Pack de entrenamiento con seis pelotas de 40+ mm.', 16990, 'Donic', '16 g', 50, 3),
    ('Pelotas Stiga Training (x12)', 'Pack económico de pelotas para entrenamiento y robots lanzadores.', 18990, 'Stiga', '32 g', 40, 3),
    ('Malla Joola Rally Portátil', 'Malla con soporte de abrazadera, se instala en segundos en cualquier mesa.', 19990, 'Joola', '450 g', 18, 4),
    ('Malla Butterfly Classic', 'Malla reglamentaria con postes de aluminio.', 32990, 'Butterfly', '900 g', 9, 4),
    ('Mesa Stiga Optimum 30', 'Mesa de competición con superficie de 25 mm y patas plegables.', 549990, 'Stiga', '95 kg', 3, 5),
    ('Mesa Joola Inside 15', 'Mesa de entrenamiento de interior con ruedas y plegado de una pieza.', 389990, 'Joola', '68 kg', 4, 5),
    ('Mesa Cornilleau 100 Outdoor', 'Mesa resistente a la intemperie para patio o club.', 459990, 'Cornilleau', '78 kg', 2, 5),
    ('Goma Butterfly Tenergy 05', 'Goma de ataque con gran efecto y velocidad, 2.1 mm.', 54990, 'Butterfly', '50 g', 22, 6),
    ('Goma DHS Neo Hurricane 3', 'Goma china de alto efecto para juego de topspin.', 29990, 'DHS', '48 g', 26, 6),
    ('Goma Yasaka Mark V', 'Goma clásica de control y consistencia, 2.0 mm.', 24990, 'Yasaka', '45 g', 28, 6);

INSERT INTO cliente (nombre, apellido, correo, contrasena, telefono, direccion, rut, id_rol) VALUES
    ('Camila', 'Rojas', 'cliente@spinzone.cl', 'cliente123', 912345678, 'Av. Providencia 1234, Santiago', '12345678-5', 1),
    ('Diego', 'Fuentes', 'vip@spinzone.cl', 'vip12345', 987654321, 'Calle Los Olmos 456, Valparaíso', '98765432-5', 2);

INSERT INTO empleado (nombre, apellido, rut, correo, contrasena, direccion, telefono, rol_id) VALUES
    ('Admin', 'SpinZone', '11111111-1', 'admin@spinzone.cl', 'admin123', 'Casa matriz', 911111111, 2),
    ('Valentina', 'Soto', '22222222-2', 'vendedor@spinzone.cl', 'vendedor123', 'Sucursal Centro', 922222222, 3),
    ('Matías', 'Pérez', '33333333-3', 'bodega@spinzone.cl', 'bodega123', 'Bodega Central', 933333333, 4),
    ('Francisca', 'Núñez', '44444444-4', 'contabilidad@spinzone.cl', 'conta123', 'Casa matriz', 944444444, 5);

-- Sample orders: one paid with Webpay and delivered, one pending transfer.
INSERT INTO pedido (fecha, medio_pago_id, id_estado_envio, id_estado, id_cliente) VALUES
    (CURRENT_DATE - 7, 2, 3, 1, 1),
    (CURRENT_DATE - 1, 1, 2, 2, 2);

INSERT INTO pedido_producto (cantidad, precio_unitario, subtotal, id_pedido, id_producto) VALUES
    (1, 99990, 99990, 1, 2),
    (2, 12990, 25980, 1, 9),
    (1, 549990, 549990, 2, 15);
