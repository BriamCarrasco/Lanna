# Seguridad — Lanna

**Versión documentada:** `0.1.0+1` (`pubspec.yaml`; todavía no hay releases publicados)

Este documento explica cómo se protege Lanna hoy: qué entra en la app desde fuera, qué puede hacer un
archivo preparado para hacer daño, qué controles hay en el código y qué riesgos se conocen. Es para
quien contribuye código que lee archivos o toca permisos, y para quien quiere auditar la app.

No cubre:

- Cómo reportar una vulnerabilidad: está en [`SECURITY.md`](../../SECURITY.md), en la raíz. Este
  documento lo complementa; no lo sustituye.
- Qué datos personales guarda la app y cómo se borran: [Privacidad y datos personales](PRIVACIDAD-Y-DATOS-PERSONALES.md).
- Las tablas de la base de datos: [Modelo y diccionario de datos](../03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md).
- Cómo se firma y publica una versión: [Guía de publicación](../06-despliegue/GUIA-DE-PUBLICACION.md).

**Evidencia:** todo lo de este documento es *Observado* (lectura del código y la configuración del
repositorio, 2026-12-19), salvo lo marcado. No se ejecutó la app ni las pruebas para escribirlo: que
exista una prueba quiere decir que existe, no que pasa.

## Índice

1. [Resumen](#1-resumen)
2. [Autenticación y autorización](#2-autenticación-y-autorización)
3. [Superficie de exposición](#3-superficie-de-exposición)
4. [Modelo de amenazas: archivos hostiles](#4-modelo-de-amenazas-archivos-hostiles)
5. [Límites de lectura](#5-límites-de-lectura)
6. [Código nativo de terceros](#6-código-nativo-de-terceros)
7. [Permisos de Android y el canal `lanna/saf`](#7-permisos-de-android-y-el-canal-lannasaf)
8. [Importación del archivo de progreso](#8-importación-del-archivo-de-progreso)
9. [Gestión de secretos](#9-gestión-de-secretos)
10. [Dependencias y cadena de suministro](#10-dependencias-y-cadena-de-suministro)
11. [Hallazgos y mejoras](#11-hallazgos-y-mejoras)
12. [Reporte de vulnerabilidades](#12-reporte-de-vulnerabilidades)
13. [Historial del documento](#13-historial-del-documento)

## 1. Resumen

- Lanna es una app local: no tiene cuentas, inicio de sesión, servidor propio ni roles. No hay nada
  que autenticar ni autorizar dentro de la app.
- La superficie de ataque principal son los archivos que abre: EPUB, PDF, CBZ y CBR que pueden
  venir de cualquier sitio. Las reglas para el código que los lee están en
  [`AGENTS.md`](../../AGENTS.md), regla 12.
- El código propio que lee esos archivos acota lo que descomprime y parsea (`lib/data/read_limits.dart`)
  y descarta las rutas que escapan de la carpeta, tanto al extraer un EPUB como al leer sus capítulos,
  hojas de estilo, fuentes e imágenes. Hay pruebas para estos casos en
  `test/data/hostile_files_test.dart`.
- Dos partes de la lectura corren en código nativo de terceros que Lanna no controla: PDFium (PDF)
  y libarchive (CBR). Un fallo en ellas puede cerrar la app.
- No se encontró código de red en `lib/`. La versión de Android no declara el permiso `INTERNET`. El
  único uso de `url_launcher` abre dos enlaces fijos de **Ajustes** en el navegador del sistema.
- No hay secretos en el repositorio. La clave de firma de Android vive fuera de git
  (`android/key.properties`, ignorado).
- Hallazgos abiertos más relevantes ([§11](#11-hallazgos-y-mejoras)): la libarchive que se compila para
  Android es una versión antigua; hay descargas de herramientas de compilación sin verificación de
  huella.

## 2. Autenticación y autorización

No aplica. Lanna no tiene usuarios, sesiones, contraseñas propias ni permisos por rol (hecho
compartido 10). Quien tiene acceso al dispositivo tiene acceso a toda la biblioteca de Lanna.

Lo único parecido a una contraseña es la de un PDF protegido: si el documento la pide, el lector
muestra un diálogo (`lib/features/reader/reader_screen.dart:616`, `_askPassword`) y se la pasa a
PDFium. Lanna no la guarda.

No hay matriz de roles y permisos para este proyecto, porque no hay roles.

## 3. Superficie de exposición

| Entrada | Quién la controla | Cómo llega | Protección | Origen |
|---|---|---|---|---|
| Archivos EPUB | Cualquiera que haya creado el libro | Carpetas elegidas por el usuario | Límites de lectura, extracción acotada, parser propio sin scripts ([§4](#4-modelo-de-amenazas-archivos-hostiles)) | `lib/data/epub/`, `lib/data/read_limits.dart` |
| Archivos PDF | Cualquiera | Carpetas | PDFium sin motor JavaScript ([§6](#6-código-nativo-de-terceros)) | `lib/data/library/book_metadata.dart:33`, `lib/features/reader/pdf/` |
| Archivos CBZ | Cualquiera | Carpetas | Límites de lectura; se lee página a página sin extraer | `lib/data/comic/comic_archive.dart` |
| Archivos CBR | Cualquiera | Carpetas | Límites por entrada; lectura con libarchive por FFI ([§6](#6-código-nativo-de-terceros)) | `lib/data/comic/libarchive.dart` |
| Fuentes incrustadas en EPUB (TTF, OTF, TTC, WOFF) | Autor del libro | Dentro del EPUB | Conversor WOFF propio con tope de tamaño; el resto lo parsea el motor de Flutter | `lib/data/epub/woff.dart`, `lib/data/epub/epub_fonts.dart:41` |
| Imágenes de libros y cómics | Autor del libro | Dentro del archivo | Tope de píxeles antes de decodificar | `lib/data/read_limits.dart:51`, `lib/data/comic/image_dimensions.dart` |
| Archivo de progreso (JSON) | El usuario, u otra persona que se lo pase | **Ajustes › Importar progreso** | Tope de 32 MB y validación campo a campo ([§8](#8-importación-del-archivo-de-progreso)) | `lib/data/transfer/progress_transfer.dart` |
| Canal de plataforma `lanna/saf` (Android) | Solo el código Dart de Lanna | Interno, dentro del proceso | No es accesible desde otras apps ([§7](#7-permisos-de-android-y-el-canal-lannasaf)) | `android/app/src/main/kotlin/com/lanna/reader/MainActivity.kt:26` |
| Red | — | No hay | Sin código de red en `lib/`; sin permiso `INTERNET` en el manifiesto de release de Android | ver abajo |

### Red

- **Sin código de red.** En `lib/` no hay `HttpClient`, `package:http`, sockets, WebView ni
  `Image.network`. Los paquetes `http`, `shelf` y `web_socket_channel` aparecen en `pubspec.lock` solo
  como dependencias transitivas de herramientas de compilación y pruebas; ningún archivo de `lib/` los
  importa.
- **Android:** `android/app/src/main/AndroidManifest.xml` no declara `INTERNET`. Solo lo declaran los
  manifiestos de `debug` y `profile`, que Flutter necesita para depurar. El manifiesto combinado del
  último build local de release (`build/app/intermediates/merged_manifest/release/`, 2026-12-15, fuera
  de git) tampoco lo incluye.
- **Windows y Linux:** el sistema operativo no restringe la red de la app; la garantía es que no hay
  código que la use.
- **Enlaces:** `url_launcher` solo se usa en `lib/features/settings/settings_screen.dart:27`, para abrir
  **Código fuente** y la página de versiones del repositorio con `LaunchMode.externalApplication`. Los
  enlaces que hay dentro de un libro se pintan con otro color, pero no se encontró código que los abra.
- `android/app/src/main/res/xml/network_security_config.xml` prohíbe el tráfico sin cifrar sin
  excepciones. La que había para `127.0.0.1` y `localhost`, de cuando el lector usaba un servidor local,
  se quitó (H-06).

### Lo que Lanna no expone

- No escucha en ningún puerto.
- En Android, la única actividad exportada es `MainActivity`, con el filtro `MAIN`/`LAUNCHER`. Lanna no
  se registra para abrir archivos desde otras apps (no hay filtros `VIEW` ni `SEND` para documentos).
  El manifiesto combinado sí incluye un receptor exportado que trae AndroidX
  (`androidx.profileinstaller.ProfileInstallReceiver`), protegido por el permiso `android.permission.DUMP`,
  que solo tienen las herramientas de depuración del sistema (`adb`).
- No hay deep links ni esquemas de URL propios.

## 4. Modelo de amenazas: archivos hostiles

El adversario es quien prepara un archivo y consigue que el usuario lo ponga en una carpeta de su
biblioteca. No necesita nada más. Los objetivos posibles son cerrar o colgar la app, agotar la memoria
o el disco, escribir fuera de la carpeta de Lanna, ejecutar código o leer datos que no debería.

| Amenaza | Componente | Control existente | Evidencia | Riesgo residual |
|---|---|---|---|---|
| Bomba ZIP: una entrada pequeña que se infla a gigabytes | EPUB, CBZ, WOFF | El inflado se corta al pasar 256 MB por entrada, aunque el ZIP declare un tamaño menor (`_BoundedSink`, `_BoundedOutput`). En EPUB, la extracción entera se corta al pasar 2 GB y borra lo extraído | `read_limits.dart:83-124`, `:141-193`; `epub_extractor.dart:40-42`, `:22-27`; prueba `hostile_files_test.dart:55`, `:129` | Bajo. En CBR el tope por entrada lo aplica el código de Lanna al copiar los datos que entrega libarchive (`libarchive.dart:251`, `:260`) |
| ZIP con miles de entradas | EPUB, CBZ, CBR, carpeta extraída | Máximo 20 000 entradas | `read_limits.dart:28`; `libarchive.dart:147`; `comic_archive.dart:371`; prueba `hostile_files_test.dart:70` | Bajo |
| Rutas `../` o absolutas al extraer (*zip slip*) | Extracción de EPUB a la caché | Se normaliza cada ruta y se descarta la que no queda dentro del destino (`p.isWithin`). Las barras invertidas se convierten antes | `epub_extractor.dart:35-38`; prueba `epub_extractor_test.dart:86` | Bajo. Para la lectura, ver la fila "Leer archivos fuera del libro" |
| Enlaces simbólicos dentro del archivo | Extracción de EPUB | El extractor escribe cada entrada como archivo normal con sus bytes: nunca crea un enlace | `epub_extractor.dart:44-46` | Bajo |
| Leer archivos fuera del libro (rutas de recursos con `../`, absolutas o de red `\\servidor\…` que apuntan fuera) | Lectura de capítulos, CSS, fuentes e imágenes ya extraídos | Toda lectura de disco del lector pasa por `NativeBookSource.fileFor`, que normaliza la ruta y devuelve `null` si no queda dentro de la carpeta extraída (`p.isWithin`). Para una ruta de fuera no se toca el disco ni la red: el recurso se trata como si faltara. Además se ignoran los recursos `http://`, `https://` y `data:` | `book_source.dart:111-115`, `:161`; prueba `hostile_files_test.dart:114`, `:123` | Bajo |
| XML con anidamiento profundo | `container.xml`, OPF, NCX, nav, ComicInfo | Se cuenta la profundidad con un parser por eventos antes de construir el árbol; más de 256 niveles se rechaza | `read_limits.dart:126-137`; prueba `hostile_files_test.dart:148`, `:172` | Bajo |
| XHTML con anidamiento profundo | Capítulos de EPUB | Tras parsear con `package:html` se recorre el árbol sin recursión y se rechaza si pasa de 256 niveles | `epub_document.dart:155`, `:172-181`; prueba `hostile_files_test.dart:160` | Bajo: el parser construye el árbol antes de la comprobación, acotado por los 256 MB de la entrada |
| Entidades XML (*billion laughs*, entidades externas) | Parser XML | `package:xml` solo decodifica entidades predefinidas y numéricas con su tabla fija; no expande entidades declaradas en un DTD ni carga recursos externos | `package:xml` 7.0.1, `XmlDefaultEntityMapping` | Bajo |
| Imágenes enormes | Páginas de cómic, imágenes de EPUB, portadas | Se lee el tamaño de la cabecera antes de decodificar; más de 8192 × 8192 píxeles en total se rechaza. `image_dimensions.dart` mide PNG, JPEG, GIF, WebP y BMP, y una página de cómic que no se puede medir se rechaza. Una portada que no se puede decodificar no se guarda | `comic_archive.dart` (`_checkedPage`); `book_source.dart`; `book_metadata.dart`; prueba `hostile_files_test.dart` (imagen desmesurada, BMP, portada) | Bajo |
| Fuente WOFF mal formada o bomba | Fuentes incrustadas | Conversor propio: suma de tablas acotada a 256 MB, inflado acotado y cualquier error devuelve `null` (se usa la fuente del lector) | `woff.dart:15-25`, `:47-50`; prueba `woff_test.dart:133`, `:138` | Las fuentes TTF/OTF/TTC y el resultado del WOFF los parsea el motor de texto de Flutter (código nativo) |
| Scripts en el EPUB | Capítulos | El lector no usa WebView: un parser propio convierte el XHTML en bloques de texto y descarta `script`, `style`, `link`, `meta`, `noscript` y `template`. No hay motor de JavaScript | `epub_document.dart:254-263`; `lib/features/reader/native/` | Bajo |
| Recursos remotos en el EPUB (imágenes, fuentes, CSS por URL) | Capítulos, CSS | No hay código de red; las imágenes `http(s)` se saltan al medir y no se pintan | `book_source.dart:161`; `page_canvas.dart:360-373` | Bajo |
| JavaScript en PDF | PDFium | El binario de PDFium que se descarga es la variante sin V8 (sin motor JavaScript) | `pdfium_dart` 0.2.5, `hook/build.dart` (`pdfium-<plataforma>-<arch>.tgz`, release `chromium/7811`) | Bajo |
| PDF o RAR que explota un fallo de memoria | PDFium, libarchive | Ninguno propio: es código de terceros. En cómics, la lectura corre en un isolate aparte, que no aísla un fallo nativo | `comic_archive.dart:173`, `:406` | **Medio**: un fallo nativo cierra la app (incumple la regla 12 sin que Lanna pueda evitarlo). Ver [§6](#6-código-nativo-de-terceros) |
| Archivo enorme (varios GB) | EPUB | El EPUB se lee entero en memoria, pero antes se comprueba su tamaño: más de 512 MB se rechaza sin leerlo (`readAllWithin`) | `reader_prepare.dart`; `book_metadata.dart`; prueba `hostile_files_test.dart` | Bajo: hasta 512 MB en memoria por libro abierto |
| Fuente incrustada con el nombre de una de la interfaz | Fuentes del EPUB | Cada libro registra sus fuentes con un nombre propio (`lanna-book-<n>-<familia>`), así que no puede sustituir Manrope ni Newsreader ni chocar con otro libro | `book_source.dart` (`_fontPrefix`); prueba `hostile_files_test.dart` | Bajo |
| Archivo truncado o que no es lo que dice | Todos | Se detecta por firma (`sniffSource`) y los errores se convierten en mensajes: **No se pudo abrir el libro**, **No se pudo leer la estructura del libro**, **No se puede abrir el CBR: falta libarchive en este equipo** | `comic_archive.dart:29-46`, `:59-67`; `epub_archive.dart` | Bajo |

> **Nota:** las valoraciones de riesgo (bajo, medio, en revisión) son una valoración de quien escribe este documento, no una
> severidad confirmada por el mantenedor.

## 5. Límites de lectura

Los valores salen de `ReadLimits.standard` (`lib/data/read_limits.dart:11-56`). Un límite superado lanza
`InputLimitException`, una `FormatException` que la interfaz muestra como error al abrir.

| Límite | Valor | Dónde se aplica |
|---|---|---|
| Entradas por archivo comprimido | 20 000 | ZIP de EPUB y CBZ (`decodeZip`), CBR (`RarReader`), carpeta extraída de un CBR (`_DirectoryReader`) |
| Tamaño descomprimido por entrada | 256 MB | Cada entrada de EPUB y CBZ (`readEntry`), cada entrada de CBR, cada archivo de una carpeta extraída, suma de tablas de un WOFF |
| Total descomprimido | 2 GB | Solo la extracción de un EPUB a la caché (`epub_extractor.dart:42`) |
| Anidamiento XML / XHTML | 256 niveles | `parseXml` (contenedor, OPF, NCX, nav, ComicInfo) y capítulos (`_checkNesting`) |
| Píxeles por imagen | 67 108 864 (8192 × 8192) en total, ancho por alto | Páginas de cómic medibles, imágenes de EPUB, portadas |
| Archivo de progreso | 32 MB | `importProgressFile` comprueba el tamaño antes de leer; `decodeProgressFile` lo vuelve a comprobar (`progress_transfer.dart:12`) |
| Archivo EPUB | 512 MB | `readAllWithin` al abrir (`prepareEpub`) y al leer sus datos (`book_metadata.dart`) |

Si añades un lector de un formato nuevo, pásale un `ReadLimits` y usa `decodeZip`, `readEntry`,
`inflate` y `parseXml` en vez de las funciones del paquete `archive` o `xml` directamente. Si una
función de lectura nueva crea archivos en disco, tiene que descartar rutas como lo hace
`EpubExtractor`; si lee del disco rutas que vienen del archivo, tiene que confinarlas como
`NativeBookSource.fileFor`.

## 6. Código nativo de terceros

| Componente | Para qué | Cómo llega | Versión | Superficie |
|---|---|---|---|---|
| PDFium | Abrir y pintar PDF, portadas de PDF | Paquete `pdfrx` 2.5.0 → `pdfium_dart` 0.2.5, que en la compilación descarga el binario precompilado de `bblanchon/pdfium-binaries`, release `chromium/7811`, variante sin V8 | `chromium/7811` | Todo el PDF lo parsea PDFium. Contraseñas de PDF. Licencias en `assets/licenses/pdfium/` |
| libarchive (Windows) | Leer CBR | `archiveint.dll` del sistema (Windows 10/11), cargada por FFI | La del sistema; la actualiza Windows Update | Cabeceras y datos de cada entrada RAR |
| libarchive (Linux) | Leer CBR | `libarchive.so.13` del sistema, cargada por FFI | La de la distribución | Igual que en Windows |
| libarchive (Android) | Leer CBR | `liblanna_archive.so`, que Lanna compila desde el código fuente oficial con `FetchContent`, URL y `URL_HASH` SHA-256 fijos (`android/app/src/main/cpp/CMakeLists.txt`), sin dependencias de compresión externas | 3.8.11 | Igual que en Windows. Ver H-01 |
| libc | Leer por descriptor de archivo los libros que llegan por SAF | `libc.so` (Android) / `libc.so.6`, por FFI (`pread64`, `lseek64`, `close`) | La del sistema | Solo lectura de bytes; sin parseo |
| Motor de Flutter | Decodificar imágenes y parsear fuentes incrustadas | Parte de Flutter | La de Flutter 3.47 | Imágenes de libros y cómics, fuentes de EPUB |

Notas:

- Si libarchive no carga, el CBR no se abre y se muestra un error: no hay camino de reserva que
  extraiga el archivo a disco. Ver H-04.
- Los fallos de PDFium o libarchive hay que reportarlos también a su proyecto (lo dice
  [`SECURITY.md`](../../SECURITY.md)).

## 7. Permisos de Android y el canal `lanna/saf`

### Permisos

| Permiso | Declarado en | Para qué |
|---|---|---|
| Ninguno de almacenamiento ni de red | `android/app/src/main/AndroidManifest.xml` | Lanna no pide `READ_EXTERNAL_STORAGE`, `MANAGE_EXTERNAL_STORAGE` ni `INTERNET` |
| `INTERNET` | Solo `src/debug` y `src/profile` | Depuración de Flutter; no llega a la versión de release |
| `com.lanna.reader.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | Lo añade AndroidX al combinar manifiestos | Permiso interno de nivel `signature`; no lo concede el usuario |

El acceso a los libros va por el Storage Access Framework (SAF): el usuario elige una carpeta en el
selector del sistema y Android le da a Lanna permiso sobre esa carpeta y nada más.

### Canal `lanna/saf`

Lo registra `MainActivity.kt:26` y lo usa `SafFolderAccess` (`lib/data/library/folder_access.dart:120-177`).
Un `MethodChannel` solo lo puede llamar el código Dart que corre en el mismo proceso; otras apps no
tienen acceso.

| Método | Qué hace | Permiso que usa |
|---|---|---|
| `pickTree` | Abre `ACTION_OPEN_DOCUMENT_TREE` y guarda un permiso persistente sobre la carpeta elegida | Pide lectura y escritura; guarda las que el sistema concede (`MainActivity.kt:71-95`) |
| `listTree` | Recorre la carpeta y devuelve URI, ruta relativa, tamaño y fecha de cada archivo | Lectura |
| `openFd` | Abre un documento en modo `"r"` y entrega el descriptor a Dart | Lectura |
| `closeFd` | Cierra ese descriptor | — |
| `releaseTree` | Suelta el permiso persistente al quitar la carpeta | — |
| `deleteDocument` | Borra un archivo del usuario | Escritura. Si falta, responde `denied` y la interfaz muestra «Lanna no tiene permiso para borrar en esa carpeta. Vuelve a añadir la carpeta desde la Biblioteca para concederlo.» |
| `persistedTrees` | Lista las carpetas con permiso guardado | — |

- Los libros se abren siempre en solo lectura (`"r"`), lo que cumple la regla 35 de
  [`AGENTS.md`](../../AGENTS.md).
- Borrar un archivo del usuario solo ocurre con **Eliminar del dispositivo**, tras una confirmación.
- Las carpetas añadidas antes de que `pickTree` pidiera escritura pueden tener solo permiso de lectura:
  para borrar hay que volver a añadirlas (texto `deleteDeniedFolder` de `app_es.arb`).
- **Quitar carpeta** llama a `releaseTree` (`book_repository.dart:65`), así que Lanna deja de tener
  acceso a esa carpeta.

### Escritorio

En Windows y Linux, `DirectoryFolderAccess` (`folder_access.dart:60-118`) usa rutas normales y el
selector de carpetas de `file_picker`. Al recorrer la carpeta no sigue enlaces simbólicos
(`followLinks: false`). Lanna tiene los mismos permisos que el usuario que la ejecuta: no hay
sandbox.

## 8. Importación del archivo de progreso

**Ajustes › Importar progreso** lee un JSON que puede venir de otra persona. Validaciones
(`lib/data/transfer/progress_transfer.dart`):

| Comprobación | Qué pasa si falla | Origen |
|---|---|---|
| Tamaño máximo 32 MB | **El archivo es demasiado grande** | `:12`, `:790-792` |
| JSON válido en UTF-8 | **El archivo no es un respaldo válido** | `:793-798` |
| `kind` igual a `"lanna-progress"` | **El archivo no es un respaldo de progreso de Lanna** | `:799-801` |
| Hay una lista `books` | **El respaldo no contiene libros** | `:802-805` |
| Cada entrada de libro, marcador, subrayado, sesión y colección se valida por separado | Lo dañado se salta y el resto se importa. Solo las entradas de libro dañadas se cuentan («N entradas no válidas»); un marcador, subrayado, sesión o colección dañados se saltan sin contarse | `:574-584`, `:713-720`; pruebas `progress_transfer_test.dart:170`, `:407`, `:581` |
| Sesiones de más de 24 horas, de 0 segundos o con fecha futura | Se descartan | `:13`, `:73-80`, `:622`; prueba `:279` |
| Sesiones con más de 100 000 páginas | La sesión se importa con 0 páginas | `:14`, `:86-88` |
| Fechas futuras de progreso, terminado, favorito, marcadores, subrayados y colecciones | Se recortan a la fecha actual, para que un archivo no gane siempre | `:556-557`, `:595` |
| Textos de subrayados y notas de más de 100 000 caracteres | Se recortan | `:15`, `:306`, `:310`; prueba `:619` |
| Etiquetas de marcador, títulos, autores y series de más de 512 caracteres; nombres de colección de más de 120 | El campo se descarta (la etiqueta queda vacía; una entrada sin huella ni título válidos cuenta como no válida). Una serie vacía no se descarta: es un libro separado de su serie | `:155-157`, `:259`, `:379`, `:829-838` |
| Localizadores de más de 16 384 caracteres o que no empiezan por `spine:` o `page:` según el formato | El marcador o subrayado se descarta; en el progreso se pierde solo la posición exacta | `:16`, `:872-882`; prueba `:565` |
| Porcentajes fuera de 0–1 | Se acotan | `:867` |

El archivo de progreso no trae rutas ni archivos, y la importación no escribe fuera de la base de
datos. El peor efecto de un archivo preparado es adelantar el progreso, marcar libros como terminados
o favoritos, añadir sesiones, marcadores, subrayados y colecciones, y cambiar la serie o el estado de
archivado de los libros que coinciden por huella (o, con menos campos, por título, autor y formato).
La app no tiene forma de deshacer una importación: volver a importar un archivo anterior no quita lo
añadido. Solo restaurar una copia de la base hecha antes la revierte
([Plan de respaldos §4.2](../07-operacion/PLAN-DE-RESPALDOS-Y-RECUPERACION.md#42-copiar-la-base-completa-a-mano-procedimiento-propuesto)).

> **Nota:** `importProgressFile` (`lib/features/settings/progress_backup.dart`) comprueba el tamaño del
> archivo antes de leerlo: uno de más de 32 MB se rechaza sin cargarlo en memoria.

## 9. Gestión de secretos

| Secreto | Para qué | Dónde se configura | En git | Quién lo custodia | Rotación |
|---|---|---|---|---|---|
| `android/key.properties` y el almacén de claves al que apunta | Firmar el APK de release | Lo lee `android/app/build.gradle.kts:10-12`, `:40-58` | No: `android/.gitignore` excluye `key.properties`, `*.keystore` y `*.jks` | Solo el mantenedor, en su equipo con respaldo privado (Confirmado, mantenedor, 2026-12-19) | No verificable — responde: mantenedor |

- Si `key.properties` no existe, el build de release se firma con la clave de depuración y Gradle
  avisa (`build.gradle.kts:56`). `scripts/release.ps1` comprueba después con `apksigner` que el APK
  lleva el certificado de release esperado, y se detiene si no.
- No hay secretos en el CI: `.github/workflows/linux.yml` tiene `permissions: contents: read` y no usa
  `secrets.*`.
- Los instaladores de Windows no se firman con certificado de código: no se encontró `signtool` ni
  `SignTool` en `scripts/release.ps1` ni en `windows/installer/lanna.iss`. Los dos scripts de release
  generan sumas SHA-256 de lo que compilan (`SHA256SUMS.txt` y `SHA256SUMS-linux.txt`).
- La regla 11 de [`AGENTS.md`](../../AGENTS.md) prohíbe secretos y datos personales en el código, los
  logs, los tests y los commits. Usar la clave de firma necesita permiso del mantenedor (regla 3).

## 10. Dependencias y cadena de suministro

- Versiones fijadas en `pubspec.lock`. No hay Dependabot, Renovate ni auditoría automática de
  dependencias en el CI.
- `flutter analyze` y `flutter test` corren antes de cada release (`scripts/release.ps1`,
  `scripts/release-linux.sh`), en el CI de Linux y, con `dart format`, en el CI de cada PR
  (`.github/workflows/ci.yml`). No hay análisis de seguridad específico.
- Descargas durante la compilación:
  - PDFium: el hook de `pdfium_dart` lo baja por HTTPS desde GitHub; no se encontró verificación de
    huella del archivo descargado.
  - libarchive para Android: `android/app/src/main/cpp/CMakeLists.txt` la baja con `FetchContent` y
    comprueba su SHA-256 (`URL_HASH`).
  - appimagetool y el runtime del AppImage: `scripts/release-linux.sh` baja versiones fijas
    (appimagetool `1.9.1`, `type2-runtime` `20251108`) y para si su SHA-256 no coincide.
- Las licencias de las dependencias tienen que ser compatibles con GPL-3.0 (regla 6 de
  [`AGENTS.md`](../../AGENTS.md)); los créditos están en `ATTRIBUTION.md`.
- No se afirma cumplimiento de ninguna norma (OWASP MASVS, ASVS u otra): no hubo revisión formal.

## 11. Hallazgos y mejoras

Las recomendaciones son *Propuesto* (las propone quien escribe este documento). La severidad no la ha
confirmado el mantenedor.

| ID | Hallazgo | Evidencia | Recomendación (Propuesto) | Estado |
|---|---|---|---|---|
| H-01 | La libarchive de Android se compila desde la versión 3.7.2 (2023). Las versiones posteriores corrigieron fallos de seguridad en el lector RAR | Observado (`rar-0.3.0/android/CMakeLists.txt`) | Comprobar los avisos de libarchive posteriores a 3.7.2 y, si aplican, pedir al paquete que suba la versión o compilar una libarchive actual | Corregido: se retira el paquete `rar` y Lanna compila libarchive 3.8.11 con huella fija (`android/app/src/main/cpp/CMakeLists.txt`). Al subir de versión, revisar los avisos de libarchive |
| H-02 | Un EPUB se lee entero en memoria antes de abrir el ZIP, sin tope de tamaño de archivo | Observado (`reader_prepare.dart:20`, `book_metadata.dart:54`) | Leer el ZIP desde el archivo (como ya hace CBZ con `_SourceHandle`) o rechazar archivos por encima de un tamaño | Corregido: se rechazan los EPUB de más de 512 MB antes de leerlos (`ReadLimits.fileBytes`). Leer el ZIP desde el archivo queda como mejora |
| H-03 | Las páginas de cómic `.bmp` y otros formatos que `image_dimensions.dart` no mide pasan sin tope de píxeles | Observado (`comic_archive.dart:390-398`, `comic_book.dart:74`) | Medir BMP o rechazar la página cuando no se puede medir | Corregido: se mide BMP y una página que no se puede medir se rechaza |
| H-04 | El camino de reserva `Rar.extractRarFile` extrae a disco con código del paquete `rar` que no activa las opciones de libarchive contra rutas `../` y enlaces simbólicos, ni tiene tope de tamaño. Hoy no se alcanza en la práctica ([§6](#6-código-nativo-de-terceros)) | Observado (`comic_archive.dart:258-276`; `rar-0.3.0/src/rar_native.c`) | Quitar el camino de reserva o validar las rutas antes de usarlo | Corregido: el camino de reserva desaparece con el paquete `rar` |
| H-05 | El archivo de progreso se lee entero antes de comprobar los 32 MB | Observado (`progress_backup.dart:45`) | Comprobar el tamaño antes de leer | Corregido |
| H-06 | `network_security_config.xml` permite tráfico sin cifrar a `localhost`, que ya no se usa | Observado | Quitar la excepción | Corregido |
| H-11 | Las fuentes de un EPUB se registraban con el nombre del CSS, así que un libro podía sustituir la tipografía de la interfaz durante la sesión | Observado (`book_source.dart`) | Registrarlas con un nombre propio de cada libro | Corregido |
| H-12 | Si una portada no se podía decodificar, se guardaba con sus bytes crudos y se mostraba sin comprobar sus dimensiones | Observado (`book_metadata.dart`) | No guardarla | Corregido: el libro queda sin portada |
| H-07 | Descargas de compilación sin verificación de huella (PDFium) | Observado ([§10](#10-dependencias-y-cadena-de-suministro)) | appimagetool y el runtime del AppImage ya van fijos y con SHA-256; libarchive de Android ya comprobaba su `URL_HASH`. Queda PDFium: pedirlo aguas arriba | Corregido en parte (2026-12-24) |
| H-08 | Los binarios de Windows no van firmados | Observado ([§9](#9-gestión-de-secretos)) | Valorar la firma de código | Abierto |
| H-09 | Un fallo nativo en PDFium o libarchive cierra la app entera | Observado ([§6](#6-código-nativo-de-terceros)) | Valorar procesos separados para el parseo nativo en escritorio | Abierto |
| H-10 | Sin auditoría automática de dependencias | Observado ([§10](#10-dependencias-y-cadena-de-suministro)) | Añadir un aviso de dependencias con vulnerabilidades conocidas | Abierto |

La fila de leer archivos fuera del libro del [§4](#4-modelo-de-amenazas-archivos-hostiles) estuvo *En
revisión* y se trató por el canal privado de [`SECURITY.md`](../../SECURITY.md). Está corregida desde
el commit `9984eae`.

## 12. Reporte de vulnerabilidades

El repositorio es público y tiene [`SECURITY.md`](../../SECURITY.md) en la raíz: no abras un issue
público; usa el reporte privado de GitHub (pestaña `Security`, botón `Report a vulnerability`). Si
reportas algo sobre un archivo, adjunta uno mínimo creado para la prueba, nunca un libro con derechos.

Si arreglas un cierre inesperado provocado por un archivo, añade un caso a
`test/data/hostile_files_test.dart` (regla 25 de [`AGENTS.md`](../../AGENTS.md)). Las pruebas de ese
archivo construyen sus entradas hostiles en el propio test; no hay libros reales en el repositorio.

## 13. Historial del documento

| Fecha | Versión | Cambio |
|---|---|---|
| 2026-12-19 | `0.1.0+1` | Primera versión, escrita desde el código |
