-- SpinZone schema. Reconstructed from the columns the backend and the
-- frontend actually read and write. Runs once, on the first start of the
-- database container (empty data volume).

CREATE TABLE categoria (
    id_categoria SERIAL PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL
);

CREATE TABLE producto (
    id_producto  SERIAL PRIMARY KEY,
    nombre       VARCHAR(200) NOT NULL,
    descripcion  TEXT NOT NULL,
    precio       INTEGER NOT NULL CHECK (precio >= 0),
    marca        VARCHAR(100) NOT NULL,
    peso         VARCHAR(50) NOT NULL,
    stock        INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
    categoria_id INTEGER NOT NULL REFERENCES categoria (id_categoria)
);

CREATE TABLE rol_cliente (
    id_rol SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL
);

CREATE TABLE cliente (
    id_cliente SERIAL PRIMARY KEY,
    nombre     VARCHAR(100) NOT NULL,
    apellido   VARCHAR(100) NOT NULL,
    correo     VARCHAR(150) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL,
    telefono   BIGINT,
    direccion  VARCHAR(255),
    rut        VARCHAR(20) UNIQUE,
    id_rol     INTEGER NOT NULL DEFAULT 1 REFERENCES rol_cliente (id_rol)
);

CREATE TABLE rol_empleado (
    id_rol SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL
);

CREATE TABLE empleado (
    id_empleado SERIAL PRIMARY KEY,
    nombre      VARCHAR(100) NOT NULL,
    apellido    VARCHAR(100) NOT NULL,
    rut         VARCHAR(20) NOT NULL UNIQUE,
    correo      VARCHAR(150) NOT NULL UNIQUE,
    contrasena  VARCHAR(255) NOT NULL,
    direccion   VARCHAR(255),
    telefono    BIGINT,
    rol_id      INTEGER NOT NULL REFERENCES rol_empleado (id_rol)
);

CREATE TABLE medio_pago (
    id_medio_pago SERIAL PRIMARY KEY,
    nombre        VARCHAR(50) NOT NULL
);

CREATE TABLE estado_pago (
    id_estado SERIAL PRIMARY KEY,
    nombre    VARCHAR(50) NOT NULL
);

CREATE TABLE estado_envio (
    id_estado_envio SERIAL PRIMARY KEY,
    nombre          VARCHAR(50) NOT NULL
);

CREATE TABLE pedido (
    id_pedido       SERIAL PRIMARY KEY,
    fecha           DATE NOT NULL DEFAULT CURRENT_DATE,
    medio_pago_id   INTEGER NOT NULL REFERENCES medio_pago (id_medio_pago),
    id_estado_envio INTEGER NOT NULL REFERENCES estado_envio (id_estado_envio),
    id_estado       INTEGER NOT NULL REFERENCES estado_pago (id_estado),
    id_cliente      INTEGER NOT NULL REFERENCES cliente (id_cliente)
);

CREATE TABLE pedido_producto (
    id_pedido_producto SERIAL PRIMARY KEY,
    cantidad           INTEGER NOT NULL CHECK (cantidad > 0),
    precio_unitario    INTEGER NOT NULL,
    subtotal           INTEGER NOT NULL,
    id_pedido          INTEGER NOT NULL REFERENCES pedido (id_pedido) ON DELETE CASCADE,
    id_producto        INTEGER NOT NULL REFERENCES producto (id_producto)
);

CREATE TABLE transacciones_pendientes (
    buy_order  VARCHAR(64) PRIMARY KEY,
    session_id VARCHAR(128),
    amount     INTEGER NOT NULL,
    items      JSONB NOT NULL,
    user_id    INTEGER,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_producto_categoria ON producto (categoria_id);
CREATE INDEX idx_pedido_cliente ON pedido (id_cliente);
CREATE INDEX idx_pedido_producto_pedido ON pedido_producto (id_pedido);

-- Lookup data. The ids are hard-coded in the frontend, so they must match.
INSERT INTO categoria (id_categoria, nombre) VALUES
    (1, 'Paletas'), (2, 'Bolsos'), (3, 'Pelotas'),
    (4, 'Mallas'), (5, 'Mesas'), (6, 'Gomas');
SELECT setval('categoria_id_categoria_seq', 6);

INSERT INTO rol_cliente (id_rol, nombre) VALUES (1, 'Cliente'), (2, 'Cliente VIP');
SELECT setval('rol_cliente_id_rol_seq', 2);

INSERT INTO rol_empleado (id_rol, nombre) VALUES
    (2, 'Administrador'), (3, 'Vendedor'), (4, 'Bodeguero'), (5, 'Contador');
SELECT setval('rol_empleado_id_rol_seq', 5);

INSERT INTO medio_pago (id_medio_pago, nombre) VALUES (1, 'Transferencia'), (2, 'Webpay');
SELECT setval('medio_pago_id_medio_pago_seq', 2);

INSERT INTO estado_pago (id_estado, nombre) VALUES (1, 'Pagado'), (2, 'Pendiente');
SELECT setval('estado_pago_id_estado_seq', 2);

INSERT INTO estado_envio (id_estado_envio, nombre) VALUES (1, 'Enviado'), (2, 'Pendiente'), (3, 'Recibido');
SELECT setval('estado_envio_id_estado_envio_seq', 3);
