# 01 · Análisis de requisitos

> **Proyecto:** BookShelf · **Módulos:** Bases de Datos + Sistemas Informáticos (1º DAM/DAW, Accedia Sevilla)
> **Estado:** borrador v1 · **Apartado del trabajo escrito:** 2

## 1. Descripción del dominio

**BookShelf** es una aplicación web para gestionar la biblioteca personal de cada lector y compartir su actividad lectora con una comunidad de amigos.

El punto de partida es el **libro** como obra (título, ISBN, editorial, año, número de páginas), escrito por uno o varios **autores** que pueden tener distintos roles: autor principal, coautor o traductor. Cada libro se clasifica en uno o varios **géneros** (novela, ensayo, fantasía, ciencia ficción, historia…).

Cada usuario posee **ejemplares**: copias concretas de un libro, ya sean físicas (tapa dura, tapa blanda, bolsillo) o digitales (ebook, audiolibro). Del ejemplar interesa cómo llegó a la estantería (comprado, prestado o regalado), su estado de conservación, la fecha de adquisición y el precio pagado.

Sobre los ejemplares el usuario registra **lecturas**: cuándo empezó, cuándo terminó, cuántas páginas lleva, en qué estado está (pendiente, leyendo, terminada o dejada) y qué puntuación (1-5) le da al terminarla. Una lectura terminada puede acompañarse de una **reseña** con texto libre. Un mismo ejemplar puede leerse varias veces, y también puede leerlo otro usuario al que se le haya prestado.

Los usuarios pueden marcar libros en su **lista de deseos** (*wishlist*), crear y unirse a **retos de lectura** ("12 libros en 2026", "5.000 páginas") y establecer **amistades** con otros usuarios para ver qué están leyendo y qué reseñas publican. Por último, la aplicación calcula **estadísticas** (libros por año, páginas totales, nota media, distribución por género).

**Alcance fuera del proyecto:** autenticación real, subida de portadas, recomendaciones automáticas e integración con APIs externas de ISBN. La base de datos guarda lo necesario para que la aplicación los implemente, pero no se desarrollan en esta entrega.

## 2. Requisitos funcionales

| ID | Requisito | Entidades implicadas |
|----|-----------|----------------------|
| **RF-01** | Registrar un libro por ISBN o manualmente (el ISBN es opcional). | `libro` |
| **RF-02** | Asociar uno o varios autores a un libro indicando su rol (autor principal, coautor, traductor). | `libro_autor`, `autor` |
| **RF-03** | Clasificar un libro en uno o varios géneros. | `libro_genero`, `genero` |
| **RF-04** | Registrar un ejemplar nuevo (comprado, prestado o regalado) con formato, estado, fecha y precio. | `ejemplar` |
| **RF-05** | Marcar un libro como «leyendo» y actualizar el seguimiento de páginas leídas. | `lectura` |
| **RF-06** | Completar una lectura con fecha de fin y puntuación (1-5). | `lectura` |
| **RF-07** | Escribir una reseña sobre una lectura. | `resena` |
| **RF-08** | Ver estadísticas: libros leídos al año, páginas totales, media de puntuación y distribución por género. | `lectura`, `libro`, `libro_genero` |
| **RF-09** | Crear un reto de lectura y unirse a él (con objetivo opcional personalizado); consultar el progreso. | `reto`, `usuario_reto` |
| **RF-10** | Buscar libros por autor, género o año de publicación. | `libro`, `autor`, `genero` |
| **RF-11** | Filtrar la librería personal por estado (pendiente / leyendo / terminada / dejada). | `lectura` |
| **RF-12** | Ver qué están leyendo los amigos. | `amistad`, `lectura` |
| **RF-13** | Consultar los libros sin leer comprados hace más de 1 año. | `ejemplar`, `lectura` |
| **RF-14** | Enviar, aceptar o rechazar solicitudes de amistad. | `amistad` |
| **RF-15** | Gestionar la lista de deseos (añadir y quitar libros, con prioridad). | `wishlist` |
| **RF-16** | Registrar usuarios con nombre de usuario y email únicos. | `usuario` |

## 3. Reglas de negocio

| ID | Regla | Cómo se garantiza |
|----|-------|-------------------|
| RN-01 | La puntuación de una lectura está entre 1 y 5. | `CHECK` en `lectura` |
| RN-02 | Una lectura *terminada* debe tener fecha de inicio, fecha de fin y puntuación. | `CHECK` en `lectura` |
| RN-03 | La fecha de fin no puede ser anterior a la de inicio. | `CHECK` en `lectura` |
| RN-04 | Una lectura *pendiente* tiene 0 páginas leídas. | `CHECK` en `lectura` |
| RN-05 | Una lectura tiene como máximo una reseña. | `UNIQUE` en `resena.id_lectura` |
| RN-06 | El ISBN, si existe, tiene 13 dígitos y es único. | `UNIQUE` + `CHECK` en `libro` |
| RN-07 | Nadie puede ser amigo de sí mismo. | `CHECK` en `amistad` |
| RN-08 | Un usuario no puede repetir la misma solicitud de amistad ni el mismo libro en la wishlist. | `UNIQUE` sobre la pareja de FK |
| RN-09 | El objetivo de un reto es positivo y su fecha de fin no precede a la de inicio. | `CHECK` en `reto` |
| RN-10 | Las páginas leídas no pueden superar las del libro. | **Aplicación** (una `CHECK` no puede consultar otra tabla) |
| RN-11 | Solo se reseñan lecturas *terminadas* o *dejadas*. | **Aplicación** |
| RN-12 | El progreso de un reto se calcula, no se almacena. | Consulta sobre `lectura` |

## 4. Requisitos no funcionales (resumen)

- La base de datos corre en un contenedor **MariaDB** desplegable con un solo comando.
- El usuario de aplicación solo puede hacer `SELECT/INSERT/UPDATE/DELETE` sobre `bookshelf`.
- Las contraseñas de usuario se guardan como *hash*, nunca en claro.
- Juego de caracteres `utf8mb4` para soportar acentos y símbolos.

## 5. Trazabilidad

Cada requisito se refleja en tablas concretas (tercera columna de la sección 2). En `04_consultas.sql` (parte opcional) se enlazará cada consulta con su `RF-xx` y con la pantalla del mock correspondiente.
