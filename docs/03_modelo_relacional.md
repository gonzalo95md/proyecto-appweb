# 03 · Modelo relacional y diccionario de datos

> **Apartado del trabajo escrito:** 3 · **Fuente de verdad:** [`sql/01_crear.sql`](../sql/01_crear.sql)
> Si cambia el script, hay que actualizar este documento (y viceversa).

## 1. Paso de E/R a tablas

Reglas aplicadas:

1. **Entidad → tabla**, con su identificador como clave primaria (PK) autoincremental.
2. **Relación 1:N → clave ajena (FK)** en el lado «N» (`ejemplar.id_libro`, `ejemplar.id_usuario`, `reto.id_creador`).
3. **Relación 1:1 → FK con `UNIQUE`** en el lado dependiente (`resena.id_lectura`).
4. **Relación M:N → tabla intermedia** con PK compuesta por las dos FK y los atributos de la relación (`libro_autor`, `libro_genero`, `usuario_reto`, `amistad`, `wishlist`).
5. **M:N con atributos y vida propia → entidad asociativa** con PK propia (`lectura`): permite relecturas y que se le cuelgue una reseña.

**Resultado: 13 tablas** (el mínimo del enunciado es 8).

## 2. Esquema relacional

En cada tabla, el primer atributo es la PK (salvo indicación de PK compuesta) · `#` = FK · `*` = UNIQUE.

```text
usuario      (id_usuario, nombre_usuario*, email*, password_hash, discord, fecha_registro)
autor        (id_autor, nombre, nacionalidad, biografia)
genero       (id_genero, nombre*)
libro        (id_libro, titulo, isbn*, editorial, anio_publicacion, num_paginas)
libro_autor  (#id_libro, #id_autor, rol)                          PK = (id_libro, id_autor, rol)
libro_genero (#id_libro, #id_genero)
ejemplar     (id_ejemplar, #id_libro, #id_usuario, formato, origen, estado_conservacion,
              fecha_adquisicion, precio)
lectura      (id_lectura, #id_usuario, #id_ejemplar, estado, fecha_inicio, fecha_fin,
              paginas_leidas, puntuacion)
resena       (id_resena, #id_lectura*, titulo, texto, fecha_publicacion, publica)
reto         (id_reto, nombre, descripcion, tipo_objetivo, objetivo, fecha_inicio, fecha_fin,
              #id_creador)
usuario_reto (#id_usuario, #id_reto, fecha_union, objetivo_personal)
amistad      (#id_solicitante, #id_destinatario, estado, fecha_solicitud)
wishlist     (#id_usuario, #id_libro, fecha_alta, prioridad)

* = UNIQUE
```

## 3. Diagrama del modelo relacional

```mermaid
erDiagram
    usuario ||--o{ ejemplar : posee
    libro ||--o{ ejemplar : "es copia de"
    libro ||--o{ libro_autor : tiene
    autor ||--o{ libro_autor : participa
    libro ||--o{ libro_genero : tiene
    genero ||--o{ libro_genero : clasifica
    usuario ||--o{ lectura : realiza
    ejemplar ||--o{ lectura : "se lee en"
    lectura ||--o| resena : tiene
    usuario ||--o{ reto : crea
    usuario ||--o{ usuario_reto : participa
    reto ||--o{ usuario_reto : tiene
    usuario ||--o{ amistad : solicita
    usuario ||--o{ amistad : recibe
    usuario ||--o{ wishlist : desea
    libro ||--o{ wishlist : "es deseado"

    libro_autor {
        int id_libro PK,FK
        int id_autor PK,FK
        enum rol PK
    }
    libro_genero {
        int id_libro PK,FK
        int id_genero PK,FK
    }
    usuario_reto {
        int id_usuario PK,FK
        int id_reto PK,FK
        date fecha_union
        int objetivo_personal
    }
    amistad {
        int id_solicitante PK,FK
        int id_destinatario PK,FK
        enum estado
        date fecha_solicitud
    }
    wishlist {
        int id_usuario PK,FK
        int id_libro PK,FK
        date fecha_alta
        int prioridad
    }
    lectura {
        int id_lectura PK
        int id_usuario FK
        int id_ejemplar FK
        enum estado
        date fecha_inicio
        date fecha_fin
        int paginas_leidas
        int puntuacion
    }
    ejemplar {
        int id_ejemplar PK
        int id_libro FK
        int id_usuario FK
        enum formato
        enum origen
        date fecha_adquisicion
        decimal precio
    }
    resena {
        int id_resena PK
        int id_lectura FK
        text texto
        date fecha_publicacion
    }
    reto {
        int id_reto PK
        int id_creador FK
        string nombre
        int objetivo
    }
    usuario { int id_usuario PK }
    libro { int id_libro PK }
    autor { int id_autor PK }
    genero { int id_genero PK }
```

> *Figura 2.* Modelo relacional (resumen de claves; las columnas completas están en el diccionario).

## 4. Normalización

### Primera forma normal (1FN)
Todos los atributos son atómicos y no hay grupos repetitivos. Lo que en el planteamiento inicial podía ser una lista (varios autores, varios géneros) se movió a tablas intermedias (`libro_autor`, `libro_genero`).

### Segunda forma normal (2FN)
Las tablas con PK compuesta no tienen dependencias parciales:
- `libro_autor`: el único atributo (`rol`) forma parte de la PK.
- `usuario_reto`: `fecha_union` y `objetivo_personal` dependen de **la pareja** (usuario, reto), no de uno solo.
- `amistad`, `wishlist`: sus atributos dependen de la pareja completa.

El resto de tablas tienen PK simple, así que cumplen 2FN directamente.

### Tercera forma normal (3FN)
No hay dependencias transitivas entre atributos no clave. Decisiones concretas:

| Posible violación | Solución |
|-------------------|----------|
| Puntuación en `lectura` y en `resena` | Solo en `lectura`; la reseña la obtiene por su FK. |
| «Es físico o digital» + «formato» (formato → soporte) | Solo se guarda `formato`; el soporte se deduce. |
| Progreso del reto (libros leídos) | **No se almacena**: se calcula con una consulta sobre `lectura`. Un dato derivado almacenado puede quedar desincronizado. |
| Género como texto en `libro` | Tabla `genero` + `libro_genero`. |
| Nombre y datos del amigo repetidos | Todos son filas de `usuario`; `amistad` solo guarda la relación. |

### Decisiones conscientes (compromisos)

- **`libro.editorial` y `autor.nacionalidad` como texto.** Se podrían normalizar en tablas propias, pero la editorial no tiene atributos propios en el enunciado, así que seguiría cumpliendo 3FN y se evita complejidad. Es una posible mejora futura.
- **`lectura.id_usuario` junto a `ejemplar.id_usuario`.** Parece redundante, pero significan cosas distintas: *propietario* y *lector*. Permite los préstamos entre amigos. El coste es que la aplicación debe decidir quién puede leer qué.
- **`libro_autor` incluye `rol` en la PK.** Una persona puede ser autora y traductora del mismo libro; con (libro, autor) como PK no se podría.
- **`amistad` con un solo registro por solicitud.** La aplicación debe consultar en ambos sentidos para saber si dos usuarios son amigos.

## 5. Acciones referenciales (FK)

| Tabla.FK → Padre | ON DELETE | Razón |
|------------------|-----------|-------|
| `ejemplar.id_libro` → `libro` | RESTRICT | No se borra un libro que alguien tiene en su estantería. |
| `ejemplar.id_usuario` → `usuario` | CASCADE | Al borrar un usuario desaparecen sus ejemplares. |
| `lectura.*` → `usuario`, `ejemplar` | CASCADE | Una lectura no tiene sentido sin lector o ejemplar. |
| `resena.id_lectura` → `lectura` | CASCADE | La reseña depende de su lectura. |
| `libro_autor.id_autor`, `libro_genero.id_genero` | RESTRICT | No se borran autores/géneros en uso. |
| `libro_autor.id_libro`, `libro_genero.id_libro` | CASCADE | Se limpian las asociaciones del libro. |
| `reto.id_creador` → `usuario` | CASCADE | — |
| `usuario_reto`, `amistad`, `wishlist` → padres | CASCADE | Tablas de relación puras. |

> **Nota técnica:** en `amistad` las FK usan `ON UPDATE RESTRICT` porque MariaDB no permite una `CHECK` (`id_solicitante <> id_destinatario`) sobre columnas con `ON UPDATE CASCADE` (error 1901). Los identificadores nunca se modifican, así que no tiene efecto práctico.

## 6. Diccionario de datos

Leyenda: **PK** clave primaria · **FK** clave ajena · **UQ** único · **NN** `NOT NULL` · **AI** autoincremental.

### 6.1 `usuario`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_usuario | INT UNSIGNED | PK, AI | |
| nombre_usuario | VARCHAR(30) | UQ | NN |
| email | VARCHAR(120) | UQ | NN, `CHECK` formato básico |
| password_hash | VARCHAR(255) | | NN. Hash, nunca texto plano |
| discord | VARCHAR(40) | | Opcional |
| fecha_registro | DATE | | NN, por defecto la fecha actual |

### 6.2 `autor`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_autor | INT UNSIGNED | PK, AI | |
| nombre | VARCHAR(100) | | NN, indexado |
| nacionalidad | VARCHAR(60) | | Opcional |
| biografia | TEXT | | Opcional (breve) |

### 6.3 `genero`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_genero | INT UNSIGNED | PK, AI | |
| nombre | VARCHAR(50) | UQ | NN |

### 6.4 `libro`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_libro | INT UNSIGNED | PK, AI | |
| titulo | VARCHAR(200) | | NN, indexado |
| isbn | CHAR(13) | UQ | Opcional (alta manual); `CHECK` 13 dígitos |
| editorial | VARCHAR(100) | | Opcional |
| anio_publicacion | SMALLINT | | Opcional; `CHECK` rango −3000…2100; indexado |
| num_paginas | SMALLINT UNSIGNED | | NN, `CHECK` > 0 |

### 6.5 `libro_autor` (M:N con atributo)
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_libro | INT UNSIGNED | PK, FK → libro | CASCADE |
| id_autor | INT UNSIGNED | PK, FK → autor | RESTRICT |
| rol | ENUM('autor_principal','coautor','traductor') | PK | NN, por defecto `autor_principal` |

### 6.6 `libro_genero`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_libro | INT UNSIGNED | PK, FK → libro | CASCADE |
| id_genero | INT UNSIGNED | PK, FK → genero | RESTRICT |

### 6.7 `ejemplar`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_ejemplar | INT UNSIGNED | PK, AI | |
| id_libro | INT UNSIGNED | FK → libro | NN |
| id_usuario | INT UNSIGNED | FK → usuario | NN, propietario |
| formato | ENUM('tapa_dura','tapa_blanda','bolsillo','ebook','audiolibro') | | NN |
| origen | ENUM('comprado','prestado','regalado') | | NN, por defecto `comprado` |
| estado_conservacion | ENUM('nuevo','bueno','aceptable','deteriorado') | | NN, por defecto `nuevo` |
| fecha_adquisicion | DATE | | NN, indexado |
| precio | DECIMAL(8,2) | | NULL si regalo/préstamo; `CHECK` ≥ 0 |

### 6.8 `lectura` (M:N Usuario–Ejemplar con atributos)
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_lectura | INT UNSIGNED | PK, AI | |
| id_usuario | INT UNSIGNED | FK → usuario | NN, lector |
| id_ejemplar | INT UNSIGNED | FK → ejemplar | NN |
| estado | ENUM('pendiente','leyendo','terminada','dejada') | | NN, por defecto `pendiente` |
| fecha_inicio | DATE | | Opcional |
| fecha_fin | DATE | | Opcional |
| paginas_leidas | SMALLINT UNSIGNED | | NN, por defecto 0 |
| puntuacion | TINYINT UNSIGNED | | Opcional; `CHECK` 1–5 |

`CHECK` de la tabla: fechas coherentes (RN-03) · pendiente ⇒ 0 páginas (RN-04) · leyendo ⇒ fecha_inicio · terminada ⇒ inicio, fin y puntuación (RN-02).
Índices: `(id_usuario, estado)`, `id_ejemplar`, `fecha_fin`.

### 6.9 `resena`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_resena | INT UNSIGNED | PK, AI | |
| id_lectura | INT UNSIGNED | FK → lectura, UQ | NN; una reseña por lectura |
| titulo | VARCHAR(120) | | Opcional |
| texto | TEXT | | NN |
| fecha_publicacion | DATE | | NN, por defecto la fecha actual |
| publica | BOOLEAN | | NN, por defecto verdadero (visible para amigos) |

### 6.10 `reto`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_reto | INT UNSIGNED | PK, AI | |
| nombre | VARCHAR(100) | | NN |
| descripcion | VARCHAR(255) | | Opcional |
| tipo_objetivo | ENUM('libros','paginas') | | NN, por defecto `libros` |
| objetivo | INT UNSIGNED | | NN, `CHECK` > 0 |
| fecha_inicio | DATE | | NN |
| fecha_fin | DATE | | NN, `CHECK` ≥ fecha_inicio |
| id_creador | INT UNSIGNED | FK → usuario | NN |

### 6.11 `usuario_reto` (M:N con atributos)
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_usuario | INT UNSIGNED | PK, FK → usuario | |
| id_reto | INT UNSIGNED | PK, FK → reto | |
| fecha_union | DATE | | NN, por defecto la fecha actual |
| objetivo_personal | INT UNSIGNED | | NULL = usa el del reto; `CHECK` > 0 |

### 6.12 `amistad` (M:N reflexiva con atributos)
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_solicitante | INT UNSIGNED | PK, FK → usuario | |
| id_destinatario | INT UNSIGNED | PK, FK → usuario | `CHECK` ≠ id_solicitante |
| estado | ENUM('pendiente','aceptada','rechazada') | | NN, por defecto `pendiente` |
| fecha_solicitud | DATE | | NN, por defecto la fecha actual |

### 6.13 `wishlist` (M:N con atributos)
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_usuario | INT UNSIGNED | PK, FK → usuario | |
| id_libro | INT UNSIGNED | PK, FK → libro | |
| fecha_alta | DATE | | NN, por defecto la fecha actual |
| prioridad | TINYINT UNSIGNED | | NN, por defecto 2; `CHECK` 1–3 (1 alta) |

## 7. Limitaciones conocidas

| Limitación | Motivo | Mitigación |
|------------|--------|------------|
| `paginas_leidas` puede superar `libro.num_paginas` | Una `CHECK` no puede mirar otra tabla | Validación en la aplicación (RN-10) o *trigger* como mejora |
| Una reseña puede colgar de una lectura *pendiente* | Idem | Validación en la aplicación (RN-11) |
| Amistad duplicada en sentido inverso (A→B y B→A) | La PK solo cubre un sentido | La aplicación consulta ambos sentidos antes de insertar |
