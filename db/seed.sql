-- Demo data, loaded once on the first start of the database container,
-- right after init.sql. Everything here is fictitious.
-- Passwords are stored in plain text because that is how the apps compare
-- them today: use these accounts for local development only.

-- Ids match the photos in frontend/public/productos/<id>.webp (there is no
-- photo for id 15, so it is skipped). Do not renumber them.
INSERT INTO producto (id_producto, nombre, descripcion, precio, marca, peso, stock, categoria_id) VALUES
    (1, 'Madera Butterfly Viscaria Arylate Carbon', 'Madera ofensiva de competición con fibras Arylate Carbon: velocidad y control para juego de ataque.', 189990, 'Butterfly', '90 g', 6, 1),
    (2, 'Madera DHS Hurricane', 'Madera de cinco capas para jugadores avanzados, con mango anatómico y buen equilibrio entre control y potencia.', 89990, 'DHS', '86 g', 9, 1),
    (3, 'Mochila Joola Vision', 'Mochila deportiva con compartimento para paletas, ropa y accesorios. Disponible en negro y azul.', 44990, 'Joola', '900 g', 12, 2),
    (4, 'Bolso deportivo Stiga', 'Bolso amplio con compartimentos para paletas, zapatillas y ropa de entrenamiento.', 39990, 'Stiga', '750 g', 10, 2),
    (5, 'Funda para paleta Tibhar', 'Funda rígida con cierre para proteger la paleta y llevar pelotas.', 17990, 'Tibhar', '200 g', 25, 2),
    (6, 'Pelotas de ping pong Radost (x6)', 'Pack de seis pelotas blancas para entrenamiento y juego recreativo.', 4990, 'Radost', '16 g', 80, 3),
    (7, 'Caja de 120 pelotas Joola 3 estrellas', 'Caja de entrenamiento con 120 pelotas de tres estrellas, ideal para clubes y colegios.', 79990, 'Joola', '1 kg', 15, 3),
    (8, 'Pelota Andro 3 estrellas 40+', 'Pelota de competición de tres estrellas y 40 mm, aprobada para torneos.', 2490, 'Andro', '3 g', 150, 3),
    (9, 'Poste y malla Double Fish', 'Poste con malla reglamentaria y base de fijación firme para mesas de competición.', 34990, 'Double Fish', '1.2 kg', 14, 4),
    (10, 'Set de malla K-FIT', 'Set de ping pong con malla y soportes, listo para instalar en cualquier mesa.', 12990, 'K-FIT', '450 g', 30, 4),
    (11, 'Soporte de malla de pinza Double Fish', 'Soporte de pinza regulable que se instala en segundos y mantiene la malla tensa.', 15990, 'Double Fish', '600 g', 22, 4),
    (12, 'Mesa de competición azul ITTF', 'Mesa plegable de competición con superficie azul homologada y ruedas para guardarla.', 549990, 'Double Fish', '95 kg', 3, 5),
    (13, 'Mesa negra con borde verde', 'Mesa de entrenamiento de diseño oscuro con líneas verdes, plegable y con ruedas.', 489990, 'Joola', '78 kg', 2, 5),
    (14, 'Mesa azul de entrenamiento con ruedas', 'Mesa azul plegable con ruedas y niveladores, pensada para club y uso intensivo.', 429990, 'Double Fish', '70 kg', 4, 5),
    (16, 'Goma Loki Pink 3', 'Goma de control con esponja blanda y superficie con buen agarre.', 24990, 'Loki', '45 g', 24, 6),
    (17, 'Goma Loki RXTON 1', 'Goma para juego ofensivo con esponja de alta densidad y gran velocidad.', 29990, 'Loki', '48 g', 20, 6),
    (18, 'Goma Butterfly Tenergy 05', 'Goma de ataque de gama alta con gran efecto y velocidad.', 69990, 'Butterfly', '50 g', 18, 6);
SELECT setval('producto_id_producto_seq', 18);

INSERT INTO cliente (nombre, apellido, correo, contrasena, telefono, direccion, rut, id_rol) VALUES
    ('Camila', 'Rojas', 'cliente@spinzone.cl', 'cliente123', 912345678, 'Av. Providencia 1234, Santiago', '12345678-5', 1),
    ('Diego', 'Fuentes', 'vip@spinzone.cl', 'vip12345', 987654321, 'Calle Los Olmos 456, Valparaíso', '98765432-5', 2);

INSERT INTO empleado (nombre, apellido, rut, correo, contrasena, direccion, telefono, rol_id) VALUES
    ('Admin', 'SpinZone', '11111111-1', 'admin@spinzone.cl', 'admin123', 'Casa matriz', 911111111, 2),
    ('Valentina', 'Soto', '22222222-2', 'vendedor@spinzone.cl', 'vendedor123', 'Sucursal Centro', 922222222, 3),
    ('Matías', 'Pérez', '33333333-3', 'bodega@spinzone.cl', 'bodega123', 'Bodega Central', 933333333, 4),
    ('Francisca', 'Núñez', '44444444-4', 'contabilidad@spinzone.cl', 'conta123', 'Casa matriz', 944444444, 5);

-- Sample orders (they feed the "most sold" ranking on the home page).
INSERT INTO pedido (fecha, medio_pago_id, id_estado_envio, id_estado, id_cliente) VALUES
    (CURRENT_DATE - 9, 2, 3, 1, 1),
    (CURRENT_DATE - 3, 2, 1, 1, 1),
    (CURRENT_DATE - 1, 1, 2, 2, 2);

INSERT INTO pedido_producto (cantidad, precio_unitario, subtotal, id_pedido, id_producto) VALUES
    (1, 189990, 189990, 1, 1),
    (2, 4990, 9980, 1, 6),
    (2, 69990, 139980, 2, 18),
    (1, 79990, 79990, 2, 7),
    (1, 12990, 12990, 2, 10),
    (1, 549990, 549990, 3, 12);
