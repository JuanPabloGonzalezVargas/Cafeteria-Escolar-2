-- crear_base.sql
-- Ejecutar conectado a la base "cafeteria" como postgres

CREATE TABLE usuarios (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    correo VARCHAR(120) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL,          -- cifrada con password_hash
    rol VARCHAR(10) NOT NULL DEFAULT 'alumno'
        CHECK (rol IN ('alumno', 'admin')),
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE productos (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    categoria VARCHAR(20) NOT NULL,
    precio NUMERIC(8,2) NOT NULL CHECK (precio >= 0),
    existencia INTEGER NOT NULL DEFAULT 0 CHECK (existencia >= 0),   -- piezas disponibles
    imagen VARCHAR(255),                       -- nombre del archivo en uploads/
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE pedidos (
    id SERIAL PRIMARY KEY,
    usuario_id INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    total NUMERIC(10,2) NOT NULL,
    hora_recoger TIME NOT NULL,
    estado VARCHAR(12) NOT NULL DEFAULT 'pendiente'
        CHECK (estado IN ('pendiente', 'preparando', 'listo', 'entregado', 'cancelado')),
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Qué productos lleva cada pedido
CREATE TABLE pedido_detalle (
    id SERIAL PRIMARY KEY,
    pedido_id INTEGER NOT NULL REFERENCES pedidos(id) ON DELETE CASCADE,
    producto_id INTEGER NOT NULL REFERENCES productos(id),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    precio NUMERIC(8,2) NOT NULL               -- precio al momento de comprar
);

-- Permisos mínimos para el usuario de la aplicación
GRANT SELECT, INSERT, UPDATE, DELETE ON usuarios, productos, pedidos, pedido_detalle TO cafeteria_app;
GRANT USAGE, SELECT ON SEQUENCE usuarios_id_seq, productos_id_seq, pedidos_id_seq, pedido_detalle_id_seq TO cafeteria_app;

-- Productos de ejemplo
INSERT INTO productos (nombre, categoria, precio, existencia) VALUES
('Torta de jamón', 'Comida', 45.00, 20),
('Sándwich de pollo', 'Comida', 40.00, 15),
('Agua natural 600 ml', 'Bebida', 15.00, 40),
('Jugo de naranja', 'Bebida', 25.00, 20),
('Galletas de avena', 'Snack', 12.00, 30),
('Fruta picada', 'Snack', 30.00, 10);
