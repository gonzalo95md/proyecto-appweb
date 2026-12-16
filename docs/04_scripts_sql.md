# 04 · SQL scripts

> **Written-work section:** 4 · **Folder:** [`sql/`](../sql/)
> The three scripts were tested on **MariaDB 10.11** on a clean installation, running them in order. The deployment image is **MariaDB 12.3 LTS**; the scripts still have to be run against it once on the target machine (see section 4).

| Script | Type | What it does |
|--------|------|--------------|
| [`01_crear.sql`](../sql/01_crear.sql) | DDL | Creates the `bookshelf` database and the 13 tables with their constraints. |
| [`02_usuarios.sql`](../sql/02_usuarios.sql) | DCL | Creates the `bookshelf-user` user with permissions limited to `bookshelf`. |
| [`03_datos.sql`](../sql/03_datos.sql) | DML | Inserts the test data. |

The numeric prefix is not decorative: the official MariaDB image runs the `.sql` files in `/docker-entrypoint-initdb.d/` **in alphabetical order**, and each script depends on the previous one (you cannot grant permissions on tables that do not exist, nor insert into them).

## 1. `01_crear.sql`

**Main decisions**

- **InnoDB engine**: required for foreign keys and transactions (signing up a reading together with its review will touch several tables).
- **`utf8mb4` / `utf8mb4_unicode_ci`**: correct accents, ñ and emojis.
- **One PK per table** (`BIGINT UNSIGNED AUTO_INCREMENT`), junction tables included. In those, the FK pair is `UNIQUE` to prevent duplicates.
- **Named constraints** (`pk_`, `fk_`, `uq_`, `ck_`): error messages tell which rule was violated.
- **`CHECK`** for business rules that depend on a single row (RN-01…RN-09, see [01](01_requisitos.md)).
- **Extra indexes** only where queries need them: search by title/author/year, `lectura(id_usuario, estado)` to filter the library, `lectura(fecha_fin)` for statistics.
- **Default values** with `DEFAULT (CURRENT_DATE)` (MariaDB ≥ 10.2 syntax).

**Representative fragment** (`lectura` table, the richest in rules):

```sql
CREATE TABLE lectura (
    id_lectura      BIGINT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_usuario      BIGINT UNSIGNED    NOT NULL,
    id_ejemplar     BIGINT UNSIGNED    NOT NULL,
    estado          ENUM('pendiente','leyendo','terminada','dejada') NOT NULL DEFAULT 'pendiente',
    fecha_inicio    DATE               NULL,
    fecha_fin       DATE               NULL,
    paginas_leidas  SMALLINT UNSIGNED  NOT NULL DEFAULT 0,
    puntuacion      TINYINT UNSIGNED   NULL,
    CONSTRAINT pk_lectura PRIMARY KEY (id_lectura),
    CONSTRAINT ck_lec_puntuacion CHECK (puntuacion BETWEEN 1 AND 5),
    CONSTRAINT ck_lec_terminada  CHECK (estado <> 'terminada' OR
        (fecha_inicio IS NOT NULL AND fecha_fin IS NOT NULL AND puntuacion IS NOT NULL)),
    -- ... FKs, remaining CHECKs and indexes in the script
);
```

**Issue solved:** MariaDB rejected `CHECK (id_solicitante <> id_destinatario)` in `amistad` (error 1901) because those columns had `ON UPDATE CASCADE`. It was changed to `ON UPDATE RESTRICT`, with no real effect since identifiers are never modified.

## 2. `02_usuarios.sql`

```sql
CREATE USER IF NOT EXISTS 'bookshelf-user'@'%' IDENTIFIED BY '<practice password>';
GRANT SELECT, INSERT, UPDATE, DELETE ON bookshelf.* TO 'bookshelf-user'@'%';
FLUSH PRIVILEGES;
```

### Why these permissions and not others?

| Permission | Granted? | Justification |
|------------|:--------:|---------------|
| `SELECT`, `INSERT`, `UPDATE`, `DELETE` | Yes | It is all an application needs to work with the data (**least privilege** principle). |
| `CREATE`, `DROP`, `ALTER`, `INDEX` | No | Changing the structure is the job of whoever deploys, not of the app. An SQL injection could not drop tables. |
| `GRANT OPTION` | No | The user cannot give permissions to others. |
| `SHOW DATABASES` | No | It must not see other databases on the server. |
| Access to `mysql.*`, `sys.*`, `performance_schema.*` | No | They contain internal accounts and data. |
| `ON *.*` | No | Permissions are limited to `bookshelf.*`. |

### Checks performed

| Test (as `bookshelf-user`) | Result |
|----------------------------|--------|
| `SELECT COUNT(*) FROM bookshelf.libro` | ✅ Works |
| `DROP TABLE bookshelf.wishlist` | ❌ `ERROR 1142: DROP command denied` |
| `CREATE DATABASE x` | ❌ `ERROR 1044: Access denied for user ... to database 'x'` |
| `SHOW DATABASES` | Only `bookshelf` and `information_schema` |

### Deployment decisions (Computer Systems)

1. **The user is created here, not with `MARIADB_USER`.** The official image would grant that user `ALL PRIVILEGES` on the database, and the assignment only allows CRUD. Therefore `compose.yml` does not define `MARIADB_USER` / `MARIADB_PASSWORD`.
2. **`root` cannot be used from phpMyAdmin.** `MARIADB_ROOT_HOST=localhost` restricts root to the local socket inside the `mariadb` container, so the only account that can log in through phpMyAdmin is `bookshelf-user`. The application user keeps host `%` because phpMyAdmin connects from another container; this is safe because port 3306 is not published.
3. **`information_schema` is always visible** to any MariaDB user and cannot be revoked. phpMyAdmin hides it (and the other system databases) with `hide_db` in `docker/phpmyadmin/config.user.inc.php`. This is cosmetic: the real protection is the `GRANT`s above.
4. **The user also exists in the operating system of the `mariadb` container** (assignment requirement). It is a separate account managed by `/etc/passwd`, not by MariaDB, created in `docker/Dockerfile.mariadb`.
5. **The password in the script is a practice password**, declared as such in the written work. The repository is public, so no real password may be committed. `MARIADB_ROOT_PASSWORD` is the only secret and lives in `.env` (git-ignored).

## 3. `03_datos.sql`

### Volume

| Table | Rows | Table | Rows |
|-------|:----:|-------|:----:|
| `usuario` | 10 | `libro_autor` | 18 |
| `autor` | 14 | `libro_genero` | 29 |
| `genero` | 11 | `usuario_reto` | 21 |
| `libro` | 16 | `amistad` | 11 |
| `ejemplar` | 22 | `wishlist` | 11 |
| `lectura` | 27 | | |
| `resena` | 13 | | |
| `reto` | 10 | | |

The assignment requires ≥ 10 rows per main table: met in all 8 main tables.

### Criteria for the data

- **Reference date:** December 2026 (current project date). There are active challenges (ids 1, 2, 6, 7, 9, 10) and finished ones.
- **All reading statuses**: 19 finished, 5 reading, 1 abandoned, 2 pending.
- **All authorship roles**: main author, co-author (*Buenos presagios*) and translator (*Dune*).
- **A book without ISBN** (id 12) to show manual entry.
- **Special cases** to exercise the logic: re-readings (readings 24-27, already-read copies); a loan (reading 11 is done by `marta_libros` on a copy owned by `carlos_r`); pending/rejected friendships; a non-public review.
- **Unread books bought more than 1 year ago** (RF-13): copies 4, 13 and 20.
- **Challenges have real progress**: for example, in "12 books in 2026" (challenge 1), `lucia_lee` has 2 finished, `carlos_r` and `marta_libros` 1 each.
- **ISBNs are samples** (valid 13-digit format, not real) and password **hashes** are fake.

### Verification queries (sanity checks)

Results against the loaded data. They are not the catalogue of the optional `04_consultas.sql`, which will be done separately.

```sql
-- RF-13 · Unread books bought more than 1 year ago
SELECT e.id_ejemplar, u.nombre_usuario, l.titulo, e.fecha_adquisicion
FROM ejemplar e
JOIN libro l   USING (id_libro)
JOIN usuario u USING (id_usuario)
WHERE e.fecha_adquisicion < DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
  AND NOT EXISTS (SELECT 1 FROM lectura le
                  WHERE le.id_ejemplar = e.id_ejemplar
                    AND le.estado IN ('leyendo','terminada'));
-- → copies 4 (Fundación), 13 (Buenos presagios) and 20 (El camino de los reyes)

-- RF-09 · Progress in challenge 1 (books finished within its dates)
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
-- → user 1: 2 of 12 · user 2: 1 of 8 · user 3: 1 of 12

-- RF-08 · Average score per genre
SELECT g.nombre, COUNT(*) AS lecturas, ROUND(AVG(le.puntuacion), 2) AS media
FROM lectura le
JOIN ejemplar e      USING (id_ejemplar)
JOIN libro_genero lg USING (id_libro)
JOIN genero g        USING (id_genero)
WHERE le.estado = 'terminada'
GROUP BY g.id_genero
ORDER BY media DESC;
```

### Constraint tests (must fail)

| Attempt | Rule | Result |
|---------|------|--------|
| `UPDATE lectura SET puntuacion = 9 ...` | RN-01 | ❌ rejected |
| `INSERT INTO amistad VALUES (1, 1, ...)` | RN-07 | ❌ rejected |
| `INSERT INTO lectura (..., estado) VALUES (1, 1, 'terminada')` | RN-02 | ❌ rejected |
| Second review for reading 1 | RN-05 | ❌ rejected |
| Same book twice in a user's wishlist | RN-08 | ❌ rejected (`UNIQUE`) |

## 4. How they are run

### Manually

```bash
mariadb -u root -p < sql/01_crear.sql
mariadb -u root -p < sql/02_usuarios.sql
mariadb -u root -p < sql/03_datos.sql
```

### In the container stack

`docker/compose.yml` mounts the three files, **one by one**, into `/docker-entrypoint-initdb.d/` (read-only). Two consequences:

- They run **only on the first start**, when the data volume is empty. To start from scratch: `podman compose down -v`.
- They are mounted individually, not the whole `sql/` folder, so that the optional `04_consultas.sql` (which contains `INSERT/UPDATE/DELETE` examples) is never executed at startup.

The files must be readable by the container (`chmod 644`): the image drops privileges to the `mysql` user before reading them.

### Pending check on MariaDB 12.3

The scripts were not run on 12.3 yet. Release notes mention that `innodb_snapshot_isolation` is now ON by default; it should not affect these scripts, but after the first `podman compose up -d` check the log (`podman logs mariadb`) for errors, and that phpMyAdmin shows 13 tables and the expected row counts. Then update the first note of this document.
