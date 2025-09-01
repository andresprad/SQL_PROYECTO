-- =====================================================
-- SCRIPT SQL PARA BASE DE DATOS BIBLIOTECA CIUDADELISTA
-- Basado en documento IEEE 830
-- Sistema: SIRS (Sistema de Información de Requerimientos Software)
-- Normalizado hasta 3FN con buenas prácticas MySQL
-- Zona horaria: -05:00 (Colombia)
-- Codificación: utf8mb4_spanish_ci
-- =====================================================

-- Configuración inicial de zona horaria
SET time_zone = '-05:00';

-- Configuración de codificación para la sesión
SET NAMES utf8mb4 COLLATE utf8mb4_spanish_ci;

-- Verificar y crear base de datos si no existe
CREATE DATABASE IF NOT EXISTS biblioteca_ciudadelista 
CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;

-- Seleccionar la base de datos
USE biblioteca_ciudadelista;

-- =====================================================
-- TABLA: roles_usuario
-- Descripción: Almacena los tipos de roles de usuario del sistema
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS roles_usuario (
    id_rol INT AUTO_INCREMENT,                        -- Llave primaria única
    nombre_rol VARCHAR(50) NOT NULL UNIQUE,           -- Nombre del rol (Administrador, Usuario Externo, Empleado)
    descripcion_rol TEXT,                             -- Descripción del rol
    permisos_lectura BOOLEAN DEFAULT TRUE,            -- Permisos de lectura
    permisos_escritura BOOLEAN DEFAULT FALSE,         -- Permisos de escritura
    permisos_eliminacion BOOLEAN DEFAULT FALSE,       -- Permisos de eliminación
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_rol),                             -- Definición de llave primaria
    INDEX idx_nombre_rol (nombre_rol)                 -- Índice para optimizar búsquedas por nombre
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de roles de usuario del sistema';

-- =====================================================
-- TABLA: usuarios
-- Descripción: Almacena información de usuarios del sistema
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS usuarios (
    id_usuario INT AUTO_INCREMENT,                    -- Llave primaria única
    nombre VARCHAR(100) NOT NULL,                     -- Nombre del usuario
    apellido VARCHAR(100) NOT NULL,                   -- Apellido del usuario
    email VARCHAR(255) NOT NULL UNIQUE,               -- Email único del usuario
    password_hash VARCHAR(255) NOT NULL,              -- Contraseña encriptada
    id_rol INT NOT NULL,                              -- Llave foránea hacia roles_usuario
    activo BOOLEAN DEFAULT TRUE,                      -- Estado del usuario (activo/inactivo)
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de registro
    ultima_conexion TIMESTAMP NULL,                   -- Fecha de última conexión
    intentos_fallidos INT DEFAULT 0,                  -- Contador de intentos fallidos de login
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_usuario),                         -- Definición de llave primaria
    FOREIGN KEY (id_rol) REFERENCES roles_usuario(id_rol), -- Relación con tabla roles_usuario
    INDEX idx_email (email),                          -- Índice para optimizar búsquedas por email
    INDEX idx_activo (activo),                        -- Índice para filtrar usuarios activos
    INDEX idx_fecha_registro (fecha_registro)         -- Índice para ordenar por fecha de registro
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de usuarios del sistema';

-- =====================================================
-- TABLA: categorias_libro
-- Descripción: Almacena las categorías de libros
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS categorias_libro (
    id_categoria INT AUTO_INCREMENT,                  -- Llave primaria única
    nombre_categoria VARCHAR(100) NOT NULL UNIQUE,    -- Nombre de la categoría
    descripcion_categoria TEXT,                       -- Descripción de la categoría
    activa BOOLEAN DEFAULT TRUE,                      -- Estado de la categoría
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_categoria),                       -- Definición de llave primaria
    INDEX idx_nombre_categoria (nombre_categoria),    -- Índice para búsquedas por nombre
    INDEX idx_activa (activa)                         -- Índice para filtrar categorías activas
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de categorías de libros';

-- =====================================================
-- TABLA: catalogos
-- Descripción: Almacena los catálogos de organización de libros
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS catalogos (
    id_catalogo INT AUTO_INCREMENT,                   -- Llave primaria única
    nombre_catalogo VARCHAR(150) NOT NULL,            -- Nombre del catálogo
    descripcion_catalogo TEXT,                        -- Descripción del catálogo
    id_categoria INT NOT NULL,                        -- Llave foránea hacia categorias_libro
    activo BOOLEAN DEFAULT TRUE,                      -- Estado del catálogo
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_catalogo),                        -- Definición de llave primaria
    FOREIGN KEY (id_categoria) REFERENCES categorias_libro(id_categoria), -- Relación con tabla categorias_libro
    INDEX idx_nombre_catalogo (nombre_catalogo),      -- Índice para búsquedas por nombre
    INDEX idx_activo (activo),                        -- Índice para filtrar catálogos activos
    INDEX idx_categoria (id_categoria)                -- Índice para búsquedas por categoría
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de catálogos de libros';

-- =====================================================
-- TABLA: autores
-- Descripción: Almacena información de autores de libros
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS autores (
    id_autor INT AUTO_INCREMENT,                      -- Llave primaria única
    nombre_autor VARCHAR(100) NOT NULL,               -- Nombre del autor
    apellido_autor VARCHAR(100) NOT NULL,             -- Apellido del autor
    biografia TEXT,                                   -- Biografía del autor
    fecha_nacimiento DATE,                            -- Fecha de nacimiento
    nacionalidad VARCHAR(50),                         -- Nacionalidad del autor
    activo BOOLEAN DEFAULT TRUE,                      -- Estado del autor
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_autor),                           -- Definición de llave primaria
    INDEX idx_nombre_completo (nombre_autor, apellido_autor), -- Índice compuesto para búsquedas por nombre
    INDEX idx_nacionalidad (nacionalidad)             -- Índice para búsquedas por nacionalidad
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de autores de libros';

-- =====================================================
-- TABLA: libros
-- Descripción: Almacena información de libros del sistema
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS libros (
    id_libro INT AUTO_INCREMENT,                      -- Llave primaria única
    titulo VARCHAR(200) NOT NULL,                     -- Título del libro
    isbn VARCHAR(20) UNIQUE,                          -- ISBN único del libro
    año_publicacion YEAR,                             -- Año de publicación
    descripcion TEXT,                                 -- Descripción del libro
    numero_paginas INT,                               -- Número de páginas
    editorial VARCHAR(100),                           -- Editorial del libro
    id_catalogo INT NOT NULL,                         -- Llave foránea hacia catalogos
    disponible BOOLEAN DEFAULT TRUE,                  -- Disponibilidad del libro
    fecha_ingreso DATE DEFAULT (CURRENT_DATE),        -- Fecha de ingreso al sistema
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_libro),                           -- Definición de llave primaria
    FOREIGN KEY (id_catalogo) REFERENCES catalogos(id_catalogo), -- Relación con tabla catalogos
    INDEX idx_titulo (titulo),                        -- Índice para búsquedas por título
    INDEX idx_isbn (isbn),                            -- Índice para búsquedas por ISBN
    INDEX idx_disponible (disponible),                -- Índice para filtrar libros disponibles
    INDEX idx_año_publicacion (año_publicacion),      -- Índice para búsquedas por año
    INDEX idx_catalogo (id_catalogo)                  -- Índice para búsquedas por catálogo
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de libros del sistema';

-- =====================================================
-- TABLA: libro_autor (Tabla de relación muchos a muchos)
-- Descripción: Relaciona libros con sus autores
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS libro_autor (
    id_libro_autor INT AUTO_INCREMENT,                -- Llave primaria única
    id_libro INT NOT NULL,                            -- Llave foránea hacia libros
    id_autor INT NOT NULL,                            -- Llave foránea hacia autores
    tipo_participacion ENUM('autor_principal', 'coautor', 'editor') DEFAULT 'autor_principal', -- Tipo de participación
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    PRIMARY KEY (id_libro_autor),                     -- Definición de llave primaria
    FOREIGN KEY (id_libro) REFERENCES libros(id_libro), -- Relación con tabla libros
    FOREIGN KEY (id_autor) REFERENCES autores(id_autor), -- Relación con tabla autores
    UNIQUE KEY uk_libro_autor (id_libro, id_autor),   -- Clave única compuesta para evitar duplicados
    INDEX idx_libro (id_libro),                       -- Índice para búsquedas por libro
    INDEX idx_autor (id_autor)                        -- Índice para búsquedas por autor
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de relación entre libros y autores';

-- =====================================================
-- TABLA: tipos_documento
-- Descripción: Almacena los tipos de documentos del sistema
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS tipos_documento (
    id_tipo_documento INT AUTO_INCREMENT,             -- Llave primaria única
    nombre_tipo VARCHAR(50) NOT NULL UNIQUE,          -- Nombre del tipo (PDF, Word, Imagen, Modelo)
    extension_permitida VARCHAR(20) NOT NULL,         -- Extensión permitida (.pdf, .docx, .jpg, etc.)
    tamaño_maximo_mb DECIMAL(5,2) DEFAULT 10.00,      -- Tamaño máximo permitido en MB
    descripcion TEXT,                                 -- Descripción del tipo
    activo BOOLEAN DEFAULT TRUE,                      -- Estado del tipo
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_tipo_documento),                  -- Definición de llave primaria
    INDEX idx_nombre_tipo (nombre_tipo),              -- Índice para búsquedas por nombre
    INDEX idx_activo (activo)                         -- Índice para filtrar tipos activos
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de tipos de documentos';

-- =====================================================
-- TABLA: proyectos
-- Descripción: Almacena información de proyectos
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS proyectos (
    id_proyecto INT AUTO_INCREMENT,                   -- Llave primaria única
    nombre_proyecto VARCHAR(200) NOT NULL,            -- Nombre del proyecto
    descripcion_proyecto TEXT,                        -- Descripción del proyecto
    id_usuario_responsable INT NOT NULL,              -- Llave foránea hacia usuarios (responsable)
    fecha_inicio DATE NOT NULL,                       -- Fecha de inicio del proyecto
    fecha_fin_estimada DATE,                          -- Fecha estimada de finalización
    fecha_fin_real DATE,                              -- Fecha real de finalización
    estado ENUM('planificacion', 'en_desarrollo', 'en_revision', 'completado', 'cancelado') DEFAULT 'planificacion', -- Estado del proyecto
    prioridad ENUM('baja', 'media', 'alta', 'critica') DEFAULT 'media', -- Prioridad del proyecto
    activo BOOLEAN DEFAULT TRUE,                      -- Estado del proyecto
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_proyecto),                        -- Definición de llave primaria
    FOREIGN KEY (id_usuario_responsable) REFERENCES usuarios(id_usuario), -- Relación con tabla usuarios
    INDEX idx_nombre_proyecto (nombre_proyecto),      -- Índice para búsquedas por nombre
    INDEX idx_estado (estado),                        -- Índice para filtrar por estado
    INDEX idx_prioridad (prioridad),                  -- Índice para filtrar por prioridad
    INDEX idx_fecha_inicio (fecha_inicio),            -- Índice para ordenar por fecha de inicio
    INDEX idx_responsable (id_usuario_responsable)    -- Índice para búsquedas por responsable
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de proyectos del sistema';

-- =====================================================
-- TABLA: documentos
-- Descripción: Almacena información de documentos del sistema
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS documentos (
    id_documento INT AUTO_INCREMENT,                  -- Llave primaria única
    nombre_documento VARCHAR(200) NOT NULL,           -- Nombre del documento
    ruta_archivo VARCHAR(500) NOT NULL,               -- Ruta del archivo en el sistema
    id_tipo_documento INT NOT NULL,                   -- Llave foránea hacia tipos_documento
    id_proyecto INT NOT NULL,                         -- Llave foránea hacia proyectos
    id_usuario_creador INT NOT NULL,                  -- Llave foránea hacia usuarios (creador)
    tamaño_archivo_kb DECIMAL(10,2),                  -- Tamaño del archivo en KB
    version VARCHAR(10) DEFAULT '1.0',                -- Versión del documento
    estado_aprobacion ENUM('pendiente', 'en_revision', 'aprobado', 'rechazado') DEFAULT 'pendiente', -- Estado de aprobación
    comentarios TEXT,                                 -- Comentarios sobre el documento
    fecha_subida TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de subida del documento
    fecha_ultima_modificacion TIMESTAMP,              -- Fecha de última modificación del archivo
    activo BOOLEAN DEFAULT TRUE,                      -- Estado del documento
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_documento),                       -- Definición de llave primaria
    FOREIGN KEY (id_tipo_documento) REFERENCES tipos_documento(id_tipo_documento), -- Relación con tabla tipos_documento
    FOREIGN KEY (id_proyecto) REFERENCES proyectos(id_proyecto), -- Relación con tabla proyectos
    FOREIGN KEY (id_usuario_creador) REFERENCES usuarios(id_usuario), -- Relación con tabla usuarios
    INDEX idx_nombre_documento (nombre_documento),    -- Índice para búsquedas por nombre
    INDEX idx_proyecto (id_proyecto),                 -- Índice para búsquedas por proyecto
    INDEX idx_tipo_documento (id_tipo_documento),     -- Índice para búsquedas por tipo
    INDEX idx_estado_aprobacion (estado_aprobacion),  -- Índice para filtrar por estado
    INDEX idx_usuario_creador (id_usuario_creador),   -- Índice para búsquedas por creador
    INDEX idx_fecha_subida (fecha_subida)             -- Índice para ordenar por fecha de subida
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de documentos del sistema';

-- =====================================================
-- TABLA: tipos_pqrs
-- Descripción: Almacena los tipos de PQRS (Peticiones, Quejas, Reclamos, Sugerencias)
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS tipos_pqrs (
    id_tipo_pqrs INT AUTO_INCREMENT,                  -- Llave primaria única
    nombre_tipo VARCHAR(50) NOT NULL UNIQUE,          -- Nombre del tipo (Petición, Queja, Reclamo, Sugerencia)
    descripcion_tipo TEXT,                            -- Descripción del tipo
    tiempo_respuesta_dias INT DEFAULT 15,             -- Tiempo de respuesta en días
    prioridad_defecto ENUM('baja', 'media', 'alta') DEFAULT 'media', -- Prioridad por defecto
    activo BOOLEAN DEFAULT TRUE,                      -- Estado del tipo
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_tipo_pqrs),                       -- Definición de llave primaria
    INDEX idx_nombre_tipo (nombre_tipo),              -- Índice para búsquedas por nombre
    INDEX idx_activo (activo)                         -- Índice para filtrar tipos activos
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de tipos de PQRS';

-- =====================================================
-- TABLA: pqrs
-- Descripción: Almacena las PQRS del sistema
-- Normalización: Cumple 1FN, 2FN, 3FN
-- =====================================================
CREATE TABLE IF NOT EXISTS pqrs (
    id_pqrs INT AUTO_INCREMENT,                       -- Llave primaria única
    numero_radicado VARCHAR(20) NOT NULL UNIQUE,      -- Número de radicado único
    id_tipo_pqrs INT NOT NULL,                        -- Llave foránea hacia tipos_pqrs
    id_usuario_solicitante INT NOT NULL,              -- Llave foránea hacia usuarios (solicitante)
    asunto VARCHAR(200) NOT NULL,                     -- Asunto de la PQRS
    descripcion TEXT NOT NULL,                        -- Descripción detallada
    prioridad ENUM('baja', 'media', 'alta') DEFAULT 'media', -- Prioridad de la PQRS
    estado ENUM('recibido', 'en_proceso', 'solucionado', 'cerrado') DEFAULT 'recibido', -- Estado de la PQRS
    id_usuario_asignado INT,                          -- Llave foránea hacia usuarios (asignado para resolución)
    respuesta TEXT,                                   -- Respuesta a la PQRS
    fecha_limite_respuesta DATE,                      -- Fecha límite para respuesta
    fecha_respuesta TIMESTAMP NULL,                   -- Fecha de respuesta
    satisfaccion_usuario ENUM('muy_insatisfecho', 'insatisfecho', 'neutral', 'satisfecho', 'muy_satisfecho'), -- Nivel de satisfacción
    activo BOOLEAN DEFAULT TRUE,                      -- Estado de la PQRS
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_pqrs),                            -- Definición de llave primaria
    FOREIGN KEY (id_tipo_pqrs) REFERENCES tipos_pqrs(id_tipo_pqrs), -- Relación con tabla tipos_pqrs
    FOREIGN KEY (id_usuario_solicitante) REFERENCES usuarios(id_usuario), -- Relación con tabla usuarios (solicitante)
    FOREIGN KEY (id_usuario_asignado) REFERENCES usuarios(id_usuario), -- Relación con tabla usuarios (asignado)
    INDEX idx_numero_radicado (numero_radicado),      -- Índice para búsquedas por radicado
    INDEX idx_tipo_pqrs (id_tipo_pqrs),               -- Índice para búsquedas por tipo
    INDEX idx_usuario_solicitante (id_usuario_solicitante), -- Índice para búsquedas por solicitante
    INDEX idx_estado (estado),                        -- Índice para filtrar por estado
    INDEX idx_prioridad (prioridad),                  -- Índice para filtrar por prioridad
    INDEX idx_fecha_limite (fecha_limite_respuesta),  -- Índice para ordenar por fecha límite
    INDEX idx_usuario_asignado (id_usuario_asignado)  -- Índice para búsquedas por asignado
) ENGINE=InnoDB 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_spanish_ci
  COMMENT='Tabla de PQRS del sistema';

-- =====================================================
-- INSERCIÓN DE DATOS FICTICIOS PARA PRUEBAS
-- =====================================================

-- Insertar datos en tabla roles_usuario
INSERT INTO roles_usuario (nombre_rol, descripcion_rol, permisos_lectura, permisos_escritura, permisos_eliminacion) VALUES
('Administrador', 'Usuario con todos los permisos del sistema', TRUE, TRUE, TRUE),
('Usuario Externo', 'Usuario externo con permisos limitados', TRUE, FALSE, FALSE),
('Empleado', 'Empleado con permisos de lectura y escritura', TRUE, TRUE, FALSE);

-- Insertar datos en tabla usuarios
INSERT INTO usuarios (nombre, apellido, email, password_hash, id_rol) VALUES
('Andrés Felipe', 'Prada Capera', 'andresfelipepradacapera123@gmail.com', SHA2('password123', 256), 1),
('Julián David', 'Ramírez Pinilla', 'ramirez262010@gmail.com', SHA2('password456', 256), 1),
('Matthew Alejandro', 'Obando López', 'matthew.obando@email.com', SHA2('password789', 256), 1),
('María José', 'García Hernández', 'maria.garcia@email.com', SHA2('userpass123', 256), 2),
('Carlos Andrés', 'López Martínez', 'carlos.lopez@email.com', SHA2('empleado123', 256), 3),
('Ana Lucía', 'Rodríguez Peña', 'ana.rodriguez@email.com', SHA2('externa456', 256), 2);

-- Insertar datos en tabla categorias_libro
INSERT INTO categorias_libro (nombre_categoria, descripcion_categoria) VALUES
('Ciencias de la Computación', 'Libros relacionados con programación, algoritmos y tecnología'),
('Matemáticas', 'Libros de matemáticas aplicadas y puras'),
('Ingeniería de Software', 'Libros sobre metodologías, diseño y desarrollo de software'),
('Literatura Técnica', 'Documentación técnica y manuales especializados'),
('Base de Datos', 'Libros sobre diseño, administración y optimización de bases de datos');

-- Insertar datos en tabla catalogos
INSERT INTO catalogos (nombre_catalogo, descripcion_catalogo, id_categoria) VALUES
('Catálogo Técnico Avanzado', 'Libros técnicos para nivel avanzado', 1),
('Catálogo Matemático Básico', 'Libros de matemáticas nivel básico e intermedio', 2),
('Catálogo Desarrollo de Software', 'Libros sobre desarrollo y metodologías ágiles', 3),
('Catálogo Documentación Técnica', 'Manuales y documentación especializada', 4),
('Catálogo Gestión de Datos', 'Libros sobre administración de bases de datos', 5);

-- Insertar datos en tabla autores
INSERT INTO autores (nombre_autor, apellido_autor, biografia, fecha_nacimiento, nacionalidad) VALUES
('Robert Cecil', 'Martin', 'Ingeniero de software conocido por Clean Code', '1952-12-05', 'Estadounidense'),
('Erich', 'Gamma', 'Uno de los autores del Gang of Four', '1961-03-13', 'Suizo'),
('Martin', 'Fowler', 'Experto en desarrollo de software y refactoring', '1963-12-18', 'Británico'),
('Donald Ervin', 'Knuth', 'Científico de la computación y matemático', '1938-01-10', 'Estadounidense'),
('Andrew Stuart', 'Tanenbaum', 'Profesor de sistemas distribuidos', '1944-03-16', 'Estadounidense');

-- Insertar datos en tabla libros
INSERT INTO libros (titulo, isbn, año_publicacion, descripcion, numero_paginas, editorial, id_catalogo) VALUES
('Clean Code: A Handbook of Agile Software Craftsmanship', '978-0132350884', 2008, 'Guía para escribir código limpio y mantenible', 464, 'Prentice Hall', 1),
('Design Patterns: Elements of Reusable Object-Oriented Software', '978-0201633610', 1994, 'Patrones de diseño fundamentales', 395, 'Addison-Wesley', 1),
('Refactoring: Improving the Design of Existing Code', '978-0201485677', 1999, 'Técnicas para mejorar código existente', 431, 'Addison-Wesley', 3),
('The Art of Computer Programming Vol. 1', '978-0201896831', 1997, 'Algoritmos fundamentales', 672, 'Addison-Wesley', 1),
('Modern Operating Systems', '978-0133591620', 2014, 'Sistemas operativos modernos', 1136, 'Pearson', 1);

-- Insertar datos en tabla libro_autor
INSERT INTO libro_autor (id_libro, id_autor, tipo_participacion) VALUES
(1, 1, 'autor_principal'),
(2, 2, 'autor_principal'),
(3, 3, 'autor_principal'),
(4, 4, 'autor_principal'),
(5, 5, 'autor_principal');

-- Insertar datos en tabla tipos_documento
INSERT INTO tipos_documento (nombre_tipo, extension_permitida, tamaño_maximo_mb, descripcion) VALUES
('PDF', '.pdf', 25.00, 'Documentos en formato PDF'),
('Word', '.docx', 20.00, 'Documentos de Microsoft Word'),
('Imagen JPEG', '.jpg', 5.00, 'Imágenes en formato JPEG'),
('Imagen PNG', '.png', 8.00, 'Imágenes en formato PNG'),
('Modelo UML', '.uml', 15.00, 'Modelos y diagramas UML');

-- Insertar datos en tabla proyectos
INSERT INTO proyectos (nombre_proyecto, descripcion_proyecto, id_usuario_responsable, fecha_inicio, fecha_fin_estimada, estado, prioridad) VALUES
('Sistema Biblioteca Ciudadelista', 'Desarrollo del sistema de gestión de biblioteca escolar', 1, '2025-05-07', '2025-12-15', 'en_desarrollo', 'alta'),
('Módulo PQRS', 'Desarrollo del módulo de peticiones, quejas y reclamos', 2, '2025-06-01', '2025-08-30', 'planificacion', 'media'),
('Sistema de Catalogación', 'Implementación del sistema de catalogación de libros', 3, '2025-05-15', '2025-10-01', 'en_desarrollo', 'alta');

-- Insertar datos en tabla documentos
INSERT INTO documentos (nombre_documento, ruta_archivo, id_tipo_documento, id_proyecto, id_usuario_creador, tamaño_archivo_kb, version, estado_aprobacion, comentarios) VALUES
('Especificación IEEE 830 - Biblioteca Ciudadelista.pdf', '/documentos/proyectos/1/ieee830_v1.pdf', 1, 1, 1, 2048.50, '1.0', 'aprobado', 'Documento base del proyecto'),
('Diagrama Entidad-Relación.png', '/documentos/proyectos/1/der_v1.png', 4, 1, 2, 512.25, '1.0', 'en_revision', 'Diagrama de base de datos'),
('Manual de Usuario.docx', '/documentos/proyectos/1/manual_usuario_v1.docx', 2, 1, 3, 1536.75, '1.0', 'pendiente', 'Manual para usuarios finales'),
('Casos de Uso.pdf', '/documentos/proyectos/2/casos_uso_v1.pdf', 1, 2, 2, 890.30, '1.0', 'aprobado', 'Casos de uso del módulo PQRS'),
('Arquitectura del Sistema.uml', '/documentos/proyectos/3/arquitectura_v1.uml', 5, 3, 3, 345.80, '1.0', 'en_revision', 'Modelo de arquitectura UML');

-- Insertar datos en tabla tipos_pqrs
INSERT INTO tipos_pqrs (nombre_tipo, descripcion_tipo, tiempo_respuesta_dias, prioridad_defecto) VALUES
('Petición', 'Solicitud de información o servicios', 10, 'media'),
('Queja', 'Manifestación de inconformidad sobre un servicio', 8, 'alta'),
('Reclamo', 'Solicitud de solución a un problema específico', 5, 'alta'),
('Sugerencia', 'Propuesta de mejora para el sistema', 15, 'baja'),
('Felicitación', 'Reconocimiento positivo del servicio', 30, 'baja');

-- Insertar datos en tabla pqrs
INSERT INTO pqrs (numero_radicado, id_tipo_pqrs, id_usuario_solicitante, asunto, descripcion, prioridad, estado, id_usuario_asignado, fecha_limite_respuesta) VALUES
('PQRS-2025-001', 2, 4, 'Problema con el sistema de búsqueda', 'El sistema de búsqueda no encuentra libros por autor correctamente', 'alta', 'en_proceso', 1, DATE_ADD(CURRENT_DATE, INTERVAL 8 DAY)),
('PQRS-2025-002', 1, 5, 'Solicitud de nuevos libros técnicos', 'Petición para agregar más libros de inteligencia artificial', 'media', 'recibido', 2, DATE_ADD(CURRENT_DATE, INTERVAL 10 DAY)),
('PQRS-2025-003', 4, 6, 'Sugerencia para mejorar la interfaz', 'La interfaz podría ser más intuitiva para usuarios nuevos', 'baja', 'recibido', NULL, DATE_ADD(CURRENT_DATE, INTERVAL 15 DAY)),
('PQRS-2025-004', 3, 4, 'Reclamo por pérdida de contraseña', 'No puedo recuperar mi contraseña mediante el sistema', 'media', 'solucionado', 3, DATE_ADD(CURRENT_DATE, INTERVAL -2 DAY)),
('PQRS-2025-005', 1, 5, 'Información sobre horarios de atención', 'Solicito información sobre los horarios de la biblioteca', 'baja', 'solucionado', 1, DATE_ADD(CURRENT_DATE, INTERVAL -5 DAY));

-- =====================================================
-- CONSULTAS DE VERIFICACIÓN DEL FUNCIONAMIENTO
-- =====================================================

-- Verificar la estructura de las tablas creadas
SHOW TABLES;

-- Consultar usuarios con sus roles
SELECT u.nombre, u.apellido, u.email, r.nombre_rol 
FROM usuarios u 
INNER JOIN roles_usuario r ON u.id_rol = r.id_rol;

-- Consultar libros con sus autores y categorías
SELECT l.titulo, l.isbn, l.año_publicacion, 
       CONCAT(a.nombre_autor, ' ', a.apellido_autor) AS autor_completo,
       cat.nombre_categoria,
       c.nombre_catalogo
FROM libros l
INNER JOIN libro_autor la ON l.id_libro = la.id_libro
INNER JOIN autores a ON la.id_autor = a.id_autor
INNER JOIN catalogos c ON l.id_catalogo = c.id_catalogo
INNER JOIN categorias_libro cat ON c.id_categoria = cat.id_categoria;

-- Consultar PQRS con información completa
SELECT p.numero_radicado, tp.nombre_tipo, 
       CONCAT(us.nombre, ' ', us.apellido) AS solicitante,
       p.asunto, p.estado, p.prioridad,
       CONCAT(ua.nombre, ' ', ua.apellido) AS asignado
FROM pqrs p
INNER JOIN tipos_pqrs tp ON p.id_tipo_pqrs = tp.id_tipo_pqrs
INNER JOIN usuarios us ON p.id_usuario_solicitante = us.id_usuario
LEFT JOIN usuarios ua ON p.id_usuario_asignado = ua.id_usuario;

-- Consultar documentos por proyecto
SELECT pr.nombre_proyecto, d.nombre_documento, td.nombre_tipo,
       CONCAT(u.nombre, ' ', u.apellido) AS creador,
       d.estado_aprobacion, d.version
FROM documentos d
INNER JOIN proyectos pr ON d.id_proyecto = pr.id_proyecto
INNER JOIN tipos_documento td ON d.id_tipo_documento = td.id_tipo_documento
INNER JOIN usuarios u ON d.id_usuario_creador = u.id_usuario;

-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS PARA OPERACIONES COMUNES
-- =====================================================

-- Procedimiento para registrar un nuevo usuario
DELIMITER $
CREATE PROCEDURE IF NOT EXISTS RegistrarUsuario(
    IN p_nombre VARCHAR(100),
    IN p_apellido VARCHAR(100),
    IN p_email VARCHAR(255),
    IN p_password VARCHAR(255),
    IN p_id_rol INT
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    
    -- Verificar si el email ya existe
    SELECT COUNT(*) INTO v_existe 
    FROM usuarios 
    WHERE email = p_email;
    
    IF v_existe = 0 THEN
        -- Insertar el nuevo usuario
        INSERT INTO usuarios (nombre, apellido, email, password_hash, id_rol)
        VALUES (p_nombre, p_apellido, p_email, SHA2(p_password, 256), p_id_rol);
        
        SELECT 'Usuario registrado exitosamente' AS mensaje;
    ELSE
        SELECT 'El email ya está registrado' AS mensaje;
    END IF;
END$

-- Procedimiento para consultar libros disponibles
CREATE PROCEDURE IF NOT EXISTS ConsultarLibrosDisponibles()
BEGIN
    SELECT l.id_libro, l.titulo, l.isbn,
           CONCAT(a.nombre_autor, ' ', a.apellido_autor) AS autor,
           l.año_publicacion, cat.nombre_categoria
    FROM libros l
    INNER JOIN libro_autor la ON l.id_libro = la.id_libro
    INNER JOIN autores a ON la.id_autor = a.id_autor
    INNER JOIN catalogos c ON l.id_catalogo = c.id_catalogo
    INNER JOIN categorias_libro cat ON c.id_categoria = cat.id_categoria
    WHERE l.disponible = TRUE
    ORDER BY l.titulo;
END$

-- Función para generar número de radicado PQRS
CREATE FUNCTION IF NOT EXISTS GenerarRadicadoPQRS() 
RETURNS VARCHAR(20)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_contador INT;
    DECLARE v_año YEAR;
    DECLARE v_radicado VARCHAR(20);
    
    SET v_año = YEAR(CURRENT_DATE);
    
    -- Obtener el siguiente número correlativo
    SELECT COALESCE(MAX(CAST(SUBSTRING(numero_radicado, -3) AS UNSIGNED)), 0) + 1
    INTO v_contador
    FROM pqrs 
    WHERE YEAR(fecha_creacion) = v_año;
    
    -- Generar el radicado
    SET v_radicado = CONCAT('PQRS-', v_año, '-', LPAD(v_contador, 3, '0'));
    
    RETURN v_radicado;
END$

DELIMITER ;

-- =====================================================
-- TRIGGERS PARA AUDITORÍA Y VALIDACIONES
-- =====================================================

-- Trigger para validar email antes de insertar usuario
DELIMITER $
CREATE TRIGGER IF NOT EXISTS tr_validar_email_usuario
    BEFORE INSERT ON usuarios
    FOR EACH ROW
BEGIN
    -- Validar formato de email
    IF NEW.email NOT REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,} THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Formato de email inválido';
    END IF;
END$

-- Trigger para calcular fecha límite de respuesta PQRS
CREATE TRIGGER IF NOT EXISTS tr_calcular_fecha_limite_pqrs
    BEFORE INSERT ON pqrs
    FOR EACH ROW
BEGIN
    DECLARE v_dias_respuesta INT;
    
    -- Obtener días de respuesta según tipo de PQRS
    SELECT tiempo_respuesta_dias INTO v_dias_respuesta
    FROM tipos_pqrs 
    WHERE id_tipo_pqrs = NEW.id_tipo_pqrs;
    
    -- Calcular fecha límite
    SET NEW.fecha_limite_respuesta = DATE_ADD(CURRENT_DATE, INTERVAL v_dias_respuesta DAY);
    
    -- Generar número de radicado si no se proporciona
    IF NEW.numero_radicado IS NULL OR NEW.numero_radicado = '' THEN
        SET NEW.numero_radicado = GenerarRadicadoPQRS();
    END IF;
END$

DELIMITER ;

-- =====================================================
-- VISTAS PARA CONSULTAS FRECUENTES
-- =====================================================

-- Vista para catálogo completo de libros
CREATE OR REPLACE VIEW vista_catalogo_completo AS
SELECT 
    l.id_libro,
    l.titulo,
    l.isbn,
    l.año_publicacion,
    l.descripcion,
    l.numero_paginas,
    l.editorial,
    GROUP_CONCAT(CONCAT(a.nombre_autor, ' ', a.apellido_autor) SEPARATOR ', ') AS autores,
    cat.nombre_categoria,
    c.nombre_catalogo,
    l.disponible,
    l.fecha_ingreso
FROM libros l
INNER JOIN libro_autor la ON l.id_libro = la.id_libro
INNER JOIN autores a ON la.id_autor = a.id_autor
INNER JOIN catalogos c ON l.id_catalogo = c.id_catalogo
INNER JOIN categorias_libro cat ON c.id_categoria = cat.id_categoria
GROUP BY l.id_libro, l.titulo, l.isbn, l.año_publicacion, l.descripcion, 
         l.numero_paginas, l.editorial, cat.nombre_categoria, 
         c.nombre_catalogo, l.disponible, l.fecha_ingreso;

-- Vista para dashboard de PQRS
CREATE OR REPLACE VIEW vista_dashboard_pqrs AS
SELECT 
    p.id_pqrs,
    p.numero_radicado,
    tp.nombre_tipo,
    CONCAT(us.nombre, ' ', us.apellido) AS solicitante,
    p.asunto,
    p.prioridad,
    p.estado,
    p.fecha_creacion,
    p.fecha_limite_respuesta,
    DATEDIFF(p.fecha_limite_respuesta, CURRENT_DATE) AS dias_restantes,
    CASE 
        WHEN DATEDIFF(p.fecha_limite_respuesta, CURRENT_DATE) < 0 THEN 'VENCIDO'
        WHEN DATEDIFF(p.fecha_limite_respuesta, CURRENT_DATE) <= 2 THEN 'URGENTE'
        WHEN DATEDIFF(p.fecha_limite_respuesta, CURRENT_DATE) <= 5 THEN 'PRÓXIMO_A_VENCER'
        ELSE 'EN_TIEMPO'
    END AS estado_tiempo
FROM pqrs p
INNER JOIN tipos_pqrs tp ON p.id_tipo_pqrs = tp.id_tipo_pqrs
INNER JOIN usuarios us ON p.id_usuario_solicitante = us.id_usuario
WHERE p.activo = TRUE;

-- Vista para estadísticas de proyectos
CREATE OR REPLACE VIEW vista_estadisticas_proyectos AS
SELECT 
    pr.id_proyecto,
    pr.nombre_proyecto,
    pr.estado,
    pr.prioridad,
    CONCAT(u.nombre, ' ', u.apellido) AS responsable,
    COUNT(d.id_documento) AS total_documentos,
    SUM(CASE WHEN d.estado_aprobacion = 'aprobado' THEN 1 ELSE 0 END) AS documentos_aprobados,
    SUM(CASE WHEN d.estado_aprobacion = 'pendiente' THEN 1 ELSE 0 END) AS documentos_pendientes,
    ROUND((SUM(CASE WHEN d.estado_aprobacion = 'aprobado' THEN 1 ELSE 0 END) * 100.0) / COUNT(d.id_documento), 2) AS porcentaje_avance
FROM proyectos pr
INNER JOIN usuarios u ON pr.id_usuario_responsable = u.id_usuario
LEFT JOIN documentos d ON pr.id_proyecto = d.id_proyecto AND d.activo = TRUE
WHERE pr.activo = TRUE
GROUP BY pr.id_proyecto, pr.nombre_proyecto, pr.estado, pr.prioridad, u.nombre, u.apellido;

-- =====================================================
-- ÍNDICES ADICIONALES PARA OPTIMIZACIÓN
-- =====================================================

-- Índice compuesto para búsquedas frecuentes en libros
CREATE INDEX idx_libro_busqueda ON libros (titulo, disponible, año_publicacion);

-- Índice para consultas de PQRS por fechas
CREATE INDEX idx_pqrs_fechas ON pqrs (fecha_creacion, fecha_limite_respuesta, estado);

-- Índice para documentos por estado y proyecto
CREATE INDEX idx_documentos_estado_proyecto ON documentos (estado_aprobacion, id_proyecto, fecha_creacion);

-- =====================================================
-- COMENTARIOS FINALES SOBRE RELACIONES DE LA BASE DE DATOS
-- =====================================================

/*
TIPOS DE RELACIONES EXISTENTES EN LA BASE DE DATOS:

1. RELACIONES UNO A MUCHOS (1:N):
   - roles_usuario (1) → usuarios (N)
     Campo relacionado: usuarios.id_rol → roles_usuario.id_rol
   
   - categorias_libro (1) → catalogos (N)
     Campo relacionado: catalogos.id_categoria → categorias_libro.id_categoria
   
   - catalogos (1) → libros (N)
     Campo relacionado: libros.id_catalogo → catalogos.id_catalogo
   
   - tipos_documento (1) → documentos (N)
     Campo relacionado: documentos.id_tipo_documento → tipos_documento.id_tipo_documento
   
   - usuarios (1) → proyectos (N) [como responsable]
     Campo relacionado: proyectos.id_usuario_responsable → usuarios.id_usuario
   
   - proyectos (1) → documentos (N)
     Campo relacionado: documentos.id_proyecto → proyectos.id_proyecto
   
   - usuarios (1) → documentos (N) [como creador]
     Campo relacionado: documentos.id_usuario_creador → usuarios.id_usuario
   
   - tipos_pqrs (1) → pqrs (N)
     Campo relacionado: pqrs.id_tipo_pqrs → tipos_pqrs.id_tipo_pqrs
   
   - usuarios (1) → pqrs (N) [como solicitante]
     Campo relacionado: pqrs.id_usuario_solicitante → usuarios.id_usuario
   
   - usuarios (1) → pqrs (N) [como asignado]
     Campo relacionado: pqrs.id_usuario_asignado → usuarios.id_usuario

2. RELACIONES MUCHOS A MUCHOS (N:M):
   - libros (N) ↔ autores (M)
     Tabla intermedia: libro_autor
     Campos relacionados: 
     - libro_autor.id_libro → libros.id_libro
     - libro_autor.id_autor → autores.id_autor

3. CARACTERÍSTICAS ESPECIALES:
   - Todas las llaves primarias son AUTO_INCREMENT para garantizar unicidad
   - No se permite eliminación en cascada para mantener integridad referencial
   - Se utilizan índices compuestos para optimizar consultas frecuentes
   - Campos de auditoría (fecha_creacion, fecha_actualizacion) en todas las tablas
   - Soporte completo para caracteres en español con utf8mb4_spanish_ci
   - Zona horaria configurada para Colombia (-05:00)

4. NORMALIZACIÓN:
   - Primera Forma Normal (1FN): Todos los atributos son atómicos
   - Segunda Forma Normal (2FN): Eliminación de dependencias parciales
   - Tercera Forma Normal (3FN): Eliminación de dependencias transitivas
   
   Ejemplo de normalización aplicada:
   - Separación de roles_usuario de usuarios (evita redundancia)
   - Separación de categorias_libro de catalogos y libros
   - Tabla intermedia libro_autor para relación N:M
   - Separación de tipos_documento y tipos_pqrs

5. BUENAS PRÁCTICAS IMPLEMENTADAS:
   - Nomenclatura consistente en español
   - Índices estratégicos para optimización
   - Triggers para validaciones automáticas
   - Procedimientos almacenados para operaciones comunes
   - Vistas para consultas frecuentes
   - Campos de auditoría en todas las tablas
   - Validaciones de integridad referencial
*/