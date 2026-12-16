# 01 · Requirements analysis

> **Project:** BookShelf · **Modules:** Databases + Computer Systems (1º DAM/DAW, Accedia Sevilla)
> **Status:** draft v2 · **Written-work section:** 2

## 1. Domain description

**BookShelf** is a web application to manage each reader's personal library and share their reading activity with a community of friends.

The starting point is the **book** as a work (title, ISBN, publisher, year, number of pages), written by one or more **authors** who can have different roles: main author, co-author or translator. Each book is classified into one or more **genres** (novel, essay, fantasy, science fiction, history…).

Every user owns **copies** (*ejemplares*): concrete copies of a book, either physical (hardcover, paperback, pocket) or digital (ebook, audiobook). For a copy we care about how it reached the shelf (bought, borrowed or gifted), its condition, the acquisition date and the price paid.

On those copies the user records **readings** (*lecturas*): when they started, when they finished, how many pages they have read, the status (pending, reading, finished or abandoned) and the score (1-5) given at the end. A finished reading can come with a **review** (*reseña*) in free text. The same copy can be read several times, and it can also be read by another user to whom it has been lent.

Users can add books to their **wishlist**, create and join **reading challenges** ("12 books in 2026", "5,000 pages") and become **friends** with other users to see what they are reading and which reviews they publish. Finally, the application computes **statistics** (books per year, total pages, average score, distribution by genre).

**Out of scope:** real authentication, cover uploads, automatic recommendations and integration with external ISBN APIs. The database stores what is needed for the application to implement them, but they are not developed in this delivery.

## 2. Functional requirements

| ID | Requirement | Tables involved |
|----|-------------|-----------------|
| **RF-01** | Register a book by ISBN or manually (the ISBN is optional). | `libro` |
| **RF-02** | Link one or more authors to a book, with their role (main author, co-author, translator). | `libro_autor`, `autor` |
| **RF-03** | Classify a book into one or more genres. | `libro_genero`, `genero` |
| **RF-04** | Register a new copy (bought, borrowed or gifted) with format, condition, date and price. | `ejemplar` |
| **RF-05** | Mark a book as "reading" and update the pages-read tracking. | `lectura` |
| **RF-06** | Complete a reading with an end date and a score (1-5). | `lectura` |
| **RF-07** | Write a review about a reading. | `resena` |
| **RF-08** | View statistics: books read per year, total pages, average score and distribution by genre. | `lectura`, `libro`, `libro_genero` |
| **RF-09** | Create a reading challenge and join it (with an optional personal goal); check progress. | `reto`, `usuario_reto` |
| **RF-10** | Search books by author, genre or publication year. | `libro`, `autor`, `genero` |
| **RF-11** | Filter the personal library by status (pending / reading / finished / abandoned). | `lectura` |
| **RF-12** | See what friends are reading. | `amistad`, `lectura` |
| **RF-13** | List unread books bought more than 1 year ago. | `ejemplar`, `lectura` |
| **RF-14** | Send, accept or reject friend requests. | `amistad` |
| **RF-15** | Manage the wishlist (add and remove books, with priority). | `wishlist` |
| **RF-16** | Register users with a unique username and email. | `usuario` |

## 3. Business rules

| ID | Rule | How it is enforced |
|----|------|--------------------|
| RN-01 | The score of a reading is between 1 and 5. | `CHECK` on `lectura` |
| RN-02 | A *finished* reading must have a start date, an end date and a score. | `CHECK` on `lectura` |
| RN-03 | The end date cannot be earlier than the start date. | `CHECK` on `lectura` |
| RN-04 | A *pending* reading has 0 pages read and no dates. | `CHECK` on `lectura` |
| RN-05 | A reading has at most one review. | `UNIQUE` on `resena.id_lectura` |
| RN-06 | The ISBN, if present, has the right format and is unique. | `UNIQUE` + `CHECK` on `libro` |
| RN-07 | Nobody can be their own friend. | `CHECK` on `amistad` |
| RN-08 | A user cannot repeat the same friend request or the same book in the wishlist. | `UNIQUE` on the FK pair |
| RN-09 | A challenge goal is positive and its end date is not before its start date. | `CHECK` on `reto` |
| RN-10 | Pages read cannot exceed the pages of the book. | **Application** (a `CHECK` cannot query another table) |
| RN-11 | Only *finished* or *abandoned* readings get reviewed. | **Application** |
| RN-12 | Challenge progress is computed, not stored. | Query over `lectura` |

## 4. Non-functional requirements (summary)

- The database runs in a **MariaDB** container that can be deployed with a single command.
- The application user can only do `SELECT/INSERT/UPDATE/DELETE` on `bookshelf`.
- User passwords are stored as a *hash*, never in plain text.
- `utf8mb4` character set to support accents and symbols.

## 5. Traceability

Each requirement maps to specific tables (third column of section 2). In `04_consultas.sql` (optional part) every query will be linked to its `RF-xx` and to the matching mock screen.
