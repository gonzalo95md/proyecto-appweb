# 02 · Conceptual design (Entity/Relationship diagram)

> **Written-work section:** 3 (database design)
> Diagrams are written in **Mermaid**, which GitHub renders directly. For the final PDF, export them to an image (or redraw them in draw.io / Excalidraw with (min, max) cardinality notation).
> Entity and attribute names are the Spanish identifiers used in the database; see the glossary in [`03_modelo_relacional.md`](03_modelo_relacional.md).

## 1. Entities

The E/R has **8 entities** (the assignment asks for 6-8). The *Friend / Group* entity of the initial idea is solved with **Usuario** and a reflexive friendship relationship.

| # | Entity | Meaning | Attributes | Identifier |
|---|--------|---------|------------|------------|
| 1 | **Usuario** (user) | Registered person | nombre_usuario, email, password_hash, discord, fecha_registro | id_usuario |
| 2 | **Libro** (book) | The work, not the copy | título, ISBN (opt.), editorial, year, number of pages | id_libro |
| 3 | **Autor** (author) | Person who writes or translates | nombre, nacionalidad, biografía | id_autor |
| 4 | **Género** (genre) | Literary category | nombre | id_genero |
| 5 | **Ejemplar** (copy) | Physical or digital copy of a book | formato, origen, estado_conservación, fecha_adquisición, precio | id_ejemplar |
| 6 | **Lectura** (reading) | The act of reading a copy | estado, fecha_inicio, fecha_fin, páginas_leídas, puntuación | id_lectura |
| 7 | **Reseña** (review) | Written opinion about a reading | título, texto, fecha_publicación, pública | id_resena |
| 8 | **Reto** (challenge) | Reading goal over a period | nombre, descripción, tipo_objetivo, objetivo, fecha_inicio, fecha_fin | id_reto |

## 2. Relationships and cardinalities

Notation **(min, max)**, read from each entity towards the relationship.

| Relationship | Entity A | Entity B | Relationship attributes | Type |
|--------------|----------|----------|-------------------------|------|
| **owns** (*posee*) | Usuario (0,N) | Ejemplar (1,1) | — | 1:N |
| **is copy of** (*es_copia_de*) | Libro (0,N) | Ejemplar (1,1) | — | 1:N |
| **written by** (*escrito_por*) | Libro (1,N) | Autor (0,N) | **rol** | **M:N with attribute** |
| **belongs to** (*pertenece_a*) | Libro (1,N) | Género (0,N) | — | M:N |
| **reads** (*lee*) | Usuario (0,N) | Ejemplar (0,N) | **estado, fecha_inicio, fecha_fin, páginas_leídas, puntuación** | **M:N with attributes** (resolved with the *Lectura* entity) |
| **has** (*tiene*) | Lectura (0,1) | Reseña (1,1) | — | 1:1 |
| **creates** (*crea*) | Usuario (0,N) | Reto (1,1) | — | 1:N |
| **takes part in** (*participa_en*) | Usuario (0,N) | Reto (0,N) | **fecha_unión, objetivo_personal** | **M:N with attributes** |
| **is friend of** (*es_amigo_de*) | Usuario (0,N) | Usuario (0,N) | **estado, fecha_solicitud** | **Reflexive M:N with attributes** |
| **wishes** (*desea*) | Usuario (0,N) | Libro (0,N) | **fecha_alta, prioridad** | **M:N with attributes** |

**Assignment minimums:** 6-8 entities are required (there are 8) and at least one M:N with its own attributes (there are five: `escrito_por`, `lee`, `participa_en`, `es_amigo_de` and `desea`).

## 3. E/R diagram

```mermaid
erDiagram
    USUARIO  ||--o{ EJEMPLAR : "owns"
    LIBRO    ||--o{ EJEMPLAR : "is copy of"
    LIBRO    }o--|{ AUTOR    : "written by (role)"
    LIBRO    }o--|{ GENERO   : "belongs to"
    USUARIO  ||--o{ LECTURA  : "does"
    EJEMPLAR ||--o{ LECTURA  : "is read in"
    LECTURA  ||--o| RESENA   : "has"
    USUARIO  ||--o{ RETO     : "creates"
    USUARIO  }o--o{ RETO     : "takes part in"
    USUARIO  }o--o{ USUARIO  : "is friend of"
    USUARIO  }o--o{ LIBRO    : "wishes"

    USUARIO {
        bigint id_usuario PK
        string nombre_usuario
        string email
        string password_hash
        string discord
        datetime fecha_registro
    }
    LIBRO {
        bigint id_libro PK
        string titulo
        string isbn
        string editorial
        int anio_publicacion
        int num_paginas
    }
    AUTOR {
        bigint id_autor PK
        string nombre
        string nacionalidad
        text biografia
    }
    GENERO {
        bigint id_genero PK
        string nombre
    }
    EJEMPLAR {
        bigint id_ejemplar PK
        string formato
        string origen
        string estado_conservacion
        datetime fecha_adquisicion
        decimal precio
    }
    LECTURA {
        bigint id_lectura PK
        string estado
        date fecha_inicio
        date fecha_fin
        int paginas_leidas
        int puntuacion
    }
    RESENA {
        bigint id_resena PK
        string titulo
        text texto
        date fecha_publicacion
        bool publica
    }
    RETO {
        bigint id_reto PK
        string nombre
        string tipo_objetivo
        int objetivo
        date fecha_inicio
        date fecha_fin
    }
```

> *Figure 1.* E/R diagram of BookShelf. Reading the symbols: the marker next to an entity says how many of **that** entity relate to one of the other. For example, `LIBRO }o--|{ AUTOR` means a book has **one or more** authors and an author has **zero or more** books. Mermaid cannot draw attributes on relationships, so the attributes of the M:N relationships (`rol`, `fecha_union`, `objetivo_personal`, `estado`, `fecha_solicitud`, `fecha_alta`, `prioridad`) are listed in the table of section 2 and appear as columns of the junction tables in the relational model ([03](03_modelo_relacional.md)).

## 4. Design decisions compared with the initial idea

| # | Initial idea | Decision | Reason |
|---|--------------|----------|--------|
| D1 | "Friend / Group" as an entity | Removed; **Usuario** + reflexive *is_friend_of* relationship | A friend is another user. A separate table would duplicate data (name, email, Discord). |
| D2 | No User entity | Added | Lectura is "user × copy": without a user there is no M:N. |
| D3 | A book has one genre | A book has **N genres** | The same book can be "Novel" and "Magical realism". |
| D4 | Score in both Lectura **and** Reseña | Only in **Lectura** | Avoids redundancy (3NF) and two different scores for the same reading. The review inherits it through its reading. |
| D5 | Challenges without participants | *takes_part_in* added | Several users follow a challenge; each one with their own join date and goal. |
| D6 | "Pending" and "wishlist" not modelled | *Pending* is a status of **Lectura**; *wishlist* is a User–Book M:N | "Pending" = I own the copy but have not started; "wishlist" = I do not own it yet. Different concepts. |
| D7 | Book and copy mixed together | Separated | One book (work) can have many copies from different users and formats. |
| D8 | Physical/digital as an attribute | **Deduced from `formato`** | Avoids a transitive dependency (the format determines whether it is physical or digital). |
| D9 | Reading linked only to the owner | Lectura has its own `id_usuario` | Allows reading a copy lent by a friend, and re-readings. |
