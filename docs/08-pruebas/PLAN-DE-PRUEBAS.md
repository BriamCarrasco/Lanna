# Plan de pruebas — Lanna

**Versión documentada:** `0.1.0+1` (de `pubspec.yaml`; todavía no hay versiones publicadas ni tags de git)

Este plan dice qué se prueba en Lanna, con qué herramientas, cómo se corre cada nivel y qué tiene que cumplirse antes de publicar una versión. Lo leen quienes contribuyen (para saber qué prueba protege qué y qué correr antes de un PR) y el mantenedor antes de un release. No cubre cómo se compila ni se publica cada plataforma: eso está en la [guía de publicación](../06-despliegue/GUIA-DE-PUBLICACION.md). El entorno de desarrollo está en la [guía de desarrollo](../05-desarrollo/GUIA-DE-DESARROLLO.md) y el esquema de la base de datos, en el [modelo de datos](../03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md).

**Evidencia:** todo lo de este documento es *Observado* en el código del repositorio (`test/`, `integration_test/`, `test_driver/`, `scripts/`, `.github/workflows/`, `AGENTS.md`), salvo lo marcado. Ninguna prueba se ejecutó para escribirlo: "existe una prueba que protege X" no significa "X funciona". No hay ninguna ejecución registrada. Cuando se corran las pruebas de una versión, el resultado va en `docs/08-pruebas/informes/AAAA-MM-DD-<versión>.md` (ver [§9.6](#96-informe-de-una-ejecución)).

No hay especificación de requisitos (SRS), así que el plan no traza a identificadores de requisito: se organiza por área funcional y por riesgo.

## Índice

1. [Alcance](#1-alcance)
2. [Estrategia](#2-estrategia)
3. [Entornos y datos de prueba](#3-entornos-y-datos-de-prueba)
4. [Inventario de pruebas](#4-inventario-de-pruebas)
5. [Pruebas manuales](#5-pruebas-manuales)
6. [Criterios de entrada y salida de una versión](#6-criterios-de-entrada-y-salida-de-una-versión)
7. [Cobertura](#7-cobertura)
8. [Trazabilidad por riesgo](#8-trazabilidad-por-riesgo)
9. [Cómo ejecutar las pruebas](#9-cómo-ejecutar-las-pruebas)
10. [Huecos de cobertura y recomendaciones](#10-huecos-de-cobertura-y-recomendaciones)

## 1. Alcance

Se prueba de forma automática:

- Lectura de formatos: EPUB (paquete OPF, índice, documento XHTML, estilos, fuentes incrustadas WOFF), cómics CBZ y CBR, medida de imágenes.
- Archivos de entrada hostiles: bombas ZIP, demasiadas entradas, XML demasiado anidado, rutas que escapan del destino, imágenes desmesuradas.
- Base de datos Drift: operaciones del repositorio, cascadas al borrar y migraciones de esquema.
- Biblioteca: escaneo de carpetas, huella de contenido, series, filtros, archivado, eliminación.
- Exportar e importar progreso entre dispositivos.
- Lector: paginación, motor EPUB nativo, cómics de maquetación fija, dirección de derecha a izquierda, paso de página (deslizar, fundido, curl), número de página, marcadores, subrayados, búsqueda, panel de apariencia.
- Estadísticas: sesiones de lectura, meta diaria, racha, calendario, diario.
- Interfaz: anchos de ventana de 320 a 2560 px, idiomas español e inglés, etiquetas para el lector de pantalla, uso con teclado, contraste de los temas del lector.
- Rendimiento del paso de página en un dispositivo real (prueba de integración, a mano, en modo profile).
No se prueba de forma automática (ver [§5](#5-pruebas-manuales) y [§10](#10-huecos-de-cobertura-y-recomendaciones)):

- El lector de PDF (`lib/features/reader/pdf/`, pdfrx): ningún archivo de prueba lo abre.
- El acceso a carpetas de Android con SAF (canal `lanna/saf`, `MainActivity.kt`): las pruebas usan el acceso a carpetas de escritorio (`DirectoryFolderAccess`).
- La lectura de CBR en Android (`liblanna_archive.so`).
- Los instaladores y paquetes (Inno Setup, AppImage, tarball, APK).
- El lector de pantalla real (NVDA, Narrador, Orca, TalkBack) y el teclado físico: las pruebas simulan el árbol de semántica y los eventos de teclado.
- La sincronización con Google Drive: está apagada (`driveSyncEnabled = false` en `lib/core/features.dart`) y no se prueba.

## 2. Estrategia

| Nivel | Qué verifica | Herramienta | Dónde están | Cuándo corre |
|---|---|---|---|---|
| Unitarias | Lógica sin interfaz: parsers, límites de lectura, paginador, repositorio y base de datos, migraciones, transferencia de progreso, estadísticas, geometría del curl. | `flutter_test` (`test()`), Drift con SQLite en memoria | `test/**/<nombre>_test.dart` | `flutter test`, a mano antes de un PR (regla 28 de `AGENTS.md`) y en los scripts de release |
| Widget (interfaz) | Pantallas y componentes montados en un `WidgetTester`: navegación, lector completo, paneles, anchos de ventana, teclado, semántica. | `flutter_test` (`testWidgets()`, `readerTest()` de `test/support/reader_harness.dart`) | `test/**/<nombre>_test.dart` | Igual que las unitarias: corren juntas con `flutter test` |
| Integración y rendimiento | Tiempos de build y raster de cada frame mientras se pasa página, en un dispositivo real. Imprime percentiles; no falla por lentitud. | `integration_test` + `flutter drive --profile` con `test_driver/perf_driver.dart` | `integration_test/page_turn_perf_test.dart` | A mano, cuando un cambio toca el paso de página (regla 37). No corre en cada cambio (regla 27) ni en CI |
| Análisis estático | Lints de `flutter_lints` más `strict-casts`, `strict-inference` y `strict-raw-types`. | `flutter analyze` (`analysis_options.yaml`) | Todo `lib/`, `test/`, `integration_test/` | Antes de un PR (regla 28) y en los scripts de release |
| Formato | Que el código esté formateado. | `dart format` | `lib`, `test`, `integration_test` | Antes de un PR (regla 28). Ningún script ni CI lo corre |
| Manuales | Lo que no se automatiza: teclado y lector de pantalla reales, Android real, Linux real, instaladores, PDF. | A mano | [§5](#5-pruebas-manuales) | Antes de un release y en cambios que tocan esas áreas |

Las reglas de `AGENTS.md` que deciden qué merece una prueba:

- Regla 23: un test protege un comportamiento que un cambio razonable podría romper y que ningún otro test cubre. No se testea el cableado, las constantes ni el comportamiento de Flutter o de una librería.
- Regla 24: se comprueban relaciones ("cabe en el ancho", "la posición avanzó"), no valores exactos elegidos ni tiempos.
- Regla 25: un arreglo de bug trae un test que falla sin el arreglo; si el bug era un cierre con un archivo de entrada, ese archivo se añade a `test/data/hostile_files_test.dart`.
- Regla 26: no se borra, debilita ni salta (`skip:`) un test para que una comprobación pase.
- Regla 27: los tests de pantalla usan los ayudantes de `test/support/`; las pruebas de rendimiento viven en `integration_test/`.
- Regla 29: los cambios de interfaz se prueban a 400, 1275, 1919 y 2560 px.

## 3. Entornos y datos de prueba

### 3.1. Entorno

- Flutter estable. El CI usa Flutter 3.47.2 (`.github/workflows/linux.yml`); el README pide 3.47 o superior; Dart SDK `^3.13.2`.
- Las pruebas unitarias y de widget corren en el equipo de desarrollo (Windows, Linux o macOS), sin dispositivo ni emulador.
- La prueba de rendimiento necesita un dispositivo real conectado (Android, o el escritorio) y modo profile.

### 3.2. Qué se simula y cómo

| Qué | Cómo | Dónde |
|---|---|---|
| Base de datos | `AppDatabase.forTesting(NativeDatabase.memory())`: SQLite en memoria, una base nueva por prueba. | Todas las pruebas que tocan datos |
| Carpetas del sistema (`path_provider`) | `FakePathProvider`: cada carpeta (`support`, `cache`, `docs`, `tmp`…) es una subcarpeta de un directorio temporal. | `test/support/reader_harness.dart` |
| Bloqueo de pantalla (`wakelock_plus`) | `FakeWakelock`: guarda si está activo y cuántas veces cambió. | `test/support/reader_harness.dart` |
| Selector de carpetas y permiso de escritura | `_PickingAccess`, subclase de `DirectoryFolderAccess`: devuelve la carpeta elegida y puede negar el borrado (`FolderWriteDenied`). | `test/data/library_scanner_test.dart` |
| Directorios del repositorio | `BookRepository(..., dirs: ...)` recibe carpetas temporales para portadas, caché y libros importados antiguos. | `test/data/library_scanner_test.dart` |
| Reloj | `ReadingTracker(clock: () => now)` con una fecha fija que la prueba avanza. | `test/stats/reading_tracker_test.dart` |
| Tamaño de ventana | `tester.view.physicalSize` y `devicePixelRatio = 1.0`. | Pruebas de anchos y del lector |
| Idioma | `localesTestValue = [Locale('es')]` o `locale: Locale('es')`; las pruebas de idioma cambian a inglés. | Pruebas de interfaz |
| Tipografías | `FontLoader` carga Manrope y Newsreader de `assets/fonts/` para que las medidas y capturas sean reales. | Pruebas con capturas y de paginación |
| Lector de pantalla | `tester.ensureSemantics()` y los ayudantes de `test/support/semantics.dart` recorren el árbol de semántica. | Pruebas de accesibilidad |
| Teclado | `tester.sendKeyEvent` con los ayudantes de `test/support/keyboard.dart`. | Pruebas de teclado |

### 3.3. Libros y archivos de prueba

No hay libros reales en el repositorio (regla 10): `test/` solo contiene archivos `.dart`. Todo libro o archivo de prueba se genera en memoria, dentro del propio test:

| Archivo | Cómo se genera | Dónde |
|---|---|---|
| EPUB 3 mínimo | `buildReaderEpub(chapters:, title:, author:, spineAttrs:)`: ZIP con `mimetype`, `META-INF/container.xml`, `OEBPS/content.opf` y un XHTML por capítulo. El texto de relleno sale de `words(n)` (`palabra0 palabra1 …`). | `test/support/reader_harness.dart` |
| CBZ | `buildComicZip(pages:, comicInfo:, images:)`: ZIP con imágenes y, si se pide, `ComicInfo.xml`. | `test/support/reader_harness.dart` |
| Imágenes PNG | `tinyPng` (1×1 en base64) y `solidPng(ancho, alto)` (PNG válido construido byte a byte, con CRC). | `test/support/reader_harness.dart` |
| CBR (RAR4 y RAR5) | Dos archivos diminutos en base64 (`_rar4`, `_rar5`) con tres PNG de 1×1 y un `ComicInfo.xml`, creados para la prueba. | `test/data/comic_book_test.dart` |
| Bomba ZIP | `zipOf` comprime 1 MB de ceros y `declareUncompressedSize` reescribe la cabecera para declarar 100 bytes. | `test/data/hostile_files_test.dart` |
| XML demasiado anidado | `nested(tag, profundidad, contenido)` con `ReadLimits.standard.nesting + 1` niveles. | `test/data/hostile_files_test.dart` |
| Imagen desmesurada | `tinyPng` con la cabecera IHDR reescrita a 100 000 × 100 000. | `test/data/hostile_files_test.dart` |
| WOFF | Construido en el test a partir de tablas sfnt de prueba, comprimidas o no. | `test/data/woff_test.dart` |
| Cabeceras de imagen (JPEG, GIF, WebP) | Bytes escritos a mano en el test. | `test/data/image_dimensions_test.dart` |
| Respaldos de progreso | JSON construido en el test, también con entradas dañadas y versiones futuras. | `test/data/progress_transfer_test.dart` |

Para añadir un archivo hostil nuevo (regla 25), constrúyelo en código con estas funciones en `test/data/hostile_files_test.dart`; no se suben binarios de libros.

## 4. Inventario de pruebas

56 archivos de prueba: 55 en `test/` y 1 en `integration_test/`. La columna `Tests` da dos números:

- Declarados: llamadas a `test()`, `testWidgets()` o `readerTest()` en el código.
- Casos: pruebas que se ejecutan. Es mayor cuando una declaración está dentro de un bucle (por ejemplo, una por ancho de ventana).

Total: 500 declarados (317 unitarios, 182 de widget, 1 de integración) y 554 casos (318 unitarios, 233 de widget, 3 de integración). `flutter test` ejecuta los 551 casos de `test/`; los 3 de `integration_test/` solo corren con `flutter drive`.

La columna `Riesgo` usa estas marcas: H archivos hostiles, M migraciones y datos del usuario, P paginación y posición, A accesibilidad, W anchos de ventana, R rendimiento del paso de página.

### 4.1. Interfaz general (raíz de `test/`)

| Archivo | Nivel | Tests (declarados / casos) | Qué protege | Riesgo |
|---|---|---|---|---|
| `test/widget_test.dart` | Widget | 26 / 28 | La biblioteca de punta a punta con `LannaApp`: las carpetas se revisan al arrancar sin entrar en Biblioteca, arranque vacío, búsqueda (también por carpeta y archivo, series primero), menú de orden, menú del libro junto al cursor, filtros de formato y estado (panel lateral, flotante u hoja inferior según la ventana), series agrupadas en un modal, renombrar, fusionar y separar series, mover cómics a una serie, archivar con Deshacer y recuperar desde Ajustes, archivar desde Detalles con el botón **Archivar** y Deshacer, dos carpetas con el mismo nombre abren cada una sus libros, eliminar del dispositivo tras confirmar, eliminar una colección solo tras confirmar sin tocar sus libros, archivar una serie entera, favoritos, etiqueta de formato en portadas, Ctrl+F y `/` llevan al buscador y Esc lo limpia, `NavigationBar` en pantalla estrecha, grid sin desbordar a 980, 1280 y 1680 px. | M, A, W |
| `test/accessibility_test.dart` | Widget | 1 / 2 | A 1400 y 400 px, todo lo que se puede tocar en Biblioteca, Colecciones, Autores, Estadísticas y Ajustes tiene nombre para el lector de pantalla (regla 20). | A, W |
| `test/layout_test.dart` | Widget | 1 / 5 | A 400, 760, 1275, 1919 y 2560 px, cada sección llena el ancho (no queda más del 5 % vacío a la derecha) y nada desborda (regla 29). | W |
| `test/narrow_window_test.dart` | Widget | 3 / 14 | De 320 a 600 px, la barra inferior no parte etiquetas en dos líneas y el calendario de estadísticas cabe sin desplazarse; de 1100 a 2200 px se ven los 12 meses y el resumen. | W |

### 4.2. Núcleo (`test/core/`)

| Archivo | Nivel | Tests | Qué protege | Riesgo |
|---|---|---|---|---|
| `test/core/bundled_licenses_test.dart` | Unitaria | 1 / 1 | La app incluye las licencias de pdfium (19 archivos), libarchive, Manrope y Newsreader, y ningún otro paquete (regla 9). | — |
| `test/core/focus_tap_test.dart` | Widget | 2 / 2 | `FocusTap` y `Pressable`: Tab llega al control, Enter o Espacio lo activan y el foco de teclado se ve (regla 21). | A |
| `test/core/tap_semantics_test.dart` | Widget | 2 / 2 | `TapSemantics`: una zona táctil se anuncia como botón con su nombre y se activa por semántica; una portada se anuncia por su título sin repetir el texto interior. | A |
| `test/core/text_search_test.dart` | Unitaria | 4 / 4 | La búsqueda ignora acentos y mayúsculas, acepta palabras en cualquier orden, y una búsqueda vacía coincide con todo. | — |

### 4.3. Datos y formatos (`test/data/`)

| Archivo | Nivel | Tests | Qué protege | Riesgo |
|---|---|---|---|---|
| `test/data/hostile_files_test.dart` | Unitaria | 13 / 13 | Archivos hostiles (regla 12): una entrada que se infla por encima del límite se rechaza aunque el ZIP declare un tamaño pequeño; un ZIP con demasiadas entradas se rechaza; un EPUB cuyo manifiesto apunta fuera de su carpeta (`../` o ruta absoluta) no lee ese archivo, y una ruta de red (`//servidor/…` o `\\servidor\…`) no se convierte en archivo; la extracción se corta al pasar el total y no deja la carpeta a medias; `container.xml`, un capítulo o un `ComicInfo.xml` demasiado anidados no se procesan; una página de cómic con dimensiones desmesuradas no se entrega, tampoco una BMP desmesurada ni una que no se puede medir (y una BMP normal sí); una portada que no se puede decodificar no se guarda; una fuente del libro con el nombre de una de la interfaz no la sustituye; un archivo más grande que el límite no se lee entero. | H |
| `test/data/epub_extractor_test.dart` | Unitaria | 6 / 6 | Extracción de EPUB: conserva rutas, no reextrae el mismo libro si terminó, reextrae si el libro cambió por dentro (y borra sus conteos), reextrae si quedó a medias, deja el marcador al terminar e ignora entradas con `../` (zip slip). | H |
| `test/data/epub_package_test.dart` | Unitaria | 4 / 4 | Paquete OPF: EPUB 3 (metadatos, portada, manifest, spine, índice por documento nav), EPUB 2 (portada por `meta`, índice NCX, `linear="no"`), libros sin portada ni índice, y bytes que no son ZIP lanzan `FormatException`. | H |
| `test/data/epub_document_test.dart` | Unitaria | 38 / 38 | Conversión de XHTML a bloques y tramos: estructura, marcas en línea, enlaces, espacios y `br`, desplazamientos contiguos, anclas, imágenes (también dentro de SVG y con escapes), listas, alineación, entidades, marcado mal cerrado, BOM, charset declarado (también `windows-1252`) y rutas con `%` suelto sin tumbar el capítulo. | H, P |
| `test/data/epub_toc_prune_test.dart` | Unitaria | 6 / 6 | Limpieza del índice: quita entradas que son solo un número o que repiten el título del padre, sin borrar todo ni cambiar los `href` de lo que queda. | — |
| `test/data/epub_fonts_test.dart` | Unitaria | 9 / 9 | Fuentes incrustadas: elige la familia del cuerpo del libro, acepta WOFF, descarta caras solo en WOFF2 dejando constancia, ignora `data:` URI y resuelve rutas en varias carpetas. | — |
| `test/data/woff_test.dart` | Unitaria | 7 / 7 | Conversión WOFF a sfnt: tablas intactas y alineadas; lo que no es WOFF, un WOFF truncado o uno cuyas tablas pasan del límite se rechazan sin lanzar. | H |
| `test/data/image_dimensions_test.dart` | Unitaria | 7 / 7 | Lee el tamaño de PNG, JPEG (también progresivo), GIF y WebP sin decodificar; un archivo que no es imagen no tiene tamaño. | H |
| `test/data/comic_book_test.dart` | Unitaria | 14 / 15 | Cómics: orden natural de páginas, `ComicInfo` (título con serie y número, manga RTL, XML roto), filtro de ocultas y `__MACOSX`, lectura por página de CBZ sin extraer y en paralelo, borrado de extracciones antiguas, mensajes claros para un archivo que no es cómic, un ZIP dañado o sin imágenes, CBR RAR4 y RAR5 con libarchive, y detección ZIP/RAR por firma. Los dos casos CBR se saltan si libarchive no carga en el equipo (ver [§7](#7-cobertura)). | H |
| `test/data/app_database_test.dart` | Unitaria | 11 / 11 | Repositorio Drift: alta de libros, orden de la biblioteca, una fila de progreso por libro, borrado en cascada de progreso, marcadores, subrayados y colecciones, separar una serie y deshacerlo, archivar en lote y revertir, un libro archivado no se ve ni cuenta en sus colecciones hasta restaurarlo, y "seguir leyendo" (empezados y sin la marca de terminado, por recencia). | M |
| `test/data/migration_test.dart` | Unitaria | 13 / 13 | Migraciones de esquema (regla 18): de v9 a la actual (cae la tabla muerta `book_locations`, llegan las columnas nuevas), sin la tabla muerta no revienta, las tablas vivas siguen ahí, y los pasos v12→v13, v13→v14 (los libros siguen), v14→v15, v16→v17, v17→v18, v19→v20, v20→v21 (los libros leídos hasta el final sin marca quedan terminados con la fecha de su última lectura) y v21→v22 (se retira `engine` y se conservan las preferencias), de v1 a la actual sin repetir columnas; cada paso se detiene en su versión de destino; una base en la versión actual no se toca. | M |
| `test/data/import_dedupe_test.dart` | Unitaria | 4 / 4 | Huella de contenido: distingue contenidos y coincide en copias, en archivos grandes mira tamaño, inicio y final, la migración recalcula las huellas y `findBookByHash` encuentra el libro ya importado. | M |
| `test/data/library_scanner_test.dart` | Unitaria | 18 / 18 | Biblioteca desde carpetas: libros de subcarpetas, reescanear no duplica, mover o renombrar conserva el progreso, un libro editado en su sitio sigue siendo el mismo (progreso, título nuevo, sin la copia descomprimida vieja), archivo que desaparece queda no disponible y vuelve, libro importado antes pasa a la carpeta, carpeta que ya no existe, quitar la carpeta no toca los archivos, archivar oculta y no vuelve, eliminar borra el archivo, si no se puede borrar el libro sigue archivado, series de cómics y PDF, portadas grandes se achican una vez, una copia idéntica en otra carpeta no roba el lugar, elegir dos veces la misma carpeta no la duplica. | M |
| `test/data/progress_transfer_test.dart` | Unitaria | 17 / 17 | **Exportar progreso** e **Importar progreso**: el progreso viaja por la huella, gana la lectura más reciente y reimportar no cambia nada, sin huella usa el título solo si es único, sesiones, colecciones (sin duplicar, unidas por nombre), series, archivados, favoritos, marcadores y subrayados (también uno de PDF de muchas líneas), un libro separado de su serie sigue separado; entradas, sesiones, colecciones y anotaciones dañadas se descartan sin romper el resto; textos muy largos se recortan; un archivo que no es respaldo se rechaza; un respaldo de una versión futura importa lo que entiende. | M, H |
| `test/data/series_test.dart` | Unitaria | 5 / 5 | Deducción de la serie desde el nombre del archivo: formas habituales de numerar tomos, títulos sin número, archivo que es solo un número, palabras que empiezan por `v` o `t`. | — |

### 4.4. Inicio, idiomas y biblioteca

| Archivo | Nivel | Tests | Qué protege | Riesgo |
|---|---|---|---|---|
| `test/home/home_screen_test.dart` | Widget | 9 / 12 | Pantalla de inicio: en tablet la semana va junto a los libros abiertos; sin libros invita a elegir carpeta; a 400, 1275, 1919 y 2560 px abre en el libro que se está leyendo; variantes de teléfono (bienvenida con logo, filas de libros, listas, botón abajo en pantallas altas); el enlace y la búsqueda llevan a la biblioteca. Puede guardar capturas (ver [§9.4](#94-capturas-de-pantalla)). | W |
| `test/l10n/app_language_test.dart` | Unitaria + widget | 4 / 6 | El idioma del dispositivo decide y lo desconocido cae en inglés; `app_es.arb` y `app_en.arb` tienen las mismas claves y marcadores (regla 15); en inglés las secciones no desbordan a 1400, 760 y 400 px; el ajuste de idioma manda sobre el sistema y cambia la app al momento. | W |
| `test/library/book_cover_test.dart` | Unitaria + widget | 2 / 2 | La portada se decodifica al tamaño en que se muestra, en escalones según la pantalla. | R |
| `test/library/book_grid_test.dart` | Unitaria + widget | 2 / 10 | La grilla no desborda a 400, 900 y 1600 px sin escalar, al 150 % y con escalado no lineal; el alto del texto crece con el escalado del sistema. | A, W |
| `test/library/folders_screen_test.dart` | Unitaria | 4 / 4 | Vista de carpetas: subcarpetas con su total, tomos en orden natural, niveles intermedios y búsqueda en todo el árbol. | — |
| `test/library/scan_report_test.dart` | Widget | 1 / 1 | Si la revisión de carpetas falla, el aviso es un texto propio, sin el detalle técnico de la excepción (reglas 15 y 16). | — |
| `test/library/library_filters_test.dart` | Unitaria | 4 / 4 | Filtros de formato y estado (terminado lo decide la marca, no el porcentaje) y su combinación. | — |
| `test/library/library_tabs_test.dart` | Widget | 3 / 7 | A 320, 360 y 400 px la barra tiene 4 secciones con etiqueta; en el teléfono se cambia de sección deslizando; a 1275, 1919 y 2560 px sigue la barra lateral. Puede guardar capturas. | W |
| `test/library/scan_progress_dialog_test.dart` | Widget | 2 / 2 | El diálogo de escaneo dice cuántos libros lleva y qué archivo lee, y antes de contar dice que está buscando. | — |
| `test/library/series_group_test.dart` | Unitaria | 9 / 9 | Agrupación en series (PDF y cómics sí, EPUB no; una novela con serie no se agrupa; un solo tomo se muestra como libro) y búsqueda que pone primero las series. | — |

### 4.5. Lector (`test/reader/`)

| Archivo | Nivel | Tests | Qué protege | Riesgo |
|---|---|---|---|---|
| `test/reader/paginator_test.dart` | Unitaria | 44 / 44 | Paginador: las páginas son contiguas y cubren todo el documento, listas con sangría, medir a trozos no cambia dónde caen las páginas, ningún fragmento se sale de la columna, letra más grande o columna más baja dan más páginas, cortes en límite de línea, imágenes que no se parten y se escalan (porcentaje, `em`, `max-width`), dos columnas, localización por desplazamiento, bloques con muchos saltos duros, trabajo reanudable (avanzar a trozos da el mismo resultado), altura contra contenido, familia tipográfica y clave de composición. | P, R |
| `test/reader/page_canvas_test.dart` | Widget | 1 / 1 | Cada fragmento pintado cabe en el alto que midió el paginador. | P |
| `test/reader/page_counts_test.dart` | Unitaria | 10 / 10 | Número de página exacto (regla 41): sin los capítulos anteriores no hay número; con todo contado da página y total; cuenta primero hacia atrás; sin las columnas del último pliego el conteo no está completo; capítulo vacío cuenta como una página; no restaura cuentas de otro libro ni de una versión anterior; la caché por disposición guarda solo las más recientes y un archivo dañado no rompe nada. | P, H |
| `test/reader/native_engine_test.dart` | Unitaria + widget | 58 / 58 | Motor EPUB nativo: primera página e índice, avanzar y retroceder entre capítulos, restaurar la posición, porcentaje monótono, `goToPercentage`, selección con desplazamientos exactos, cambiar tipografía conserva la posición, CFI antiguos y `href` del índice, búsqueda en todos los capítulos, resaltados, capítulo actual, navegación por anclas, RTL con dos columnas, marcador de lista, tiempo restante, no pagina de fondo durante la animación (regla 37), libera memoria de capítulos lejanos, estrechar el hueco conserva la posición, un ajuste que no toca la composición no repagina (regla 39), capítulo ilegible avisa con un texto propio, sin el detalle técnico, número de página real y estable, a dos columnas el total acaba en la última columna escrita, reabrir no retrocede. | P, H, R |
| `test/reader/reader_screen_test.dart` | Widget | 22 / 28 | Pantalla de lectura completa: abre y pinta, el índice de un EPUB ofrece sus notas, libro inexistente o EPUB corrupto avisa, cada animación (curl, deslizar, fundido) superpone su transición y no anima hacia atrás en la primera página, sin animación no se superpone nada, pasar página guarda el progreso, reabrir vuelve al capítulo, marcador, bloqueo de pantalla, panel Aa y búsqueda caben a 360 y 600 px, buscar una sola letra pide más letras, al llegar al tope de coincidencias el panel lo dice, controles con nombre, uso con teclado (panel Aa, búsqueda, Enter oculta los controles sin dejarles foco, Esc cierra el panel y luego vuelve a la biblioteca). | A, W, H |
| `test/reader/fixed_layout_test.dart` | Widget | 16 / 16 | Cómics en la misma pantalla de lectura: el índice no ofrece notas, pasar página guarda el progreso, curl en cómic, sin animación en los extremos, reabrir en la página guardada, abrir en el porcentaje guardado cuando no hay localizador (progreso importado) sin pisarlo, páginas dobles en pantalla ancha, páginas apaisadas, manga RTL, la dirección elegida manda sobre `ComicInfo`, cambio de dirección desde Apariencia, un EPUB no ofrece cambiar la dirección (regla 40) y un CBZ dañado muestra un error. | P, H |
| `test/reader/reader_frame_cost_test.dart` | Widget | 3 / 3 | Coste por frame (regla 37): el arrastre no reconstruye la página bajo la transición (como mucho una vez en 12 frames), el deslizado mueve la página entrante frame a frame, y el capítulo vecino se prepara en reposo, no durante el giro. | R |
| `test/reader/page_curl_test.dart` | Unitaria + widget | 13 / 13 | Controlador del paso de página: anima si hay página de salida, no solapa dos giros, el arrastre completado o cancelado deja la página correcta, deshacer espera al avance lento, deslizado y fundido mueven lo que deben, y cada ajuste de animación tiene su transición. | R |
| `test/reader/page_curl_paint_test.dart` | Widget | 6 / 6 | Pintado del curl: el dorso aparece al plegarse, la cara impresa convive con él, sin pliegue la hoja cubre todo, el faldón se tumba sobre la hoja, hacia atrás va por el otro lado y al terminar la hoja salió. | — |
| `test/reader/curl_geometry_test.dart` | Unitaria | 7 / 7 | Geometría del curl: el borde acompaña al dedo uno a uno, el recorrido es el del borde, soltar completa pasada la mitad, eje y borde inversos, pliegue monótono. | — |
| `test/reader/appearance_panel_test.dart` | Widget | 4 / 4 | Panel Aa: permite elegir el paso de página (Pasar hoja, Deslizar, Desvanecer, Ninguna), no desborda en ventanas angostas ni bajas, y cada control tiene nombre y los temas dicen cuál está elegido. Puede guardar capturas. | A, W |
| `test/reader/reader_settings_test.dart` | Unitaria | 10 / 10 | Preferencias del lector: valores por defecto, presentación de cada tema, una sola fila que se actualiza, escala de letra acotada, animación desconocida cae a la de por defecto, y contraste mínimo (4.5:1 texto, 3:1 acento) en cada tema del lector y en el texto atenuado de la interfaz (regla 22). | A |
| `test/reader/rtl_test.dart` | Unitaria | 10 / 10 | Dirección de derecha a izquierda: `page-progression-direction`, `dir` en html, bloques y contenedores, alineación relativa, texto árabe que se pagina entero, RTL y LTR ocupan lo mismo. | P |
| `test/reader/rtl_gestures_test.dart` | Unitaria | 4 / 4 | Sentido de los gestos según la dirección del libro: arrastre, toque de borde y pliegue. | — |
| `test/reader/selection_toolbar_test.dart` | Unitaria | 5 / 5 | La barra de selección se centra sobre el texto, baja si no cabe arriba, no se sale por los bordes y no lanza en ventanas diminutas. | W |

### 4.6. Ajustes y estadísticas

| Archivo | Nivel | Tests | Qué protege | Riesgo |
|---|---|---|---|---|
| `test/settings/about_licenses_test.dart` | Widget | 1 / 1 | Las licencias se abren desde la versión, sin enlace propio. | — |
| `test/settings/origin_screen_test.dart` | Widget | 1 / 4 | A 400, 1275, 1919 y 2560 px la pantalla "De dónde viene Lanna" se ve completa. Puede guardar capturas. | W |
| `test/settings/settings_screen_test.dart` | Widget | 3 / 6 | A 400, 1275, 1919 y 2560 px Ajustes agrupa sus opciones sin cajas. Puede guardar capturas. Importar progreso pregunta antes y cancelar no importa nada; un archivo de progreso de más de 32 MB se rechaza sin leerlo. | W |
| `test/stats/reading_tracker_test.dart` | Unitaria | 6 / 6 | Medida del tiempo de lectura: suma entre actividades, tras 5 minutos sin actividad no cuenta el hueco, descarta sesiones de menos de 10 segundos, corta en la medianoche y pausar dos veces no duplica. | M |
| `test/stats/reading_stats_test.dart` | Unitaria | 12 / 12 | Estadísticas: totales por mes (también al cambiar de año), racha y mejor racha según la meta, semana desde el lunes, cambio de hora, nivel del calendario, formato del tiempo y estimación que exige datos suficientes (regla 41). | — |
| `test/stats/diary_view_test.dart` | Unitaria + widget | 5 / 8 | Diario: junta sesiones del mismo libro y día, respeta fecha y límite; a 400, 1275, 1919 y 2560 px es la vista por defecto; la elección se guarda; en pantalla ancha solo se desplaza la lista. Puede guardar capturas. | W |
| `test/stats/stats_screen_test.dart` | Widget | 6 / 7 | Pantalla de estadísticas: sin sesiones explica desde cuándo se mide, muestra día, racha y calendario, cambiar la meta recalcula la racha, no desborda a 360 y 700 px, cada día del calendario se anuncia por su fecha y se recorre con el teclado. | A, W |

### 4.7. Integración y rendimiento

| Archivo | Nivel | Tests | Qué protege | Riesgo |
|---|---|---|---|---|
| `integration_test/page_turn_perf_test.dart` | Integración (rendimiento) | 1 / 3 | En un dispositivo real, abre un EPUB generado (6 capítulos de 1200 palabras), espera a que la página esté lista y hace 14 arrastres de página. Mide build, raster y tiempo total de cada frame con `addTimingsCallback` para las animaciones `slide`, `fade` y `none`, e imprime una línea `MEDIDA[<animación>]` con p50, p90, p99, máximo y frames fuera del presupuesto de 16,7 ms. No tiene umbrales: no falla por lentitud, sirve para comparar antes y después (regla 37). | R |

### 4.8. Ayudantes y conductor

| Archivo | Qué ofrece |
|---|---|
| `test/support/reader_harness.dart` | `setUpReader()` y `readerTest()` (prueba de widget con base en memoria, `FakePathProvider` y `FakeWakelock`, que limpia todo al terminar); `seedBook`, `seedComic`, `corrupt`, `setAnimation`, `turnForward` (flechas), `pumpReader` (tamaño de ventana, opción de abrir desde una pantalla anterior), `settleReader`; generadores `buildReaderEpub`, `buildComicZip`, `tinyPng`, `solidPng`. También lo usa `integration_test/page_turn_perf_test.dart`. |
| `test/support/keyboard.dart` | `focusIsIn` (el foco está dentro de un widget), `tabTo` (pulsa Tab hasta llegar, con tope de 40) y `press`. |
| `test/support/semantics.dart` | `tappableNodes`, `unlabeledTapTargets` (nodos que se pueden tocar sin etiqueta, valor ni tooltip) y `tapBySemantics`. |
| `test_driver/perf_driver.dart` | Conductor de `flutter drive`: `integrationDriver()`. |
## 5. Pruebas manuales

Lo que las pruebas automáticas no cubren. La columna `Origen` dice de dónde sale cada caso: una regla de `AGENTS.md` (*Observado* en ese archivo) o este plan (*Propuesto*: el mantenedor tiene que confirmarlo).

> **Pregunta abierta (responde: mantenedor):** ¿qué pruebas manuales se hacen hoy antes de un release, quién las hace y con qué lector de pantalla y qué distribución de Linux? El repositorio no tiene plantilla de PR ni lista de comprobación de release; las reglas 21, 29 y 37 de `AGENTS.md` sugieren MAN-01, MAN-03 y MAN-04 como obligatorias.

| ID | Caso | Pasos | Resultado esperado | Cuándo | Origen |
|---|---|---|---|---|---|
| MAN-01 | Lectura solo con teclado en escritorio | En Windows y en Linux, sin ratón: recorrer la barra lateral con Tab, abrir un libro con Enter, pasar página con las flechas, abrir y cerrar el panel Aa, el índice y la búsqueda, ocultar los controles con Enter y volver con Esc. | El foco se ve siempre, se mueve de verdad y nunca queda atrapado; Esc cierra primero el panel y después vuelve a la biblioteca. | Antes de un release y en cambios del lector o de navegación | Regla 21 |
| MAN-02 | Lector de pantalla real | Con el lector de pantalla de cada plataforma publicada (por ejemplo NVDA o Narrador en Windows, Orca en Linux, TalkBack en Android), recorrer biblioteca, lector, panel Aa y estadísticas. | Cada control se anuncia con una etiqueta traducida que empieza por su texto visible; los temas y días del calendario dicen su estado. | Antes de un release | Regla 20 (las herramientas concretas son *Propuesto*) |
| MAN-03 | Anchos de ventana en la app real | Ejecutar en escritorio y redimensionar la ventana a 400, 1275, 1919 y 2560 px; revisar inicio, biblioteca, lector, ajustes y estadísticas. Se puede apoyar en las capturas de [§9.4](#94-capturas-de-pantalla). | La interfaz llena el espacio en todos los anchos, sin desbordes ni huecos vacíos a la derecha. | En cambios de interfaz | Regla 29 |
| MAN-04 | Rendimiento del paso de página | Correr la prueba de rendimiento de [§9.5](#95-rendimiento-del-paso-de-página) en un dispositivo real, antes y después del cambio, en las mismas condiciones. Para la animación curl, que la prueba no mide, usar la sonda `LANNA_PERF` de [§9.5](#95-rendimiento-del-paso-de-página). | Los percentiles y los frames fuera de presupuesto no empeoran. | En cambios que tocan el paso de página | Regla 37 |
| MAN-05 | Android real con carpeta SAF | En un dispositivo Android: elegir una carpeta con libros de dominio público, abrir un EPUB, un PDF, un CBZ y un CBR, pasar página, cerrar y reabrir; probar **Eliminar del dispositivo** sobre un libro de esa carpeta. | Los cuatro formatos abren desde la carpeta; vuelven a la posición guardada; eliminar pide confirmación y borra el archivo (o explica que hace falta permiso de escritura si la carpeta solo tiene lectura). | Antes de un release | *Propuesto* |
| MAN-06 | Linux real (Ubuntu) | Arrancar el AppImage y el tarball producidos por `scripts/release-linux.sh`; añadir una carpeta, abrir un CBR y un PDF. | La app arranca, guarda su base y lee CBR con la libarchive del sistema. | Antes de un release | *Propuesto* |
| MAN-07 | Windows real con instalador | Instalar con el instalador de `windows/installer/lanna.iss`, arrancar, añadir una carpeta y abrir un CBR y un PDF. | La app arranca desde el acceso directo y lee CBR con `archiveint.dll` del sistema. | Antes de un release | *Propuesto* |
| MAN-08 | Lector de PDF | Abrir un PDF de dominio público, pasar página, buscar si la opción aparece, cerrar y reabrir. | Abre, pagina y vuelve a la página guardada; las opciones que el PDF no admite no aparecen (regla 40). | Antes de un release | *Propuesto* (no hay ninguna prueba automática del PDF) |
| MAN-09 | Actualización sobre datos reales | Instalar la versión publicada anterior, leer, marcar, subrayar y crear una colección; instalar la nueva sobre ella. | Progreso, marcadores, subrayados, notas, colecciones y estadísticas siguen ahí (regla 36). | Desde el segundo release (hoy no hay ninguno publicado) | Regla 36 (el procedimiento es *Propuesto*) |
| MAN-10 | Respaldo entre dos dispositivos | **Exportar progreso** en un equipo e **Importar progreso** en otro con los mismos libros. | El progreso, los marcadores y las colecciones llegan; los libros se reconocen por contenido. | Antes de un release | *Propuesto* |
| MAN-11 | Contraste en los cuatro temas | Revisar el lector en los temas claro, sepia, oscuro y negro, con un marcador y un subrayado visibles. | El texto y los controles se leen; un marcador no se distingue solo por color. | En cambios de colores o temas | Regla 22 |

## 6. Criterios de entrada y salida de una versión

### 6.1. Criterios de entrada (para empezar las pruebas de una versión)

| Criterio | Cómo se comprueba | Evidencia |
|---|---|---|
| El árbol de trabajo está limpio | Los scripts de release se niegan a seguir con cambios sin commit (salvo `--allow-dirty` o `-AllowDirty`, solo para builds de prueba). | Observado (`scripts/release-linux.sh`, `scripts/release.ps1`) |
| La versión de `pubspec.yaml` coincide con `_appVersion` de Ajustes | `scripts/release.ps1` y `scripts/release-linux.sh` comparan `version:` de `pubspec.yaml` con `_appVersion` de `lib/features/settings/settings_screen.dart` y paran si difieren. Hoy ambos dicen `0.1.0`. | Observado |
| Código generado al día | Si se tocaron tablas o textos: `dart run build_runner build --delete-conflicting-outputs` y `flutter gen-l10n` (regla 18 y `AGENTS.md` § Comandos). | Observado (`AGENTS.md`) |

### 6.2. Criterios de salida (para publicar)

| Criterio | Cómo se comprueba | Evidencia |
|---|---|---|
| Formato sin cambios | `dart format --output=none --set-exit-if-changed lib test integration_test` sale con código 0. Ningún script lo corre: hay que hacerlo a mano. | Observado (regla 28) |
| Análisis estático limpio | `flutter analyze` sin avisos. Los lints no se silencian (regla 13). Los scripts de release lo corren. | Observado (regla 28, scripts) |
| Todas las pruebas de `test/` pasan | `flutter test` sale con código 0. Los scripts de release lo corren y se detienen si falla. Un caso saltado (los dos CBR sin libarchive) se dice en el informe. | Observado (regla 28, scripts) |
| Rendimiento medido si cambió el paso de página | MAN-04, con las medidas antes y después en el PR o en el informe. | Observado (regla 37) |
| Pruebas manuales hechas | Las de [§5](#5-pruebas-manuales) que apliquen; las que no se hicieron se dicen. | Propuesto |
| Informe de la ejecución | Un informe en `docs/08-pruebas/informes/AAAA-MM-DD-<versión>.md` con los comandos y sus resultados reales. | Propuesto |
| Permiso del mantenedor | Publicar un release lo decide el mantenedor (regla 3). | Observado (`AGENTS.md`) |

> **Importante:** `scripts/release-linux.sh --skip-checks` y `scripts/release.ps1 -SkipChecks` compilan sin correr `flutter analyze` ni `flutter test`. Un build así no cumple los criterios de salida.

### 6.3. Qué corre el CI

| Dónde | Cuándo | Qué corre | Qué no corre |
|---|---|---|---|
| `.github/workflows/linux.yml` | Al subir un tag `v*` o a mano (`workflow_dispatch`). No corre en PRs ni en pushes a `main`. | En `ubuntu-22.04`: instala `clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev`, Flutter 3.47.2 y ejecuta `bash scripts/release-linux.sh` sin opciones, que corre `flutter analyze`, `flutter test`, compila y sube `dist/` como artefacto `lanna-linux`. | `dart format`, la prueba de rendimiento, Android y Windows. |
| `scripts/release.ps1` (local, Windows) | Cuando el mantenedor prepara un release de Android y Windows. | `flutter analyze` y `flutter test` (salvo `-SkipChecks`), luego el APK y el instalador de Windows. | `dart format`, la prueba de rendimiento. |
| `scripts/release-linux.sh` (local o CI) | Release de Linux. | `flutter analyze` y `flutter test` (salvo `--skip-checks`), luego tarball, AppImage, símbolos y checksums. | `dart format`, la prueba de rendimiento. |

Como el CI no corre en los PRs, quien contribuye tiene que correr las tres comprobaciones de la regla 28 en su equipo y decir en el PR qué corrió y qué no.

## 7. Cobertura

- No hay un mínimo de cobertura configurado. Ningún script, workflow ni archivo de configuración exige un porcentaje.
- Cómo se mide: `flutter test --coverage` deja `coverage/lcov.info` (la carpeta `/coverage/` está en `.gitignore`). `scripts/sonar.ps1` lo hace con `flutter test --coverage --machine` y envía el resultado a un SonarQube local (`sonar-project.properties`: fuentes `lib`, pruebas `test,integration_test`, excluye `*.g.dart`, `*.freezed.dart` y `lib/l10n/app_localizations*.dart`).
- Qué queda fuera de la medición: el código generado, la prueba de rendimiento (no corre con `flutter test`), el código nativo (Kotlin, C++, runners) y lo que solo se ejecuta en un dispositivo: el lector de PDF, el canal SAF de Android y la carga de libarchive en Android.
- Casos que dependen del equipo: los dos casos CBR de `test/data/comic_book_test.dart` llevan `skip: LibArchive.instance == null ? 'sin libarchive' : false`. En un equipo donde libarchive no carga (por ejemplo, un Linux sin `libarchive.so.13`), `flutter test` pasa con esos casos saltados y la lectura de CBR queda sin probar.
> **Pregunta abierta (responde: mantenedor):** ¿el runner `ubuntu-22.04` del CI tiene `libarchive.so.13`? El workflow no instala `libarchive13` de forma explícita, así que el código sugiere que los casos CBR podrían saltarse en CI sin que nadie lo note. Si se quiere asegurar, el workflow tendría que instalarla (cambio de CI, en un commit propio: regla 31).

## 8. Trazabilidad por riesgo

Sin SRS, la trazabilidad se hace contra los riesgos que `AGENTS.md` señala. "Cubierto por" quiere decir que existe una prueba, no que pase.

| Riesgo | Regla | Cubierto por | Sin cubrir |
|---|---|---|---|
| H. Un archivo de entrada truncado, mal formado o malicioso cierra la app o agota la memoria | 12 | `hostile_files_test.dart` (bomba ZIP, entradas, rutas fuera del libro al leer un EPUB, total, anidamiento XML, imagen desmesurada), `epub_extractor_test.dart` (zip slip con `../`), `epub_package_test.dart` (no ZIP), `epub_document_test.dart` (marcado roto, charset, `%` suelto), `woff_test.dart` (truncado, límite), `image_dimensions_test.dart`, `comic_book_test.dart` (ZIP dañado, no cómic, `ComicInfo` roto), `progress_transfer_test.dart` (respaldos dañados), `page_counts_test.dart`, `reader_screen_test.dart` y `fixed_layout_test.dart` (EPUB y CBZ corruptos avisan), `native_engine_test.dart` (capítulo ilegible) | PDF hostil; CBR hostil; rutas absolutas en la extracción; límite de 32 MB del archivo de progreso ([§10](#10-huecos-de-cobertura-y-recomendaciones)) |
| M. Una migración, importación o borrado pierde datos del usuario en silencio | 18, 35, 36 | `migration_test.dart`, `app_database_test.dart` (cascadas), `import_dedupe_test.dart`, `library_scanner_test.dart` (quitar carpeta no toca archivos, mover conserva progreso, borrado denegado), `progress_transfer_test.dart`, `widget_test.dart` (archivar con Deshacer, eliminar tras confirmar), `reading_tracker_test.dart` | Migraciones de v1 a v9; los pasos v10→v11, v11→v12, v15→v16 y v18→v19 solo se cubren dentro del salto de v9 a la actual; las migraciones se prueban sobre un esquema reconstruido desde el actual, no sobre bases reales de versiones antiguas |
| P. La paginación pierde texto, se sale de la columna o la posición salta | 39, 41 | `paginator_test.dart`, `page_canvas_test.dart`, `page_counts_test.dart`, `native_engine_test.dart` (posición, número de página, no repaginar), `rtl_test.dart`, `fixed_layout_test.dart`, `epub_document_test.dart` (desplazamientos) | Paginación de PDF (la hace pdfrx) |
| A. Controles sin nombre, sin teclado o con poco contraste | 20, 21, 22 | `accessibility_test.dart`, `tap_semantics_test.dart`, `focus_tap_test.dart`, `reader_screen_test.dart` (teclado y nombres), `appearance_panel_test.dart`, `stats_screen_test.dart` (calendario con teclado y lector), `widget_test.dart` (Ctrl+F, `/`, Esc), `reader_settings_test.dart` (contraste), `book_grid_test.dart` (escalado de texto) | Que la etiqueta empiece por el texto visible (las pruebas solo exigen que no esté vacía); lector de pantalla y teclado reales (MAN-01, MAN-02); que el color no sea la única señal |
| W. La interfaz desborda o deja huecos en algún ancho | 29 | `layout_test.dart` (400 a 2560 px), `narrow_window_test.dart`, `library_tabs_test.dart`, `home_screen_test.dart`, `settings_screen_test.dart`, `origin_screen_test.dart`, `diary_view_test.dart`, `book_grid_test.dart`, `app_language_test.dart` (inglés), `reader_screen_test.dart` y `appearance_panel_test.dart` (paneles del lector) | El lector solo se prueba a 360 y 600 px y en un ancho de pantalla doble para cómics, no a 1275, 1919 ni 2560 px |
| R. El paso de página hace trabajo costoso durante la animación | 37, 38 | `reader_frame_cost_test.dart`, `native_engine_test.dart` (no pagina durante la transición), `page_curl_test.dart`, `book_cover_test.dart`; medida real con `integration_test/page_turn_perf_test.dart` | La prueba de rendimiento no mide la animación `curl`; no hay umbrales que fallen ([§10](#10-huecos-de-cobertura-y-recomendaciones)) |

## 9. Cómo ejecutar las pruebas

### 9.1. Preparar

```bash
flutter pub get
```

Si cambiaste tablas de Drift o textos ARB:

```bash
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

### 9.2. Las tres comprobaciones antes de un PR (regla 28)

```bash
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
```

`flutter test` sin argumentos ejecuta todo `test/` (551 casos); no ejecuta `integration_test/`.

### 9.3. Un archivo o una prueba concreta

```bash
flutter test test/data/hostile_files_test.dart
flutter test test/reader/
flutter test --plain-name "zip slip"
```

### 9.4. Capturas de pantalla

Seis archivos guardan capturas PNG si la variable `LANNA_SHOTS` apunta a una carpeta que ya existe: `test/home/home_screen_test.dart`, `test/library/library_tabs_test.dart`, `test/reader/appearance_panel_test.dart`, `test/settings/origin_screen_test.dart`, `test/settings/settings_screen_test.dart` y `test/stats/diary_view_test.dart`. Sin la variable no se guarda nada y las pruebas corren igual.

En Bash:

```bash
LANNA_SHOTS=/ruta/a/capturas flutter test test/home/home_screen_test.dart
```

En PowerShell:

```powershell
$env:LANNA_SHOTS = 'C:\ruta\a\capturas'; flutter test test/home/home_screen_test.dart
```

### 9.5. Rendimiento del paso de página

Necesita un dispositivo real conectado (consulta su id con `flutter devices`) y corre en modo profile:

```bash
flutter drive --profile \
  --driver=test_driver/perf_driver.dart \
  --target=integration_test/page_turn_perf_test.dart \
  -d <id-del-dispositivo>
```

En la salida, busca una línea por animación:

```
MEDIDA[slide] frames=… build p50=… p90=… p99=… max=… | raster p50=… p90=… p99=… max=… | total p90=… fuera_de_presupuesto=… (…%)
```

Compara las líneas antes y después del cambio, en el mismo dispositivo y en las mismas condiciones. La prueba no falla por lentitud: la decisión es de quien revisa.

Para medir con una biblioteca real o con la animación curl, la app tiene una sonda que se activa al compilar:

```bash
flutter run --profile --dart-define=LANNA_PERF=true -d <id-del-dispositivo>
```

Cada 2 segundos imprime una línea `[lanna-perf]` con la frecuencia de la pantalla, los frames lentos y los percentiles de build y raster (`lib/perf_probe.dart`, activada en `lib/main.dart`).

### 9.6. Informe de una ejecución

Hoy no hay ninguna ejecución registrada. Cuando se corran las pruebas para una versión, el resultado se escribe en `docs/08-pruebas/informes/AAAA-MM-DD-<versión>.md` con la fecha, el commit, quién lo ejecutó, el entorno, los totales por nivel (pasan, fallan, saltadas), las fallas, las pruebas manuales hechas y no hechas, y los comandos corridos. Los informes anteriores no se editan.

Para tener números que copiar al informe:

```bash
flutter test --reporter expanded
```

## 10. Huecos de cobertura y recomendaciones

Todo lo de esta sección es *Propuesto*: son huecos vistos al leer las pruebas, no partes del sistema.

| Hueco | Por qué importa | Recomendación |
|---|---|---|
| El lector de PDF no tiene ninguna prueba | Es uno de los cuatro formatos publicados; un PDF hostil o un cambio en pdfrx no lo detecta nadie. | MAN-08 en cada release; valorar una prueba de integración que abra un PDF creado para el test. |
| La prueba de rendimiento mide `slide`, `fade` y `none`, pero no `curl` | El curl es el paso de página más costoso y el que más cambia (shader `shaders/page_curl.frag`). | Añadir `curl` al bucle de animaciones de `integration_test/page_turn_perf_test.dart`, o confirmar por qué se dejó fuera. |
| El límite de 32 MB del archivo de progreso (`maxProgressFileBytes`) solo se prueba en la pantalla (`settings_screen_test.dart`), no en `decodeProgressFile` | La segunda comprobación, la que protege a cualquier otro llamador, no tiene test. | Un caso en `test/data/progress_transfer_test.dart` o en `hostile_files_test.dart`. |
| El zip slip solo se prueba con `../` | La regla 12 también pide rechazar rutas absolutas. | Un caso con una entrada de ruta absoluta en `test/data/epub_extractor_test.dart`. |
| Las migraciones se prueban sobre un esquema reconstruido desde el actual | Si una versión antigua tenía columnas con otro tipo o tablas que ya no existen, el test no lo vería. Tampoco hay casos para v1 a v9. | Guardar un volcado SQL de cada esquema publicado (a partir del primer release) y migrar desde él en `test/data/migration_test.dart`. |
| Las pruebas de accesibilidad solo exigen que la etiqueta no esté vacía | La regla 20 pide que empiece por el texto visible. | Ampliar `unlabeledTapTargets` en `test/support/semantics.dart` para comparar con el texto visible. |
| El lector no se prueba a 1275, 1919 ni 2560 px | La regla 29 pide esos anchos para los cambios de interfaz. | Añadir esos anchos a las pruebas de paneles de `test/reader/reader_screen_test.dart`. |
| El CI no corre en PRs ni ejecuta `dart format` | Un PR puede llegar sin las comprobaciones de la regla 28. | Un workflow de PR con las tres comprobaciones (cambio de CI en un commit propio: regla 31). |
