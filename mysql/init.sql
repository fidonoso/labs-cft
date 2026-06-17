-- ============================================================
-- Base de datos empresarial — CFT Valparaíso 2026
-- Se inyecta automáticamente al iniciar el contenedor MySQL
-- ============================================================

USE cft_valparaiso;

-- -----------------------------------------------------------
-- TABLA: empleados
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS empleados (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    rut           VARCHAR(12)  NOT NULL,
    nombre        VARCHAR(60)  NOT NULL,
    apellido      VARCHAR(60)  NOT NULL,
    cargo         VARCHAR(100),
    departamento  VARCHAR(100),
    salario       INT,
    email         VARCHAR(120),
    telefono      VARCHAR(15),
    fecha_ingreso DATE
);

INSERT INTO empleados (rut, nombre, apellido, cargo, departamento, salario, email, telefono, fecha_ingreso) VALUES
('12.345.678-9', 'Rodrigo',   'Muñoz Pérez',     'Gerente General',       'Gerencia',       1250000, 'romunoz@cftvalparaiso.cl',    '+56912345678', '2018-03-01'),
('13.456.789-0', 'Claudia',   'Vega Rojas',       'Jefa de Finanzas',      'Finanzas',        980000, 'cvega@cftvalparaiso.cl',      '+56923456789', '2019-07-15'),
('14.567.890-1', 'Sebastián', 'Fuentes Soto',     'Administrador TI',      'Tecnología',      750000, 'sfuentes@cftvalparaiso.cl',   '+56934567890', '2020-02-10'),
('15.678.901-2', 'Patricia',  'Lagos Morales',    'Analista RRHH',         'RRHH',            580000, 'plagos@cftvalparaiso.cl',     '+56945678901', '2021-04-22'),
('16.789.012-3', 'Carlos',    'Ibáñez Castro',    'Técnico de Soporte',    'Tecnología',      480000, 'cibanez@cftvalparaiso.cl',    '+56956789012', '2022-01-08'),
('17.890.123-4', 'María',     'Contreras Díaz',   'Contadora',             'Finanzas',        620000, 'mcontreras@cftvalparaiso.cl', '+56967890123', '2019-11-30'),
('18.901.234-5', 'Jorge',     'Alvarado Núñez',   'Guardia de Seguridad',  'Seguridad',       420000, 'jalvarado@cftvalparaiso.cl',  '+56978901234', '2020-09-17'),
('19.012.345-6', 'Valentina', 'Pizarro Flores',   'Secretaria Ejecutiva',  'Administración',  510000, 'vpizarro@cftvalparaiso.cl',   '+56989012345', '2021-08-05'),
('20.123.456-7', 'Felipe',    'Herrera Ramos',    'Analista de Sistemas',  'Tecnología',      680000, 'fherrera@cftvalparaiso.cl',   '+56990123456', '2020-06-01'),
('21.234.567-8', 'Lorena',    'Sandoval Torres',  'Jefa de RRHH',          'RRHH',            890000, 'lsandoval@cftvalparaiso.cl',  '+56901234567', '2017-05-20');

-- -----------------------------------------------------------
-- TABLA: usuarios_sistema
-- Contraseñas hasheadas en MD5 (inseguro — para el ejercicio)
-- password    → 5f4dcc3b5aa765d61d8327deb882cf99
-- admin       → 21232f297a57a5a743894a0e4a801fc3
-- qwerty      → d8578edf8458ce06fbc5bb76a58c5ca4
-- letmein     → 0d107d09f5bbe40cade3de5c71e9e9b7
-- 123456      → e10adc3949ba59abbe56e057f20f883e
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS usuarios_sistema (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    usuario       VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(64)  NOT NULL,
    rol           ENUM('admin','usuario','auditor') DEFAULT 'usuario',
    activo        TINYINT(1)   DEFAULT 1,
    ultimo_acceso DATETIME
);

INSERT INTO usuarios_sistema (usuario, password_hash, rol, activo, ultimo_acceso) VALUES
('admin',      '5f4dcc3b5aa765d61d8327deb882cf99', 'admin',   1, '2026-05-28 09:15:33'),
('sfuentes',   '21232f297a57a5a743894a0e4a801fc3', 'admin',   1, '2026-05-30 14:22:10'),
('fherrera',   'd8578edf8458ce06fbc5bb76a58c5ca4', 'usuario', 1, '2026-05-29 11:05:47'),
('mcontreras', '0d107d09f5bbe40cade3de5c71e9e9b7', 'usuario', 1, '2026-05-27 16:30:00'),
('backup_usr', 'e10adc3949ba59abbe56e057f20f883e', 'auditor', 0, '2026-03-15 08:00:00');

-- -----------------------------------------------------------
-- TABLA: nominas
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS nominas (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    empleado_id      INT NOT NULL,
    periodo          VARCHAR(7) NOT NULL,
    salario_bruto    INT NOT NULL,
    descuento_afp    INT,
    descuento_salud  INT,
    otros_descuentos INT,
    salario_liquido  INT,
    fecha_pago       DATE,
    FOREIGN KEY (empleado_id) REFERENCES empleados(id)
);

INSERT INTO nominas (empleado_id, periodo, salario_bruto, descuento_afp, descuento_salud, otros_descuentos, salario_liquido, fecha_pago) VALUES
(1, '2026-04', 1250000, 137500, 100000, 25000,  987500, '2026-04-30'),
(2, '2026-04',  980000, 107800,  78400, 19600,  774200, '2026-04-30'),
(3, '2026-04',  750000,  82500,  60000, 15000,  592500, '2026-04-30'),
(4, '2026-04',  580000,  63800,  46400, 11600,  458200, '2026-04-30'),
(5, '2026-04',  480000,  52800,  38400,  9600,  379200, '2026-04-30'),
(1, '2026-05', 1250000, 137500, 100000, 25000,  987500, '2026-05-31'),
(2, '2026-05',  980000, 107800,  78400, 19600,  774200, '2026-05-31'),
(3, '2026-05',  750000,  82500,  60000, 15000,  592500, '2026-05-31'),
(4, '2026-05',  580000,  63800,  46400, 11600,  458200, '2026-05-31'),
(5, '2026-05',  480000,  52800,  38400,  9600,  379200, '2026-05-31');

-- -----------------------------------------------------------
-- TABLA: logs_acceso (simula trazas de auditoría reales)
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS logs_acceso (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    usuario   VARCHAR(50),
    ip_origen VARCHAR(15),
    fecha     DATETIME,
    accion    VARCHAR(200),
    resultado ENUM('exitoso','fallido') DEFAULT 'exitoso'
);

INSERT INTO logs_acceso (usuario, ip_origen, fecha, accion, resultado) VALUES
('admin',      '192.168.1.5',  '2026-05-28 09:15:33', 'LOGIN panel de administracion',              'exitoso'),
('sfuentes',   '192.168.1.12', '2026-05-30 14:22:10', 'Modificacion de usuarios del sistema',       'exitoso'),
('backup_usr', '10.50.20.99',  '2026-03-15 08:00:00', 'Backup automatico de base de datos',         'exitoso'),
('admin',      '10.50.20.88',  '2026-05-31 23:47:11', 'Intento de acceso fuera de horario laboral', 'fallido'),
('unknown',    '10.50.10.99',  '2026-06-01 03:22:05', 'Conexion no autorizada detectada',           'fallido');

-- -----------------------------------------------------------
-- TABLAS API REST NODE.JS
-- -----------------------------------------------------------

-- Usuarios de la API (passwords en texto plano — vulnerabilidad intencional)
CREATE TABLE IF NOT EXISTS api_usuarios (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50)              NOT NULL UNIQUE,
    password VARCHAR(100)             NOT NULL,
    role     ENUM('user','admin')     DEFAULT 'user',
    activo   TINYINT(1)              DEFAULT 1
);

INSERT INTO api_usuarios (username, password, role, activo) VALUES
('api_admin', 'password',  'admin', 1),
('jperez',    'user1pass', 'user',  1),
('mgarcia',   'letmein',   'user',  1);

-- Pista para la flag de la API (la flag real está en /flag_api.txt dentro del contenedor)
CREATE TABLE IF NOT EXISTS _flag_api (
    id    INT PRIMARY KEY DEFAULT 1,
    pista VARCHAR(300) NOT NULL
);

INSERT INTO _flag_api VALUES (
    1,
    'La flag no está en la base de datos. Busca un endpoint de administración que ejecute comandos del sistema. Necesitarás acceso de administrador. Pista: /api/admin/ping'
);

-- -----------------------------------------------------------
-- FLAG DEL EJERCICIO MYSQL
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS _flag_ctf (
    id    INT PRIMARY KEY DEFAULT 1,
    flag  VARCHAR(100) NOT NULL,
    pista VARCHAR(250)
);

INSERT INTO _flag_ctf VALUES (
    1,
    'FLAG{F5_MYSQL_D4T4_3XF1L7R4T10N_CFT2026}',
    'Accediste a la DB interna via pivoting. Documenta: tablas sensibles, hashes MD5 encontrados, credenciales en texto plano y metodo de acceso.'
);
