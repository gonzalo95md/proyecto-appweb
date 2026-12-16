# 00 · AI usage log

> The assignment allows AI as a tool (documentation, command testing) **as long as it is declared** in the written work and in each individual report. This log is the basis for section 8 of the written work.
> **The Prezi presentation is written by the group, without AI.**

## Group rules

1. Everything handed in must be **explainable in the defence** by any member, even if an AI generated or suggested it.
2. Every time AI is used for something that ends up in the repository, add a row to the table.
3. What the AI proposes is **reviewed and tested** before being accepted (scripts are run, diagrams are compared with the script).

## Log

| Date | Tool | What for | What was accepted / changed | Reviewed by |
|------|------|----------|-----------------------------|-------------|
| 2026-12-13 | Claude (Anthropic) | Review of the idea against the assignment; data model proposal (13 tables) | Model accepted; `usuario`, `libro_genero`, `usuario_reto`, `amistad` and `wishlist` were added | _(pending)_ |
| 2026-12-13 | Claude (Anthropic) | Draft of `01_crear.sql`, `02_usuarios.sql`, `03_datos.sql`; tested on MariaDB 10.11 | Group changes: `BIGINT` ids, own PK in every table, year as `SMALLINT`, optional copy fields | _(pending)_ |
| 2026-12-13 | Claude (Anthropic) | Draft of the Markdown documentation (`docs/01`–`04`, README) | Pending group review | _(pending)_ |
| 2026-12-16 | Claude (Anthropic) | Review of `compose.yml`, `Dockerfile.mariadb`, `containers.typ`; Apache `web` container (T25); translation of the Markdown to English | Applied after group discussion (see PR); needs a real run with Podman | _(pending)_ |

## To do by the group

- Read and understand every script and design decision (the defence asks anyone about anything).
- Put real names in the "Reviewed by" column.
- Reflect this AI usage in each member's **individual report**.
