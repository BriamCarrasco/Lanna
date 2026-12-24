# Modelo y diccionario de datos — Lanna

**Versión documentada:** `0.1.0+1` (sin versiones publicadas todavía) · **Esquema:** `schemaVersion` 21

Estado actual de la base de datos local de Lanna (SQLite, a través de Drift), reconstruido desde las 9 tablas de `lib/data/local/tables.dart`, el código generado `lib/data/local/app_database.g.dart` y los 18 bloques de migración de `onUpgrade` (no hay bloque para la versión 4) en `lib/data/local/app_database.dart` (de la versión 1 a la 20). Cubre también los datos que viven fuera de la base (portadas, caché, conteo de páginas) y el formato del archivo de progreso que exporta la app.

Es para contribuyentes: quien toca el esquema, escribe una migración, cambia la importación o el respaldo, o diagnostica un problema de datos. Para saber cómo se respaldan y recuperan estos datos, ver el [plan de respaldos y recuperación](../07-operacion/PLAN-DE-RESPALDOS-Y-RECUPERACION.md). Para la estructura del código, ver el [documento de arquitectura](../02-arquitectura/DOCUMENTO-DE-ARQUITECTURA.md).

Todo lo de este documento es *Observado* en el código (análisis estático, sin ejecutar la app ni las pruebas), salvo lo que se marca de otra forma. Si el esquema cambia, este documento se actualiza desde las migraciones nuevas.

## Índice

1. [Modelo de datos](#1-modelo-de-datos)
2. [Cómo usar este documento para diagnosticar un problema](#2-cómo-usar-este-documento-para-diagnosticar-un-problema)
3. [Convenciones generales](#3-convenciones-generales)
4. [Tablas](#4-tablas)
5. [Funciones, procedimientos y triggers](#5-funciones-procedimientos-y-triggers)
6. [Enums y catálogos](#6-enums-y-catálogos)
7. [Vistas](#7-vistas)
8. [Almacenamiento de archivos](#8-almacenamiento-de-archivos)
9. [Limitaciones conocidas y particularidades históricas](#9-limitaciones-conocidas-y-particularidades-históricas)
10. [Archivo de progreso (`lanna-progress`)](#10-archivo-de-progreso-lanna-progress)

## 1. Modelo de datos

Lanna no tiene servidor ni cuentas: todos los datos son del usuario y viven en su dispositivo. La base guarda *qué libros hay* (y dónde están sus archivos), *cómo va la lectura* de cada uno y *las preferencias* de la app. Los archivos de los libros no entran en la base: Lanna los lee en su sitio, desde las carpetas que eligió el usuario.

### 1.1. Entidades

| Entidad | Qué representa | Tabla SQL | Dueño del dato |
|---|---|---|---|
| Carpeta de la biblioteca | Una carpeta que el usuario eligió para que Lanna lea sus libros en su sitio | `library_folders` | Esta app (la ubicación la elige el usuario) |
| Libro | Un archivo EPUB, PDF, CBZ o CBR de la biblioteca, con sus metadatos y estado | `books` | Esta app (el archivo es del usuario y no se modifica) |
| Progreso | La última posición leída de un libro | `reading_progress` | Esta app |
| Marcador | Una posición guardada a mano dentro de un libro | `bookmarks` | Esta app |
| Subrayado | Un fragmento marcado con color, con nota opcional | `highlights` | Esta app |
| Colección | Una lista de libros con nombre, creada por el usuario | `collections` | Esta app |
| Entrada de colección | La pertenencia de un libro a una colección | `collection_entries` | Esta app |
| Preferencias | Ajustes del lector y de la app (tema, letra, meta diaria, idioma…); una sola fila | `reader_prefs` | Esta app |
| Sesión de lectura | Un tramo de lectura activa, para las estadísticas | `reading_sessions` | Esta app |

### 1.2. Diagrama entidad-relación

```mermaid
erDiagram
    library_folders |o--o{ books : "contiene (folder_id, nulo = libro importado antiguo)"
    books ||--o| reading_progress : "tiene (book_id es la PK)"
    books ||--o{ bookmarks : "tiene"
    books ||--o{ highlights : "tiene"
    books ||--o{ reading_sessions : "registra"
    books ||--o{ collection_entries : "pertenece"
    collections ||--o{ collection_entries : "agrupa"

    library_folders {
        text id PK
        text location UK
    }
    books {
        text id PK
        text folder_id FK
        text content_hash
    }
    reading_progress {
        text book_id PK, FK
    }
    bookmarks {
        text id PK
        text book_id FK
    }
    highlights {
        text id PK
        text book_id FK
    }
    reading_sessions {
        integer id PK
        text book_id FK
    }
    collections {
        text id PK
    }
    collection_entries {
        text collection_id PK, FK
        text book_id PK, FK
    }
    reader_prefs {
        integer id PK
    }
```

`reader_prefs` no se relaciona con ninguna tabla: tiene una sola fila (`id = 0`).

Todas las claves foráneas son `ON DELETE CASCADE` y se cumplen porque la base se abre con `PRAGMA foreign_keys = ON` (`beforeOpen` en `app_database.dart`).

### 1.3. Ciclo de vida

#### Libro

Un libro tiene dos indicadores independientes: `available` (el archivo está donde Lanna lo espera) y `hidden` (el usuario lo archivó). Además lleva dos marcas que no son estados: favorito (`favorited_at`) y terminado (`finished_at`).

```mermaid
stateDiagram-v2
    [*] --> Disponible: el escaneo encuentra un archivo con huella nueva
    Disponible --> NoDisponible: el escaneo no lo encuentra o la carpeta no responde
    NoDisponible --> Disponible: reaparece con la misma huella (en esa u otra carpeta)
    Disponible --> Archivado: Archivar
    Archivado --> Disponible: restaurar desde Libros archivados
    Disponible --> [*]: Eliminar del dispositivo o Quitar carpeta
    Archivado --> [*]: Eliminar del dispositivo o Quitar carpeta
    NoDisponible --> [*]: Quitar carpeta
```

| Transición | Qué cambia en la base | Código |
|---|---|---|
| El escaneo encuentra un archivo nuevo | Inserta en `books` con `id` UUID v4, huella, metadatos y portada | `LibraryScanner._addNew` (`lib/data/library/library_scanner.dart`) |
| El escaneo encuentra un archivo con una huella ya conocida | Actualiza `folder_id`, `relative_path`, `file_path`, tamaño, fecha y `available = 1`; conserva el `id` y, con él, todo su progreso | `LibraryScanner._relocate` |
| El escaneo encuentra, en la ruta de un libro, un archivo con otra huella que no es de ningún libro (el libro se editó) | Conserva el `id` y todo su progreso; actualiza la huella, tamaño y fecha, relee título, autor y portada (la serie no cambia) y borra la copia descomprimida `<cache>/reader/<id>`. Si el archivo se sustituyó por otro libro con el mismo nombre, ese libro hereda el progreso | `LibraryScanner._refreshEdited` |
| El archivo no aparece, o la carpeta no se puede listar | `available = 0`; no se borra nada. La biblioteca muestra **No disponible** | `LibraryScanner._markMissing` |
| **Archivar** (libro o serie) | `hidden = 1`; conserva todo | `AppDatabase.setHidden`, `BookRepository.archiveBooks` / `hideBook` |
| Restaurar desde **Ajustes › Libros archivados** | `hidden = 0` | `BookRepository.restoreBook` / `restoreBooks` |
| Marcar como favorito / quitar | `favorited_at = ahora` / `NULL` | `AppDatabase.setFavorite` |
| Llegar al final del libro | `finished_at = ahora`, solo si estaba en `NULL` | `AppDatabase.markFinished` (desde `ReaderScreen._onLocation`) |
| Marcar o desmarcar terminado a mano | `finished_at = ahora` / `NULL` | `AppDatabase.setFinished` |

**Borrados y todo lo que arrastran.** Este es el comportamiento que repiten el manual y el plan de respaldos:

| Acción | Fila que se borra | Se borra en cascada | Archivos que se borran | Archivos del usuario |
|---|---|---|---|---|
| **Quitar carpeta** | `library_folders` | Todos sus `books` y, de cada libro: `reading_progress`, `bookmarks`, `highlights`, `collection_entries`, `reading_sessions` | Portada y caché de cada libro (`_discardDerived`) | No se tocan. En Android, además, se libera el permiso SAF de la carpeta (`releaseTree`) |
| **Eliminar del dispositivo** (libro de carpeta) | `books` | `reading_progress`, `bookmarks`, `highlights`, `collection_entries`, `reading_sessions` | Portada y caché | Se borra el archivo del libro (con confirmación). En Android exige permiso de escritura SAF; si falta, lanza `FolderWriteDenied`. En escritorio también lo lanza si el sistema niega el borrado. Si el borrado falla, no se toca la base |
| Eliminar un libro importado antiguo (sin carpeta) | `books` | Igual que arriba | Portada, caché y la copia interna en `<application support>/library/books` | No aplica: el archivo era una copia de Lanna |
| `deleteBook` sobre un libro de carpeta | Ninguna | Nada | Nada | Nada: solo lo archiva (`hidden = 1`) |
| Borrar una colección | `collections` | Sus `collection_entries` | Ninguno | No aplica. Los libros siguen en la biblioteca |
| Borrar un marcador o un subrayado | `bookmarks` / `highlights` | Nada | Ninguno | No aplica |

Código: `BookRepository.removeFolder`, `deleteFromDevice`, `deleteBook` y `_discardDerived` en `lib/data/book_repository.dart`.

> **Importante:** el aviso de **Quitar carpeta** (`removeFolderBody` en `lib/l10n/app_es.arb`) menciona progreso, marcadores y subrayados, pero no las sesiones de lectura (estadísticas) ni la pertenencia a colecciones, que también se borran. *En revisión*: ver §9.3.

#### Colección

Una colección se crea, se renombra y se borra a mano (`AppDatabase.createCollection`, `renameCollection`, `deleteCollection`). No tiene estados.

### 1.4. Datos personales y sensibles

No hay cuentas, contraseñas ni datos de contacto. Lo que sí hay describe los hábitos de lectura de una persona.

| Dato | Entidad.columna | Clasificación | Protección | Retención |
|---|---|---|---|---|
| Títulos, autores y series de lo que lee | `books.title`, `books.author`, `books.series` | Personal | Ninguna: texto plano en `lanna.sqlite` | Hasta que el usuario borre el libro o la carpeta |
| Rutas de archivos y carpetas (pueden incluir el nombre de usuario del sistema) | `books.file_path`, `books.relative_path`, `books.cover_path`, `library_folders.location`, `library_folders.name` | Personal | Ninguna | Igual que arriba |
| Fragmentos subrayados y notas escritas por el usuario | `highlights.content`, `highlights.note`, `bookmarks.label` | Personal | Ninguna | Hasta que se borren |
| Cuándo y cuánto lee | `reading_sessions.*`, `books.last_opened_at`, `books.finished_at`, `reading_progress.updated_at` | Personal | Ninguna | Hasta que se borre el libro o la carpeta |

La base no está cifrada. El archivo de progreso exportado (§10) contiene títulos, autores, notas, subrayados y sesiones en JSON sin cifrar. Ningún dato sale del dispositivo salvo que el usuario exporte el archivo y lo mueva él mismo (AGENTS.md, regla 34).

## 2. Cómo usar este documento para diagnosticar un problema

La app casi nunca muestra los errores de la base: la mayoría de las operaciones los capturan y muestran un mensaje genérico, o los ignoran (`catch (_) {}`). Para ver el error real hay que ejecutar la app con `flutter run` y leer la consola.

| Mensaje del motor | Qué significa | Dónde está la regla |
|---|---|---|
| `UNIQUE constraint failed: library_folders.location` | Se intentó añadir una carpeta que ya está en la biblioteca | `TextColumn get location => text().unique()()` en `tables.dart`. `BookRepository.pickFolder` busca antes con `findFolderByLocation` y devuelve la existente |
| `UNIQUE constraint failed: bookmarks.id` (o `collections.id`, `collection_entries...`) | Clave primaria repetida | PK de cada tabla (§4). La importación comprueba los id antes de insertar |
| `FOREIGN KEY constraint failed` | Se insertó un hijo (progreso, marcador, sesión…) de un libro o colección que no existe | `references(..., onDelete: KeyAction.cascade)` en `tables.dart`; activo por `PRAGMA foreign_keys = ON` |
| `NOT NULL constraint failed: books.file_path` (u otra columna sin nulo) | Falta un valor obligatorio | Columna «Nulo: No» sin valor por defecto (§4) |
| `CHECK constraint failed: available` (o `hidden`, `edge_taps`, `keep_awake`, `page_numbers`) | Un booleano con un valor distinto de 0 o 1 | `CHECK ("<columna>" IN (0, 1))` generado por Drift |
| `InvalidDataException` de Drift | El título de un libro no tiene entre 1 y 512 caracteres, o el nombre de una colección entre 1 y 120 | `withLength(min: 1, max: 512)` / `withLength(min: 1, max: 120)`. Es una validación de Drift en Dart, antes de llegar a SQLite: no hay `CHECK` en SQL |
| `duplicate column name: ...` durante una migración | La migración añade una columna que la tabla ya tiene | Ver §9.3: subir desde la versión 1 provoca este error |
| `no such column` o `no such table` | La base es de una versión distinta a la que espera el código (migración que falló, o una base más nueva abierta con una app más vieja) | `schemaVersion` y `onUpgrade` en `app_database.dart` |

Mensajes que ve el usuario y vienen de los datos:

| Mensaje en la interfaz | Causa | Dónde |
|---|---|---|
| **No disponible** (en la portada del libro) | `books.available = 0`: el último escaneo no encontró el archivo o no pudo leer la carpeta | `LibraryScanner._markMissing`; widget `book_grid.dart` |
| **El libro no está en la biblioteca** | La ruta `/reader/:bookId` apunta a un `id` que no existe en `books` | `ReaderEntry` (`lib/features/reader/reader_entry.dart`) |
| Mensajes de **Importar progreso** | Ver el [plan de respaldos, §4.1](../07-operacion/PLAN-DE-RESPALDOS-Y-RECUPERACION.md#41-importar-el-archivo-de-progreso) | `lib/features/settings/progress_backup.dart` |

## 3. Convenciones generales

- **Nombres.** Las tablas y columnas se declaran en Dart en *camelCase* (`ReadingProgress.chapterIndex`) y Drift las crea en SQL en *snake_case* (`reading_progress.chapter_index`). Este documento usa los nombres SQL; la tabla de cada sección da el nombre Dart cuando difiere de forma no obvia.
- **Claves primarias.** Texto con UUID v4 (paquete `uuid`) en `books`, `library_folders`, `bookmarks`, `highlights` y `collections`. `reading_sessions` usa un entero autoincremental. `reading_progress` usa el `book_id` (una fila por libro). `collection_entries` usa la pareja (`collection_id`, `book_id`). `reader_prefs` usa el entero fijo `0`.
- *Fechas* (`DateTimeColumn`). Drift las guarda como `INTEGER` con segundos desde 1970 (no hay `build.yaml` que cambie esa opción). La precisión es de un segundo. `currentDateAndTime` es la hora del momento de la inserción.
- *Booleanos* (`BoolColumn`). `INTEGER` con `CHECK (... IN (0, 1))`.
- **Enums de texto.** `books.format` usa `textEnum<BookFormat>()`: se guarda el nombre del valor (`epub`, `pdf`, `comic`). El resto de valores cerrados (tema, animación…) se guardan como texto libre y el código los valida al leer (§6).
- **Borrado.** No hay borrado lógico salvo el archivo de libros (`hidden`), que no es un borrado. Todo lo demás se borra de verdad, con cascadas.
- **Sin multiusuario ni auditoría.** Hay un único usuario por instalación y no se registra quién cambió qué.
- **Índices.** No hay índices más allá de las claves primarias y el `UNIQUE` de `library_folders.location`.

## 4. Tablas

### 4.1. `books`

Un libro de la biblioteca: dónde está su archivo, sus metadatos y su estado. Clase Dart `Books`, fila `Book`.

| Columna | Tipo | Nulo | Por defecto | Descripción / reglas |
|---|---|---|---|---|
| `id` | `TEXT` | No | — | PK. UUID v4 generado al añadir el libro |
| `title` | `TEXT` | No | — | Título del metadato del libro; si falta, el nombre del archivo sin extensión. Entre 1 y 512 caracteres (validación de Drift) |
| `author` | `TEXT` | Sí | — | Autor según los metadatos |
| `file_path` | `TEXT` | No | — | Dónde abrir el archivo: ruta absoluta en escritorio, URI `content://` de SAF en Android, o ruta de la copia interna en libros importados antiguos |
| `format` | `TEXT` | No | — | Enum `BookFormat`: `epub`, `pdf`, `comic` (§6.1). Se decide por la extensión |
| `cover_path` | `TEXT` | Sí | — | Ruta absoluta de la portada en `<application support>/library/covers` (§8) |
| `file_size_bytes` | `INTEGER` | Sí | — | Tamaño del archivo en bytes, del último escaneo |
| `content_hash` | `TEXT` | Sí | — | Huella del contenido: 64 caracteres hexadecimales (ver «La huella», debajo de la tabla). Reconoce el libro aunque cambie de nombre o de carpeta. Nulo en libros antiguos cuyo archivo no existía al calcularla (migración 12) |
| `reading_direction` | `TEXT` | Sí | — | Dirección de lectura elegida para este libro: `ltr`, `rtl` o nulo (la que declare el libro) (§6.6) |
| `folder_id` | `TEXT` | Sí | — | FK → `library_folders.id`, `ON DELETE CASCADE`. Nulo = libro importado por copia en versiones antiguas |
| `relative_path` | `TEXT` | Sí | — | Ruta del archivo relativa a su carpeta, con `/`. Es la clave con la que el escaneo reconoce un archivo sin recalcular la huella |
| `file_modified` | `INTEGER` | Sí | — | Fecha de modificación del archivo, en milisegundos desde 1970 (no en segundos, a diferencia de las columnas de fecha) |
| `available` | `INTEGER` (bool) | No | `1` | `0` si el último escaneo no encontró el archivo. `CHECK ("available" IN (0, 1))` |
| `hidden` | `INTEGER` (bool) | No | `0` | `1` = archivado por el usuario: no aparece en la biblioteca, en **Favoritos** ni dentro de sus colecciones (ni cuenta en su número de libros), pero conserva todo, también su lugar en `collection_entries`. `CHECK ("hidden" IN (0, 1))` |
| `favorited_at` | `INTEGER` (fecha) | Sí | — | Cuándo se marcó como favorito; nulo = no es favorito |
| `series` | `TEXT` | Sí | — | Serie del libro. Nulo = sin serie; cadena vacía = el usuario separó el libro de su serie y el escaneo no la vuelve a deducir. Solo agrupa en PDF y cómics (`BookFormat.hasSeries`) |
| `added_at` | `INTEGER` (fecha) | No | `currentDateAndTime` | Cuándo entró en la biblioteca. Ordena la biblioteca (más recientes primero) |
| `last_opened_at` | `INTEGER` (fecha) | Sí | — | Última vez que se abrió en el lector |
| `finished_at` | `INTEGER` (fecha) | Sí | — | Cuándo se terminó; nulo = no terminado. Es lo único que decide si un libro está terminado: filtros, **Seguir leyendo**, barra de progreso y recuento de series |

**Claves foráneas:** `folder_id` → `library_folders.id` (`ON DELETE CASCADE`).
**Índices y restricciones:** PK (`id`). `CHECK ("available" IN (0, 1))`, `CHECK ("hidden" IN (0, 1))`.

**La huella (`content_hash`).** SHA-256 de: el tamaño del archivo (8 bytes, big-endian), seguido del archivo entero si mide hasta 512 KiB, o de los primeros y los últimos 256 KiB si es más grande (`fingerprintSource` en `lib/data/import/fingerprint.dart`). Dos archivos con el mismo tamaño, principio y final tienen la misma huella. El escaneo no la recalcula si en esa misma ruta relativa hay un libro conocido con igual tamaño y fecha de modificación; en cualquier otro caso (archivo nuevo, movido, renombrado o modificado) la calcula (`LibraryScanner._scanEntry`).

### 4.2. `library_folders`

Una carpeta de la que Lanna lee libros. Clase Dart `LibraryFolders`.

| Columna | Tipo | Nulo | Por defecto | Descripción / reglas |
|---|---|---|---|---|
| `id` | `TEXT` | No | — | PK. UUID v4 |
| `location` | `TEXT` | No | — | Ruta absoluta de la carpeta (escritorio) o URI de árbol SAF `content://` (Android). `UNIQUE` |
| `name` | `TEXT` | No | — | Nombre visible: el último segmento de la ruta, o el nombre que da SAF |
| `added_at` | `INTEGER` (fecha) | No | `currentDateAndTime` | Cuándo se añadió. Ordena la lista de carpetas |

**Índices y restricciones:** PK (`id`), `UNIQUE (location)`.

### 4.3. `reading_progress`

La última posición leída de cada libro. Una fila por libro como máximo. Clase Dart `ReadingProgress`, fila `ReadingProgressData`.

| Columna | Tipo | Nulo | Por defecto | Descripción / reglas |
|---|---|---|---|---|
| `book_id` | `TEXT` | No | — | PK y FK → `books.id` (`ON DELETE CASCADE`) |
| `locator` | `TEXT` | Sí | — | Posición exacta, con el formato del motor del libro (§6.7). Nulo si solo se conoce el porcentaje (por ejemplo, tras importar progreso de otra edición) |
| `percent` | `REAL` | No | `0` | Avance de 0 a 1. No decide si el libro está terminado (eso es `books.finished_at`) |
| `chapter_index` | `INTEGER` | Sí | — | EPUB: índice del capítulo en el *spine* (desde 0). PDF y cómics: número de la primera página visible menos 1 |
| `updated_at` | `INTEGER` (fecha) | No | `currentDateAndTime` | Cuándo se guardó. Ordena **Seguir leyendo** y decide qué lectura gana al importar (§10.4) |

**Claves foráneas:** `book_id` → `books.id` (`ON DELETE CASCADE`).
**Cómo se escribe:** `AppDatabase.saveProgress` hace *upsert*. El lector lo llama 700 ms después del último cambio de posición (`ReaderScreen._onLocation`).

### 4.4. `bookmarks`

Posiciones que el usuario guardó a mano. Clase Dart `Bookmarks`.

| Columna | Tipo | Nulo | Por defecto | Descripción / reglas |
|---|---|---|---|---|
| `id` | `TEXT` | No | — | PK. UUID v4 |
| `book_id` | `TEXT` | No | — | FK → `books.id` (`ON DELETE CASCADE`) |
| `cfi` | `TEXT` | No | — | Posición, con el formato de `locator` (§6.7). El nombre viene de los CFI de EPUB de cuando el lector usaba epub.js; ya no guarda un CFI |
| `chapter_index` | `INTEGER` | Sí | — | Como en `reading_progress` |
| `percent` | `REAL` | No | `0` | Avance de 0 a 1. Ordena la lista de marcadores |
| `label` | `TEXT` | Sí | — | Texto del marcador |
| `created_at` | `INTEGER` (fecha) | No | `currentDateAndTime` | Cuándo se creó |

**Claves foráneas:** `book_id` → `books.id` (`ON DELETE CASCADE`).

### 4.5. `highlights`

Fragmentos subrayados, con nota opcional. Clase Dart `Highlights`.

| Columna | Tipo | Nulo | Por defecto | Descripción / reglas |
|---|---|---|---|---|
| `id` | `TEXT` | No | — | PK. UUID v4 |
| `book_id` | `TEXT` | No | — | FK → `books.id` (`ON DELETE CASCADE`) |
| `cfi` | `TEXT` | No | — | Rango subrayado (§6.7): `spine:<capítulo>#<inicio>-<fin>` en EPUB, `page:<n>#<rectángulos>` en PDF. Los cómics no admiten subrayados (su motor no es seleccionable) |
| `content` | `TEXT` | No | `''` | Texto subrayado |
| `color` | `TEXT` | No | `'yellow'` | Color: `yellow`, `green`, `blue`, `pink` (§6.3) |
| `note` | `TEXT` | Sí | — | Nota del usuario |
| `chapter_index` | `INTEGER` | Sí | — | Como en `reading_progress` |
| `percent` | `REAL` | No | `0` | Avance de 0 a 1. Ordena la lista de subrayados |
| `created_at` | `INTEGER` (fecha) | No | `currentDateAndTime` | Cuándo se creó |

**Claves foráneas:** `book_id` → `books.id` (`ON DELETE CASCADE`).
**Cómo se escribe:** `AppDatabase.addHighlight` hace *upsert* por `id`; `updateHighlight` cambia solo el color o la nota.

### 4.6. `collections`

Listas de libros creadas por el usuario. Clase Dart `Collections`.

| Columna | Tipo | Nulo | Por defecto | Descripción / reglas |
|---|---|---|---|---|
| `id` | `TEXT` | No | — | PK. UUID v4 |
| `name` | `TEXT` | No | — | Nombre, entre 1 y 120 caracteres (validación de Drift); se guarda sin espacios al principio ni al final. Ordena la lista de colecciones. No es único |
| `created_at` | `INTEGER` (fecha) | No | `currentDateAndTime` | Cuándo se creó |

### 4.7. `collection_entries`

Qué libros hay en cada colección. Clase Dart `CollectionEntries`.

| Columna | Tipo | Nulo | Por defecto | Descripción / reglas |
|---|---|---|---|---|
| `collection_id` | `TEXT` | No | — | PK (con `book_id`) y FK → `collections.id` (`ON DELETE CASCADE`) |
| `book_id` | `TEXT` | No | — | PK (con `collection_id`) y FK → `books.id` (`ON DELETE CASCADE`) |
| `added_at` | `INTEGER` (fecha) | No | `currentDateAndTime` | Cuándo se añadió el libro. Ordena los libros de la colección (más recientes primero) |

**Claves foráneas:** las dos, con `ON DELETE CASCADE`: borrar la colección o el libro borra la entrada.

### 4.8. `reader_prefs`

Preferencias del lector y de la app. Tiene una sola fila, con `id = 0`: `saveReaderPrefs` fuerza ese valor. Si no hay fila, la app usa los valores por defecto de `ReaderSettings` (`lib/features/reader/reader_theme.dart`). Clase Dart `ReaderPrefs`, fila `ReaderPref`.

| Columna | Tipo | Nulo | Por defecto | Descripción / reglas |
|---|---|---|---|---|
| `id` | `INTEGER` | No | `0` | PK. Siempre `0` |
| `theme` | `TEXT` | No | `'dark'` | Tema del lector: `light`, `sepia`, `dark`, `black` (§6.2). Un valor desconocido se lee como `dark` |
| `font_scale` | `INTEGER` | No | `110` | Tamaño de letra en porcentaje. El código lo limita entre `70` y `220` (`minScale`, `maxScale`) |
| `font_family` | `TEXT` | No | `'serif'` | Fuente: `serif`, `sans` o `book` (la del propio libro, si la trae) (§6.4) |
| `line_height` | `REAL` | No | `1.6` | Interlineado. La interfaz ofrece `1.45`, `1.7` y `2.0` y marca el más cercano al valor guardado. El valor por defecto del código (`ReaderSettings`) es `1.7`, distinto del de la columna (§9.3) |
| `columns` | `TEXT` | No | `'auto'` | Columnas o páginas por pantalla: `auto`, `single`, `double` (§6.5) |
| `page_animation` | `TEXT` | No | `'slide'` | Paso de página: `curl`, `slide`, `fade`, `none` (§6.5). Un valor desconocido se lee como `slide` |
| `edge_taps` | `INTEGER` (bool) | No | `1` | Pasar página tocando los bordes. `CHECK ("edge_taps" IN (0, 1))` |
| `keep_awake` | `INTEGER` (bool) | No | `0` | Mantener la pantalla encendida mientras se lee. `CHECK ("keep_awake" IN (0, 1))` |
| `page_numbers` | `INTEGER` (bool) | No | `1` | Mostrar el número de página. `CHECK ("page_numbers" IN (0, 1))` |
| `engine` | `TEXT` | No | `'webview'` | **Sin uso.** Ninguna parte del código lo lee ni lo escribe salvo la migración 9 que lo creó. Queda de cuando el lector de EPUB usaba un WebView. Ver la pregunta abierta en §9.3 |
| `daily_goal_minutes` | `INTEGER` | No | `20` | Meta diaria de lectura en minutos. La interfaz ofrece `10`, `20`, `30`, `45` y `60` |
| `language` | `TEXT` | No | `'system'` | Idioma de la app: `system`, `es`, `en` (§6.8) |
| `stats_view` | `TEXT` | No | `'diary'` | Vista de estadísticas: `diary` o `summary` (§6.9). Un valor desconocido se lee como `diary` |

**Índices y restricciones:** PK (`id`) y los tres `CHECK` de booleanos.

### 4.9. `reading_sessions`

Tramos de lectura activa, para las estadísticas (tiempo diario, racha, calendario). Clase Dart `ReadingSessions`, fila `ReadingSession`.

| Columna | Tipo | Nulo | Por defecto | Descripción / reglas |
|---|---|---|---|---|
| `id` | `INTEGER` | No | autoincremental | PK `AUTOINCREMENT` |
| `book_id` | `TEXT` | No | — | FK → `books.id` (`ON DELETE CASCADE`) |
| `started_at` | `INTEGER` (fecha) | No | — | Inicio del tramo, en hora local del dispositivo |
| `seconds` | `INTEGER` | No | — | Segundos de lectura activa |
| `start_percent` | `REAL` | No | `0` | Avance al empezar (0 a 1) |
| `end_percent` | `REAL` | No | `0` | Avance al terminar (0 a 1) |
| `pages` | `INTEGER` | No | `0` | Páginas pasadas durante el tramo |

**Claves foráneas:** `book_id` → `books.id` (`ON DELETE CASCADE`).
*Reglas de registro* (`ReadingTracker` en `lib/features/stats/reading_tracker.dart`): un tramo se cierra tras más de 5 minutos sin actividad (pasar página o tocar), al pausar o al cambiar de día; los tramos de menos de 10 segundos no se guardan.

## 5. Funciones, procedimientos y triggers

No hay funciones SQL, procedimientos ni triggers. Las reglas viven en Dart (`lib/data/local/app_database.dart`, `lib/data/book_repository.dart`, `lib/data/library/library_scanner.dart`) y en las claves foráneas con cascada.

## 6. Enums y catálogos

Los valores son los que el código escribe y acepta. Solo `books.format` es un enum de Drift; los demás son texto que el código valida al leer.

### 6.1. Formato del libro (`books.format`)

`enum BookFormat` en `lib/data/models/book_format.dart`; extensión → valor en `formatForName` (`lib/data/library/book_metadata.dart`).

| Valor | Extensiones | Motor | ¿Agrupa por serie? |
|---|---|---|---|
| `epub` | `.epub` | Nativo de texto reflujable (`lib/features/reader/native/`) | No |
| `pdf` | `.pdf` | Paginado fijo con pdfrx (`lib/features/reader/pdf/`) | Sí |
| `comic` | `.cbz`, `.cbr` | Paginado fijo por imágenes (`lib/features/reader/comic/`) | Sí |

CBZ y CBR comparten el valor `comic`: la base no distingue entre los dos.

### 6.2. Tema del lector (`reader_prefs.theme`)

`enum ReaderThemePreset` en `lib/features/reader/reader_theme.dart`.

| Valor | Interfaz |
|---|---|
| `light` | **Claro** |
| `sepia` | **Sepia** |
| `dark` (por defecto) | **Oscuro** |
| `black` | **Negro** |

### 6.3. Color de subrayado (`highlights.color`)

`readerHighlightColors` en `reader_theme.dart`. Un color desconocido se pinta amarillo (`highlightTint`).

| Valor | Interfaz |
|---|---|
| `yellow` (por defecto) | **Subrayar en amarillo** |
| `green` | **Subrayar en verde** |
| `blue` | **Subrayar en azul** |
| `pink` | **Subrayar en rosa** |

### 6.4. Fuente (`reader_prefs.font_family`)

`ReaderSettings.fontFamilies` = `serif`, `sans`, `book`. En la interfaz: **Serif**, **Sans** y **Libro** (esta solo aparece si el EPUB trae su propia fuente). En PDF y cómics no se aplica.

### 6.5. Columnas y paso de página

| Columna | Valores | Interfaz |
|---|---|---|
| `reader_prefs.columns` | `auto` (por defecto), `single`, `double` | **Auto**, `1`, `2` |
| `reader_prefs.page_animation` | `curl`, `slide` (por defecto), `fade`, `none` (`ReaderSettings.pageAnimations`) | **Pasar hoja**, **Deslizar**, **Desvanecer**, **Ninguna** |

### 6.6. Dirección de lectura (`books.reading_direction`)

| Valor | Significa | Interfaz |
|---|---|---|
| `NULL` | Usar la que declare el libro (`page-progression-direction` en EPUB) o izquierda a derecha | — |
| `ltr` | Izquierda a derecha | **Izq → Der** |
| `rtl` | Derecha a izquierda (manga, por ejemplo) | **Der → Izq** |

### 6.7. Formato del localizador (`reading_progress.locator`, `bookmarks.cfi`, `highlights.cfi`)

Depende del motor que abre el libro.

| Formato | Uso | Sintaxis | Ejemplo | Código |
|---|---|---|---|---|
| EPUB | Posición | `spine:<capítulo>#<desplazamiento>` | `spine:3#1520` | `ReaderLocator` (`lib/features/reader/native/book_source.dart`) |
| EPUB | Rango (subrayado) | `spine:<capítulo>#<inicio>-<fin>` | `spine:3#1520-1610` | `ReaderLocator` |
| PDF y cómics | Posición | `page:<n>` | `page:12` | `FixedLayoutEngineState._emit` (`lib/features/reader/fixed/fixed_layout_engine.dart`) |
| PDF | Rango (subrayado) | `page:<n>#<x>,<y>,<ancho>,<alto>;…` | `page:12#0.1200,0.3400,0.6000,0.0200` | `PdfSelection.encodeCfi` (`lib/features/reader/pdf/selectable_pdf_page.dart`) |

- `<capítulo>` es el índice en el *spine* del EPUB, desde 0. `<desplazamiento>` es la posición del carácter dentro del texto del capítulo.
- `<n>` es el número de página, desde 1. Con dos páginas por pantalla se guarda la primera.
- Los rectángulos del PDF van normalizados al tamaño de la página (de 0 a 1), con 4 decimales; hay uno por línea subrayada.
- Si el localizador falta o no se puede interpretar, todos los formatos abren en el porcentaje guardado. En PDF y cómic la página es `ceil(porcentaje × páginas)`, la misma cuenta que el salto a un porcentaje (`FixedLayoutEngineState.initialPage`); sin porcentaje, la página 1.

### 6.8. Idioma (`reader_prefs.language`)

| Valor | Interfaz | Efecto |
|---|---|---|
| `system` (por defecto) | **Sistema** | Español si el sistema está en español; inglés en cualquier otro caso (`resolveAppLocale` en `lib/l10n/l10n.dart`) |
| `es` | **Español** | Español |
| `en` | **English** | Inglés |

### 6.9. Vista de estadísticas (`reader_prefs.stats_view`)

`ReaderSettings.statsViews` = `diary` (por defecto, **Diario**) y `summary` (**Resumen**).

## 7. Vistas

No hay vistas SQL. Las consultas combinadas (por ejemplo, **Seguir leyendo**, o las colecciones con su número de libros) se arman en Dart con `join` en `app_database.dart`.

## 8. Almacenamiento de archivos

Datos que Lanna guarda fuera de la base. Las rutas base las da `path_provider`; las de Windows y Linux salen del código de `path_provider_windows` 2.3.0 y `path_provider_linux` 2.2.2 (versiones de `pubspec.lock`).

| Qué | Ruta | Se puede regenerar | Código |
|---|---|---|---|
| Base de datos | `lanna.sqlite` en el directorio de documentos de la app (`getApplicationDocumentsDirectory()`): Windows, carpeta Documentos del usuario; Linux, el directorio XDG `DOCUMENTS`; Android, el directorio privado de la app (`app_flutter`) | No | `driftDatabase(name: 'lanna')` en `app_database.dart` (drift_flutter 0.3.1) |
| Portadas | `<application support>/library/covers/<id>.png` (o con sufijo `-450`, o con la extensión original si no se pudo convertir). Windows: `%APPDATA%\Lanna\Lanna`; Linux: `$XDG_DATA_HOME/com.lanna.reader` | Solo si el libro se vuelve a añadir: el escaneo extrae la portada únicamente al crear el libro | `defaultLibraryDirs`, `readBookMeta`, `shrinkCover` |
| Marca de portadas reducidas | `<application support>/library/covers/.miniaturas-450` | Sí | `BookRepository.shrinkCovers` |
| Copias de libros importados en versiones antiguas | `<application support>/library/books` | No (pero el escaneo las borra si encuentra el mismo libro en una carpeta) | `legacyBooks` en `defaultLibraryDirs`; `_discardLegacyCopy` |
| Caché de lectura (EPUB y CBR extraídos) | `<application cache>/reader/<bookId>/`, con una marca `.lanna-complete` cuando la extracción terminó, que guarda una firma de las entradas del EPUB; si el libro cambia por dentro, la carpeta se borra y se vuelve a extraer. Windows: `%LOCALAPPDATA%\Lanna\Lanna`; Linux: `$XDG_CACHE_HOME/com.lanna.reader` | Sí, al volver a abrir el libro | `EpubExtractor`, `ComicArchive`, `ReaderScreen._extractDir` |
| Caché de conteo de páginas (EPUB) | `<application cache>/reader/<bookId>/.lanna-pages.json`: JSON `{"version": 3, "layouts": [{"key": …, "counts": […]}]}` con hasta 8 disposiciones (tamaño de letra, ventana…); `counts` lleva las páginas de cada capítulo y, al final, cuántas columnas usa la última página del libro | Sí: se recalcula en segundo plano | `PageCountStore` (`lib/features/reader/native/page_counts.dart`) |
| Archivo de progreso exportado | Donde elija el usuario; nombre propuesto `lanna-progreso-AAAA-MM-DD.json` | No | `exportProgressFile` (`lib/features/settings/progress_backup.dart`) |

No hay preferencias fuera de Drift: no se usa `shared_preferences` ni archivos de configuración propios. Todas las preferencias están en `reader_prefs`.

Las rutas de `books.cover_path` y `books.file_path` son absolutas. Si la base se lleva a otra máquina o a otra cuenta, esas rutas dejan de valer (ver el [plan de respaldos, §4.2](../07-operacion/PLAN-DE-RESPALDOS-Y-RECUPERACION.md#42-copiar-la-base-completa-a-mano-procedimiento-propuesto)).

## 9. Limitaciones conocidas y particularidades históricas

### 9.1. Historial de migraciones

`schemaVersion` = 21. Las migraciones son incrementales dentro de un único `onUpgrade`: cada bloque `if (from < N)` lleva la base a la versión N. No hay `onCreate` propio: una instalación nueva crea el esquema actual completo con `createAll`.

| Versión | Cambio | Paso en `onUpgrade` |
|---|---|---|
| 1 | Esquema inicial: `books` y `reading_progress`. El repositorio no guarda su definición. Las columnas que ninguna migración añade (`books`: `id`, `title`, `author`, `file_path`, `format`, `cover_path`, `file_size_bytes`, `added_at`, `last_opened_at`; `reading_progress`: `book_id`, `locator`, `percent`, `updated_at`) tienen que venir de ahí | — |
| 2 | `reading_progress.chapter_index`; se crea `reader_prefs` | `from < 2` |
| 3 | `reader_prefs.columns` | `from < 3` |
| 4 | Ningún cambio: no hay bloque `from < 4` | — |
| 5 | `reader_prefs.page_animation`, `edge_taps`, `keep_awake` | `from < 5` |
| 6 | Se crea `bookmarks` | `from < 6` |
| 7 | Se crean `collections` y `collection_entries` | `from < 7` |
| 8 | Se crea `highlights` | `from < 8` |
| 9 | `reader_prefs.engine` (hoy sin uso) | `from < 9` |
| 10 | `DROP TABLE IF EXISTS book_locations`: borra la caché de posiciones de la época de epub.js | `from < 10` |
| 11 | `books.content_hash` | `from < 11` |
| 12 | Migración de datos: calcula la huella de cada libro leyendo su `file_path` (`refreshFingerprints`); queda nula si el archivo no existe | `from < 12` |
| 13 | `books.reading_direction` | `from < 13` |
| 14 | Se crea `library_folders`; `books.folder_id`, `relative_path`, `file_modified`, `available`, `hidden` | `from < 14` |
| 15 | `books.favorited_at` | `from < 15` |
| 16 | `books.series` | `from < 16` |
| 17 | `reader_prefs.page_numbers` | `from < 17` |
| 18 | `books.finished_at`, `reader_prefs.daily_goal_minutes`; se crea `reading_sessions` | `from < 18` |
| 19 | `reader_prefs.language` | `from < 19` |
| 20 | `reader_prefs.stats_view` | `from < 20` |
| 21 | Sin cambios de esquema: los libros con `reading_progress.percent >= 0.99` y sin `finished_at` reciben `finished_at = reading_progress.updated_at` | `from < 21` |

Las columnas nuevas siempre llegan con su valor por defecto o con nulo, así que ninguna migración pierde datos existentes (regla 36 de AGENTS.md).

*Cómo se añade una migración* (AGENTS.md, regla 18): subir `schemaVersion`, añadir un bloque `if (from < N)` al final de `onUpgrade`, añadir un caso en `test/data/migration_test.dart` y regenerar con `dart run build_runner build --delete-conflicting-outputs`. Nunca se edita un bloque ya publicado. El código generado (`app_database.g.dart`) no se edita a mano.

### 9.2. Pruebas de migración

`test/data/migration_test.dart` tiene 10 pruebas (*Observado*; no se ejecutaron para este documento). Simula versiones antiguas quitando columnas y tablas del esquema actual (`atSchema`) y prueba la subida desde las versiones 9, 12, 13, 14, 16, 17 y 19, más el caso de una base ya en la versión actual. *La versión más antigua que se prueba es la 9*: no hay prueba que suba desde la 1 a la 8.

`onUpgrade` no mira el argumento `to`: siempre aplica todos los bloques hasta la versión actual. Por eso una prueba como `de v17 a v18` en realidad sube hasta la 21 (y comprueba `language`, que llega en la 19). En la app no cambia nada, porque `to` siempre es `schemaVersion`.

### 9.3. Particularidades y preguntas abiertas

- **Nombres históricos.** `bookmarks.cfi` y `highlights.cfi` ya no guardan un CFI de EPUB sino el localizador de §6.7. La tabla `book_locations` existió hasta la versión 9 y la migración 10 la borra.
- **`reader_prefs.engine` no se usa.** Su valor por defecto, `'webview'`, corresponde al lector antiguo. `ReaderSettings.fromRow` no lo lee y `toCompanion` no lo escribe, así que conserva lo que tuviera.
  > **Pregunta abierta:** ¿se quiere retirar `engine` con una migración nueva (la 21), o se deja? El código sugiere que es un resto sin efecto que puede quedarse (responde: mantenedor).
- **Subir desde la versión 1 probablemente falla.** El bloque `from < 2` crea `reader_prefs` con `m.createTable`, que en Drift usa la definición *actual* de la tabla, con todas sus columnas. Después, los bloques 3, 5, 9, 17, 18, 19 y 20 intentan añadir columnas que ya existen, y SQLite respondería `duplicate column name`. *En revisión*: no se ejecutó, y no hay prueba desde la versión 1.
  > **Pregunta abierta:** ¿queda alguna base en versión 1 a 8 fuera del equipo de desarrollo? Como no hay versiones publicadas, el código sugiere que no y que el riesgo es solo teórico (responde: mantenedor).
- **Versión 4 sin migración.** No hay bloque `from < 4`.
  > **Pregunta abierta:** ¿la versión 4 no cambió el esquema? El código sugiere que no hubo cambio de tablas en esa versión (responde: mantenedor).
- **Interlineado por defecto distinto.** La columna `line_height` tiene `1.6` por defecto; `ReaderSettings` usa `1.7`, y la interfaz solo ofrece `1.45`, `1.7` y `2.0`. En la práctica el valor de la columna no se usa: la fila de preferencias siempre se escribe con todos los valores desde `toCompanion`, y si no hay fila se usa `1.7`.
- **Avisos al borrar.** Antes, los avisos de **Quitar carpeta**, **Eliminar** (libro importado) y **Eliminar del dispositivo** no nombraban todo lo que se borra en cascada. Corregido: los cuatro textos (`removeFolderBody`, `deleteBookBody`, `deleteFromDeviceBody`, `deleteFromFolderBody`) nombran progreso, marcadores, subrayados, tiempo de lectura (sesiones), favorito, serie y el lugar en las colecciones. El de **Quitar carpeta** dice además que incluye los libros archivados y que, al volver a añadir la carpeta, los libros empiezan de cero (regla 36).
- **Sin índices secundarios.** Las búsquedas por `content_hash`, `folder_id` o `book_id` recorren la tabla entera. Con bibliotecas personales no se ha medido que sea un problema (*No verificable*).

## 10. Archivo de progreso (`lanna-progress`)

**Exportar progreso** genera un JSON con todo lo necesario para llevar la lectura a otra biblioteca. **Importar progreso** lo aplica. Código: `lib/data/transfer/progress_transfer.dart` (formato e importación) y `lib/features/settings/progress_backup.dart` (diálogos y mensajes). Pruebas: `test/data/progress_transfer_test.dart` (15 pruebas, *Observado*).

### 10.1. Estructura

Constantes: `progressFileKind = 'lanna-progress'`, `progressFileVersion = 2`, `maxProgressFileBytes` = 32 MiB. JSON en UTF-8, con sangría de 2 espacios. Todas las fechas van en UTC, en ISO 8601. Los campos nulos no se escriben.

```json
{
  "kind": "lanna-progress",
  "version": 2,
  "exportedAt": "2026-12-19T10:00:00.000Z",
  "books": [
    {
      "hash": "<64 caracteres hexadecimales>",
      "title": "<título>",
      "author": "<autor>",
      "format": "epub",
      "progress": {
        "locator": "spine:3#1520",
        "percent": 0.42,
        "chapterIndex": 3,
        "updatedAt": "2026-12-18T21:30:00.000Z"
      },
      "finishedAt": "2026-12-18T22:00:00.000Z",
      "sessions": [
        { "startedAt": "2026-12-18T21:00:00.000Z", "seconds": 1800,
          "startPercent": 0.30, "endPercent": 0.42, "pages": 25 }
      ],
      "series": "<serie>",
      "hidden": false,
      "favoritedAt": "2026-12-01T09:00:00.000Z",
      "bookmarks": [
        { "id": "<uuid>", "cfi": "spine:2#100", "chapterIndex": 2,
          "percent": 0.2, "label": "<texto>", "createdAt": "…" }
      ],
      "highlights": [
        { "id": "<uuid>", "cfi": "spine:2#100-180", "content": "<texto>",
          "color": "yellow", "note": "<nota>", "chapterIndex": 2,
          "percent": 0.2, "createdAt": "…" }
      ]
    }
  ],
  "collections": [
    { "id": "<uuid>", "name": "<nombre>", "createdAt": "…",
      "books": [ { "hash": "…", "title": "…", "author": "…", "format": "pdf", "addedAt": "…" } ] }
  ]
}
```

Un libro se exporta si tiene al menos una de estas cosas: progreso, fecha de terminado, sesiones, serie, archivado, favorito, marcadores o subrayados. Los libros archivados también se exportan. Todas las colecciones se exportan, aunque estén vacías.

### 10.2. Qué incluye y qué no

| Incluye | No incluye |
|---|---|
| Por libro: huella, título, autor, formato | Los archivos de los libros |
| Posición (`locator`), porcentaje, capítulo y fecha del progreso | Portadas y caché |
| Fecha de terminado | Carpetas de la biblioteca (`library_folders`) y rutas (`file_path`, `relative_path`) |
| Sesiones de lectura | Preferencias (`reader_prefs`): tema, letra, meta diaria, idioma, vista de estadísticas… |
| Serie, archivado, favorito | Dirección de lectura por libro (`reading_direction`) |
| Marcadores y subrayados (con notas) | `added_at`, `last_opened_at`, `available`, tamaño y fecha del archivo |
| Colecciones, con sus libros (por huella y título) | El `id` interno de los libros y de las sesiones |

### 10.3. Validaciones al importar

| Comprobación | Regla | Si falla |
|---|---|---|
| Tamaño del archivo | Hasta 32 MiB (`maxProgressFileBytes`) | Se rechaza todo: `tooLarge` |
| JSON válido en UTF-8 | `jsonDecode(utf8.decode(...))` | Se rechaza todo: `invalid` |
| Tipo de archivo | Objeto con `"kind": "lanna-progress"` | Se rechaza todo: `notLanna` |
| Lista de libros | `books` tiene que ser una lista | Se rechaza todo: `noBooks` |
| `version` | **No se comprueba.** Un archivo de una versión futura se importa en lo que se entiende, y los campos desconocidos se ignoran (prueba `un respaldo de una versión futura importa lo que entiende`) | — |
| Identificación del libro | `hash` con `^[0-9a-f]{64}$` o `title` de 1 a 512 caracteres | La entrada cuenta como no válida |
| Contenido útil | Al menos uno de: progreso con fecha, terminado, sesiones, serie, archivado, favorito, marcadores, subrayados | La entrada cuenta como no válida |
| `format` | `epub`, `pdf` o `comic` | Queda nulo: no se puede emparejar por título y se descartan localizadores, marcadores y subrayados |
| Localizador (`locator`, `cfi`) | Hasta 16 384 caracteres (`_maxLocatorLength`, cabe una página entera de líneas subrayadas en un PDF); en EPUB empieza por `spine:` o `page:`; en PDF y cómic, por `page:` | Se descarta ese localizador (y el marcador o subrayado que lo usa) |
| Fechas | ISO 8601 con año entre 2000 y 9999; las fechas futuras se recortan a «ahora» | Se ignora el campo |
| Porcentajes | Número finito; se limita a 0–1 | Queda en 0 |
| `chapterIndex` | Entero ≥ 0 | Queda nulo |
| Sesión | `seconds` entero entre 1 y 86 400; `pages` entre 0 y 100 000 (si no, 0); se descartan las que empiezan en el futuro | Se descarta la sesión |
| `id` de marcador, subrayado o colección | `^[A-Za-z0-9_-]{1,64}$` | Se descarta el elemento |
| `color` de subrayado | `^[a-z]{1,20}$` | Queda `yellow` |
| `content` y `note` de subrayado | Se recortan a 100 000 caracteres (sin partir un emoji) | — |
| `title`, `author`, `series`, `label` | Texto de 1 a 512 caracteres tras quitar espacios; `series` también puede ir vacía (libro separado de su serie) | Se ignora el campo |
| `name` de colección | Texto de 1 a 120 caracteres | Se descarta la colección |

Una entrada dañada no detiene la importación: se cuenta y se sigue con la siguiente. Todos los cambios se aplican en una sola transacción.

### 10.4. Emparejamiento y conflictos

1. **Emparejamiento del libro.** Primero por huella (`hash`) exacta. Si no hay, por título + autor + formato normalizados (`foldForSearch`: sin mayúsculas ni tildes), solo si en la biblioteca hay *un único* libro con esa clave. Si no, el libro cuenta como «no está en esta biblioteca».
2. **Qué se aplica según el emparejamiento:**

| Dato | Emparejado por huella | Emparejado solo por título | Regla de conflicto |
|---|---|---|---|
| Progreso | Porcentaje, localizador y capítulo | Solo el porcentaje (localizador y capítulo quedan nulos, porque puede ser otra edición) | Gana la fecha `updatedAt` más reciente |
| Terminado | Sí | Sí | Solo se aplica si el libro local no está terminado; nunca se desmarca |
| Sesiones | Sí | Sí | Se suman; se omite una sesión si ya hay otra del mismo libro que empezó en el mismo segundo |
| Favorito | Sí | Sí | Si el libro local ya es favorito, se conserva su fecha; nunca se quita |
| Serie | Sí (si el archivo trae una) | No | Gana la del archivo |
| Archivado | Sí | No | Gana el valor del archivo, en los dos sentidos: puede archivar o desarchivar |
| Marcadores y subrayados | Sí | No | Se añaden los que no existen; se omiten si ya hay uno con el mismo `id` o en la misma posición. No se borran ni se modifican los existentes |
| Colecciones | — | — | Se busca la colección por `id` o, si no, por nombre normalizado; si no existe, se crea. Se añaden los libros que falten (emparejados igual que arriba). Nunca se quita un libro ni se renombra una colección |

Importar el mismo archivo dos veces no cambia nada la segunda vez (prueba `gana la lectura más reciente y reimportar no cambia nada`).

> **Pregunta abierta:** el archivado es el único dato en el que gana el archivo y no el valor más reciente ni el local. ¿Es lo que se quiere? El código sugiere que es intencionado para llevar el estado de un dispositivo a otro, pero puede desarchivar un libro que el usuario archivó después de exportar (responde: mantenedor).

### 10.5. Posibles problemas observados

- **PDF o cómic emparejado solo por título.** El progreso llega sin localizador. Antes, los motores de PDF y cómic ignoraban el porcentaje: el libro abría en la página 1 y guardaba esa posición encima. Corregido: abren en la página que corresponde al porcentaje importado (prueba en `test/reader/fixed_layout_test.dart`).
- **Subrayados largos de PDF.** El localizador de un subrayado de PDF guarda un rectángulo por línea (unos 28 caracteres cada uno). Antes, la importación aceptaba 512 caracteres, y un subrayado de más de unas 18 líneas se descartaba sin aviso. Corregido: el límite de los localizadores es de 16 384 caracteres, unas 580 líneas, más que cualquier página (prueba en `test/data/progress_transfer_test.dart`).
- **Serie separada.** Un libro separado de su serie tiene `series = ''`. Antes, la importación descartaba los textos vacíos y esa separación no viajaba. Corregido: una `series` vacía se importa como separación (prueba en `test/data/progress_transfer_test.dart`).
