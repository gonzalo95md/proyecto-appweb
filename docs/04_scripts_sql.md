# 04 · Scripts SQL

> **Apartado del trabajo escrito:** 4 · **Carpeta:** [`sql/`](../sql/)
> Los tres scripts se han probado en **MariaDB 10.11** sobre una instalación limpia, ejecutándolos en orden.

| Script | Tipo | Qué hace |
|--------|------|----------|
| [`01_crear.sql`](../sql/01_crear.sql) | DDL | Crea la base `bookshelf` y las 13 tablas con sus restricciones. |
| [`02_usuarios.sql`](../sql/02_usuarios.sql) | DCL | Crea el usuario `bookshelf_app` con permisos limitados a `bookshelf`. |
| [`03_datos.sql`](../sql/03_datos.sql) | DML | Inserta los datos de prueba. |

El prefijo numérico no es decorativo: la imagen oficial de MariaDB ejecuta los `.sql` de `/docker-entrypoint-initdb.d/` **por orden alfabético**, y cada script depende del anterior (no se pueden dar permisos sobre tablas inexistentes ni insertar en ellas).

## 1. `01_crear.sql`

**Decisiones principales**

- **Motor InnoDB**: obligatorio para claves ajenas y transacciones (el alta de un pedido/lectura tocará varias tablas).
- **`utf8mb4` / `utf8mb4_unicode_ci`**: acentos, ñ y emojis correctos.
- **Una PK propia por tabla** (`BIGINT UNSIGNED AUTO_INCREMENT`), también en las tablas de relación. En estas, la pareja de FK es `UNIQUE` para impedir duplicados.
- **Restricciones con nombre** (`pk_`, `fk_`, `uq_`, `ck_`): los mensajes de error indican qué regla se ha violado.
- **`CHECK`** para las reglas de negocio que dependen de una sola fila (RN-01…RN-09, ver [01](01_requisitos.md)).
- **Índices** adicionales solo donde las consultas lo necesitan: búsqueda por título/autor/año, `lectura(id_usuario, estado)` para filtrar la librería, `lectura(fecha_fin)` para estadísticas.
- **Valores por defecto** con `DEFAULT (CURRENT_DATE)` (sintaxis MariaDB ≥ 10.2).

**Fragmento representativo** (tabla `lectura`, la más rica en reglas):

```sql
CREATE TABLE lectura (
    id_lectura      INT UNSIGNED       NOT NULL AUTO_INCREMENT,
    id_usuario      INT UNSIGNED       NOT NULL,
    id_ejemplar     INT UNSIGNED       NOT NULL,
    estado          ENUM('pendiente','leyendo','terminada','dejada') NOT NULL DEFAULT 'pendiente',
    fecha_inicio    DATE               NULL,
    fecha_fin       DATE               NULL,
    paginas_leidas  SMALLINT UNSIGNED  NOT NULL DEFAULT 0,
    puntuacion      TINYINT UNSIGNED   NULL,
    CONSTRAINT pk_lectura PRIMARY KEY (id_lectura),
    CONSTRAINT ck_lec_puntuacion CHECK (puntuacion BETWEEN 1 AND 5),
    CONSTRAINT ck_lec_terminada  CHECK (estado <> 'terminada' OR
        (fecha_inicio IS NOT NULL AND fecha_fin IS NOT NULL AND puntuacion IS NOT NULL)),
    -- ... FK, resto de CHECK e índices en el script
);
```

**Incidencia resuelta:** MariaDB rechazó `CHECK (id_solicitante <> id_destinatario)` en `amistad` (error 1901) porque esas columnas tenían `ON UPDATE CASCADE`. Se cambió a `ON UPDATE RESTRICT`, sin efecto real, ya que los identificadores no se modifican.

## 2. `02_usuarios.sql`

```sql
CREATE USER IF NOT EXISTS 'bookshelf_app'@'%' IDENTIFIED BY '<contraseña>';
GRANT SELECT, INSERT, UPDATE, DELETE ON bookshelf.* TO 'bookshelf_app'@'%';
FLUSH PRIVILEGES;
```

### ¿Por qué esos permisos y no otros?

| Permiso | ¿Concedido? | Justificación |
|---------|:-----------:|---------------|
| `SELECT`, `INSERT`, `UPDATE`, `DELETE` | Sí | Es todo lo que necesita una aplicación para operar con los datos (principio de **mínimo privilegio**). |
| `CREATE`, `DROP`, `ALTER`, `INDEX` | No | Cambiar la estructura es tarea de quien despliega, no de la app. Una inyección SQL no podrá borrar tablas. |
| `GRANT OPTION` | No | El usuario no puede dar permisos a otros. |
| `SHOW DATABASES` | No | No debe ver otras bases del servidor. |
| Acceso a `mysql.*`, `sys.*`, `performance_schema.*` | No | Contienen cuentas y datos internos del sistema. |
| `ON *.*` | No | Los permisos se limitan a `bookshelf.*`. |

### Comprobaciones realizadas

| Prueba (como `bookshelf_app`) | Resultado |
|-------------------------------|-----------|
| `SELECT COUNT(*) FROM bookshelf.libro` | ✅ Funciona |
| `DROP TABLE bookshelf.wishlist` | ❌ `ERROR 1142: DROP command denied` |
| `CREATE DATABASE x` | ❌ `ERROR 1044: Access denied for user ... to database 'x'` |
| `SELECT * FROM mysql.user` | ❌ `ERROR 1142: SELECT command denied` |
| `SHOW DATABASES` | Solo `bookshelf` e `information_schema` |

### Puntos a tener en cuenta para el despliegue (Sistemas Informáticos)

1. **`information_schema` siempre es visible** para cualquier usuario de MariaDB; no se puede revocar. En phpMyAdmin se puede ocultar con la directiva `hide_db` en su configuración. Esto debe resolverse en el `compose.yml`.
2. **No usar** las variables `MARIADB_USER` / `MARIADB_PASSWORD` / `MARIADB_DATABASE` de la imagen para crear este usuario: la imagen le concedería `ALL PRIVILEGES` sobre la base. Por eso el usuario se crea con este script.
3. **El usuario también debe existir en el sistema operativo del contenedor `db`** (requisito del enunciado). Es una cuenta independiente (la gestiona `/etc/passwd`, no MariaDB) y se creará en la parte de despliegue.
4. **La contraseña del script es un marcador.** El repositorio de GitHub es público: la contraseña real no debe subirse (usar un `.env` en `.gitignore` y comentarlo en la defensa).
5. Alternativa para pasar la contraseña desde el entorno: generar el `.sql` en el arranque con `envsubst`, o crear el usuario con un script `.sh` en `docker-entrypoint-initdb.d/`. A decidir en el despliegue.

## 3. `03_datos.sql`

### Volumen

| Tabla | Filas | Tabla | Filas |
|-------|:----:|-------|:----:|
| `usuario` | 10 | `libro_autor` | 18 |
| `autor` | 14 | `libro_genero` | 29 |
| `genero` | 11 | `usuario_reto` | 21 |
| `libro` | 16 | `amistad` | 11 |
| `ejemplar` | 22 | `wishlist` | 11 |
| `lectura` | 27 | | |
| `resena` | 13 | | |
| `reto` | 10 | | |

El enunciado exige ≥ 10 filas por tabla principal: se cumple en las 8 tablas principales.

### Criterios de los datos

- **Fecha de referencia:** diciembre de 2026 (fecha actual del proyecto). Hay retos activos (ids 1, 2, 6, 7, 9, 10) y terminados.
- **Todos los estados de lectura**: 19 terminadas, 5 leyendo, 1 dejada, 2 pendientes.
- **Todos los roles de autoría**: autor principal, coautor (*Buenos presagios*) y traductor (*Dune*).
- **Un libro sin ISBN** (id 12) para ejemplificar el alta manual.
- **Casos especiales** para probar la lógica: relecturas (lecturas 24-27, ejemplares ya leídos); préstamo (la lectura 11 la hace `marta_libros` sobre un ejemplar de `carlos_r`); estados de amistad pendiente/rechazada; una reseña no pública.
- **Libros sin leer comprados hace más de 1 año** (RF-13): ejemplares 4, 13 y 20.
- **Los retos tienen progreso real**: por ejemplo, en «12 libros en 2026» (reto 1), `lucia_lee` lleva 2 terminados, `carlos_r` y `marta_libros` 1 cada uno.
- Los **ISBN son de ejemplo** (13 dígitos válidos en formato, no reales) y los **hashes** de contraseña son ficticios.

### Consultas de verificación (sanity checks)

Resultados contra los datos cargados. No son el catálogo del `04_consultas.sql` opcional, que se hará aparte.

```sql
-- RF-13 · Libros sin leer comprados hace más de 1 año
SELECT e.id_ejemplar, u.nombre_usuario, l.titulo, e.fecha_adquisicion
FROM ejemplar e
JOIN libro l   USING (id_libro)
JOIN usuario u USING (id_usuario)
WHERE e.fecha_adquisicion < DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
  AND NOT EXISTS (SELECT 1 FROM lectura le
                  WHERE le.id_ejemplar = e.id_ejemplar
                    AND le.estado IN ('leyendo','terminada'));
-- → ejemplares 4 (Fundación), 13 (Buenos presagios) y 20 (El camino de los reyes)

-- RF-09 · Progreso en el reto 1 (libros terminados dentro de sus fechas)
SELECT ur.id_usuario,
       COALESCE(ur.objetivo_personal, r.objetivo) AS objetivo,
       COUNT(le.id_lectura) AS leidos
FROM usuario_reto ur
JOIN reto r USING (id_reto)
LEFT JOIN lectura le ON le.id_usuario = ur.id_usuario
                    AND le.estado = 'terminada'
                    AND le.fecha_fin BETWEEN r.fecha_inicio AND r.fecha_fin
WHERE ur.id_reto = 1
GROUP BY ur.id_usuario, objetivo;
-- → usuario 1: 2 de 12 · usuario 2: 1 de 8 · usuario 3: 1 de 12

-- RF-08 · Nota media por género
SELECT g.nombre, COUNT(*) AS lecturas, ROUND(AVG(le.puntuacion), 2) AS media
FROM lectura le
JOIN ejemplar e     USING (id_ejemplar)
JOIN libro_genero lg USING (id_libro)
JOIN genero g       USING (id_genero)
WHERE le.estado = 'terminada'
GROUP BY g.id_genero
ORDER BY media DESC;
```

### Pruebas de restricciones (deben fallar)

| Intento | Regla | Resultado |
|---------|-------|-----------|
| `UPDATE lectura SET puntuacion = 9 ...` | RN-01 | ❌ rechazado |
| `INSERT INTO amistad VALUES (1, 1, ...)` | RN-07 | ❌ rechazado |
| `INSERT INTO lectura (..., estado) VALUES (1, 1, 'terminada')` | RN-02 | ❌ rechazado |
| Segunda reseña para la lectura 1 | RN-05 | ❌ rechazado |

## 4. Cómo ejecutarlos manualmente

```bash
mariadb -u root -p < sql/01_crear.sql
mariadb -u root -p < sql/02_usuarios.sql
mariadb -u root -p < sql/03_datos.sql
```

En el despliegue final se montarán en `/docker-entrypoint-initdb.d/` y se ejecutarán solos en el primer arranque del contenedor (**solo si el volumen de datos está vacío**; para reiniciar de cero: `podman compose down -v`).
