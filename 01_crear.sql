-- ============================================================================
-- BookShelf · 01_crear.sql (DDL)
-- Gestión de biblioteca personal y comunidad de lectura
-- Motor: MariaDB 10.6+ (probado en 10.11 / 11.x) · InnoDB · utf8mb4
-- ----------------------------------------------------------------------------
-- Contenido: CREATE DATABASE + 13 tablas con PK, FK, UNIQUE, NOT NULL y CHECK.
-- Orden de creación: primero las tablas "independientes" y después las que
-- dependen de ellas mediante claves ajenas.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS bookshelf
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE bookshelf;

-- ----------------------------------------------------------------------------
-- 1. USUARIO · persona registrada en la aplicación (cubre "Amigo" del enunciado)
-- ----------------------------------------------------------------------------
CREATE TABLE usuario (
    id_usuario      INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    nombre_usuario  VARCHAR(30)   NOT NULL,
    email           VARCHAR(120)  NOT NULL,
    password_hash   VARCHAR(255)  NOT NULL,          -- nunca la contraseña en claro
    discord         VARCHAR(40)   NULL,
    fecha_registro  DATE          NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT pk_usuario        PRIMARY KEY (id_usuario),
    CONSTRAINT uq_usuario_nombre UNIQUE (nombre_usuario),
    CONSTRAINT uq_usuario_email  UNIQUE (email),
    CONSTRAINT ck_usuario_email  CHECK (email LIKE '%_@_%._%')
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. AUTOR
-- ----------------------------------------------------------------------------
CREATE TABLE autor (
    id_autor      INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    nombre        VARCHAR(100)  NOT NULL,
    nacionalidad  VARCHAR(60)   NULL,
    biografia     TEXT          NULL,                -- biografía breve
    CONSTRAINT pk_autor PRIMARY KEY (id_autor),
    INDEX idx_autor_nombre (nombre)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. GENERO
-- ----------------------------------------------------------------------------
CREATE TABLE genero (
    id_genero  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    nombre     VARCHAR(50)   NOT NULL,
    CONSTRAINT pk_genero        PRIMARY KEY (id_genero),
    CONSTRAINT uq_genero_nombre UNIQUE (nombre)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. LIBRO · la obra (no la copia física). ISBN opcional: alta manual posible.
-- ----------------------------------------------------------------------------
CREATE TABLE libro (
    id_libro         INT UNSIGNED       NOT NULL AUTO_INCREMENT,
    titulo           VARCHAR(200)       NOT NULL,
    isbn             CHAR(13)           NULL,
    editorial        VARCHAR(100)       NULL,
    anio_publicacion SMALLINT           NULL,
    num_paginas      SMALLINT UNSIGNED  NOT NULL,
    CONSTRAINT pk_libro      PRIMARY KEY (id_libro),
    CONSTRAINT uq_libro_isbn UNIQUE (isbn),          -- varios NULL permitidos
    CONSTRAINT ck_libro_isbn CHECK (isbn REGEXP '^[0-9]{13}$'),
    CONSTRAINT ck_libro_anio CHECK (anio_publicacion BETWEEN -3000 AND 2100),
    CONSTRAINT ck_libro_pag  CHECK (num_paginas > 0),
    INDEX idx_libro_titulo (titulo),
    INDEX idx_libro_anio   (anio_publicacion)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. LIBRO_AUTOR · M:N Libro-Autor con atributo propio "rol"
--    La PK incluye el rol: una misma persona puede ser autora y traductora.
-- ----------------------------------------------------------------------------
CREATE TABLE libro_autor (
    id_libro  INT UNSIGNED NOT NULL,
    id_autor  INT UNSIGNED NOT NULL,
    rol       ENUM('autor_principal','coautor','traductor') NOT NULL DEFAULT 'autor_principal',
    CONSTRAINT pk_libro_autor PRIMARY KEY (id_libro, id_autor, rol),
    CONSTRAINT fk_la_libro FOREIGN KEY (id_libro) REFERENCES libro (id_libro)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_la_autor FOREIGN KEY (id_autor) REFERENCES autor (id_autor)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_la_autor (id_autor)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. LIBRO_GENERO · M:N Libro-Genero
-- ----------------------------------------------------------------------------
CREATE TABLE libro_genero (
    id_libro   INT UNSIGNED NOT NULL,
    id_genero  INT UNSIGNED NOT NULL,
    CONSTRAINT pk_libro_genero PRIMARY KEY (id_libro, id_genero),
    CONSTRAINT fk_lg_libro  FOREIGN KEY (id_libro)  REFERENCES libro (id_libro)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_lg_genero FOREIGN KEY (id_genero) REFERENCES genero (id_genero)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_lg_genero (id_genero)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. EJEMPLAR · copia (física o digital) de un libro que posee un usuario.
--    "Física/digital" se deduce de formato (ebook/audiolibro = digital).
-- ----------------------------------------------------------------------------
CREATE TABLE ejemplar (
    id_ejemplar         INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    id_libro            INT UNSIGNED  NOT NULL,
    id_usuario          INT UNSIGNED  NOT NULL,       -- propietario
    formato             ENUM('tapa_dura','tapa_blanda','bolsillo','ebook','audiolibro') NOT NULL,
    origen              ENUM('comprado','prestado','regalado') NOT NULL DEFAULT 'comprado',
    estado_conservacion ENUM('nuevo','bueno','aceptable','deteriorado') NOT NULL DEFAULT 'nuevo',
    fecha_adquisicion   DATE          NOT NULL,
    precio              DECIMAL(8,2)  NULL,           -- NULL si fue regalo o préstamo
    CONSTRAINT pk_ejemplar PRIMARY KEY (id_ejemplar),
    CONSTRAINT fk_ej_libro   FOREIGN KEY (id_libro)   REFERENCES libro (id_libro)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ej_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
        ON DELETE CASCADE  ON UPDATE CASCADE,
    CONSTRAINT ck_ej_precio CHECK (precio IS NULL OR precio >= 0),
    INDEX idx_ej_usuario (id_usuario),
    INDEX idx_ej_libro   (id_libro),
    INDEX idx_ej_fecha   (fecha_adquisicion)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 8. LECTURA · M:N Usuario-Ejemplar con atributos propios.
--    La puntuación vive SOLO aquí (la reseña la obtiene por su lectura).
--    Un ejemplar puede leerse varias veces (relecturas) o por un amigo
--    al que se le ha prestado, por eso hay PK propia y no (usuario, ejemplar).
-- ----------------------------------------------------------------------------
CREATE TABLE lectura (
    id_lectura      INT UNSIGNED       NOT NULL AUTO_INCREMENT,
    id_usuario      INT UNSIGNED       NOT NULL,      -- lector
    id_ejemplar     INT UNSIGNED       NOT NULL,
    estado          ENUM('pendiente','leyendo','terminada','dejada') NOT NULL DEFAULT 'pendiente',
    fecha_inicio    DATE               NULL,
    fecha_fin       DATE               NULL,
    paginas_leidas  SMALLINT UNSIGNED  NOT NULL DEFAULT 0,
    puntuacion      TINYINT UNSIGNED   NULL,
    CONSTRAINT pk_lectura PRIMARY KEY (id_lectura),
    CONSTRAINT fk_lec_usuario  FOREIGN KEY (id_usuario)  REFERENCES usuario (id_usuario)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_lec_ejemplar FOREIGN KEY (id_ejemplar) REFERENCES ejemplar (id_ejemplar)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_lec_puntuacion CHECK (puntuacion BETWEEN 1 AND 5),
    CONSTRAINT ck_lec_fechas     CHECK (fecha_fin IS NULL OR (fecha_inicio IS NOT NULL AND fecha_fin >= fecha_inicio)),
    CONSTRAINT ck_lec_pendiente  CHECK (estado <> 'pendiente' OR paginas_leidas = 0),
    CONSTRAINT ck_lec_leyendo    CHECK (estado <> 'leyendo'   OR fecha_inicio IS NOT NULL),
    CONSTRAINT ck_lec_terminada  CHECK (estado <> 'terminada' OR
                                        (fecha_inicio IS NOT NULL AND fecha_fin IS NOT NULL AND puntuacion IS NOT NULL)),
    INDEX idx_lec_usuario_estado (id_usuario, estado),
    INDEX idx_lec_ejemplar       (id_ejemplar),
    INDEX idx_lec_fin            (fecha_fin)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 9. RESENA · texto asociado a una lectura (como máximo una por lectura)
--    (se evita la "ñ" en identificadores para no depender de la codificación)
-- ----------------------------------------------------------------------------
CREATE TABLE resena (
    id_resena          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    id_lectura         INT UNSIGNED  NOT NULL,
    titulo             VARCHAR(120)  NULL,
    texto              TEXT          NOT NULL,
    fecha_publicacion  DATE          NOT NULL DEFAULT (CURRENT_DATE),
    publica            BOOLEAN       NOT NULL DEFAULT TRUE,   -- visible para amigos
    CONSTRAINT pk_resena PRIMARY KEY (id_resena),
    CONSTRAINT uq_resena_lectura UNIQUE (id_lectura),
    CONSTRAINT fk_res_lectura FOREIGN KEY (id_lectura) REFERENCES lectura (id_lectura)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 10. RETO · reto de lectura (p. ej. "12 libros en 2026")
-- ----------------------------------------------------------------------------
CREATE TABLE reto (
    id_reto         INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(100)  NOT NULL,
    descripcion     VARCHAR(255)  NULL,
    tipo_objetivo   ENUM('libros','paginas') NOT NULL DEFAULT 'libros',
    objetivo        INT UNSIGNED  NOT NULL,
    fecha_inicio    DATE          NOT NULL,
    fecha_fin       DATE          NOT NULL,
    id_creador      INT UNSIGNED  NOT NULL,
    CONSTRAINT pk_reto PRIMARY KEY (id_reto),
    CONSTRAINT fk_reto_creador FOREIGN KEY (id_creador) REFERENCES usuario (id_usuario)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_reto_objetivo CHECK (objetivo > 0),
    CONSTRAINT ck_reto_fechas   CHECK (fecha_fin >= fecha_inicio),
    INDEX idx_reto_fechas (fecha_inicio, fecha_fin)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 11. USUARIO_RETO · M:N Usuario-Reto con atributos propios.
--     El progreso NO se guarda: se calcula a partir de LECTURA (evita
--     dependencias derivadas y datos desincronizados).
-- ----------------------------------------------------------------------------
CREATE TABLE usuario_reto (
    id_usuario         INT UNSIGNED  NOT NULL,
    id_reto            INT UNSIGNED  NOT NULL,
    fecha_union        DATE          NOT NULL DEFAULT (CURRENT_DATE),
    objetivo_personal  INT UNSIGNED  NULL,          -- NULL = usa el objetivo del reto
    CONSTRAINT pk_usuario_reto PRIMARY KEY (id_usuario, id_reto),
    CONSTRAINT fk_ur_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ur_reto    FOREIGN KEY (id_reto)    REFERENCES reto (id_reto)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_ur_objetivo CHECK (objetivo_personal IS NULL OR objetivo_personal > 0),
    INDEX idx_ur_reto (id_reto)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 12. AMISTAD · M:N reflexiva Usuario-Usuario con estado y fecha.
--     Un único registro por solicitud (solicitante -> destinatario).
-- ----------------------------------------------------------------------------
CREATE TABLE amistad (
    id_solicitante     INT UNSIGNED  NOT NULL,
    id_destinatario    INT UNSIGNED  NOT NULL,
    estado             ENUM('pendiente','aceptada','rechazada') NOT NULL DEFAULT 'pendiente',
    fecha_solicitud    DATE          NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT pk_amistad PRIMARY KEY (id_solicitante, id_destinatario),
    -- ON UPDATE RESTRICT: MariaDB no permite CHECK sobre columnas de una FK con
    -- ON UPDATE CASCADE (error 1901). Los id_usuario no cambian nunca, así que no afecta.
    CONSTRAINT fk_am_solicitante  FOREIGN KEY (id_solicitante)  REFERENCES usuario (id_usuario)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT fk_am_destinatario FOREIGN KEY (id_destinatario) REFERENCES usuario (id_usuario)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT ck_am_distintos CHECK (id_solicitante <> id_destinatario),
    INDEX idx_am_destinatario (id_destinatario)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 13. WISHLIST · M:N Usuario-Libro (libros que se quieren leer/comprar)
-- ----------------------------------------------------------------------------
CREATE TABLE wishlist (
    id_usuario  INT UNSIGNED      NOT NULL,
    id_libro    INT UNSIGNED      NOT NULL,
    fecha_alta  DATE              NOT NULL DEFAULT (CURRENT_DATE),
    prioridad   TINYINT UNSIGNED  NOT NULL DEFAULT 2,     -- 1 alta · 2 media · 3 baja
    CONSTRAINT pk_wishlist PRIMARY KEY (id_usuario, id_libro),
    CONSTRAINT fk_wl_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_wl_libro   FOREIGN KEY (id_libro)   REFERENCES libro (id_libro)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_wl_prioridad CHECK (prioridad BETWEEN 1 AND 3),
    INDEX idx_wl_libro (id_libro)
) ENGINE=InnoDB;
