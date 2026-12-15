-- ============================================================================
-- BookShelf · 02_usuarios.sql (DCL)
-- Usuario de aplicación con permisos limitados EXCLUSIVAMENTE a la base
-- de datos "bookshelf". Es el usuario "enlace" con la aplicación y el único
-- que se usará para entrar en phpMyAdmin.
-- ----------------------------------------------------------------------------
-- Permisos concedidos : SELECT, INSERT, UPDATE, DELETE sobre bookshelf.*
-- Permisos NO concedidos: CREATE, DROP, ALTER, INDEX, GRANT OPTION,
--                         SHOW DATABASES, ni nada sobre otras bases
--                         (mysql, sys, performance_schema...).
-- ----------------------------------------------------------------------------
-- IMPORTANTE: la contraseña de este fichero es un MARCADOR. El repositorio es
-- público, así que la contraseña real de la entrega no debe subirse a GitHub.
-- ============================================================================

CREATE USER IF NOT EXISTS 'bookshelf-user'@'%'
    IDENTIFIED BY 'CambiaEstaClave_2026!';

GRANT SELECT, INSERT, UPDATE, DELETE
    ON bookshelf.*
    TO 'bookshelf-user'@'%';

FLUSH PRIVILEGES;

-- Comprobación (ejecutar como root):
--   SHOW GRANTS FOR 'bookshelf_app'@'%';
-- Resultado esperado:
--   GRANT USAGE ON *.* TO `bookshelf_app`@`%` IDENTIFIED BY PASSWORD '...'
--   GRANT SELECT, INSERT, UPDATE, DELETE ON `bookshelf`.* TO `bookshelf_app`@`%`
