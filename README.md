# 📚 BookShelf

> Gestión de biblioteca personal y comunidad de lectura

## Descripción

Aplicación web para gestionar tu librería personal: registrar libros y ejemplares,
seguer lecturas en curso, escribir reseñas, participar en retos de lectura y
compartir actividad con amigos.

## Funcionalidades

- Registrar libros por ISBN o manualmente
- Asociar múltiples autores (autores principales, coautores, traductores)
- Control de ejemplares físicos y digitales
- Seguimiento de lecturas con barra de progreso
- Reseñas con puntuación (1-5)
- Retos de lectura personalizados
- Estadísticas por género, autor, año y puntuación media
- Explorar la actividad de amigos

## Entidades del modelo de datos

| # | Entidad | Descripción |
|---|---------|-------------|
| 1 | **Libro** | título, ISBN, editorial, año, número de páginas |
| 2 | **Autor** | nombre, nacionalidad, biografía breve |
| 3 | **Género** | novela, ensayo, fantasy, ciencia ficción, historia… |
| 4 | **Ejemplar** | copia física/digital — estado, fecha de adquisición, precio, formato (tapa dura, bolsillo, ebook) |
| 5 | **Lectura** | usuario × ejemplar — fecha inicio, fecha fin, páginas leídas, puntuación, estado (leyendo / terminada / dejada) |
| 6 | **Reseña** | texto libre, puntuación, lectura asociada, fecha |
| 7 | **Reto** | nombre (ej. "50 libros en 2025"), objetivo numérico, periodo |
| 8 | **Amigo / Grupo** | nombre, email, Discord — para compartir lecturas |

### Relaciones muchas a muchas

- **Libro ↔ Autor** — múltiples autores por libro; atributo: `rol` (autor principal, coautor, traductor)
- **Ejemplar ↔ Usuario** a través de **Lectura** — páginas leídas, fecha inicio/fin, puntuación, estado

## Requisitos funcionales

1. Registrar un libro por ISBN o manualmente
2. Asociar uno o varios autores a un libro
3. Registrar un ejemplar nuevo (comprado / prestado / regalado)
4. Marcar un libro como "leyendo" con seguimiento de páginas
5. Completar una lectura con fecha fin y puntuación (1-5)
6. Escribir una reseña sobre una lectura
7. Ver estadísticas: libros leídos al año, páginas totales, media de puntuación, distribución por género
8. Crear y seguir un reto de lectura
9. Buscar libros por autor, género o año
10. Filtrar la librería por estado (leyendo / pendiente / terminada)
11. Ver qué están leyendo los amigos
12. Consultar libros sin leer comprados hace más de 1 año

## Consultas de ejemplo

- **SELECT** — libros leídos por género con nota media, retos activos, libros sin leer de >1 año, autores con más obras
- **INSERT** — nueva lectura, nueva reseña, nuevo reto
- **UPDATE** — progreso de páginas, puntuación, fecha de finalización
- **DELETE** — eliminar reseña, quitar de wishlist

## Mocks de interfaz

1. **Dashboard** — libros leídos este año, lecturas en curso, progreso de retos
2. **Catálogo** — grid de portadas con filtros
3. **Ficha de libro** — autores, ejemplares, estado actual
4. **Seguimiento de lectura** — barra de progreso, fechas, notas
5. **Reseñas** — lista con puntuaciones y texto
6. **Estadísticas** — gráficos por género y media de notas

## Estado del proyecto

| Bloque | Estado | Documento / carpeta |
|--------|:------:|---------------------|
| Requisitos | ✅ Borrador | [`docs/01_requisitos.md`](docs/01_requisitos.md) |
| Diagrama E/R | ✅ Borrador | [`docs/02_diseno_er.md`](docs/02_diseno_er.md) |
| Modelo relacional + diccionario | ✅ Borrador | [`docs/03_modelo_relacional.md`](docs/03_modelo_relacional.md) |
| Scripts `01`, `02`, `03` | ✅ Probados en MariaDB 10.11 | [`sql/`](sql/) · [`docs/04_scripts_sql.md`](docs/04_scripts_sql.md) |
| Despliegue (`compose.yml`, usuario del sistema) | ⬜ Pendiente | `deploy/` |
| Mocks de pantallas _(opcional)_ | ⬜ Pendiente | `mocks/` |
| Consultas `04_consultas.sql` + flujo de alta _(opcional)_ | ⬜ Pendiente | `sql/` |
| Contenedor web Apache _(opcional)_ | ⬜ Pendiente | `deploy/web/` |
| Trabajo escrito (PDF) | ⬜ Pendiente | — |
| Prezi + defensa | ⬜ Pendiente | — |
| Partes individuales | ⬜ Pendiente | — |

## Estructura del repositorio

```text
bookshelf/
├── README.md
├── docs/
│   ├── 00_uso_de_ia.md          # registro de uso de IA (obligatorio declararlo)
│   ├── 01_requisitos.md
│   ├── 02_diseno_er.md
│   ├── 03_modelo_relacional.md
│   └── 04_scripts_sql.md
├── sql/
│   ├── 01_crear.sql             # DDL
│   ├── 02_usuarios.sql          # DCL
│   └── 03_datos.sql             # datos de prueba
├── deploy/                      # (pendiente) compose.yml, Dockerfile, .env.example
└── mocks/                       # (pendiente, opcional)
```

## Modelo en una línea

13 tablas: `usuario`, `autor`, `genero`, `libro`, `libro_autor`\*, `libro_genero`, `ejemplar`, `lectura`\*, `resena`, `reto`, `usuario_reto`\*, `amistad`\*, `wishlist`\*
(\* = M:N con atributos propios).

## Probar la base de datos

```bash
mariadb -u root -p < sql/01_crear.sql
mariadb -u root -p < sql/02_usuarios.sql
mariadb -u root -p < sql/03_datos.sql
```

## Normas de trabajo en equipo

**Ramas:** `main` solo contiene lo revisado. Cada tarea en su rama (`feat/modelo-er`, `feat/compose`, `docs/requisitos`) y *Pull Request* revisado por **otro** miembro del grupo. Así todos conocen todas las partes (en la defensa se pregunta a cualquiera de cualquier cosa).

**Commits:** mensajes en imperativo y con prefijo: `feat:`, `fix:`, `docs:`, `sql:`, `deploy:`.

**Secretos:** el repositorio es público. **Nunca** se suben contraseñas reales: se usa `.env` (en `.gitignore`) y un `.env.example` con valores de ejemplo.

**Trello (columnas sugeridas):** Backlog · En curso · En revisión · Hecho. Etiquetas por bloque: `BD`, `SI`, `Opcional`, `Escrito`, `Prezi`. Cada tarjeta lleva responsable y *revisor*.

**Reparto y conocimiento:** apuntad en Trello quién hace qué desde el principio; la parte individual pide honestidad sobre el reparto.

## Uso de IA

Declarado en [`docs/00_uso_de_ia.md`](docs/00_uso_de_ia.md). **La presentación de Prezi no se genera con IA.**

## Seguridad

- `bookshelf_app` tiene solo `SELECT/INSERT/UPDATE/DELETE` sobre `bookshelf.*`.
- La contraseña de `02_usuarios.sql` es un marcador.
- Los hashes y los ISBN de `03_datos.sql` son de ejemplo.
