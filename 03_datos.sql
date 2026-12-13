-- ============================================================================
-- BookShelf · 03_datos.sql
-- Datos de prueba coherentes. "Hoy" en el escenario = diciembre de 2026.
-- Los ISBN son de ejemplo (formato válido de 13 dígitos, no reales).
-- Las contraseñas son un hash de ejemplo, no un acceso real.
-- Volumen: 10 usuarios · 14 autores · 11 géneros · 16 libros · 22 ejemplares
--          27 lecturas · 13 reseñas · 10 retos (+ tablas intermedias)
-- ============================================================================

USE bookshelf;
SET NAMES utf8mb4;

-- ---------------------------------------------------------------- USUARIO (10)
INSERT INTO usuario (id_usuario, nombre_usuario, email, password_hash, discord, fecha_registro) VALUES
 (1,  'lucia_lee',    'lucia@bookshelf.test',   '$2y$10$EJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOha', 'lucia#1001',  '2023-01-10'),
 (2,  'carlos_r',     'carlos@bookshelf.test',  '$2y$10$EJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOha', 'carlosr#2002', '2023-02-03'),
 (3,  'marta_libros', 'marta@bookshelf.test',   '$2y$10$EJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOha', NULL,          '2023-03-21'),
 (4,  'javi_sci',     'javi@bookshelf.test',    '$2y$10$EJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOha', 'javisci#3003', '2023-05-14'),
 (5,  'elena_p',      'elena@bookshelf.test',   '$2y$10$EJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOha', 'elenap#4004',  '2023-09-02'),
 (6,  'pablo_m',      'pablo@bookshelf.test',   '$2y$10$EJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOha', NULL,          '2024-01-18'),
 (7,  'sofia_n',      'sofia@bookshelf.test',   '$2y$10$EJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOha', 'sofian#5005',  '2024-06-30'),
 (8,  'dani_g',       'dani@bookshelf.test',    '$2y$10$EJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOha', NULL,          '2024-10-11'),
 (9,  'nuria_t',      'nuria@bookshelf.test',   '$2y$10$EJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOha', 'nuriat#6006',  '2025-02-25'),
 (10, 'alex_v',       'alex@bookshelf.test',    '$2y$10$EJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOhashEJEMPLOha', 'alexv#7007',   '2025-11-08');

-- ------------------------------------------------------------------ AUTOR (14)
INSERT INTO autor (id_autor, nombre, nacionalidad, biografia) VALUES
 (1,  'Gabriel García Márquez',  'Colombia',      'Novelista y periodista, Premio Nobel de Literatura en 1982 y figura del realismo mágico.'),
 (2,  'Isabel Allende',          'Chile',         'Escritora chilena, una de las autoras en español más leídas del mundo.'),
 (3,  'George Orwell',           'Reino Unido',   'Novelista y ensayista británico, conocido por sus obras sobre el totalitarismo.'),
 (4,  'Brandon Sanderson',       'Estados Unidos','Autor de fantasía épica, creador del universo compartido del Cosmere.'),
 (5,  'J. R. R. Tolkien',        'Reino Unido',   'Filólogo y escritor, padre de la fantasía épica moderna.'),
 (6,  'Isaac Asimov',            'Estados Unidos','Escritor y divulgador científico, referente de la ciencia ficción clásica.'),
 (7,  'Carlos Ruiz Zafón',       'España',        'Novelista barcelonés, autor del ciclo El Cementerio de los Libros Olvidados.'),
 (8,  'Yuval Noah Harari',       'Israel',        'Historiador y divulgador, autor de ensayos sobre la historia de la humanidad.'),
 (9,  'Arturo Pérez-Reverte',    'España',        'Novelista y periodista, autor de novela histórica y de aventuras.'),
 (10, 'Ursula K. Le Guin',       'Estados Unidos','Autora de ciencia ficción y fantasía con una fuerte componente social y filosófica.'),
 (11, 'Terry Pratchett',         'Reino Unido',   'Autor británico de fantasía humorística, creador del Mundodisco.'),
 (12, 'Neil Gaiman',             'Reino Unido',   'Escritor de novela, cómic y guion, autor de fantasía contemporánea.'),
 (13, 'Frank Herbert',           'Estados Unidos','Escritor de ciencia ficción, autor del ciclo de Dune.'),
 (14, 'Domingo Santos',          'España',        'Escritor y traductor de ciencia ficción, figura clave del género en España.');

-- ---------------------------------------------------------------- GENERO (11)
INSERT INTO genero (id_genero, nombre) VALUES
 (1, 'Novela'), (2, 'Ensayo'), (3, 'Fantasía'), (4, 'Ciencia ficción'),
 (5, 'Historia'), (6, 'Distopía'), (7, 'Realismo mágico'), (8, 'Misterio'),
 (9, 'Aventuras'), (10, 'Humor'), (11, 'Divulgación');

-- ----------------------------------------------------------------- LIBRO (16)
-- El libro 12 se registra "manualmente" (sin ISBN).
INSERT INTO libro (id_libro, titulo, isbn, editorial, anio_publicacion, num_paginas) VALUES
 (1,  'Cien años de soledad',                           '9780000000011', 'Debolsillo',        1967, 471),
 (2,  'La casa de los espíritus',                       '9780000000028', 'Plaza & Janés',     1982, 433),
 (3,  '1984',                                           '9780000000035', 'Debolsillo',        1949, 352),
 (4,  'Rebelión en la granja',                          '9780000000042', 'Debolsillo',        1945, 144),
 (5,  'El camino de los reyes',                         '9780000000059', 'Nova',              2010, 1260),
 (6,  'El hobbit',                                      '9780000000066', 'Minotauro',         1937, 310),
 (7,  'El Señor de los Anillos: La Comunidad del Anillo','9780000000073','Minotauro',         1954, 576),
 (8,  'Fundación',                                      '9780000000080', 'Debolsillo',        1951, 255),
 (9,  'Yo, robot',                                      '9780000000097', 'Edhasa',            1950, 253),
 (10, 'La sombra del viento',                           '9780000000103', 'Planeta',           2001, 487),
 (11, 'Sapiens: de animales a dioses',                  '9780000000110', 'Debate',            2011, 498),
 (12, 'El capitán Alatriste',                           NULL,            'Alfaguara',         1996, 256),
 (13, 'La mano izquierda de la oscuridad',              '9780000000134', 'Minotauro',         1969, 304),
 (14, 'Buenos presagios',                               '9780000000141', 'Debolsillo',        1990, 400),
 (15, 'Dune',                                           '9780000000158', 'Debolsillo',        1965, 704),
 (16, 'Homo Deus',                                      '9780000000165', 'Debate',            2015, 496);

-- ---------------------------------------------------------------- LIBRO_AUTOR
INSERT INTO libro_autor (id_libro, id_autor, rol) VALUES
 (1,1,'autor_principal'),  (2,2,'autor_principal'),  (3,3,'autor_principal'),
 (4,3,'autor_principal'),  (5,4,'autor_principal'),  (6,5,'autor_principal'),
 (7,5,'autor_principal'),  (8,6,'autor_principal'),  (9,6,'autor_principal'),
 (10,7,'autor_principal'), (11,8,'autor_principal'), (12,9,'autor_principal'),
 (13,10,'autor_principal'),(14,11,'autor_principal'),(14,12,'coautor'),
 (15,13,'autor_principal'),(15,14,'traductor'),      (16,8,'autor_principal');

-- --------------------------------------------------------------- LIBRO_GENERO
INSERT INTO libro_genero (id_libro, id_genero) VALUES
 (1,1),(1,7),   (2,1),(2,7),   (3,4),(3,6),   (4,1),(4,6),
 (5,3),         (6,3),(6,9),   (7,3),(7,9),   (8,4),
 (9,4),         (10,1),(10,8), (11,2),(11,5),(11,11),
 (12,1),(12,5),(12,9),         (13,4),
 (14,3),(14,10),               (15,4),
 (16,2),(16,11);

-- ------------------------------------------------------------- EJEMPLAR (22)
INSERT INTO ejemplar (id_ejemplar, id_libro, id_usuario, formato, origen, estado_conservacion, fecha_adquisicion, precio) VALUES
 (1,  1,  1,  'tapa_blanda', 'comprado', 'bueno',     '2023-03-15', 12.95),
 (2,  3,  1,  'bolsillo',    'comprado', 'bueno',     '2023-06-20',  8.50),
 (3,  5,  1,  'ebook',       'comprado', 'nuevo',     '2024-01-10',  9.99),
 (4,  8,  1,  'tapa_dura',   'regalado', 'bueno',     '2022-12-25',  NULL),
 (5,  6,  2,  'tapa_dura',   'comprado', 'nuevo',     '2024-05-02', 18.90),
 (6,  7,  2,  'tapa_blanda', 'comprado', 'bueno',     '2024-05-02', 16.00),
 (7,  15, 2,  'ebook',       'comprado', 'nuevo',     '2025-02-14',  7.99),
 (8,  2,  3,  'bolsillo',    'comprado', 'aceptable', '2023-09-09',  9.50),
 (9,  10, 3,  'tapa_blanda', 'regalado', 'bueno',     '2024-07-01',  NULL),
 (10, 11, 3,  'tapa_blanda', 'comprado', 'nuevo',     '2025-03-03', 21.00),
 (11, 3,  4,  'ebook',       'comprado', 'nuevo',     '2025-01-20',  4.99),
 (12, 13, 4,  'bolsillo',    'comprado', 'bueno',     '2023-11-11',  9.00),
 (13, 14, 4,  'tapa_blanda', 'prestado', 'bueno',     '2025-04-04',  NULL),
 (14, 4,  5,  'bolsillo',    'comprado', 'aceptable', '2022-08-15',  5.00),
 (15, 12, 5,  'tapa_blanda', 'comprado', 'bueno',     '2024-02-28', 10.50),
 (16, 9,  5,  'ebook',       'comprado', 'nuevo',     '2025-06-06',  5.99),
 (17, 16, 6,  'tapa_dura',   'comprado', 'nuevo',     '2025-09-12', 22.50),
 (18, 11, 6,  'audiolibro',  'comprado', 'nuevo',     '2025-10-01', 14.99),
 (19, 1,  7,  'ebook',       'regalado', 'nuevo',     '2026-01-05',  NULL),
 (20, 5,  8,  'tapa_dura',   'comprado', 'nuevo',     '2024-11-23', 25.00),
 (21, 8,  9,  'bolsillo',    'comprado', 'bueno',     '2023-04-10',  8.00),
 (22, 10, 10, 'ebook',       'comprado', 'nuevo',     '2026-03-18',  6.99);

-- -------------------------------------------------------------- LECTURA (27)
-- Estados: 19 terminadas · 5 leyendo · 1 dejada · 2 pendientes
-- La lectura 11 es de marta (u3) sobre el ejemplar 6 de carlos (u2): préstamo.
INSERT INTO lectura (id_lectura, id_usuario, id_ejemplar, estado, fecha_inicio, fecha_fin, paginas_leidas, puntuacion) VALUES
 (1,  1, 1,  'terminada', '2023-04-01', '2023-05-10', 471, 5),
 (2,  1, 2,  'terminada', '2023-07-01', '2023-07-20', 352, 5),
 (3,  1, 3,  'leyendo',   '2026-11-01', NULL,         420, NULL),
 (4,  1, 4,  'pendiente', NULL,         NULL,           0, NULL),
 (5,  2, 5,  'terminada', '2024-06-01', '2024-06-15', 310, 5),
 (6,  2, 6,  'terminada', '2024-06-16', '2024-08-01', 576, 4),
 (7,  2, 7,  'leyendo',   '2026-12-01', NULL,         300, NULL),
 (8,  3, 8,  'terminada', '2023-10-01', '2023-11-02', 433, 4),
 (9,  3, 9,  'terminada', '2024-08-01', '2024-08-20', 487, 5),
 (10, 3, 10, 'leyendo',   '2026-11-20', NULL,         200, NULL),
 (11, 3, 6,  'terminada', '2025-01-05', '2025-02-20', 576, 3),
 (12, 4, 11, 'terminada', '2025-02-01', '2025-02-25', 352, 4),
 (13, 4, 12, 'terminada', '2024-01-10', '2024-02-01', 304, 4),
 (14, 4, 13, 'dejada',    '2025-05-01', '2025-05-20', 120, NULL),
 (15, 5, 14, 'terminada', '2022-09-01', '2022-09-10', 144, 3),
 (16, 5, 15, 'terminada', '2024-03-01', '2024-03-20', 256, 4),
 (17, 5, 16, 'leyendo',   '2026-12-05', NULL,         100, NULL),
 (18, 6, 17, 'terminada', '2025-10-01', '2025-11-15', 496, 4),
 (19, 6, 18, 'terminada', '2025-10-05', '2025-12-01', 498, 5),
 (20, 7, 19, 'terminada', '2026-01-10', '2026-02-28', 471, 5),
 (21, 8, 20, 'pendiente', NULL,         NULL,           0, NULL),
 (22, 9, 21, 'terminada', '2026-03-01', '2026-03-30', 255, 4),
 (23, 10,22, 'leyendo',   '2026-12-10', NULL,         150, NULL),
 -- Relecturas de 2026 (un mismo ejemplar puede leerse varias veces)
 (24, 1, 2,  'terminada', '2026-02-01', '2026-02-15', 352, 5),
 (25, 2, 5,  'terminada', '2026-03-01', '2026-03-12', 310, 5),
 (26, 3, 8,  'terminada', '2026-04-01', '2026-04-25', 433, 4),
 (27, 1, 1,  'terminada', '2026-05-01', '2026-05-30', 471, 5);

-- --------------------------------------------------------------- RESENA (13)
INSERT INTO resena (id_resena, id_lectura, titulo, texto, fecha_publicacion, publica) VALUES
 (1,  1,  'Una obra maestra',            'Me costó entrar con tantos Buendía, pero el final me dejó sin palabras. Imprescindible.', '2023-05-12', TRUE),
 (2,  2,  'Inquietante y vigente',       'Se lee en un suspiro y da bastante miedo lo actual que resulta.',                          '2023-07-22', TRUE),
 (3,  5,  'Perfecto para empezar',       'Aventura, humor y ritmo. Lo he releído con el mismo gusto que la primera vez.',            '2024-06-16', TRUE),
 (4,  6,  'Más lento pero épico',        'El mundo está construido con muchísimo cariño, aunque la mitad se hace pesada.',           '2024-08-03', TRUE),
 (5,  8,  'Saga familiar muy humana',    'Personajes femeninos potentes y una historia que mezcla política y emoción.',              '2023-11-03', TRUE),
 (6,  9,  'Barcelona y libros',          'Un misterio con atmósfera de sobra. Lo recomendaré a todo el mundo.',                      '2024-08-21', TRUE),
 (7,  11, 'Bien, pero esperaba más',     'La segunda lectura (en préstamo) me ha parecido más irregular de lo recordado.',           '2025-02-22', FALSE),
 (8,  12, 'Clásico imprescindible',      'Ideal para entender por qué la distopía sigue siendo un género vivo.',                     '2025-02-26', TRUE),
 (9,  13, 'Ciencia ficción con cabeza',  'Reflexiona sobre género e identidad sin perder el ritmo de la aventura.',                   '2024-02-02', TRUE),
 (10, 15, 'Corto y directo',             'Una fábula afilada. Le quito puntos por lo previsible del final.',                         '2022-09-11', TRUE),
 (11, 18, 'Provocador',                  'Plantea escenarios interesantes aunque algunos argumentos me parecen discutibles.',        '2025-11-16', TRUE),
 (12, 19, 'Cambia tu forma de ver todo', 'Ameno, bien documentado y lleno de datos curiosos. De los mejores ensayos que he leído.', '2025-12-02', TRUE),
 (13, 20, 'Mejor lectura del año',        'Regalo de Reyes y mejor lectura del año hasta ahora.',                                    '2026-03-01', TRUE);

-- ---------------------------------------------------------------- RETO (10)
-- Retos activos a fecha 2026-12-13: 1, 2, 6, 7, 9 y 10.
INSERT INTO reto (id_reto, nombre, descripcion, tipo_objetivo, objetivo, fecha_inicio, fecha_fin, id_creador) VALUES
 (1,  '12 libros en 2026',            'Un libro al mes durante todo 2026',          'libros',  12,   '2026-01-01', '2026-12-31', 1),
 (2,  'Maratón de 5.000 páginas',     'Leer 5.000 páginas a lo largo de 2026',       'paginas', 5000, '2026-01-01', '2026-12-31', 2),
 (3,  'Clásicos del siglo XX',        'Cinco clásicos publicados antes de 2000',     'libros',  5,    '2026-01-01', '2026-06-30', 3),
 (4,  'Lecturas de verano 2025',      'Seis libros entre junio y septiembre',        'libros',  6,    '2025-06-21', '2025-09-22', 4),
 (5,  '20 libros en 2025',            'El reto grande del año anterior',             'libros',  20,   '2025-01-01', '2025-12-31', 1),
 (6,  'Reto fantasía 2026',           'Cuatro libros de fantasía en 2026',           'libros',  4,    '2026-03-01', '2026-12-31', 2),
 (7,  'Navidad lectora',              'Dos libros entre diciembre y Reyes',          'libros',  2,    '2026-12-01', '2027-01-06', 5),
 (8,  '10 libros en 2024',            'Reto anual de 2024',                          'libros',  10,   '2024-01-01', '2024-12-31', 5),
 (9,  'Ciencia ficción en 2026',      'Seis libros de ciencia ficción',              'libros',  6,    '2026-01-01', '2026-12-31', 4),
 (10, 'Un libro al mes 2026',         'Constancia lectora: uno al mes',              'libros',  12,   '2026-01-01', '2026-12-31', 6);

-- -------------------------------------------------------------- USUARIO_RETO
INSERT INTO usuario_reto (id_usuario, id_reto, fecha_union, objetivo_personal) VALUES
 (1, 1,  '2026-01-02', NULL), (2, 1,  '2026-01-05', 8),    (3, 1,  '2026-01-07', NULL),
 (1, 2,  '2026-01-03', NULL), (2, 2,  '2026-01-01', NULL),
 (3, 3,  '2026-01-10', NULL), (4, 3,  '2026-01-12', 3),
 (4, 4,  '2025-06-21', NULL), (5, 4,  '2025-06-25', NULL),
 (1, 5,  '2025-01-02', NULL), (5, 5,  '2025-01-15', 12),
 (2, 6,  '2026-03-01', NULL), (1, 6,  '2026-03-05', NULL),
 (5, 7,  '2026-12-01', NULL), (1, 7,  '2026-12-03', NULL), (6, 7, '2026-12-04', NULL),
 (5, 8,  '2024-01-02', NULL),
 (4, 9,  '2026-01-04', NULL), (9, 9,  '2026-02-02', 3),
 (6, 10, '2026-01-06', NULL), (7, 10, '2026-01-08', 6);

-- ----------------------------------------------------------------- AMISTAD
INSERT INTO amistad (id_solicitante, id_destinatario, estado, fecha_solicitud) VALUES
 (1, 2,  'aceptada',  '2023-02-10'),
 (1, 3,  'aceptada',  '2023-03-25'),
 (2, 3,  'aceptada',  '2023-04-02'),
 (3, 4,  'aceptada',  '2023-06-01'),
 (4, 5,  'aceptada',  '2023-09-10'),
 (5, 6,  'aceptada',  '2024-02-01'),
 (6, 7,  'aceptada',  '2024-07-15'),
 (7, 8,  'pendiente', '2026-12-05'),
 (8, 9,  'aceptada',  '2025-03-01'),
 (9, 10, 'aceptada',  '2025-11-20'),
 (1, 10, 'rechazada', '2025-11-12');

-- ---------------------------------------------------------------- WISHLIST
INSERT INTO wishlist (id_usuario, id_libro, fecha_alta, prioridad) VALUES
 (1, 15, '2026-05-01', 1), (1, 13, '2026-06-12', 2),
 (2, 8,  '2025-09-30', 2), (3, 14, '2026-02-14', 1),
 (4, 15, '2025-12-20', 1), (5, 1,  '2024-10-05', 3),
 (6, 5,  '2026-04-18', 2), (7, 3,  '2026-07-07', 2),
 (8, 12, '2026-08-01', 3), (9, 6,  '2026-09-10', 1),
 (10, 2, '2026-10-22', 2);
