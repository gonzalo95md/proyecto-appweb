# 📚 BookShelf

**Personal library management and reading community.**
Group project, 1st term · Databases + Computer Systems · 1º DAM/DAW · Accedia Sevilla.

> *"Your app, your database, your deployment"*

**Members:** _(to fill in)_ · **Repository:** <https://github.com/niridium/proyecto-appweb> · **Board:** _(Trello link)_

## Project status

| Block | Status | Document / folder |
|-------|:------:|-------------------|
| Requirements | ✅ Draft | [`docs/01_requisitos.md`](docs/01_requisitos.md) |
| E/R diagram | ✅ Draft | [`docs/02_diseno_er.md`](docs/02_diseno_er.md) |
| Relational model + data dictionary | ✅ Draft | [`docs/03_modelo_relacional.md`](docs/03_modelo_relacional.md) |
| Scripts `01`, `02`, `03` | ✅ Tested on MariaDB 10.11 | [`sql/`](sql/) · [`docs/04_scripts_sql.md`](docs/04_scripts_sql.md) |
| Deployment (`compose.yml`, system user, phpMyAdmin) | 🟡 Written, needs a run on the target machine | [`docker/`](docker/) |
| Apache web container _(optional, T25)_ | 🟡 Written, needs a run on the target machine | [`docker/web/`](docker/web/) |
| UI mocks _(optional)_ | ⬜ Pending | `mocks/` |
| `04_consultas.sql` + sign-up flow _(optional)_ | ⬜ Pending | `sql/` |
| Written work (PDF) | ⬜ Pending | — |
| Prezi + defence | ⬜ Pending | — |
| Individual reports | ⬜ Pending | — |

## Repository structure

```text
.
├── README.md
├── docs/
│   ├── 00_uso_de_ia.md          # AI usage log (declaring it is mandatory)
│   ├── 01_requisitos.md
│   ├── 02_diseno_er.md
│   ├── 03_modelo_relacional.md
│   └── 04_scripts_sql.md
├── sql/
│   ├── 01_crear.sql             # DDL
│   ├── 02_usuarios.sql          # DCL
│   └── 03_datos.sql             # test data
└── docker/
    ├── compose.yml              # mariadb + phpmyadmin + web
    ├── Dockerfile.mariadb       # adds the system user
    ├── .env.example
    ├── phpmyadmin/config.user.inc.php
    └── web/public/              # index.html, docs/ (PDFs), downloads/
```

> Note: file names keep their original Spanish names so that links and Git history are not broken. Table and column names in the database are also Spanish; see the glossary in [`docs/03_modelo_relacional.md`](docs/03_modelo_relacional.md).

## Run the whole stack

From a clean machine:

```bash
cd docker
cp .env.example .env        # then edit MARIADB_ROOT_PASSWORD
podman compose up -d
```

| Service | URL | Notes |
|---------|-----|-------|
| phpMyAdmin | <http://localhost:8080> | Log in with `bookshelf-user` (see `sql/02_usuarios.sql`). Only the `bookshelf` database is visible. |
| Project web | <http://localhost:8081> | Apache `index.html`; put the PDFs in `docker/web/public/docs/`. |

The SQL scripts run **only on the first start** (empty volume). To start from scratch:

```bash
podman compose down -v && podman compose up -d
```

## Test the database without containers

```bash
mariadb -u root -p < sql/01_crear.sql
mariadb -u root -p < sql/02_usuarios.sql
mariadb -u root -p < sql/03_datos.sql
```

## Model in one line

13 tables: `usuario`, `autor`, `genero`, `libro`, `libro_autor`\*, `libro_genero`\*, `ejemplar`, `lectura`\*, `resena`, `reto`, `usuario_reto`\*, `amistad`\*, `wishlist`\*
(\* = junction table / association with its own attributes). Every table has its own `id_*` primary key.

## Teamwork rules

**Branches:** `main` only contains reviewed work. Each task goes in its own branch (`feat/er-model`, `feat/compose`, `docs/requirements`) and a *Pull Request* reviewed by **another** member of the group, so everybody knows every part (in the defence, anybody can be asked about anything).

**Commits:** imperative mood with a prefix: `feat:`, `fix:`, `docs:`, `sql:`, `deploy:`.

**Secrets:** the repository is public. **Never** commit real passwords: use `.env` (git-ignored) and an `.env.example` with sample values.

**Trello (suggested columns):** Backlog · In progress · In review · Done. Labels per block: `DB`, `SI`, `Optional`, `Written`, `Prezi`. Every card has an owner and a *reviewer*.

**Work split and knowledge sharing:** write down in Trello who does what from the start; the individual report asks for honesty about the split.

## AI usage

Declared in [`docs/00_uso_de_ia.md`](docs/00_uso_de_ia.md). **The Prezi presentation is not generated with AI.**

## Security notes

- `bookshelf-user` only has `SELECT/INSERT/UPDATE/DELETE` on `bookshelf.*`.
- `root` can only connect through the local socket inside the `mariadb` container (`MARIADB_ROOT_HOST=localhost`).
- The database port (3306) is **not** published.
- The password in `sql/02_usuarios.sql` is a **practice password**, declared as such in the written work.
- Password hashes and ISBNs in `sql/03_datos.sql` are sample data.
