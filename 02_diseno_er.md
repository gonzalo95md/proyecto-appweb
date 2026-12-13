# 02 · Diseño conceptual (diagrama Entidad/Relación)

> **Apartado del trabajo escrito:** 3 (diseño de la base de datos)
> Los diagramas están en **Mermaid**: GitHub los renderiza directamente. Para el PDF final, exportadlos a imagen (o rehacedlos en draw.io / Excalidraw con notación de cardinalidades mín-máx).

## 1. Entidades

El E/R tiene **8 entidades** (el enunciado pide 6-8). La entidad *Amigo/Grupo* del planteamiento inicial se resuelve con **Usuario** y una relación reflexiva de amistad.

| # | Entidad | Descripción | Atributos | Identificador |
|---|---------|-------------|-----------|---------------|
| 1 | **Usuario** | Persona registrada | nombre_usuario, email, password_hash, discord, fecha_registro | id_usuario |
| 2 | **Libro** | La obra, no la copia | título, ISBN (opc.), editorial, año, nº páginas | id_libro |
| 3 | **Autor** | Persona que escribe o traduce | nombre, nacionalidad, biografía | id_autor |
| 4 | **Género** | Categoría literaria | nombre | id_genero |
| 5 | **Ejemplar** | Copia física o digital de un libro | formato, origen, estado_conservación, fecha_adquisición, precio | id_ejemplar |
| 6 | **Lectura** | Acto de leer un ejemplar | estado, fecha_inicio, fecha_fin, páginas_leídas, puntuación | id_lectura |
| 7 | **Reseña** | Opinión escrita sobre una lectura | título, texto, fecha_publicación, pública | id_reseña |
| 8 | **Reto** | Objetivo de lectura en un periodo | nombre, descripción, tipo_objetivo, objetivo, fecha_inicio, fecha_fin | id_reto |

## 2. Relaciones y cardinalidades

Notación **(mín, máx)** leída desde cada entidad hacia la relación.

| Relación | Entidad A | Entidad B | Atributos de la relación | Tipo |
|----------|-----------|-----------|--------------------------|------|
| **posee** | Usuario (0,N) | Ejemplar (1,1) | — | 1:N |
| **es_copia_de** | Libro (0,N) | Ejemplar (1,1) | — | 1:N |
| **escrito_por** | Libro (1,N) | Autor (0,N) | **rol** | **M:N con atributo** |
| **pertenece_a** | Libro (1,N) | Género (0,N) | — | M:N |
| **lee** | Usuario (0,N) | Ejemplar (0,N) | **estado, fecha_inicio, fecha_fin, páginas_leídas, puntuación** | **M:N con atributos** (resuelta con la entidad *Lectura*) |
| **tiene** | Lectura (0,1) | Reseña (1,1) | — | 1:1 |
| **crea** | Usuario (0,N) | Reto (1,1) | — | 1:N |
| **participa_en** | Usuario (0,N) | Reto (0,N) | **fecha_unión, objetivo_personal** | **M:N con atributos** |
| **es_amigo_de** | Usuario (0,N) | Usuario (0,N) | **estado, fecha_solicitud** | **M:N reflexiva con atributos** |
| **desea** | Usuario (0,N) | Libro (0,N) | **fecha_alta, prioridad** | **M:N con atributos** |

**Mínimos del enunciado:** se piden 6-8 entidades (hay 8) y al menos una M:N con atributos propios (hay cinco: `escrito_por`, `lee`, `participa_en`, `es_amigo_de` y `desea`).

## 3. Diagrama E/R

```mermaid
erDiagram
    USUARIO ||--o{ EJEMPLAR : "posee"
    LIBRO   ||--o{ EJEMPLAR : "es copia de"
    LIBRO   }o--o{ AUTOR    : "escrito por (rol)"
    LIBRO   }o--o{ GENERO   : "pertenece a"
    USUARIO ||--o{ LECTURA  : "realiza"
    EJEMPLAR ||--o{ LECTURA : "es leído en"
    LECTURA ||--o| RESENA   : "tiene"
    USUARIO ||--o{ RETO     : "crea"
    USUARIO }o--o{ RETO     : "participa en"
    USUARIO }o--o{ USUARIO  : "es amigo de"
    USUARIO }o--o{ LIBRO    : "desea"

    USUARIO {
        int id_usuario PK
        string nombre_usuario
        string email
        string password_hash
        string discord
        date fecha_registro
    }
    LIBRO {
        int id_libro PK
        string titulo
        string isbn
        string editorial
        int anio_publicacion
        int num_paginas
    }
    AUTOR {
        int id_autor PK
        string nombre
        string nacionalidad
        text biografia
    }
    GENERO {
        int id_genero PK
        string nombre
    }
    EJEMPLAR {
        int id_ejemplar PK
        string formato
        string origen
        string estado_conservacion
        date fecha_adquisicion
        decimal precio
    }
    LECTURA {
        int id_lectura PK
        string estado
        date fecha_inicio
        date fecha_fin
        int paginas_leidas
        int puntuacion
    }
    RESENA {
        int id_resena PK
        string titulo
        text texto
        date fecha_publicacion
        bool publica
    }
    RETO {
        int id_reto PK
        string nombre
        string tipo_objetivo
        int objetivo
        date fecha_inicio
        date fecha_fin
    }
```

> *Figura 1.* Diagrama E/R de BookShelf. Los atributos de las relaciones M:N (`rol`, `fecha_union`, `objetivo_personal`, `estado`, `fecha_solicitud`, `fecha_alta`, `prioridad`) aparecen como columnas de las tablas intermedias en el modelo relacional ([03](03_modelo_relacional.md)), ya que Mermaid no dibuja atributos sobre rombos.

## 4. Decisiones de diseño respecto al planteamiento inicial

| # | Planteamiento inicial | Decisión | Motivo |
|---|----------------------|----------|--------|
| D1 | «Amigo / Grupo» como entidad | Se elimina; se usa **Usuario** + relación reflexiva *es_amigo_de* | Un amigo es otro usuario. Una tabla aparte duplicaría datos (nombre, email, Discord). |
| D2 | Falta la entidad Usuario | Se añade | Lectura es «usuario × ejemplar»: sin usuario no hay M:N. |
| D3 | Un libro tiene un género | Un libro tiene **N géneros** | Un mismo libro puede ser «Novela» y «Realismo mágico». |
| D4 | Puntuación en Lectura **y** en Reseña | Solo en **Lectura** | Evita redundancia (3FN) y que dos notas distintas convivan para la misma lectura. La reseña la hereda por su lectura. |
| D5 | Retos sin participantes | Se añade **participa_en** | Un reto lo siguen varios usuarios; cada uno con su fecha de unión y objetivo propio. |
| D6 | «Pendiente» y «wishlist» sin modelo | *Pendiente* es un estado de **Lectura**; *wishlist* es una M:N Usuario–Libro | «Pendiente» = ya tengo el ejemplar pero no lo he empezado; «wishlist» = aún no lo tengo. Son conceptos distintos. |
| D7 | Libro y ejemplar mezclados | Se separan | Un libro (obra) puede tener muchos ejemplares de distintos usuarios y formatos. |
| D8 | Físico/digital como atributo | Se **deduce de `formato`** | Evita una dependencia transitiva (el formato determina si es físico o digital). |
| D9 | Lectura enlazada solo al propietario | Lectura lleva su propio `id_usuario` | Permite leer un ejemplar prestado por un amigo y las relecturas. |
