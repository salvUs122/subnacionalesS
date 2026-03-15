-- ================================================================
-- SCRIPT COMPLETO DE BASE DE DATOS
-- Sistema Electoral Subnacional - Colcapirhua 2026
-- ================================================================
-- Base de datos: PostgreSQL
-- Nombre BD: subnacionales
--
-- USO:
--   1. Crear la base de datos:
--      CREATE DATABASE subnacionales;
--   2. Ejecutar este script:
--      psql -U postgres -d subnacionales -f estructura_bd.sql
--
-- Este script es IDEMPOTENTE: puede ejecutarse multiples veces
-- sin duplicar datos ni generar errores.
-- ================================================================

BEGIN;

-- ================================================================
-- 1. TABLA: rol
-- ================================================================
-- Roles del sistema para control de acceso

CREATE TABLE IF NOT EXISTS rol (
    id_rol SERIAL PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL,
    descripcion VARCHAR(255)
);

COMMENT ON TABLE rol IS 'Roles del sistema con sus permisos';

-- ================================================================
-- 2. TABLA: geografico
-- ================================================================
-- Divisiones geograficas jerarquicas (auto-referencia)

CREATE TABLE IF NOT EXISTS geografico (
    id_geografico SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    codigo VARCHAR(50) UNIQUE,
    ubicacion VARCHAR(200),
    tipo VARCHAR(50),
    fk_id_geografico INTEGER REFERENCES geografico(id_geografico) ON DELETE CASCADE,
    CONSTRAINT chk_no_auto_referencia CHECK (id_geografico != fk_id_geografico)
);

CREATE INDEX IF NOT EXISTS idx_geografico_tipo ON geografico(tipo);
CREATE INDEX IF NOT EXISTS idx_geografico_padre ON geografico(fk_id_geografico);
CREATE INDEX IF NOT EXISTS idx_geografico_nombre ON geografico(nombre);

COMMENT ON TABLE geografico IS 'Divisiones geograficas jerarquicas (Departamento, Provincia, Municipio, Distrito, Zona, OTB, etc.)';
COMMENT ON COLUMN geografico.fk_id_geografico IS 'ID del padre en la jerarquia (auto-referencia)';
COMMENT ON COLUMN geografico.tipo IS 'Tipo de division: Departamento, Provincia, Municipio, Distrito, Zona, OTB, etc.';

-- ================================================================
-- 3. TABLA: tipo_eleccion
-- ================================================================
-- Tipos de elecciones del sistema

CREATE TABLE IF NOT EXISTS tipo_eleccion (
    id_tipo_eleccion SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    codigo VARCHAR(50) UNIQUE NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_tipo_eleccion_codigo ON tipo_eleccion(codigo);

COMMENT ON TABLE tipo_eleccion IS 'Tipos de elecciones del sistema';
COMMENT ON COLUMN tipo_eleccion.codigo IS 'Codigo unico del tipo de eleccion';

-- ================================================================
-- 4. TABLA: frente_politico
-- ================================================================
-- Partidos y frentes politicos

CREATE TABLE IF NOT EXISTS frente_politico (
    id_frente SERIAL PRIMARY KEY,
    nombre VARCHAR(200) UNIQUE NOT NULL,
    siglas VARCHAR(50),
    color VARCHAR(7) DEFAULT '#E31E24',
    logo VARCHAR(255),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_frente_nombre ON frente_politico(nombre);

COMMENT ON TABLE frente_politico IS 'Partidos politicos y frentes electorales';
COMMENT ON COLUMN frente_politico.color IS 'Color en formato hexadecimal (#RRGGBB)';
COMMENT ON COLUMN frente_politico.logo IS 'Nombre del archivo de logo almacenado en el servidor';

-- Trigger para actualizar fecha_actualizacion automaticamente
CREATE OR REPLACE FUNCTION actualizar_fecha_modificacion()
RETURNS TRIGGER AS $$
BEGIN
    NEW.fecha_actualizacion = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_actualizar_frente ON frente_politico;
CREATE TRIGGER trigger_actualizar_frente
    BEFORE UPDATE ON frente_politico
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_fecha_modificacion();

-- ================================================================
-- 5. TABLA: usuario
-- ================================================================
-- Usuarios del sistema con autenticacion

CREATE TABLE IF NOT EXISTS usuario (
    id_usuario SERIAL PRIMARY KEY,
    nombre_usuario VARCHAR(100) UNIQUE NOT NULL,
    contrasena VARCHAR(255) NOT NULL,
    fecha_fin DATE,
    token VARCHAR(255),
    id_rol INTEGER REFERENCES rol(id_rol) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_usuario_nombre ON usuario(nombre_usuario);
CREATE INDEX IF NOT EXISTS idx_usuario_rol ON usuario(id_rol);
CREATE INDEX IF NOT EXISTS idx_usuario_activo ON usuario(fecha_fin) WHERE fecha_fin IS NULL;

COMMENT ON TABLE usuario IS 'Usuarios del sistema con credenciales de acceso';
COMMENT ON COLUMN usuario.contrasena IS 'Contrasena hasheada con bcrypt';
COMMENT ON COLUMN usuario.fecha_fin IS 'NULL = usuario activo, con valor = usuario inactivo (soft delete)';
COMMENT ON COLUMN usuario.token IS 'Token de sesion o recuperacion de contrasena';

-- ================================================================
-- 6. TABLA: recinto
-- ================================================================
-- Recintos electorales (colegios, centros de votacion)

CREATE TABLE IF NOT EXISTS recinto (
    id_recinto SERIAL PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    direccion VARCHAR(300),
    id_geografico INTEGER REFERENCES geografico(id_geografico) ON DELETE CASCADE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_recinto_geografico ON recinto(id_geografico);
CREATE INDEX IF NOT EXISTS idx_recinto_nombre ON recinto(nombre);

COMMENT ON TABLE recinto IS 'Recintos electorales (colegios, centros de votacion)';

-- ================================================================
-- 7. TABLA: mesa
-- ================================================================
-- Mesas electorales

CREATE TABLE IF NOT EXISTS mesa (
    id_mesa SERIAL PRIMARY KEY,
    codigo VARCHAR(50) UNIQUE NOT NULL,
    descripcion VARCHAR(200),
    numero_mesa INTEGER,
    id_recinto INTEGER REFERENCES recinto(id_recinto) ON DELETE SET NULL,
    id_geografico INTEGER REFERENCES geografico(id_geografico) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_mesa_codigo ON mesa(codigo);
CREATE INDEX IF NOT EXISTS idx_mesa_recinto ON mesa(id_recinto);
CREATE INDEX IF NOT EXISTS idx_mesa_geografico ON mesa(id_geografico);

COMMENT ON TABLE mesa IS 'Mesas electorales del sistema';
COMMENT ON COLUMN mesa.codigo IS 'Codigo unico de la mesa electoral';
COMMENT ON COLUMN mesa.numero_mesa IS 'Numero secuencial de mesa dentro del recinto';

-- ================================================================
-- 8. TABLA: acta
-- ================================================================
-- Actas electorales registradas

CREATE TABLE IF NOT EXISTS acta (
    id_acta SERIAL PRIMARY KEY,
    id_mesa INTEGER REFERENCES mesa(id_mesa) ON DELETE CASCADE NOT NULL,
    id_tipo_eleccion INTEGER REFERENCES tipo_eleccion(id_tipo_eleccion) ON DELETE SET NULL,
    id_usuario INTEGER REFERENCES usuario(id_usuario) ON DELETE SET NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    votos_totales INTEGER DEFAULT 0,
    votos_validos INTEGER DEFAULT 0,
    votos_nulos INTEGER DEFAULT 0,
    votos_blancos INTEGER DEFAULT 0,
    observaciones TEXT,
    estado VARCHAR(50) DEFAULT 'registrada',
    editada BOOLEAN DEFAULT FALSE,
    fecha_ultima_edicion TIMESTAMP,
    imagen_url VARCHAR(500),
    CONSTRAINT chk_votos_positivos CHECK (
        votos_nulos >= 0 AND
        votos_blancos >= 0 AND
        votos_validos >= 0 AND
        votos_totales >= 0
    )
);

CREATE INDEX IF NOT EXISTS idx_acta_mesa ON acta(id_mesa);
CREATE INDEX IF NOT EXISTS idx_acta_usuario ON acta(id_usuario);
CREATE INDEX IF NOT EXISTS idx_acta_estado ON acta(estado);
CREATE INDEX IF NOT EXISTS idx_acta_fecha ON acta(fecha_registro);
CREATE INDEX IF NOT EXISTS idx_acta_editada ON acta(editada);

COMMENT ON TABLE acta IS 'Actas electorales registradas';
COMMENT ON COLUMN acta.estado IS 'Estados posibles: registrada, validada, rechazada, pendiente';
COMMENT ON COLUMN acta.editada IS 'Indica si el acta ha sido editada despues de su registro inicial';
COMMENT ON COLUMN acta.fecha_ultima_edicion IS 'Fecha y hora de la ultima edicion del acta';
COMMENT ON COLUMN acta.imagen_url IS 'URL o ruta de la imagen escaneada del acta fisica';

-- ================================================================
-- 9. TABLA: voto
-- ================================================================
-- Votos por frente politico en cada acta

CREATE TABLE IF NOT EXISTS voto (
    id_voto SERIAL PRIMARY KEY,
    id_acta INTEGER REFERENCES acta(id_acta) ON DELETE CASCADE NOT NULL,
    id_frente INTEGER REFERENCES frente_politico(id_frente) ON DELETE SET NULL NOT NULL,
    cantidad INTEGER DEFAULT 0 NOT NULL,
    tipo_cargo VARCHAR(50),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_cantidad_positiva CHECK (cantidad >= 0)
);

CREATE INDEX IF NOT EXISTS idx_voto_acta ON voto(id_acta);
CREATE INDEX IF NOT EXISTS idx_voto_frente ON voto(id_frente);
CREATE INDEX IF NOT EXISTS idx_voto_cargo ON voto(tipo_cargo);

COMMENT ON TABLE voto IS 'Votos registrados por frente politico en cada acta';
COMMENT ON COLUMN voto.tipo_cargo IS 'Tipos posibles: alcalde, concejal';

-- ================================================================
-- 10. TABLA: delegado_mesa
-- ================================================================
-- Asignacion de delegados a mesas especificas (N:N)

CREATE TABLE IF NOT EXISTS delegado_mesa (
    id_delegado_mesa SERIAL PRIMARY KEY,
    id_usuario INTEGER REFERENCES usuario(id_usuario) ON DELETE CASCADE NOT NULL,
    id_mesa INTEGER REFERENCES mesa(id_mesa) ON DELETE CASCADE NOT NULL,
    fecha_asignacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE,
    UNIQUE(id_usuario, id_mesa)
);

CREATE INDEX IF NOT EXISTS idx_delegado_usuario ON delegado_mesa(id_usuario);
CREATE INDEX IF NOT EXISTS idx_delegado_mesa ON delegado_mesa(id_mesa);
CREATE INDEX IF NOT EXISTS idx_delegado_activo ON delegado_mesa(activo);

COMMENT ON TABLE delegado_mesa IS 'Asignacion de delegados a mesas especificas';
COMMENT ON COLUMN delegado_mesa.id_usuario IS 'Usuario con rol Delegado de Mesa';
COMMENT ON COLUMN delegado_mesa.id_mesa IS 'Mesa electoral a la que esta asignado';
COMMENT ON COLUMN delegado_mesa.activo IS 'TRUE = asignacion activa, FALSE = inactiva (soft delete)';

-- ================================================================
-- 11. TABLA: jefe_recinto
-- ================================================================
-- Asignacion de jefes de recinto a recintos especificos (N:N)

CREATE TABLE IF NOT EXISTS jefe_recinto (
    id_jefe_recinto SERIAL PRIMARY KEY,
    id_usuario INTEGER REFERENCES usuario(id_usuario) ON DELETE CASCADE NOT NULL,
    id_recinto INTEGER REFERENCES recinto(id_recinto) ON DELETE CASCADE NOT NULL,
    fecha_asignacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE,
    UNIQUE(id_usuario, id_recinto)
);

CREATE INDEX IF NOT EXISTS idx_jefe_usuario ON jefe_recinto(id_usuario);
CREATE INDEX IF NOT EXISTS idx_jefe_recinto ON jefe_recinto(id_recinto);
CREATE INDEX IF NOT EXISTS idx_jefe_activo ON jefe_recinto(activo);

COMMENT ON TABLE jefe_recinto IS 'Asignacion de jefes de recinto a recintos especificos';
COMMENT ON COLUMN jefe_recinto.id_usuario IS 'Usuario con rol Jefe de Recinto';
COMMENT ON COLUMN jefe_recinto.id_recinto IS 'Recinto electoral al que esta asignado';
COMMENT ON COLUMN jefe_recinto.activo IS 'TRUE = asignacion activa, FALSE = inactiva (soft delete)';

-- ================================================================
-- DATOS INICIALES (SEED DATA)
-- ================================================================

-- Roles del sistema (5 roles)
INSERT INTO rol (nombre, descripcion) VALUES
    ('Administrador del Sistema', 'Acceso total al sistema, puede gestionar usuarios, configuraciones y todos los modulos'),
    ('Supervisor', 'Puede supervisar y validar datos, acceso a reportes y control de calidad'),
    ('Operador', 'Puede digitalizar actas y capturar datos electorales'),
    ('Delegado de Mesa', 'Acceso a una mesa especifica para ver votos y registrar actas'),
    ('Jefe de Recinto', 'Acceso a un recinto completo para ver, editar y registrar actas de sus mesas')
ON CONFLICT (nombre) DO NOTHING;

-- Tipos de eleccion
INSERT INTO tipo_eleccion (nombre, codigo) VALUES
    ('Elecciones Subnacionales', 'SUBNAC'),
    ('Elecciones Generales', 'GENERAL'),
    ('Referendum', 'REFER')
ON CONFLICT (codigo) DO NOTHING;

-- Jerarquia geografica base (Cochabamba > Cercado > Colcapirhua)
INSERT INTO geografico (nombre, codigo, tipo, fk_id_geografico) VALUES
    ('Cochabamba', 'CB', 'Departamento', NULL)
ON CONFLICT (codigo) DO NOTHING;

INSERT INTO geografico (nombre, codigo, tipo, fk_id_geografico) VALUES
    ('Cercado', 'CB-CER', 'Provincia',
        (SELECT id_geografico FROM geografico WHERE codigo = 'CB' LIMIT 1))
ON CONFLICT (codigo) DO NOTHING;

INSERT INTO geografico (nombre, codigo, tipo, fk_id_geografico) VALUES
    ('Colcapirhua', 'CB-CER-COL', 'Municipio',
        (SELECT id_geografico FROM geografico WHERE codigo = 'CB-CER' LIMIT 1))
ON CONFLICT (codigo) DO NOTHING;

-- Frentes politicos de ejemplo
INSERT INTO frente_politico (nombre, siglas, color) VALUES
    ('Movimiento al Socialismo', 'MAS-IPSP', '#0066CC'),
    ('Comunidad Ciudadana', 'CC', '#FF6B00'),
    ('Creemos', 'CREEMOS', '#00A651')
ON CONFLICT (nombre) DO NOTHING;

COMMIT;

-- ================================================================
-- VERIFICACION
-- ================================================================
SELECT
    t.table_name AS tabla,
    (SELECT COUNT(*)
     FROM information_schema.columns c
     WHERE c.table_schema = 'public' AND c.table_name = t.table_name
    ) AS columnas
FROM information_schema.tables t
WHERE t.table_schema = 'public'
  AND t.table_type = 'BASE TABLE'
ORDER BY t.table_name;

-- ================================================================
-- RESUMEN DEL ESQUEMA (11 tablas)
-- ================================================================
--
--  #  | Tabla            | Descripcion
-- ----+------------------+---------------------------------------------
--  1  | rol              | Roles del sistema (Admin, Supervisor, Operador, Delegado, Jefe)
--  2  | geografico       | Divisiones geograficas jerarquicas (Depto > Prov > Mun > Dist > Zona)
--  3  | tipo_eleccion    | Tipos de eleccion (Subnacionales, Generales, Referendum)
--  4  | frente_politico  | Partidos politicos y frentes electorales
--  5  | usuario          | Usuarios con autenticacion (bcrypt + JWT)
--  6  | recinto          | Recintos electorales (colegios, centros)
--  7  | mesa             | Mesas electorales dentro de recintos
--  8  | acta             | Actas electorales con conteo de votos
--  9  | voto             | Votos por frente politico por acta
-- 10  | delegado_mesa    | Asignacion delegado <-> mesa (N:N)
-- 11  | jefe_recinto     | Asignacion jefe <-> recinto (N:N)
--
-- RELACIONES:
--   usuario.id_rol          -> rol.id_rol
--   geografico.fk_id_geo... -> geografico.id_geografico (auto-referencia)
--   recinto.id_geografico   -> geografico.id_geografico
--   mesa.id_recinto         -> recinto.id_recinto
--   mesa.id_geografico      -> geografico.id_geografico
--   acta.id_mesa            -> mesa.id_mesa
--   acta.id_tipo_eleccion   -> tipo_eleccion.id_tipo_eleccion
--   acta.id_usuario         -> usuario.id_usuario
--   voto.id_acta            -> acta.id_acta
--   voto.id_frente          -> frente_politico.id_frente
--   delegado_mesa.id_usuario -> usuario.id_usuario
--   delegado_mesa.id_mesa   -> mesa.id_mesa
--   jefe_recinto.id_usuario -> usuario.id_usuario
--   jefe_recinto.id_recinto -> recinto.id_recinto
--
-- ROLES INICIALES:
--   1. Administrador del Sistema
--   2. Supervisor
--   3. Operador
--   4. Delegado de Mesa
--   5. Jefe de Recinto
-- ================================================================
