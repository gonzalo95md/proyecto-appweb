# 03 · Modelo relacional y diccionario de datos

> **Apartado del trabajo escrito:** 3 · **Fuente de verdad:** [`sql/01_crear.sql`](../sql/01_crear.sql)
> Si cambia el script, hay que actualizar este documento (y viceversa).

## 1. Paso de E/R a tablas

Reglas aplicadas:

1. **Entidad → tabla**, con su identificador como clave primaria (PK) autoincremental. **Criterio del grupo: toda tabla, incluidas las de relación, tiene su propio `id_*` como PK única** (`BIGINT UNSIGNED AUTO_INCREMENT`).
2. **Relación 1:N → clave ajena (FK)** en el lado «N» (`ejemplar.id_libro`, `ejemplar.id_usuario`, `reto.id_creador`).
3. **Relación 1:1 → FK con `UNIQUE`** en el lado dependiente (`resena.id_lectura`).
4. **Relación M:N → tabla intermedia** con **PK propia** y las dos FK más los atributos de la relación (`libro_autor`, `libro_genero`, `usuario_reto`, `amistad`, `wishlist`). La pareja de FK (en `libro_autor`, el trío con `rol`) se protege con una restricción `UNIQUE` para no repetir filas.
5. **M:N con atributos y vida propia → entidad asociativa** con PK propia (`lectura`): permite relecturas y que se le cuelgue una reseña.

**Resultado: 13 tablas** (el mínimo del enunciado es 8).

## 2. Esquema relacional

En cada tabla, el primer atributo es la PK (siempre un `id_*` propio) · `#` = FK · `*` = UNIQUE.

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

* = UNIQUE
```

## 3. Diagrama del modelo relacional

```mermaid
%%{init: {'theme':'dark'}}%%
erDiagram
    usuario  ||--o{ reto         : "crea"
    usuario  ||--o{ usuario_reto : "participa"
    reto     ||--o{ usuario_reto : "tiene"
    usuario  ||--o{ amistad      : "solicita"
    usuario  ||--o{ amistad      : "recibe"
    usuario  ||--o{ wishlist     : "desea"
    libro    ||--o{ wishlist     : "aparece"
    usuario  ||--o{ lectura      : "realiza"
    usuario  ||--o{ ejemplar     : "posee"
    libro    ||--o{ ejemplar     : "copia"
    ejemplar ||--o{ lectura      : "se lee"
    lectura  ||--o| resena       : "genera"
    libro    ||--o{ libro_autor  : "tiene"
    autor    ||--o{ libro_autor  : "escribe"
    libro    ||--o{ libro_genero : "pertenece"
    genero   ||--o{ libro_genero : "clasifica"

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
        date fecha_adquisicion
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

> *Figura 2.* Modelo relacional (resumen de claves; las columnas completas están en el diccionario).

## 4. Normalización

### Primera forma normal (1FN)
Todos los atributos son atómicos y no hay grupos repetitivos. Lo que en el planteamiento inicial podía ser una lista (varios autores, varios géneros) se movió a tablas intermedias (`libro_autor`, `libro_genero`).

### Segunda forma normal (2FN)
Todas las tablas tienen una PK simple (`id_*`), por lo que no puede haber dependencias parciales. Aun así, en las tablas de relación se comprueba que sus atributos dependen de **la pareja completa** de FK y no de una sola, que es lo que protege la restricción `UNIQUE`:
- `usuario_reto`: `fecha_union` y `objetivo_personal` dependen de (usuario, reto).
- `amistad`, `wishlist`: sus atributos dependen de la pareja completa.
- `libro_autor`: `rol` forma parte de la clave candidata (libro, autor, rol).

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
- **PK propia en todas las tablas, también en las de relación.** Criterio uniforme del grupo: cualquier fila se identifica con un solo `id`. Para no perder la protección contra duplicados, la pareja de FK es `UNIQUE`. En `libro_autor` el `UNIQUE` incluye `rol`: una persona puede ser autora y traductora del mismo libro, pero no aparecer dos veces con el mismo rol.
- **`amistad` con un solo registro por solicitud.** La aplicación debe consultar en ambos sentidos para saber si dos usuarios son amigos.
- **`anio_publicacion` como `SMALLINT` (no `YEAR`).** `YEAR` en MariaDB solo admite 1901-2155 y no permitiría registrar clásicos anteriores (p. ej. de 1605).

## 5. Acciones referenciales (FK)

| Tabla.FK → Padre | ON DELETE | Razón |
|------------------|-----------|-------|
| `ejemplar.id_libro` → `libro` | RESTRICT | No se borra un libro que alguien tiene en su estantería. |
| `ejemplar.id_usuario` → `usuario` | CASCADE | Al borrar un usuario desaparecen sus ejemplares. |
| `lectura.id_usuario` → `usuario` | CASCADE | Una lectura no tiene sentido sin lector. |
| `lectura.id_ejemplar` → `ejemplar` | RESTRICT | No se borra un ejemplar con lecturas registradas (historial). |
| `resena.id_lectura` → `lectura` | CASCADE | La reseña depende de su lectura. |
| `libro_autor.*`, `libro_genero.*` → `libro`, `autor`, `genero` | RESTRICT | Para borrar un libro hay que quitar antes sus autores y géneros (decisión del grupo). |
| `reto.id_creador` → `usuario` | CASCADE | — |
| `usuario_reto`, `amistad`, `wishlist` → padres | CASCADE | Tablas de relación puras. |

> **Nota técnica:** en `amistad` las FK usan `ON UPDATE RESTRICT` porque MariaDB no permite una `CHECK` (`id_solicitante <> id_destinatario`) sobre columnas con `ON UPDATE CASCADE` (error 1901). Los identificadores nunca se modifican, así que no tiene efecto práctico.

## 6. Diccionario de datos

Leyenda: **PK** clave primaria · **FK** clave ajena · **UQ** único · **NN** `NOT NULL` · **AI** autoincremental.

### 6.1 `usuario`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_usuario | BIGINT UNSIGNED | PK, AI | |
| nombre_usuario | VARCHAR(30) | UQ | NN |
| email | VARCHAR(120) | UQ | NN, `CHECK` formato básico |
| password_hash | VARCHAR(255) | | NN. Hash, nunca texto plano |
| discord | VARCHAR(40) | | Opcional |
| fecha_registro | DATETIME | | NN, por defecto fecha y hora actuales |

### 6.2 `autor`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_autor | BIGINT UNSIGNED | PK, AI | |
| nombre | VARCHAR(100) | | NN, indexado |
| nacionalidad | VARCHAR(60) | | Opcional |
| biografia | TEXT | | Opcional (breve) |

### 6.3 `genero`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_genero | BIGINT UNSIGNED | PK, AI | |
| nombre | VARCHAR(50) | UQ | NN |

### 6.4 `libro`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_libro | BIGINT UNSIGNED | PK, AI | |
| titulo | VARCHAR(200) | | NN, indexado |
| isbn | VARCHAR(17) | UQ | Opcional (alta manual); `CHECK`: 10-17 caracteres (dígitos, X y guiones) |
| editorial | VARCHAR(100) | | Opcional |
| anio_publicacion | SMALLINT | | Opcional; `CHECK` rango −3000…2100; indexado |
| num_paginas | SMALLINT UNSIGNED | | NN, `CHECK` > 0 |

### 6.5 `libro_autor` (M:N con atributo)
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_libro_autor | BIGINT UNSIGNED | PK, AI | |
| id_libro | BIGINT UNSIGNED | FK → libro | NN, RESTRICT |
| id_autor | BIGINT UNSIGNED | FK → autor | NN, RESTRICT |
| rol | ENUM('autor_principal','coautor','traductor') | | NN, por defecto `autor_principal`. `UNIQUE (id_libro, id_autor, rol)` |

### 6.6 `libro_genero`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_libro_genero | BIGINT UNSIGNED | PK, AI | |
| id_libro | BIGINT UNSIGNED | FK → libro | NN, RESTRICT. `UNIQUE (id_libro, id_genero)` |
| id_genero | BIGINT UNSIGNED | FK → genero | NN, RESTRICT |

### 6.7 `ejemplar`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_ejemplar | BIGINT UNSIGNED | PK, AI | |
| id_libro | BIGINT UNSIGNED | FK → libro | NN |
| id_usuario | BIGINT UNSIGNED | FK → usuario | NN, propietario |
| formato | ENUM('tapa_dura','tapa_blanda','bolsillo','ebook','audiolibro') | | NN |
| origen | ENUM('comprado','prestado','regalado') | | NN, por defecto `comprado` |
| estado_conservacion | ENUM('nuevo','bueno','aceptable','deteriorado') | | Opcional |
| fecha_adquisicion | DATETIME | | Opcional, indexado |
| precio | DECIMAL(6,2) | | NULL si regalo/préstamo; `CHECK` ≥ 0 |

### 6.8 `lectura` (M:N Usuario–Ejemplar con atributos)
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_lectura | BIGINT UNSIGNED | PK, AI | |
| id_usuario | BIGINT UNSIGNED | FK → usuario | NN, lector |
| id_ejemplar | BIGINT UNSIGNED | FK → ejemplar | NN |
| estado | ENUM('pendiente','leyendo','terminada','dejada') | | NN, por defecto `pendiente` |
| fecha_inicio | DATE | | Opcional |
| fecha_fin | DATE | | Opcional |
| paginas_leidas | SMALLINT UNSIGNED | | NN, por defecto 0 |
| puntuacion | TINYINT UNSIGNED | | Opcional; `CHECK` 1–5 |

`CHECK` de la tabla: fechas coherentes (RN-03) · pendiente ⇒ 0 páginas y sin fechas (RN-04) · leyendo ⇒ con inicio y sin fin · dejada ⇒ con inicio · terminada ⇒ inicio, fin y puntuación (RN-02).
Índices: `(id_usuario, estado)`, `id_ejemplar`, `fecha_fin`.

### 6.9 `resena`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_resena | BIGINT UNSIGNED | PK, AI | |
| id_lectura | BIGINT UNSIGNED | FK → lectura, UQ | NN; una reseña por lectura |
| titulo | VARCHAR(120) | | Opcional |
| texto | TEXT | | NN |
| fecha_publicacion | DATE | | NN, por defecto la fecha actual |
| publica | BOOLEAN | | NN, por defecto verdadero (visible para amigos) |

### 6.10 `reto`
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_reto | BIGINT UNSIGNED | PK, AI | |
| nombre | VARCHAR(100) | | NN |
| descripcion | VARCHAR(255) | | Opcional |
| tipo_objetivo | ENUM('libros','paginas') | | NN, por defecto `libros` |
| objetivo | INT UNSIGNED | | NN, `CHECK` > 0 |
| fecha_inicio | DATE | | NN |
| fecha_fin | DATE | | NN, `CHECK` ≥ fecha_inicio |
| id_creador | BIGINT UNSIGNED | FK → usuario | NN |

### 6.11 `usuario_reto` (M:N con atributos)
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_usuario_reto | BIGINT UNSIGNED | PK, AI | |
| id_usuario | BIGINT UNSIGNED | FK → usuario | NN. `UNIQUE (id_usuario, id_reto)` |
| id_reto | BIGINT UNSIGNED | FK → reto | NN |
| fecha_union | DATE | | NN, por defecto la fecha actual |
| objetivo_personal | INT UNSIGNED | | NULL = usa el del reto; `CHECK` > 0 |

### 6.12 `amistad` (M:N reflexiva con atributos)
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_amistad | BIGINT UNSIGNED | PK, AI | |
| id_solicitante | BIGINT UNSIGNED | FK → usuario | NN. `UNIQUE (id_solicitante, id_destinatario)` |
| id_destinatario | BIGINT UNSIGNED | FK → usuario | NN, `CHECK` ≠ id_solicitante |
| estado | ENUM('pendiente','aceptada','rechazada') | | NN, por defecto `pendiente` |
| fecha_solicitud | DATE | | NN, por defecto la fecha actual |

### 6.13 `wishlist` (M:N con atributos)
| Columna | Tipo | Claves | Restricciones / notas |
|---------|------|--------|-----------------------|
| id_wishlist | BIGINT UNSIGNED | PK, AI | |
| id_usuario | BIGINT UNSIGNED | FK → usuario | NN. `UNIQUE (id_usuario, id_libro)` |
| id_libro | BIGINT UNSIGNED | FK → libro | NN |
| fecha_alta | DATE | | NN, por defecto la fecha actual |
| prioridad | TINYINT UNSIGNED | | NN, por defecto 2; `CHECK` 1–3 (1 alta) |

## 7. Limitaciones conocidas

| Limitación | Motivo | Mitigación |
|------------|--------|------------|
| `paginas_leidas` puede superar `libro.num_paginas` | Una `CHECK` no puede mirar otra tabla | Validación en la aplicación (RN-10) o *trigger* como mejora |
| Una reseña puede colgar de una lectura *pendiente* | Idem | Validación en la aplicación (RN-11) |
| Amistad duplicada en sentido inverso (A→B y B→A) | La PK solo cubre un sentido | La aplicación consulta ambos sentidos antes de insertar |
