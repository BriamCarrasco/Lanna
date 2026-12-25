# Documento de arquitectura — Lanna

**Versión documentada:** `0.1.0+1` (`pubspec.yaml`; todavía no hay tags ni versiones publicadas), commit `ae6f7dd`.

Lanna es un lector de EPUB, PDF y cómics (CBZ y CBR) hecho en Flutter para Android, Windows y Linux. Es una
aplicación local: un solo proceso, sin servidor propio, sin cuentas y sin conexión a internet, que lee los libros
en su sitio desde las carpetas que elige la persona y guarda progreso, marcadores, subrayados y estadísticas en una
base SQLite (Drift) del dispositivo. Para EPUB usa un motor de paginación propio escrito en Dart; PDF y cómics van
por un motor de maquetado fijo común. Los cuatro formatos comparten una sola pantalla de lectura que pide funciones
a cada motor según sus capacidades.

Este documento es para quien contribuye al código: explica cómo está armada la app, por qué, qué no conviene romper
y dónde buscar la causa de un problema. Para usar la app, ver el [manual de usuario](../10-usuario/MANUAL-DE-USUARIO.md);
las tablas y
columnas, en el [modelo y diccionario de datos](../03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md); cómo preparar el entorno
y trabajar en el repositorio, en la [guía de desarrollo](../05-desarrollo/GUIA-DE-DESARROLLO.md); cómo se compilan y
publican los instaladores, en la [guía de publicación](../06-despliegue/GUIA-DE-PUBLICACION.md).

> **Nota:** todo lo de este documento es *Observado* (análisis estático del código y del historial de git en el commit
> indicado), salvo lo marcado de otra forma. Nadie ejecutó la app ni los tests para escribirlo: que exista un test
> dice "existe prueba", no "pasa".

## Índice

1. [Introducción y objetivos](#1-introducción-y-objetivos)
2. [Restricciones](#2-restricciones)
3. [Contexto](#3-contexto)
4. [Contenedores y dependencias](#4-contenedores-y-dependencias)
5. [Componentes](#5-componentes)
6. [Vista de ejecución](#6-vista-de-ejecución)
7. [Vista de despliegue](#7-vista-de-despliegue)
8. [Conceptos transversales](#8-conceptos-transversales)
9. [Decisiones de arquitectura](#9-decisiones-de-arquitectura)
10. [Atributos de calidad](#10-atributos-de-calidad)
11. [Riesgos y deuda técnica](#11-riesgos-y-deuda-técnica)
12. [Diagnóstico: cómo encontrar la causa de un problema](#12-diagnóstico-cómo-encontrar-la-causa-de-un-problema)
13. [Piezas no obvias (y por qué son así)](#13-piezas-no-obvias-y-por-qué-son-así)
14. [Glosario técnico](#14-glosario-técnico)

## 1. Introducción y objetivos

Lanna existe para leer libros y cómics propios en varias pantallas sin anuncios, sin cuenta y sin nada que envíe
datos fuera del dispositivo (`README.md`, `AGENTS.md` regla 34). El detalle de lo que hace, desde el punto de vista de quien lee, está en el
[manual de usuario](../10-usuario/MANUAL-DE-USUARIO.md).

Los atributos de calidad que más pesan en las decisiones salen de las reglas del proyecto (`AGENTS.md`), que son
la fuente escrita del "por qué":

| Atributo | Qué significa en Lanna | Origen |
|---|---|---|
| Paso de página fluido | Nada costoso (capturas, maquetado, disco, base de datos) mientras dura la animación. | `AGENTS.md` reglas 37–39 |
| Robustez ante archivos hostiles | Un EPUB, PDF, CBZ o CBR truncado o malicioso no cierra la app; lo leído está acotado. | `AGENTS.md` regla 12 |
| No perder ni tocar datos del usuario | Los archivos del usuario no se reescriben, mueven ni renombran; ninguna migración, importación o sincronización pierde progreso en silencio. | `AGENTS.md` reglas 35–36 |
| Información exacta | Número de página, tiempo restante y estadísticas son exactos o dicen que se están calculando. | `AGENTS.md` regla 41 |
| Privacidad | Sin telemetría, analíticas, anuncios ni reporte de errores remoto; red solo para una función que el usuario active. | `AGENTS.md` regla 34 |

## 2. Restricciones

| Restricción | Tipo | Origen |
|---|---|---|
| Licencia GPL-3.0-or-later; toda dependencia nueva debe tener licencia compatible (MIT, BSD, Apache-2.0, LGPL, MPL-2.0, OFL…), revisando también el código nativo que trae. | Normativa | `LICENSE`, `AGENTS.md` regla 6 |
| No se copia, adapta ni traduce código de otros proyectos, ni nada de lectores propietarios. | Organizacional | `AGENTS.md` reglas 7–8 |
| Plataformas publicadas: Android, Windows y Linux. `macos/` existe pero no se publica; no hay iOS ni web. | Técnica | `AGENTS.md` § Este repositorio; `scripts/release.ps1`, `scripts/release-linux.sh` |
| Flutter 3.47 o superior (CI fija 3.47.2 stable); Dart SDK `^3.13.2`. | Técnica | `README.md`, `.github/workflows/linux.yml`, `pubspec.yaml` |
| Capas: `lib/data/` no importa de `lib/features/` ni de `material`/`widgets`/`cupertino`; `lib/core/` no importa de `lib/data/` ni de `lib/features/`, salvo `lib/core/router/`. | Técnica | `AGENTS.md` regla 17 |
| Todo texto visible pasa por `lib/l10n/` (`app_es.arb` es la plantilla, también `app_en.arb`). | Técnica | `AGENTS.md` regla 15, `l10n.yaml` |
| Colores, tamaños, espaciados y tipografías salen de `lib/core/theme/tokens.dart`. | Técnica | `AGENTS.md` regla 14 |
| Cambios de esquema: subir `schemaVersion`, añadir migración y caso en `test/data/migration_test.dart`; nunca editar una migración publicada; no editar a mano el código generado. | Técnica | `AGENTS.md` regla 18 |
| `Paragraph` y `TextPainter` solo en el isolate principal; el maquetado largo se reparte entre frames. | Técnica | `AGENTS.md` regla 38 |
| Una sola pantalla de lectura para todos los formatos; las funciones se piden al motor por capacidades. | Técnica | `AGENTS.md` regla 40 |
| Accesibilidad: etiqueta de lector de pantalla en cada control, lectura completa con teclado, contraste 4.5:1 / 3:1 en los cuatro temas. | Normativa del proyecto | `AGENTS.md` reglas 20–22 |
| Analizador estricto (`strict-casts`, `strict-inference`, `strict-raw-types`); los lints se arreglan, no se silencian. | Técnica | `analysis_options.yaml`, `AGENTS.md` regla 13 |

## 3. Contexto

Lanna no habla con ningún sistema por red. Sus "vecinos" son la persona que lee y el sistema operativo: el sistema
de archivos, el selector de carpetas, el SAF de Android y las bibliotecas nativas que carga.

```mermaid
flowchart LR
  P[Persona lectora] --> L[Lanna<br/>app Flutter]
  L -->|lee en su sitio| F[(Carpetas del usuario)]
  L -->|SAF, canal lanna/saf| A[Android<br/>DocumentsProvider]
  L -->|FFI| X[libarchive<br/>CBR]
  L -->|pdfrx| D[PDFium<br/>PDF]
  L --> S[(lanna.sqlite<br/>y cachés)]
  L -->|url_launcher| B[Navegador del sistema]
```

| Actor o sistema | Qué intercambia con Lanna | Protocolo o mecanismo |
|---|---|---|
| Persona lectora | Elige carpetas, lee, marca, subraya, exporta e importa su progreso. | Interfaz táctil, ratón y teclado |
| Carpetas del usuario (Windows, Linux) | Lanna lista y lee los libros; solo borra un archivo con botón explícito y confirmación. | `dart:io` (`DirectoryFolderAccess`, `lib/data/library/folder_access.dart`) |
| Android Storage Access Framework | Elegir una carpeta, listar su árbol, abrir un archivo como descriptor, borrar un documento, liberar el permiso. | `MethodChannel('lanna/saf')`: Dart en `lib/data/library/folder_access.dart`, Kotlin en `android/app/src/main/kotlin/com/lanna/reader/MainActivity.kt` |
| libarchive | Leer entradas de un CBR sin extraerlo. | `dart:ffi` (`lib/data/comic/libarchive.dart`) |
| PDFium | Abrir, pintar, extraer texto e índice de un PDF. | Paquete `pdfrx` (`lib/data/library/book_metadata.dart`, `lib/features/reader/pdf/`) |
| libc (Android) | `pread64`, `lseek64` y `close` sobre los descriptores que entrega el SAF. | `dart:ffi` (`lib/data/storage/random_source.dart`) |
| Navegador del sistema | Abrir el repositorio y la página de versiones desde **Ajustes**. | `url_launcher` (`lib/features/settings/settings_screen.dart`) |

La sincronización con Google Drive está *Planificada*: el interruptor `driveSyncEnabled = false`
(`lib/core/features.dart`) oculta sus entradas en la barra lateral y en **Ajustes**, y no existe código de red
(no hay carpeta `lib/data/drive/`, aunque `AGENTS.md` la nombre). Hoy Lanna no abre ninguna conexión de red propia.

## 4. Contenedores y dependencias

Lanna se compila como una sola aplicación por plataforma. Lo que corre por separado dentro de ella son isolates
de Dart para el trabajo pesado y los almacenes locales.

```mermaid
flowchart TB
  UI[Isolate principal<br/>UI, paginador, Riverpod] --> DB[(lanna.sqlite<br/>Drift)]
  UI --> SUP[(Application support<br/>portadas, copias antiguas)]
  UI --> CACHE[(Application cache<br/>reader/&lt;bookId&gt;)]
  UI --> EP[Isolate efímero<br/>prepareEpub]
  UI --> CW[Isolate de cómic<br/>ComicArchive._worker]
  UI --> FP[Isolate efímero<br/>huella SHA-256]
  EP --> CACHE
  CW --> USR[(Archivos del usuario)]
  FP --> USR
```

| Contenedor (ruta) | Tecnología | Responsabilidad |
|---|---|---|
| App Flutter (`lib/`, `android/`, `windows/`, `linux/`) | Flutter 3.47, Dart 3.13 | Interfaz, navegación, estado, motores de lectura, paginación. |
| Isolate `prepareEpub` (`lib/features/reader/reader_prepare.dart`) | `compute` | Lee el EPUB, lo descomprime con límites en la caché y analiza el paquete OPF. |
| Isolate del cómic (`lib/data/comic/comic_archive.dart`) | `Isolate.spawn` con puertos | Abre el CBZ/CBR una vez y entrega páginas bajo pedido. |
| Isolate de huella (`lib/data/import/fingerprint.dart`, `lib/data/library/library_scanner.dart`) | `Isolate.run` | Calcula la huella de contenido de cada archivo al escanear. |
| Base de datos (`lib/data/local/`) | Drift 2.34 sobre SQLite (`sqlite3` 3.x) | Biblioteca, carpetas, progreso, marcadores, subrayados, colecciones, sesiones y preferencias. Archivo `lanna.sqlite` en `getApplicationDocumentsDirectory()`. |
| Application support (`defaultLibraryDirs`, `lib/data/book_repository.dart`) | Sistema de archivos | `library/covers` (portadas) y `library/books` (copias de libros importados en versiones antiguas). |
| Application cache (`reader/<bookId>`) | Sistema de archivos | EPUB extraído y `.lanna-pages.json` con el conteo de páginas. Se puede borrar: se regenera. |

Las rutas concretas por plataforma están en el [modelo y diccionario de datos](../03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md).

### 4.1. Dependencias principales

Versiones resueltas en `pubspec.lock`. Licencia *Observada* en el archivo `LICENSE` de cada paquete. La columna
"Para qué" describe el uso en el código; el motivo de elegir cada paquete frente a otros no está registrado en el
repositorio salvo donde se cita la fuente.

| Paquete | Versión | Licencia | Para qué |
|---|---|---|---|
| `flutter_riverpod` | 2.6.1 | MIT | Estado e inyección de dependencias (§5.4). |
| `go_router` | 18.0.0 | BSD-3-Clause | Navegación declarativa (§5.3). |
| `drift`, `drift_flutter` | 2.34.3, 0.3.1 | MIT | Base de datos tipada con consultas reactivas y migraciones. |
| `sqlite3` | 3.5.2 | MIT | Motor SQLite que usa Drift (SQLite es de dominio público). |
| `pdfrx` | 2.5.0 | MIT; trae PDFium y sus dependencias (BSD-3-Clause, MIT, Apache-2.0, FreeType, ICU, IJG, zlib) | Lectura de PDF. Licencias distribuidas en `assets/licenses/pdfium/` (`ATTRIBUTION.md`). |
| `archive` | 4.2.0 | MIT | Lectura de ZIP (EPUB y CBZ), siempre a través de `decodeZip` y `readEntry` con límites. |
| `xml` | 7.0.1 | MIT | OPF, `container.xml`, NCX y `ComicInfo.xml`, a través de `parseXml` con límite de anidamiento. |
| `html` | 0.15.7 | MIT | Análisis de los capítulos XHTML a bloques (`lib/data/epub/epub_document.dart`). |
| `ffi` | 2.2.0 | BSD-3-Clause | Puente con libarchive y libc. |
| `file_picker` | 12.1.2 | MIT | Elegir carpeta (escritorio) y guardar/abrir el archivo de progreso. |
| `path_provider` | 2.1.6 | BSD-3-Clause | Directorios de documentos, soporte y caché. |
| `crypto` | 3.0.7 | BSD-3-Clause | SHA-256 de la huella. |
| `uuid` | 4.6.0 | MIT | Identificadores de libros, carpetas y colecciones. |
| `wakelock_plus` | 1.8.0 | BSD-3-Clause | Mantener la pantalla encendida al leer (preferencia `keepAwake`). |
| `url_launcher` | 6.3.2 | BSD-3-Clause | Abrir enlaces externos desde **Ajustes**. |
| `package_info_plus` | 10.2.1 | BSD-3-Clause | Leer la versión de la app para **Ajustes**. Ya llegaba antes como dependencia de `wakelock_plus`. |
| `mime`, `path`, `intl`, `flutter_localizations` | — | BSD-3-Clause | Tipos MIME, rutas, formato y traducciones. |

Tipografías empaquetadas: Manrope (interfaz) y Newsreader (serif), ambas SIL OFL 1.1, con su licencia en
`assets/licenses/`. En Windows y Linux libarchive es la del sistema y no se distribuye (`ATTRIBUTION.md`).

## 5. Componentes

### 5.1. Capas y reglas de dependencia

```mermaid
flowchart TB
  M[lib/main.dart<br/>lib/app.dart] --> R[lib/core/router]
  R --> FE[lib/features/*<br/>pantallas]
  FE --> CO[lib/core<br/>tema, widgets, búsqueda]
  FE --> DA[lib/data<br/>formatos, biblioteca, Drift]
  FE --> L10N[lib/l10n]
  DA -.->|no importa| FE
  CO -.->|no importa| DA
```

| Capa (ruta) | Qué contiene | Puede importar |
|---|---|---|
| `lib/core/` | Tema y tokens (`theme/`), router (`router/`), widgets compartidos (`widgets/`), búsqueda de texto (`text_search.dart`), licencias incluidas (`bundled_licenses.dart`), interruptores de funciones (`features.dart`). | Flutter. Solo `lib/core/router/` importa pantallas de `lib/features/` (y además `go_router` y Riverpod); hoy ningún archivo de `lib/core/` importa `lib/l10n/`. |
| `lib/data/` | Lectura de formatos (`epub/`, `comic/`), huella (`import/`), biblioteca y acceso a carpetas (`library/`), Drift (`local/`), modelos (`models/`), lectura aleatoria de archivos (`storage/`), respaldo de progreso (`transfer/`), límites (`read_limits.dart`), repositorio (`book_repository.dart`). | Paquetes de Dart, `flutter/foundation.dart`, `flutter/services.dart`, `dart:ui`, Riverpod y `lib/core/text_search.dart` (lo usa `transfer/progress_transfer.dart`). Nunca `lib/features/` ni `material`/`widgets`/`cupertino`. |
| `lib/features/` | Pantallas por área: `home`, `library`, `reader`, `settings`, `stats`. | `lib/core/`, `lib/data/`, `lib/l10n/`. |
| `lib/l10n/` | ARB y código generado por `flutter gen-l10n`. | — |

La regla se cumple por revisión: no hay un test de arquitectura ni un lint que la compruebe. En el commit documentado
se cumple: ningún archivo de `lib/data/` importa de `lib/features/` ni de los widgets de Flutter, y en `lib/core/`
solo `router/app_router.dart` importa pantallas.

### 5.2. Arranque

1. `lib/main.dart` registra las licencias de `assets/licenses/` en el `LicenseRegistry` de Flutter
   (`registerBundledLicenses`, `lib/core/bundled_licenses.dart`), para que aparezcan solas en la pantalla de licencias.
2. Si se compiló con `--dart-define=LANNA_PERF=true`, arranca la sonda de rendimiento (`lib/perf_probe.dart`), que
   escribe percentiles de build y raster por consola cada 2 s. No envía nada fuera del dispositivo.
3. `runApp(ProviderScope(child: LannaApp()))`.
4. `LannaApp` (`lib/app.dart`) construye un `MaterialApp.router` con el `GoRouter` de `appRouterProvider`, el idioma
   que sale de la preferencia `language` (`readerSettingsProvider`) y el tema de `AppTheme`. La interfaz usa siempre
   `ThemeMode.dark`; los cuatro temas claro, sepia, oscuro y negro son del lector (§8.11).
5. La base de datos se abre de forma perezosa: `appDatabaseProvider` (`lib/data/local/database_provider.dart`) crea
   `AppDatabase` la primera vez que alguien la lee, y la cierra al desecharse el proveedor.
6. El primer escaneo de carpetas lo lanza `LibraryShell` (el contenedor de todas las secciones, que se monta al
   arrancar porque la app abre en **Inicio**, `/`) tras su primer frame: `scanOnStartup`
   (`lib/features/library/library_scan_controller.dart`), una vez por ejecución y en segundo plano, seguido de
   `shrinkCovers` para reducir portadas antiguas. Sus errores no se muestran; el escaneo manual sí los avisa.

### 5.3. Router

`lib/core/router/app_router.dart` define un único `GoRouter` con `initialLocation: '/'`:

| Ruta | Nombre | Pantalla | Notas |
|---|---|---|---|
| `/reader/:bookId` | `reader` | `ReaderEntry` → `ReaderScreen` | Fuera del shell: pantalla completa, transición de fundido con `LannaMotion`. |
| `/` | `home` | `HomeScreen` | Dentro de `ShellRoute` con `LibraryShell` (barra lateral o barra inferior). |
| `/library` | `library` | `LibraryScreen` | |
| `/favorites`, `/folders`, `/authors` | `favorites`, `folders`, `authors` | `FavoritesScreen`, `FoldersScreen`, `AuthorsScreen` | |
| `/collections`, `/collections/:id` | `collections`, `collection` | `CollectionsScreen`, `CollectionScreen` | |
| `/stats` | `stats` | `StatsScreen` | |
| `/settings`, `/settings/origin` | `settings`, `origin` | `SettingsScreen`, `OriginScreen` | |

`ReaderEntry` (`lib/features/reader/reader_entry.dart`) resuelve el libro con `findBookProvider`; si no existe,
muestra "El libro no está en la biblioteca" en lugar de abrir el lector.

### 5.4. Estado con Riverpod

- El patrón dominante es `StreamProvider` sobre consultas `watch` de Drift: la interfaz se reconstruye cuando cambia
  la base, sin refrescos manuales. Están en `lib/data/book_repository.dart` (`libraryProvider`,
  `continueReadingProvider`, `favoritesProvider`, `archivedProvider`, `collectionsProvider`, y las familias
  `bookmarksProvider`, `highlightsProvider`, `bookProgressProvider`, `collectionBooksProvider`…) y en
  `lib/features/stats/stats_providers.dart`.
- Las dependencias se inyectan con `Provider`: `appDatabaseProvider`, `folderAccessProvider` (elige
  `SafFolderAccess` en Android y `DirectoryFolderAccess` en el resto), `bookRepositoryProvider`.
- Las preferencias son una fila única de `ReaderPrefs` que se observa con `readerSettingsProvider` y se escribe con
  `ReaderSettingsController` (`lib/features/reader/reader_settings_provider.dart`). Cambiar el idioma o la meta diaria
  es escribir en esa fila; `LannaApp` y las estadísticas reaccionan solas.
- El escaneo es un `NotifierProvider` (`libraryScanProvider`) con su avance (`ScanState`) para el diálogo de progreso.
- Los tests sustituyen proveedores con los ayudantes de `test/support/` (por ejemplo `reader_harness.dart`).

### 5.5. Componentes de `lib/data/`

| Componente (ruta) | Qué hace | Depende de |
|---|---|---|
| `book_repository.dart` (`BookRepository`) | Fachada que usan las pantallas: carpetas, escaneo, apertura de archivos, progreso, marcadores, subrayados, colecciones, archivar, borrar, exportar e importar progreso. | `AppDatabase`, `FolderAccess`, `LibraryScanner`, `ProgressTransfer` |
| `local/app_database.dart`, `local/tables.dart` | Esquema Drift (versión 22), migraciones incrementales en `onUpgrade`, `PRAGMA foreign_keys = ON`, consultas. | Drift |
| `library/folder_access.dart` | Abstracción `FolderAccess` (`pick`, `list`, `open`, `delete`, `release`) con dos implementaciones: `dart:io` y SAF. Entrega `OpenedFile` con un `SourceSpec` (ruta o descriptor). | `file_picker`, canal `lanna/saf` |
| `library/library_scanner.dart` | Recorre las carpetas, reconoce libros por ruta, tamaño y fecha o por huella, añade, reubica y marca como no disponibles. | `fingerprint.dart`, `book_metadata.dart`, `series.dart` |
| `library/book_metadata.dart` | Título, autor, serie y portada de cada formato; `openPdfDocument` (ruta o descriptor). | `epub/`, `comic/`, `pdfrx` |
| `import/fingerprint.dart` | Huella de contenido (§8.9). | `crypto`, `storage/random_source.dart` |
| `storage/random_source.dart` | Lectura aleatoria uniforme sobre un archivo (`FileSource`) o un descriptor de Android (`FdSource`, por FFI a libc). | `dart:ffi` |
| `epub/` | `EpubArchive` (ZIP con límites), `EpubPackage` (OPF, spine, índice), `EpubExtractor` (extracción a caché), `EpubDocument` (XHTML → bloques), `EpubStyles`, `EpubFonts`, `Woff` (WOFF → SFNT). | `archive`, `xml`, `html`, `read_limits.dart` |
| `comic/` | `ComicArchive` (isolate de páginas), `RarReader`/`LibArchive` (FFI), `ComicBook`/`ComicInfo`, `image_dimensions.dart` (tamaño de imagen sin decodificar). | `archive`, `ffi` |
| `transfer/progress_transfer.dart` | Respaldo JSON `kind: "lanna-progress"`, versión 2; reconoce libros por huella. Límite de 32 MB por archivo. | `AppDatabase` |
| `read_limits.dart` | Límites y lectores acotados de ZIP, entradas y XML (§8.6). | `archive`, `xml` |

### 5.6. Componentes de `lib/features/`

| Área (ruta) | Qué contiene |
|---|---|
| `home/` | Inicio: seguir leyendo, recientes, resumen de la meta diaria. |
| `library/` | `LibraryShell` (barra lateral `widgets/library_sidebar.dart` y búsqueda), biblioteca con filtros y series, favoritos, carpetas, colecciones, autores, acciones sobre libros (`widgets/book_actions.dart`), diálogo de escaneo. |
| `reader/` | La pantalla de lectura y los motores (§5.7). |
| `settings/` | Ajustes, libros archivados, respaldo de progreso (`progress_backup.dart`), pantalla de origen. |
| `stats/` | `ReadingTracker`, cálculo de estadísticas (`reading_stats.dart`), diario, calendario y barras semanales. |

### 5.7. El motor del lector

Hay una sola pantalla de lectura, `ReaderScreen` (`lib/features/reader/reader_screen.dart`), para todos los
formatos (`AGENTS.md` regla 40). La pantalla dibuja barras, paneles (índice, apariencia, búsqueda), gestos, teclado,
marcadores, subrayados y animaciones de paso; el contenido lo pinta un **motor** que implementa
`ReaderEngineController` (`lib/features/reader/reader_engine.dart`).

```mermaid
flowchart TB
  RS[ReaderScreen] -->|ReaderEngineController<br/>+ ReaderEngineCallbacks| E{Motor}
  E --> N[NativeEpubView<br/>native/]
  E --> FL[FixedLayoutEngine<br/>fixed/]
  FL --> PDF[PdfEngineView<br/>pdf/ + pdfrx]
  FL --> CB[ComicEngineView<br/>comic/ + ComicArchive]
  N --> PG[Paginator<br/>native/paginator.dart]
  N --> BS[NativeBookSource<br/>native/book_source.dart]
```

**Contrato.** La pantalla le habla al motor con `next`, `previous`, `goToCfi`, `goToPercentage`,
`applyPresentation`, `search`, `snapshot`, `applyHighlights`/`addHighlight`/`removeHighlight`, `clearSelection`,
`setInsets`, `setRtl` y `setAnimating`. El motor responde por `ReaderEngineCallbacks`: `onReady`,
`onLocationChanged` (`ReaderLocation`), `onTocLoaded`, `onPageCount`, `onPageLabel`, `onSearchResults`,
`onTextSelected`, `onHighlightTapped`, `onError`…

**Capacidades.** Cada motor declara `ReaderCapabilities`; la pantalla muestra u oculta opciones según ellas, sin
preguntar el formato:

| Capacidad | EPUB (`NativeEpubView`) | PDF (`PdfEngineView`) | Cómic (`ComicEngineView`) | Qué habilita en la pantalla |
|---|---|---|---|---|
| `reflowable` | Sí | No | No | Fuente, tamaño, interlínea y números de página en el panel de apariencia. |
| `searchable` | Sí | Sí | No | Botón y panel de búsqueda. |
| `searchLimit` | 400 | 200 | 0 | Tope de coincidencias; al llegar a él, el panel dice que muestra solo las primeras. |
| `selectable` | Sí | Sí | No | La pestaña **Notas** del índice solo aparece si el motor permite seleccionar (la selección en sí llega por `onTextSelected`). |
| `bookFontAvailable` / `bookFontUnsupported` | Según el libro | No | No | Opción de fuente del libro o aviso de formato de fuente no soportado. |
| `directional` | No (la dirección sale del libro) | Sí | Sí | Selector de dirección de lectura (derecha a izquierda), guardado por libro en `books.readingDirection`. |

La única bifurcación por formato está en `ReaderScreen._open`, que prepara el motor según `book.format`
(`epub`, `pdf` o `comic`; CBZ y CBR son ambos `comic`, `lib/data/models/book_format.dart`). El resto de la pantalla
no consulta el formato.

**EPUB: paginador nativo.** Desde el commit `54d8ed2` (2026-09-03) los EPUB no usan WebView (§9). El flujo es:

1. `prepareEpub` (en un isolate) extrae el EPUB a `<cache>/reader/<bookId>` con un marcador `.lanna-complete` y
   devuelve un `EpubBook` (manifest, spine, índice). El marcador guarda una firma del EPUB (SHA-256 de nombre, tamaño
   y CRC32 de cada entrada, sacados del índice del ZIP sin descomprimir): si el libro cambió por dentro, se borra la
   carpeta y se vuelve a extraer.
2. `NativeBookSource` carga cada capítulo como `EpubDocument` (bloques e *inline runs* sacados del XHTML), mide
   imágenes, registra las fuentes incrustadas con `FontLoader` bajo un nombre propio de cada libro
   (`lanna-book-<n>-<familia>`, para que no sustituyan las de la interfaz; convierte WOFF a SFNT; WOFF2, EOT y SVG
   no se soportan) y mantiene en memoria solo los capítulos cercanos (`keepNear`, radio 2).
3. `Paginator` (`native/paginator.dart`) crea un `PaginationJob` por capítulo que maqueta con `TextPainter` en el
   isolate principal, por tramos con presupuesto de tiempo (`step(budget: 6 ms)` por defecto) entre frames. Es
   reanudable: para abrir una posición solo pagina hasta alcanzarla y sigue en segundo plano (`_pump`).
4. `NativePage` (`native/page_canvas.dart`) pinta la página ya maquetada, con selección, subrayados e imágenes.
5. Las posiciones se guardan como `spine:<capítulo>#<desplazamiento>` (o `#<inicio>-<fin>` para un rango),
   `ReaderLocator` en `native/book_source.dart`. El porcentaje se calcula por peso en bytes de cada capítulo
   (`percentageAt`), y el tiempo restante es una estimación a 1100 caracteres por minuto que la interfaz muestra como
   "quedan ~{mins} min".

**PDF y cómics: maquetado fijo.** `FixedLayoutEngine` (`fixed/fixed_layout_engine.dart`) resuelve lo común a páginas
de tamaño fijo: página simple o doble según el ancho (a partir de 820 px, `fixedSpreadMinWidth`), páginas apaisadas
que ocupan toda la pantalla, dirección de lectura y posiciones `page:<n>`.

- `PdfEngineView` abre el documento con `pdfrx` (por ruta o, con SAF, por `PdfDocument.openCustom` sobre el
  descriptor), mapea el índice del PDF, permite seleccionar texto y subrayar (`page:<n>#<rectángulos>`), y busca
  página a página con un máximo de 200 resultados.
- `ComicEngineView` pide cada página a `ComicArchive`, que lee página a página sin extraer el archivo en un
  isolate propio, con una caché de las 12 páginas más recientes. Los tamaños de página se sondean alrededor de la
  posición actual para decidir las dobles páginas. La dirección natural sale de `ComicInfo.xml`.

**CBR.** `LibArchive` carga `archiveint.dll` (Windows, del sistema), `libarchive.so.13` (Linux, del sistema) o
`liblanna_archive.so` (Android: libarchive 3.8.11, que Lanna compila con versión y SHA-256 fijos en
`android/app/src/main/cpp/CMakeLists.txt`). Si no carga, se muestra "No se puede abrir el CBR: falta libarchive en
este equipo".

## 6. Vista de ejecución

### 6.1. Abrir un libro, de punta a punta

1. La persona toca un libro; la pantalla navega a `/reader/<bookId>`.
2. `ReaderEntry` espera `findBookProvider(bookId)` y monta `ReaderScreen`.
3. `ReaderScreen._open` (`reader_screen.dart`) pide el libro, abre el archivo con `BookRepository.openBookFile`
   (que delega en `FolderAccess.open`: ruta en escritorio, descriptor `content://` en Android) y lee el progreso.
4. Según el formato prepara el motor: `compute(prepareEpub, …)` para EPUB, `openPdfDocument` (con diálogo de
   contraseña si hace falta) para PDF, `ComicArchive.open` para cómics.
5. Marca el libro como abierto (`markOpened`) y construye el motor con la posición guardada.
6. El motor arranca tras el primer frame, llama a `onReady` y la pantalla le aplica preferencias, subrayados e
   insets.
7. Cada cambio de posición llega por `onLocationChanged`: la pantalla guarda el progreso con 700 ms de espera
   (`saveProgress`), avisa a `ReadingTracker`, marca el libro como terminado al llegar al final y prepara la captura
   para la próxima animación.

```mermaid
sequenceDiagram
  participant RS as ReaderScreen
  participant BR as BookRepository
  participant FA as FolderAccess
  participant IS as Isolate prepareEpub
  participant EV as NativeEpubView
  RS->>BR: findBook, openBookFile
  BR->>FA: open(filePath)
  FA-->>RS: OpenedFile (ruta o fd)
  RS->>IS: compute(prepareEpub)
  IS-->>RS: EpubBook (extraído en caché)
  RS->>EV: construye con locator guardado
  EV-->>RS: onReady(controller)
  EV-->>RS: onLocationChanged
  RS->>BR: saveProgress (700 ms después)
```

### 6.2. Pasar página con animación

1. Un toque en el borde, un arrastre o una tecla (flechas, Re Pág/Av Pág, espacio) llama a `_turn`.
2. Si hay animación (`curl`, `slide` o `fade`; `none` no anima), `PageCurlController.start` toma la imagen ya
   capturada de la página saliente (`prime`, 250 ms después de que la página quedó quieta) o, si no la hay, la
   captura en ese momento.
3. El motor avanza de inmediato por debajo (`advance()`); la imagen saliente se anima encima (`overlay`) con el
   shader `shaders/page_curl.frag` o con un deslizamiento o fundido.
4. Mientras dura, `setAnimating(true)` detiene en el motor EPUB el bombeo de paginación, la precarga de capítulos y
   el conteo de páginas.
5. Al terminar se libera la imagen y se programa la siguiente captura.

Esto cumple `AGENTS.md` regla 37: ni maquetado ni capturas en el camino de la animación, salvo la captura de respaldo
del paso 2 cuando no había imagen preparada.

### 6.3. Escanear las carpetas de la biblioteca

1. `LibraryScanController.scan` llama a `BookRepository.scan` → `LibraryScanner.scanAll`.
2. Por cada carpeta, `FolderAccess.list` devuelve las entradas (recursivo, sin seguir enlaces) y se filtran por
   extensión, ignorando rutas con segmentos que empiezan por `.`. Una carpeta inaccesible marca sus libros como no
   disponibles y se informa como "sin acceso a «{name}»".
3. Si un libro conocido tiene la misma ruta relativa, tamaño y fecha, solo se refresca.
4. Si no, se calcula la huella en un isolate: si coincide con un libro existente se reubica (conserva su id y
   todos sus datos); si no, se lee la metadata y se añade.
5. Los libros de carpetas accesibles que no aparecieron quedan con `available = false`. Nada se borra.
6. El informe (`ScanReport`) se resume en un mensaje (`describeScan`).

## 7. Vista de despliegue

No hay servidores. Cada plataforma recibe un paquete con la app y sus recursos:

| Plataforma | Paquete | Qué incluye además de la app | Script |
|---|---|---|---|
| Android | APK firmado | PDFium (pdfrx), `liblanna_archive.so` (libarchive 3.8.11 compilada por Lanna) | `scripts/release.ps1` |
| Windows | Instalador Inno Setup (`windows/installer/lanna.iss`) | PDFium; usa `archiveint.dll` del sistema | `scripts/release.ps1` |
| Linux | `tar.gz` y AppImage (`linux/packaging/`) | PDFium; usa `libarchive.so.13` del sistema | `scripts/release-linux.sh`, también en `.github/workflows/linux.yml` |

Los datos viven en el dispositivo (§4). El paso a paso, la firma y la verificación están en la
[guía de publicación](../06-despliegue/GUIA-DE-PUBLICACION.md).

## 8. Conceptos transversales

### 8.1. Modelo de datos (resumen)

Nueve tablas Drift en `lib/data/local/tables.dart`, esquema versión 22 con migraciones incrementales desde la 1:

- `LibraryFolders` (carpetas elegidas) → `Books` (un libro por archivo; `folderId` con `ON DELETE CASCADE`).
- De cada libro cuelgan, en cascada: `ReadingProgress` (una fila), `Bookmarks`, `Highlights`, `CollectionEntries` y
  `ReadingSessions`.
- `Collections` agrupa libros mediante `CollectionEntries`.
- `ReaderPrefs` es una fila única (`id = 0`) con las preferencias del lector y también de la app (idioma, meta diaria,
  vista de estadísticas).

El detalle de columnas, valores y migraciones está en el
[modelo y diccionario de datos](../03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md).

### 8.2. Seguridad: usuarios y permisos

No hay cuentas, inicio de sesión ni roles: quien usa el dispositivo usa la app. Los únicos permisos son los del
sistema operativo sobre las carpetas; en Android, el permiso SAF persistente de cada árbol elegido. Si ese permiso
no incluye escritura, borrar un archivo lanza `FolderWriteDenied`; en escritorio pasa lo mismo si el sistema niega
el borrado (error 5 o 13) (`lib/data/library/folder_access.dart`). Las vulnerabilidades se reportan en privado según `SECURITY.md`.

### 8.3. Reglas que asegura la app

| Regla | Dónde se hace cumplir |
|---|---|
| Lanna nunca reescribe, mueve ni renombra un archivo del usuario. El único borrado es **Eliminar del dispositivo**, con confirmación. | `FolderAccess` no expone escritura salvo `delete`; `BookRepository.deleteFromDevice` |
| Archivar no borra nada: solo `books.hidden = true`. | `BookRepository.archiveBooks` / `hideBook` |
| Quitar una carpeta borra en cascada sus libros y los datos de cada uno (progreso, marcadores, subrayados, sesiones y pertenencia a colecciones), además de portadas y caché, pero no los archivos. La interfaz avisa antes, aunque el aviso no menciona sesiones ni colecciones (*En revisión*, ver el modelo de datos §9.3). | FK `ON DELETE CASCADE` en `tables.dart`, `PRAGMA foreign_keys = ON` en `app_database.dart` |
| Un libro movido o renombrado conserva su progreso: se reconoce por huella. | `LibraryScanner._scanEntry` / `_relocate` |
| Un libro que desaparece de la carpeta no se borra: queda no disponible. | `LibraryScanner._markMissing` |
| Importar progreso conserva la lectura más reciente. | `ProgressTransfer` |

### 8.4. Manejo de errores y mensajes

- Los lectores de formato lanzan excepciones tipadas (`InputLimitException`, `ComicFormatException` con
  `ComicError`, `FolderWriteDenied`) o devuelven `null`; ninguna debe cerrar la app (`AGENTS.md` regla 12).
- `ReaderScreen` traduce cada fallo a un texto de `lib/l10n/` y muestra `_ErrorView` en lugar del lector. Los
  motores informan con `onError`.
- Muchos `catch (_) {}` son deliberados y acotados: una fuente incrustada que no carga, una portada que no se puede
  reducir, un índice de PDF ilegible o una caché dañada no deben impedir leer.
- Los avisos del lector nunca llevan el texto técnico de la excepción, que puede estar en inglés.
  `describeOpenError` (`lib/features/reader/open_error.dart`) convierte un fallo al abrir en un texto propio según su
  tipo: límites superados (`InputLimitException`), archivo dañado (`FormatException`), archivo ilegible
  (`FileSystemException`) o error genérico.

### 8.5. Registro, auditoría y monitoreo

No hay registro persistente, analíticas ni reporte de errores remoto (`AGENTS.md` regla 34). Para medir
rendimiento existen la sonda `lib/perf_probe.dart` (por consola, con `--dart-define=LANNA_PERF=true`) y la prueba
`integration_test/page_turn_perf_test.dart` con su driver `test_driver/perf_driver.dart`, que se corren a mano en
modo profile en un dispositivo real.

### 8.6. Lectura defensiva de archivos hostiles

`lib/data/read_limits.dart` concentra los límites (`ReadLimits.standard`) y los lectores que los aplican:

| Límite | Valor | Dónde se aplica |
|---|---|---|
| Entradas por archivo comprimido | 20 000 | `decodeZip`, `EpubExtractor`, lector de carpeta y de RAR |
| Tamaño descomprimido por entrada | 256 MB | `readEntry` (inflado por tramos con `_BoundedSink`/`_BoundedOutput`, sin fiarse del tamaño declarado) |
| Total descomprimido | 2 GB | `EpubExtractor` (si se pasa, borra la extracción a medias) |
| Anidamiento XML/XHTML | 256 niveles | `parseXml` (recorrido por eventos antes de construir el árbol) y `EpubDocumentParser` |
| Imagen | 67 108 864 píxeles de área (8192 × 8192; ancho por alto, no por lado) | `fitsImage` en portadas, imágenes de EPUB y páginas de cómic |
| Archivo de progreso | 32 MB | `importProgressFile` (antes de leer) y `ProgressTransfer` |
| Archivo EPUB | 512 MB | `readAllWithin` en `prepareEpub` y en la lectura de datos del libro (antes de leerlo entero) |

Además, `EpubExtractor` ignora entradas cuya ruta normalizada sale del destino (`p.isWithin`). Al leer, toda ruta de
un capítulo, hoja de estilo, fuente o imagen pasa por `NativeBookSource.fileFor`, que devuelve `null` si sale de la
carpeta extraída (con `../`, absoluta o de red), sin tocar el disco ni la red. El tipo de cómic se
decide por la firma del archivo (`PK` o `Rar!`), no por la extensión. Los casos hostiles cubiertos están en
`test/data/hostile_files_test.dart` y `test/data/epub_extractor_test.dart` (existe prueba).

### 8.7. Paso de página y curl con shader

- Animaciones (`PageTransition`, `lib/features/reader/widgets/page_curl.dart`): `curl` (420 ms), `slide` (260 ms),
  `fade` (200 ms); `none` no es un valor del enum (`PageTransition.forSetting` devuelve `null` y no se anima). La
  preferencia es `ReaderPrefs.pageAnimation`.
- El curl es un `FragmentShader` cargado de `shaders/page_curl.frag` (declarado en `pubspec.yaml`) que deforma la
  imagen de la página saliente como una hoja sobre un cilindro de radio 36. Si el shader no carga, el curl cae a
  `slide` (`_usable`).
- La página entrante es la página viva del motor, desplazada con `FractionalTranslation`; solo la saliente es
  una imagen. El arrastre sigue al dedo y termina con un muelle (`curlSpring`).
- La dirección del gesto y de las flechas se invierte en libros de derecha a izquierda (`foldFor`, `turnForEdge`);
  Av Pág, Re Pág y espacio siempre avanzan o retroceden en el orden del libro (`ReaderScreen._onKey`).
- Mostrar u ocultar las barras no vuelve a paginar: los insets se calculan con el `viewPadding` estable que había con
  las barras visibles (`_stableSafeArea`, `AGENTS.md` regla 39).

### 8.8. Número de página exacto en segundo plano

El pie no estima páginas (`AGENTS.md` regla 41). En `native/native_epub_view.dart` y `native/page_counts.dart`:

1. La **disposición** se identifica con una clave: `PaginationStyle.key` (fuente, monoespaciada, tamaño, interlínea,
   justificado) + `PaginationMetrics.key` (tamaño de ventana, márgenes, columnas, separación).
2. Tras precargar los capítulos vecinos, `_countPages` pagina el resto del libro con `SchedulerBinding.scheduleTask`
   en prioridad de animación, con 4 u 8 ms por tramo según haya animaciones en curso, y espera sin trabajar mientras
   se pasa página. Cuenta primero hacia atrás desde el capítulo actual y después hacia adelante.
3. El número actual aparece en cuanto están contados todos los capítulos anteriores; el total, cuando está todo el
   libro. Antes, no se muestra número.
4. Con el libro completo, guarda las cuentas en `<cache>/reader/<bookId>/.lanna-pages.json` (versión 3, hasta 8
   disposiciones). Al volver con la misma clave se restauran sin contar.
5. Cambiar tamaño de letra, interlínea, márgenes, fuente o tamaño de ventana cambia la clave y reinicia el conteo.
6. A dos columnas, cada pliego cuenta dos páginas, salvo el último del libro: el conteo guarda cuántas columnas usa
   (`PageCounts.lastColumns`) para que el total acabe en la última columna escrita. Al terminar un capítulo antes de
   tiempo, el número de la columna vacía se salta, como una página en blanco.

### 8.9. Biblioteca desde carpetas y huella de contenido

- Lanna lee los libros en su sitio: guarda `folderId`, `relativePath`, `filePath` (ruta o URI `content://`), tamaño
  y fecha de modificación.
- La **huella** (`contentHash`) es el SHA-256 de: el tamaño del archivo (8 bytes) + el archivo completo si mide hasta
  512 KiB, o sus primeros y últimos 256 KiB si es mayor (`fingerprintSource`). Es rápida aunque el libro pese cientos
  de MB, y es lo que reconoce un libro al moverlo, renombrarlo o importar un respaldo en otro dispositivo.
- En Android se usa SAF: `pickTree` pide el árbol con permiso persistente, `listTree` lo recorre en un hilo de fondo,
  `openFd` entrega un descriptor que Dart lee con `pread64` (FFI) y cierra con `close`, `deleteDocument` borra y
  `releaseTree` suelta el permiso al quitar la carpeta.
- Los libros importados por copia en versiones antiguas siguen en `<application support>/library/books`; si
  aparecen en una carpeta, se reubican y la copia interna se borra.

### 8.10. Estadísticas: `ReadingTracker`

`lib/features/stats/reading_tracker.dart` convierte la actividad en sesiones (`ReadingSessions`):

- Cada cambio de posición, toque o regreso a la app es actividad. El tiempo entre dos actividades suma si es de
  5 minutos o menos; un hueco mayor cierra la sesión.
- Una sesión de menos de 10 segundos no se guarda.
- Al pasar la medianoche, la sesión se cierra y la siguiente empieza en el día nuevo.
- Al pausar la app o salir del lector se cierra la sesión (`pause`).
- Cada sesión guarda inicio, segundos, porcentaje inicial y final y páginas pasadas. Meta diaria, racha y
  calendario se calculan al vuelo desde las sesiones (`ReadingStats.compute`, `stats_providers.dart`).

### 8.11. Tema y tokens

- `lib/core/theme/tokens.dart`: `LannaSpacing`, `LannaRadii`, `LannaType`, `LannaElevation`, `LannaScrim` y
  `LannaMotion`. `lib/core/theme/app_theme.dart`: `LannaColors`, `AppFonts` (Manrope para interfaz, Newsreader
  serif) y `AppTheme.dark()`/`AppTheme.light()`.
- La interfaz general va siempre en oscuro (`themeMode: ThemeMode.dark` en `lib/app.dart`); `AppTheme.light()`
  existe pero no se usa.
- El lector tiene cuatro temas (`ReaderThemePreset` en `lib/features/reader/reader_theme.dart`): `light`, `sepia`,
  `dark` y `black`. Los colores de barras y paneles del lector (`ReaderChrome`) se derivan mezclando fondo y texto
  del tema, para que los cuatro funcionen sin casos especiales.

### 8.12. Idiomas

- `flutter gen-l10n` (`generate: true`, `l10n.yaml`) genera `AppLocalizations` desde `lib/l10n/app_es.arb`
  (plantilla) y `app_en.arb`, con 359 claves cada uno. Se usa con `context.l10n` (`lib/l10n/l10n.dart`).
- La preferencia `ReaderPrefs.language` vale `system`, `es` o `en`. Con `system`, `resolveAppLocale` elige español si
  el idioma del dispositivo es español y, si no, inglés.

### 8.13. Integración con la plataforma

No hay sistemas externos de red, por eso no existe un documento de integraciones aparte. Las integraciones con el
sistema operativo son:

| Pieza | Plataforma | Mecanismo | Qué pasa si falla |
|---|---|---|---|
| SAF (`lanna/saf`) | Android | `MethodChannel`; Kotlin con un `Executor` de un hilo para `listTree`, `openFd`, `releaseTree` y `deleteDocument` | Carpeta inaccesible: el escaneo la informa y marca sus libros como no disponibles. Sin permiso de escritura: `FolderWriteDenied` al borrar. |
| libarchive | Android, Windows, Linux | `DynamicLibrary.open` en `lib/data/comic/libarchive.dart`, con callbacks nativos de lectura y búsqueda | No carga: "No se puede abrir el CBR: falta libarchive en este equipo". |
| PDFium | Todas | `pdfrx` (`pdfrxFlutterInitialize`, `PdfDocument.openFile`/`openCustom`) | "No se pudo abrir el PDF" o "PDF protegido con contraseña". |
| libc | Android | FFI a `pread64`, `lseek64`, `close` en `lib/data/storage/random_source.dart` | El libro no se abre ("No se encontró el archivo del libro"). |
| Bloqueo de pantalla | Todas | `wakelock_plus` | Sin efecto visible salvo que la pantalla se apaga. |

## 9. Decisiones de arquitectura

No hay ADR en el repositorio. Estas son las decisiones principales, con la fuente que las respalda. Donde el
repositorio no registra el motivo, se dice.

| Nº | Decisión | Estado | Fuente |
|---|---|---|---|
| 1 | Paginar EPUB con un motor propio en Dart en lugar de epub.js sobre WebView (`flutter_inappwebview` con un servidor local `shelf`). | Implementado (epub.js *Retirado*) | Commits `8510ead` (epub.js), `2024ae6` (paginador), `54d8ed2` (se retira epub.js, 2026-09-03). Motivo, medido durante el desarrollo en una tablet Android (2026-09) y anotado por el mantenedor: con un WebView en pantalla, las animaciones de Flutter bajaban a unos 17 fps; con el motor propio, el curl hace unos 57 fps (26–31 fotogramas en 490 ms). Ningún lector basado en WebView ofrece curl. |
| 2 | Una sola pantalla de lectura; motores con capacidades. | Implementado | `AGENTS.md` regla 40; commit `d48064b` |
| 3 | Leer los libros en su sitio desde carpetas, con SAF en Android, sin copiarlos. | Implementado | Commit `d43f803`; `AGENTS.md` regla 35 |
| 4 | Cómics leídos por página sin extraer; CBR con libarchive por FFI. | Implementado | Commit `d48064b`; `ATTRIBUTION.md` |
| 5 | Excluir junrar del APK por su licencia (UnRAR, incompatible con GPL). | Sustituido: el paquete `rar` se retiró y Lanna compila su propia libarchive en Android | Commit `d410581`; `android/app/src/main/cpp/CMakeLists.txt`; `ATTRIBUTION.md` |
| 6 | Curl con un fragment shader sobre una captura de la página saliente, con la página entrante viva debajo. | Implementado | Commits `58724b5` (se quita el curl anterior) y `cc40f4a` (vuelve con shader); `ATTRIBUTION.md` |
| 7 | Número de página exacto: conteo en segundo plano y caché por disposición. | Implementado | Commits `37c0df9`, `0889719`; `AGENTS.md` regla 41 |
| 8 | Reconocer libros por una huella parcial de contenido. | Implementado | Commit `d48064b`; `test/data/import_dedupe_test.dart` |
| 9 | `Paragraph` y `TextPainter` solo en el isolate principal; maquetado troceado entre frames. | Implementado | `AGENTS.md` regla 38 |
| 10 | Sin red ni telemetría; la sincronización con Google Drive queda oculta hasta tener la lógica. | Drive *Planificado* | `AGENTS.md` regla 34; commit `dc326f7`; `lib/core/features.dart` |
| 11 | Drift, Riverpod y go_router como base. | Implementado | `pubspec.yaml`. El motivo no está escrito en el repositorio. |

## 10. Atributos de calidad

| Atributo | Escenario concreto | Cómo lo resuelve la arquitectura | Evidencia |
|---|---|---|---|
| Fluidez | Arrastrar la página no reconstruye la página que queda debajo. | La saliente es una imagen; la entrante solo se traslada. | Observado (`test/reader/reader_frame_cost_test.dart`) |
| Fluidez | Pasar página mientras se cuentan páginas no produce tirones. | `setAnimating` pausa bombeo, precarga y conteo; tramos de 4–8 ms en `scheduleTask`. | Observado (`native_epub_view.dart`); medición en dispositivo: `integration_test/page_turn_perf_test.dart`, sin ejecución registrada |
| Robustez | Un ZIP que se infla más allá del límite, o con demasiadas entradas, o un XML anidado en exceso, se rechaza sin cerrar la app. | `ReadLimits` y lectores acotados. | Observado (`test/data/hostile_files_test.dart`) |
| Robustez | Una entrada `../` de un EPUB no se escribe fuera de la caché. | `EpubExtractor` con `p.isWithin`. | Observado (`test/data/epub_extractor_test.dart`) |
| Robustez | Un EPUB no lee archivos fuera de su carpeta extraída, aunque su manifiesto o sus imágenes apunten fuera. | `NativeBookSource.fileFor` con `p.isWithin`. | Observado (`test/data/hostile_files_test.dart`) |
| Integridad de datos | Una actualización de la app no pierde progreso. | Migraciones incrementales de Drift y caso por versión. | Observado (`test/data/migration_test.dart`) |
| Integridad de datos | Un libro renombrado conserva progreso y marcadores. | Huella + `_relocate`. | Observado (`test/data/library_scanner_test.dart`, `test/data/import_dedupe_test.dart`) |
| Exactitud | El número de página no aparece hasta que es exacto y no cambia al seguir leyendo. | `pageNumber` exige las cuentas de los capítulos anteriores. | Observado (`test/reader/page_counts_test.dart`) |
| Estabilidad del maquetado | Mostrar u ocultar los controles no vuelve a paginar. | `_stableSafeArea` en `ReaderScreen`. | Observado (`reader_screen.dart`; commit `bc78e1c`) |
| Adaptación | La interfaz llena el espacio a 400, 1275, 1919 y 2560 px. | Diseños por ancho en las pantallas. | Observado (`test/layout_test.dart`, `test/narrow_window_test.dart`) |

## 11. Riesgos y deuda técnica

| Riesgo o deuda | Impacto | Dónde está | Mitigación o plan |
|---|---|---|---|
| `epub_view_factory.dart` es un envoltorio de una línea que quedó de cuando había varios motores WebView. | Indirección sin función. | `lib/features/reader/epub_view_factory.dart` | *Propuesto:* evaluar si se conserva. |
| Las columnas de posición de marcadores y subrayados se llaman `cfi`, pero guardan `spine:…` o `page:…`, no EPUB CFI. | Nombre engañoso. | `tables.dart` (`Bookmarks.cfi`, `Highlights.cfi`) | Documentado aquí (§13). |
| El CI solo corre en tags `v*` o a mano, y solo para Linux. | Un cambio puede llegar a `main` sin análisis ni tests automáticos. | `.github/workflows/linux.yml` | Los scripts de release corren `flutter analyze` y `flutter test`; `AGENTS.md` regla 28 pide correrlos antes de cada PR. |
| `AppTheme.light()` no se usa: la interfaz va siempre en oscuro. | Código sin uso. | `lib/core/theme/app_theme.dart`, `lib/app.dart` | — |
| `sqlite3_flutter_libs` llega como dependencia transitiva en versión `0.6.0+eol`, que ya no hace nada. | Ninguno; ruido en `pubspec.lock`. | `pubspec.lock` (vía `drift_flutter`) | Nada que hacer en Lanna: `drift_flutter` 0.3.1 ya es la última versión y es quien la trae. Desaparecerá cuando `drift_flutter` la quite (revisado 2026-12-24). |

## 12. Diagnóstico: cómo encontrar la causa de un problema

| Síntoma | Dónde mirar | Causa típica |
|---|---|---|
| "El libro no está en la biblioteca" | `ReaderEntry`, `findBookProvider` | El id ya no existe (carpeta quitada, libro borrado). |
| "No se encontró el archivo del libro" | `ReaderScreen._open` → `FolderAccess.open` | Archivo movido fuera de la carpeta o permiso SAF perdido. Un nuevo escaneo lo marca como no disponible. |
| "No se pudo leer la estructura del libro" | `_prepareEpub`, `prepareEpub` | ZIP inválido, límite de `ReadLimits` superado o OPF ilegible. |
| "El libro no tiene capítulos legibles" / "No se pudo leer el capítulo {chapter}" | `NativeEpubView._openChapter`, `NativeBookSource.document` | Spine vacío o capítulo XHTML dañado o demasiado anidado. |
| "PDF protegido con contraseña" / "No se pudo abrir el PDF" | `_preparePdf`, `openPdfDocument` | Contraseña cancelada o PDF que PDFium no abre. |
| "El archivo no es un CBZ ni un CBR válido" | `sniffSource` en `comic_archive.dart` | La firma no es `PK` ni `Rar!` (extensión cambiada, archivo truncado). |
| "No se puede abrir el CBR: falta libarchive en este equipo" | `LibArchive._load`, `ComicArchive.open` | libarchive no cargó (en Linux, falta `libarchive.so.13`). |
| No aparece número de página en el pie | `_numberReady`, `_countPages` | Todavía se cuentan los capítulos anteriores. Si nunca aparece, revisar errores en el conteo (se tragan y cuentan 1 página). |
| El número de página cambia tras redimensionar | `_layoutKey` | Cambió la disposición: es un conteo nuevo, correcto. |
| El paso "Pasar hoja" se ve como deslizamiento | `PageCurlController.loadShader`, `_usable` | El shader `shaders/page_curl.frag` no cargó en ese dispositivo. |
| Un libro se abre desde el principio y no donde se dejó | `ReaderLocator.parse`, `pageFromLocator` | Posición en un formato que el motor no reconoce (por ejemplo, de la época de epub.js); se usa el porcentaje. |
| El tiempo de lectura no sube | `ReadingTracker` | Sesión menor de 10 s, o más de 5 min sin actividad. |
| Libros "no encontrados" tras actualizar | `LibraryScanner._markMissing`, `ScanReport.unreachable` | La carpeta no estaba accesible (disco desmontado, permiso SAF revocado) o los archivos se movieron fuera. |

## 13. Piezas no obvias (y por qué son así)

- **No hay WebView para EPUB.** Hubo una primera versión con epub.js (commits `11f1db8`, `8510ead`) y se retiró en
  `54d8ed2`, porque un WebView en pantalla limitaba las animaciones a unos 17 fps en Android, frente a unos 57 fps
  con el motor propio (ver la decisión 1 de §9). Volver a un WebView rompería el curl sobre la página viva, la
  selección propia y el conteo de páginas.
- **El paginador usa `TextPainter` en el isolate principal a propósito.** Moverlo a otro isolate no está permitido
  (`AGENTS.md` regla 38); por eso todo el maquetado avanza en tramos con presupuesto de tiempo y se pausa al animar.
- **Solo la página saliente es una imagen.** Capturar al pasar página es caro; la captura se prepara 250 ms después
  de que la página queda quieta (`_refreshSnapshot` → `prime`) y se invalida si cambian ajustes o selección.
- **El escaneo no compara por ruta solamente.** Primero ruta, tamaño y fecha (barato); si algo cambió, huella. Así un
  libro renombrado o movido entre carpetas conserva su id y todos sus datos. Si cambia la huella en la misma ruta (un
  libro editado) y no es la de otro libro, también es el mismo libro: se releen título, autor y portada y se borra su
  copia descomprimida (`_refreshEdited`).
- **La huella no lee todo el archivo.** Tamaño + inicio + final: identifica un libro de 500 MB en milisegundos. El
  test `import_dedupe_test.dart` cubre que copias coinciden y contenidos distintos no.
- **Las columnas `cfi` no son EPUB CFI.** Guardan `spine:<capítulo>#<desplazamiento>` o `page:<n>#<rectángulos>`; el
  nombre viene de la época de epub.js.
- **`ReaderPrefs` guarda también preferencias de la app.** Idioma, meta diaria y vista de estadísticas viven en la
  misma fila que las del lector, y `LannaApp` lee de ahí el idioma.
- **Dos marcadores de caché distintos.** `.lanna-complete` dice que una extracción terminó y de qué contenido (si
  falta o la firma no coincide, se borra la carpeta y se vuelve a extraer, con los conteos); `.lanna-pages.json`
  guarda conteos por disposición. Borrar la carpeta `reader/<bookId>` es
  seguro.
- **El descriptor SAF se cierra desde Dart.** `OpenedFile.close` llama a `FdSource.release`, que hace `close` por FFI;
  el canal no tiene un método nativo para cerrarlo.
- **Un cómic se lee en un isolate propio que vive mientras el lector está abierto.** Las páginas viajan como
  `TransferableTypedData` para no copiar bytes; al cerrar el lector se manda `null` al isolate y se espera su salida.
- **La interfaz es siempre oscura aunque haya `AppTheme.light()`.** Los temas que la persona elige son los del
  lector, no los de la app.

## 14. Glosario técnico

| Término | Significado en Lanna |
|---|---|
| Motor | Widget que implementa `ReaderEngineController` y pinta un formato: `NativeEpubView`, `PdfEngineView`, `ComicEngineView`. |
| Capacidades | `ReaderCapabilities`: lo que un motor admite; decide qué opciones muestra la pantalla. |
| Maquetado fijo | Páginas de tamaño propio (PDF, cómics): `FixedLayoutEngine`. |
| Reflujo | Texto que se vuelve a maquetar según fuente y ventana (EPUB). |
| `PaginationJob` | Paginación reanudable de un capítulo, avanzada por tramos (`step`). |
| Disposición | Combinación de estilo y medidas que define una paginación; su clave indexa la caché de conteos. |
| Locator | Posición guardada: `spine:<capítulo>#<desplazamiento>` (EPUB) o `page:<n>` (PDF y cómic). |
| Huella | `contentHash`: SHA-256 de tamaño + inicio + final del archivo. |
| SAF | Storage Access Framework de Android: acceso a carpetas por URI `content://` con permiso persistente. |
| Captura preparada | Imagen de la página saliente tomada antes de pasar página (`prime`). |
| Curl | Animación de hoja que se dobla, hecha con `shaders/page_curl.frag`. |
| Sesión de lectura | Fila de `ReadingSessions` que produce `ReadingTracker`. |
| Archivar | Ocultar un libro (`books.hidden = true`) sin borrar nada. |
| `ReadLimits` | Límites de lectura de archivos comprimidos, XML e imágenes. |
