# 03 · Relational model and data dictionary

> **Written-work section:** 3 · **Source of truth:** [`sql/01_crear.sql`](../sql/01_crear.sql)
> If the script changes, this document must be updated (and vice versa).

## Glossary (Spanish identifiers → English meaning)

| Table | Meaning | Table | Meaning |
|-------|---------|-------|---------|
| `usuario` | user | `resena` | review |
| `autor` | author | `reto` | challenge |
| `genero` | genre | `usuario_reto` | challenge participation |
| `libro` | book (the work) | `amistad` | friendship |
| `libro_autor` | book–author link (with role) | `wishlist` | wishlist |
| `libro_genero` | book–genre link | `lectura` | reading |
| `ejemplar` | copy (physical or digital) | | |

## 1. From E/R to tables

Rules applied:

1. **Entity → table**, with its identifier as an auto-incremented primary key (PK). **Group criterion: every table, junction tables included, has its own `id_*` as the single PK** (`BIGINT UNSIGNED AUTO_INCREMENT`).
2. **1:N relationship → foreign key (FK)** on the "N" side (`ejemplar.id_libro`, `ejemplar.id_usuario`, `reto.id_creador`).
3. **1:1 relationship → FK with `UNIQUE`** on the dependent side (`resena.id_lectura`).
4. **M:N relationship → junction table** with its **own PK**, the two FKs and the relationship attributes (`libro_autor`, `libro_genero`, `usuario_reto`, `amistad`, `wishlist`). The FK pair (in `libro_autor`, the triple with `rol`) is protected with a `UNIQUE` constraint so rows cannot be repeated.
5. **M:N with attributes and a life of its own → associative entity** with its own PK (`lectura`): it allows re-readings and lets a review hang from it.

**Result: 13 tables** (the assignment minimum is 8).

## 2. Relational schema

In each table, the first attribute is the PK (always its own `id_*`) · `#` = FK · `*` = UNIQUE.

```text
usuario      (id_usuario, nombre_usuario*, email*, password_hash, discord, fecha_registro)
autor        (id_autor, nombre, nacionalidad, biografia)
genero       (id_genero, nombre*)
libro        (id_libro, titulo, isbn*, editorial, anio_publicacion, num_paginas)
libro_autor  (id_libro_autor, #id_libro, #id_autor, rol)          UNIQUE (id_libro, id_autor, rol)
libro_genero (id_libro_genero, #id_libro, #id_genero)             UNIQUE (id_libro, id_genero)
ejemplar     (id_ejemplar, #id_libro, #id_usuario, formato, origen, estado_conservacion,
              fecha_adquisicion, precio)
lectura      (id_lectura, #id_usuario, #id_ejemplar, estado, fecha_inicio, fecha_fin,
              paginas_leidas, puntuacion)
resena       (id_resena, #id_lectura*, titulo, texto, fecha_publicacion, publica)
reto         (id_reto, nombre, descripcion, tipo_objetivo, objetivo, fecha_inicio, fecha_fin,
              #id_creador)
usuario_reto (id_usuario_reto, #id_usuario, #id_reto, fecha_union, objetivo_personal)
                                                                  UNIQUE (id_usuario, id_reto)
amistad      (id_amistad, #id_solicitante, #id_destinatario, estado, fecha_solicitud)
                                                                  UNIQUE (id_solicitante, id_destinatario)
wishlist     (id_wishlist, #id_usuario, #id_libro, fecha_alta, prioridad)
                                                                  UNIQUE (id_usuario, id_libro)
```

## 3. Relational model diagram

```mermaid
%%{init: {'theme':'dark'}}%%
erDiagram
    usuario  ||--o{ reto         : "creates"
    usuario  ||--o{ usuario_reto : "takes part"
    reto     ||--o{ usuario_reto : "has"
    usuario  ||--o{ amistad      : "requests"
    usuario  ||--o{ amistad      : "receives"
    usuario  ||--o{ wishlist     : "wishes"
    libro    ||--o{ wishlist     : "appears in"
    usuario  ||--o{ lectura      : "does"
    usuario  ||--o{ ejemplar     : "owns"
    libro    ||--o{ ejemplar     : "copy of"
    ejemplar ||--o{ lectura      : "is read in"
    lectura  ||--o| resena       : "generates"
    libro    ||--o{ libro_autor  : "has"
    autor    ||--o{ libro_autor  : "writes"
    libro    ||--o{ libro_genero : "belongs to"
    genero   ||--o{ libro_genero : "classifies"

    usuario {
        bigint id_usuario PK
        string nombre_usuario
        string email
        datetime fecha_registro
    }
    reto {
        bigint id_reto PK
        bigint id_creador FK
        string nombre
        int objetivo
    }
    usuario_reto {
        bigint id_usuario_reto PK
        bigint id_usuario FK
        bigint id_reto FK
        date fecha_union
        int objetivo_personal
    }
    amistad {
        bigint id_amistad PK
        bigint id_solicitante FK
        bigint id_destinatario FK
        enum estado
        date fecha_solicitud
    }
    wishlist {
        bigint id_wishlist PK
        bigint id_usuario FK
        bigint id_libro FK
        date fecha_alta
        int prioridad
    }
    libro {
        bigint id_libro PK
        string titulo
        string isbn
        int num_paginas
    }
    autor {
        bigint id_autor PK
        string nombre
        string nacionalidad
    }
    genero {
        bigint id_genero PK
        string nombre
    }
    libro_autor {
        bigint id_libro_autor PK
        bigint id_libro FK
        bigint id_autor FK
        enum rol
    }
    libro_genero {
        bigint id_libro_genero PK
        bigint id_libro FK
        bigint id_genero FK
    }
    ejemplar {
        bigint id_ejemplar PK
        bigint id_libro FK
        bigint id_usuario FK
        enum formato
        enum origen
        datetime fecha_adquisicion
        decimal precio
    }
    lectura {
        bigint id_lectura PK
        bigint id_usuario FK
        bigint id_ejemplar FK
        enum estado
        date fecha_inicio
        date fecha_fin
        int paginas_leidas
        int puntuacion
    }
    resena {
        bigint id_resena PK
        bigint id_lectura FK
        string titulo
        string texto
        date fecha_publicacion
    }
```

> *Figure 2.* Relational model (summary of keys; full columns are in the data dictionary).

## 4. Normalisation

### First normal form (1NF)
All attributes are atomic and there are no repeating groups. What could have been a list in the initial idea (several authors, several genres) was moved to junction tables (`libro_autor`, `libro_genero`).

### Second normal form (2NF)
Every table has a simple PK (`id_*`), so partial dependencies cannot exist. Even so, in the junction tables we check that their attributes depend on **the whole pair** of FKs and not on just one of them, which is what the `UNIQUE` constraint protects:
- `usuario_reto`: `fecha_union` and `objetivo_personal` depend on (user, challenge).
- `amistad`, `wishlist`: their attributes depend on the whole pair.
- `libro_autor`: `rol` is part of the candidate key (book, author, role).

### Third normal form (3NF)
There are no transitive dependencies between non-key attributes. Specific decisions:

| Possible violation | Solution |
|--------------------|----------|
| Score in both `lectura` and `resena` | Only in `lectura`; the review gets it through its FK. |
| "Is physical or digital" + "format" (format → medium) | Only `formato` is stored; the medium is deduced. |
| Challenge progress (books read) | **Not stored**: computed with a query over `lectura`. A stored derived value can get out of sync. |
| Genre as text in `libro` | `genero` table + `libro_genero`. |
| Friend's name and data repeated | They are all rows of `usuario`; `amistad` only stores the relationship. |

### Conscious trade-offs

- **`libro.editorial` and `autor.nacionalidad` as text.** They could be normalised into their own tables, but the publisher has no attributes of its own in the assignment, so 3NF would still hold and we avoid extra complexity. Possible future improvement.
- **`lectura.id_usuario` next to `ejemplar.id_usuario`.** It looks redundant, but they mean different things: *owner* and *reader*. This allows lending copies between friends. The cost is that the application must decide who may read what.
- **Own PK in every table, junction tables included.** Uniform group criterion: any row is identified by a single `id`. To keep the protection against duplicates, the FK pair is `UNIQUE`. In `libro_autor` the `UNIQUE` includes `rol`: a person can be author and translator of the same book, but cannot appear twice with the same role.
- **`amistad` with one row per request.** The application must query both directions to know whether two users are friends.
- **`anio_publicacion` as `SMALLINT` (not `YEAR`).** MariaDB's `YEAR` only supports 1901-2155 and would not allow registering older classics (e.g. from 1605).

## 5. Referential actions (FK)

| Table.FK → Parent | ON DELETE | Reason |
|-------------------|-----------|--------|
| `ejemplar.id_libro` → `libro` | RESTRICT | A book that somebody has on their shelf cannot be deleted. |
| `ejemplar.id_usuario` → `usuario` | CASCADE | Deleting a user removes their copies. |
| `lectura.id_usuario` → `usuario` | CASCADE | A reading makes no sense without its reader. |
| `lectura.id_ejemplar` → `ejemplar` | RESTRICT | A copy with recorded readings cannot be deleted (history). |
| `resena.id_lectura` → `lectura` | CASCADE | The review depends on its reading. |
| `libro_autor.*`, `libro_genero.*` → `libro`, `autor`, `genero` | RESTRICT | To delete a book, its authors and genres must be removed first (group decision). |
| `reto.id_creador` → `usuario` | CASCADE | — |
| `usuario_reto`, `amistad`, `wishlist` → parents | CASCADE | Pure relationship tables. |

> **Technical note:** in `amistad` the FKs use `ON UPDATE RESTRICT` because MariaDB does not allow a `CHECK` (`id_solicitante <> id_destinatario`) on columns with `ON UPDATE CASCADE` (error 1901). Identifiers are never modified, so it has no practical effect.

## 6. Data dictionary

Legend: **PK** primary key · **FK** foreign key · **UQ** unique · **NN** `NOT NULL` · **AI** auto-increment.

### 6.1 `usuario`
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_usuario | BIGINT UNSIGNED | PK, AI | |
| nombre_usuario | VARCHAR(30) | UQ | NN |
| email | VARCHAR(120) | UQ | NN, `CHECK` basic format |
| password_hash | VARCHAR(255) | | NN. Hash, never plain text |
| discord | VARCHAR(40) | | Optional |
| fecha_registro | DATETIME | | NN, defaults to current date and time |

### 6.2 `autor`
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_autor | BIGINT UNSIGNED | PK, AI | |
| nombre | VARCHAR(100) | | NN, indexed |
| nacionalidad | VARCHAR(60) | | Optional |
| biografia | TEXT | | Optional (short) |

### 6.3 `genero`
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_genero | BIGINT UNSIGNED | PK, AI | |
| nombre | VARCHAR(50) | UQ | NN |

### 6.4 `libro`
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_libro | BIGINT UNSIGNED | PK, AI | |
| titulo | VARCHAR(200) | | NN, indexed |
| isbn | VARCHAR(17) | UQ | Optional (manual entry); `CHECK`: 10-17 characters (digits, X and hyphens) |
| editorial | VARCHAR(100) | | Optional |
| anio_publicacion | SMALLINT | | Optional; `CHECK` range −3000…2100; indexed |
| num_paginas | SMALLINT UNSIGNED | | NN, `CHECK` > 0 |

### 6.5 `libro_autor` (M:N with attribute)
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_libro_autor | BIGINT UNSIGNED | PK, AI | |
| id_libro | BIGINT UNSIGNED | FK → libro | NN, RESTRICT |
| id_autor | BIGINT UNSIGNED | FK → autor | NN, RESTRICT |
| rol | ENUM('autor_principal','coautor','traductor') | | NN, default `autor_principal`. `UNIQUE (id_libro, id_autor, rol)` |

### 6.6 `libro_genero`
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_libro_genero | BIGINT UNSIGNED | PK, AI | |
| id_libro | BIGINT UNSIGNED | FK → libro | NN, RESTRICT. `UNIQUE (id_libro, id_genero)` |
| id_genero | BIGINT UNSIGNED | FK → genero | NN, RESTRICT |

### 6.7 `ejemplar`
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_ejemplar | BIGINT UNSIGNED | PK, AI | |
| id_libro | BIGINT UNSIGNED | FK → libro | NN |
| id_usuario | BIGINT UNSIGNED | FK → usuario | NN, owner |
| formato | ENUM('tapa_dura','tapa_blanda','bolsillo','ebook','audiolibro') | | NN |
| origen | ENUM('comprado','prestado','regalado') | | NN, default `comprado` |
| estado_conservacion | ENUM('nuevo','bueno','aceptable','deteriorado') | | Optional |
| fecha_adquisicion | DATETIME | | Optional, indexed |
| precio | DECIMAL(6,2) | | NULL if gifted/borrowed; `CHECK` ≥ 0 |

### 6.8 `lectura` (M:N User–Copy with attributes)
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_lectura | BIGINT UNSIGNED | PK, AI | |
| id_usuario | BIGINT UNSIGNED | FK → usuario | NN, reader |
| id_ejemplar | BIGINT UNSIGNED | FK → ejemplar | NN |
| estado | ENUM('pendiente','leyendo','terminada','dejada') | | NN, default `pendiente` |
| fecha_inicio | DATE | | Optional |
| fecha_fin | DATE | | Optional |
| paginas_leidas | SMALLINT UNSIGNED | | NN, default 0 |
| puntuacion | TINYINT UNSIGNED | | Optional; `CHECK` 1–5 |

Table `CHECK`s: consistent dates (RN-03) · pending ⇒ 0 pages and no dates (RN-04) · reading ⇒ has start and no end · abandoned ⇒ has start · finished ⇒ start, end and score (RN-02).
Indexes: `(id_usuario, estado)`, `id_ejemplar`, `fecha_fin`.

### 6.9 `resena`
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_resena | BIGINT UNSIGNED | PK, AI | |
| id_lectura | BIGINT UNSIGNED | FK → lectura, UQ | NN; one review per reading |
| titulo | VARCHAR(120) | | Optional |
| texto | TEXT | | NN |
| fecha_publicacion | DATE | | NN, defaults to the current date |
| publica | BOOLEAN | | NN, default true (visible to friends) |

### 6.10 `reto`
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_reto | BIGINT UNSIGNED | PK, AI | |
| nombre | VARCHAR(100) | | NN |
| descripcion | VARCHAR(255) | | Optional |
| tipo_objetivo | ENUM('libros','paginas') | | NN, default `libros` |
| objetivo | INT UNSIGNED | | NN, `CHECK` > 0 |
| fecha_inicio | DATE | | NN |
| fecha_fin | DATE | | NN, `CHECK` ≥ fecha_inicio |
| id_creador | BIGINT UNSIGNED | FK → usuario | NN |

### 6.11 `usuario_reto` (M:N with attributes)
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_usuario_reto | BIGINT UNSIGNED | PK, AI | |
| id_usuario | BIGINT UNSIGNED | FK → usuario | NN. `UNIQUE (id_usuario, id_reto)` |
| id_reto | BIGINT UNSIGNED | FK → reto | NN |
| fecha_union | DATE | | NN, defaults to the current date |
| objetivo_personal | INT UNSIGNED | | NULL = use the challenge goal; `CHECK` > 0 |

### 6.12 `amistad` (reflexive M:N with attributes)
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_amistad | BIGINT UNSIGNED | PK, AI | |
| id_solicitante | BIGINT UNSIGNED | FK → usuario | NN. `UNIQUE (id_solicitante, id_destinatario)` |
| id_destinatario | BIGINT UNSIGNED | FK → usuario | NN, `CHECK` ≠ id_solicitante |
| estado | ENUM('pendiente','aceptada','rechazada') | | NN, default `pendiente` |
| fecha_solicitud | DATE | | NN, defaults to the current date |

### 6.13 `wishlist` (M:N with attributes)
| Column | Type | Keys | Constraints / notes |
|--------|------|------|---------------------|
| id_wishlist | BIGINT UNSIGNED | PK, AI | |
| id_usuario | BIGINT UNSIGNED | FK → usuario | NN. `UNIQUE (id_usuario, id_libro)` |
| id_libro | BIGINT UNSIGNED | FK → libro | NN |
| fecha_alta | DATE | | NN, defaults to the current date |
| prioridad | TINYINT UNSIGNED | | NN, default 2; `CHECK` 1–3 (1 = high) |

## 7. Known limitations

| Limitation | Reason | Mitigation |
|------------|--------|------------|
| `paginas_leidas` can exceed `libro.num_paginas` | A `CHECK` cannot look at another table | Validation in the application (RN-10) or a *trigger* as an improvement |
| A review can hang from a *pending* reading | Same | Validation in the application (RN-11) |
| Duplicate friendship in the opposite direction (A→B and B→A) | The `UNIQUE` constraint only covers one direction | The application checks both directions before inserting |
