# Privacidad y datos personales — Lanna

**Versión documentada:** `0.1.0+1` (`pubspec.yaml`; todavía no hay releases publicados)

Este documento explica qué datos tuyos guarda Lanna, dónde, si algo sale del dispositivo, qué
contiene el archivo de progreso que exportas y cómo se borra cada cosa. Es para quien usa la app y
quiere saberlo, y para quien contribuye una función que guarda o envía datos.

No es una política de privacidad legal ni una opinión jurídica: describe lo que hace el código. Para
la protección técnica (archivos hostiles, permisos, código nativo) ve [Seguridad](SEGURIDAD.md); para
las columnas de cada tabla, el [Modelo y diccionario de datos](../03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md);
para copias y restauración, el [Plan de respaldos y recuperación](../07-operacion/PLAN-DE-RESPALDOS-Y-RECUPERACION.md).

**Evidencia:** todo es *Observado* en el código y la configuración del repositorio (2026-12-19),
salvo lo marcado. No se ejecutó la app para escribirlo.

## Índice

1. [En pocas palabras](#1-en-pocas-palabras)
2. [Responsables](#2-responsables)
3. [Datos que guarda Lanna](#3-datos-que-guarda-lanna)
4. [Dónde se guardan](#4-dónde-se-guardan)
5. [Qué sale del dispositivo](#5-qué-sale-del-dispositivo)
6. [El archivo de progreso exportado](#6-el-archivo-de-progreso-exportado)
7. [Retención y borrado](#7-retención-y-borrado)
8. [Permisos del dispositivo](#8-permisos-del-dispositivo)
9. [Funciones planificadas](#9-funciones-planificadas)
10. [Tus derechos sobre los datos](#10-tus-derechos-sobre-los-datos)
11. [Requisitos legales por confirmar](#11-requisitos-legales-por-confirmar)
12. [Historial del documento](#12-historial-del-documento)

## 1. En pocas palabras

- Lanna no tiene cuentas ni servidor. Todo lo que guarda se queda en tu dispositivo.
- No incluye telemetría, analíticas, anuncios ni reporte de errores. Lo exige la regla 34 de
  [`AGENTS.md`](../../AGENTS.md), y no se encontró ninguna librería ni código de ese tipo
  (ver [§5](#5-qué-sale-del-dispositivo)).
- Lee tus libros en su carpeta, en solo lectura. No los copia, mueve, renombra ni reescribe
  (regla 35). Solo borra un archivo si pulsas **Eliminar del dispositivo** y lo confirmas.
- Lo que sí guarda puede decir mucho de ti: qué lees, cuándo y cuánto, y lo que escribes en tus notas.
- Los datos pueden salir del dispositivo de dos formas, ninguna por iniciativa de Lanna: el archivo
  que tú exportas y la carpeta Documentos en Windows si la sincronizas con la nube
  ([§5](#5-qué-sale-del-dispositivo)). La copia de seguridad de Android no los incluye.

## 2. Responsables

Lanna no recoge datos: no hay servidor ni ninguna vía por la que tus datos lleguen al mantenedor. Los
datos los generas tú y los guardas tú en tu dispositivo.

No verificable: si el proyecto tiene un contacto para consultas de privacidad distinto del canal de
[`SECURITY.md`](../../SECURITY.md) — responde: mantenedor.

## 3. Datos que guarda Lanna

Las tablas están en `lib/data/local/tables.dart`. El detalle de columnas, en el
[Modelo y diccionario de datos](../03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md).

| Dato | Dónde (tabla o archivo) | Qué dice de ti | ¿Sensible? | Para qué lo usa la app |
|---|---|---|---|---|
| Título, autor y serie de cada libro | `Books` | Qué tienes en tu biblioteca | Puede serlo: los títulos pueden revelar salud, creencias, orientación u opiniones | Mostrar la biblioteca, Autores, series |
| Ruta del archivo (`filePath`, `relativePath`) y de cada carpeta (`LibraryFolders.location`, `name`) | `Books`, `LibraryFolders` | Cómo organizas tus archivos. En Windows y Linux la ruta suele incluir tu nombre de usuario; en Android es una URI `content://` | Puede serlo | Abrir el libro y volver a escanear la carpeta |
| Portada | Imagen en la carpeta de portadas; ruta en `Books.coverPath` | Igual que el título | Puede serlo | Mostrar la biblioteca |
| Huella del archivo (`contentHash`) | `Books` | Identifica un archivo concreto: SHA-256 del tamaño, los primeros y los últimos 256 KB (`lib/data/import/fingerprint.dart`) | No por sí sola | Reconocer el mismo libro en otro dispositivo o carpeta |
| Fechas: añadido, último abierto, terminado, favorito | `Books` | Cuándo empiezas y acabas cada libro | Puede serlo | Inicio (**Seguir leyendo**), estadísticas |
| Archivado, favorito, dirección de lectura | `Books` | Preferencias por libro | No | Biblioteca y lector |
| Posición y porcentaje de lectura | `ReadingProgress` | Por dónde vas | No | Volver a donde lo dejaste |
| Marcadores (posición y etiqueta) | `Bookmarks` | Qué te interesó | Puede serlo | Lector |
| Subrayados (texto del libro, color) y notas | `Highlights` | El texto que subrayas y lo que escribes tú | **Sí**: las notas son texto libre tuyo | Lector |
| Colecciones (nombre y libros) | `Collections`, `CollectionEntries` | Cómo agrupas tus libros | Puede serlo | Colecciones |
| Sesiones de lectura: inicio, segundos, páginas, porcentaje inicial y final | `ReadingSessions` | **Tus hábitos**: a qué hora y cuánto lees, cada día | **Sí** | Estadísticas, meta diaria, racha |
| Preferencias del lector, meta diaria, idioma | `ReaderPrefs` | Cómo te gusta leer | No | Ajustes y lector |
| Contenido extraído de libros | Caché de lectura | El contenido de los libros que abriste | Igual que el libro | Leer EPUB sin descomprimir cada vez |

No guarda: nombre, correo, teléfono, ubicación, contactos, identificadores de publicidad ni del
dispositivo. Tampoco guarda la contraseña de un PDF protegido: se pide cada vez que lo abres.

Lanna no escribe registros (logs) con tus datos. En la app, el único `debugPrint` está en
`lib/perf_probe.dart`, solo se activa al compilar con `LANNA_PERF` y escribe tiempos de dibujo, nada
del usuario. Es el único en el código versionado de `lib/`.

## 4. Dónde se guardan

Las rutas exactas las decide `path_provider` según el sistema (hecho compartido 4).

| Qué | Android | Windows | Linux |
|---|---|---|---|
| Base de datos `lanna.sqlite` | Directorio privado de la app (`app_flutter`) | Carpeta Documentos del usuario | Directorio XDG `DOCUMENTS` |
| Portadas (`library/covers`) | Almacenamiento privado de la app | `%APPDATA%\Lanna\Lanna` | `$XDG_DATA_HOME/com.lanna.reader` |
| Copias de libros importados en versiones antiguas (`library/books`) | Almacenamiento privado de la app | `%APPDATA%\Lanna\Lanna` | `$XDG_DATA_HOME/com.lanna.reader` |
| Caché de lectura (`reader/<id del libro>`) | Caché de la app | Caché de la app | Caché de la app |
| Tus libros | Donde tú los tengas | Donde tú los tengas | Donde tú los tengas |

- La base de datos no está cifrada (Drift sobre SQLite sin cifrado). En Android solo la puede leer
  la app. En Windows y Linux la puede leer cualquier programa que corra con tu usuario, y en Windows
  está a la vista en Documentos.
- Ver también el [Plan de respaldos y recuperación](../07-operacion/PLAN-DE-RESPALDOS-Y-RECUPERACION.md)
  para copiar estos archivos a mano.

## 5. Qué sale del dispositivo

### Lo que Lanna no envía

- No hay código de red en `lib/`: ni `HttpClient`, ni `package:http`, ni sockets, ni WebView.
- `pubspec.yaml` no tiene dependencias de analíticas, anuncios, reporte de errores ni servicios en la
  nube. En `pubspec.lock` no hay Firebase, Sentry ni similares; `http` y `shelf` aparecen solo como
  dependencias de herramientas de compilación y pruebas.
- La versión de Android no declara el permiso `INTERNET` (`android/app/src/main/AndroidManifest.xml`).

### Lo que puede salir, y por qué

| Vía | Qué sale | Quién lo decide | Evidencia |
|---|---|---|---|
| **Exportar progreso** | El archivo JSON descrito en [§6](#6-el-archivo-de-progreso-exportado), al sitio que elijas | Tú, cada vez | `lib/features/settings/progress_backup.dart:10-31` |
| Sincronización de Documentos en Windows | `lanna.sqlite`, si tu carpeta Documentos se sincroniza con un servicio en la nube | Tus ajustes de Windows | Consecuencia de la ubicación de [§4](#4-dónde-se-guardan) |
| Enlaces de **Ajustes** | Al pulsar **Código fuente** o el enlace de versiones, se abre la página del repositorio en tu navegador; es el navegador el que se conecta | Tú, al pulsar | `lib/features/settings/settings_screen.dart:24-36` |

**La copia de seguridad de Android no incluye nada de Lanna** (decisión del mantenedor, 2026-12-24): ni la
copia en la nube ni la transferencia directa a un móvil nuevo. El manifiesto declara
`android:allowBackup="false"` y unas reglas de extracción (`res/xml/data_extraction_rules.xml`) que excluyen
todo. Para llevar tu progreso a otro dispositivo, usa **Exportar progreso**.

## 6. El archivo de progreso exportado

**Ajustes › Exportar progreso** genera `lanna-progreso-AAAA-MM-DD.json`
(`lib/data/transfer/progress_transfer.dart`, `kind: "lanna-progress"`, versión 2). Es JSON legible,
sin cifrar. Quien tenga el archivo puede leer todo lo que contiene.

| Incluye | No incluye |
|---|---|
| Fecha de exportación | Los archivos de los libros |
| Por cada libro con algo que guardar (progreso, terminado, sesiones, serie, archivado, favorito, marcadores o subrayados; los archivados siempre): huella, título, autor, formato | Rutas de archivos o de carpetas |
| Posición, porcentaje, fecha de la última lectura, fecha de terminado | Portadas |
| Todas las sesiones de lectura (inicio, segundos, páginas, porcentajes) | Preferencias del lector, meta diaria, idioma |
| Serie, archivado, fecha de favorito | Contenido de la caché |
| Marcadores con su etiqueta | |
| Subrayados con el texto subrayado, su color y tu nota | |
| Colecciones: nombre, fecha y los libros que tienen (por huella, título, autor y formato) | |

Tenlo en cuenta antes de compartirlo o de guardarlo en una carpeta sincronizada: el texto subrayado
es un fragmento del libro, y tus notas y sesiones dicen qué lees y cuándo.

**Importar progreso** fusiona el archivo con tu biblioteca: reconoce los libros por la huella (o,
si no hay huella igual, por título, autor y formato cuando un solo libro coincide) y conserva la
lectura más reciente. No borra nada, pero sí puede cambiar la serie y el estado de archivado de un
libro, que toma del archivo. Las reglas campo por campo están en el
[Plan de respaldos §4.1](../07-operacion/PLAN-DE-RESPALDOS-Y-RECUPERACION.md#41-importar-el-archivo-de-progreso). Las validaciones
están en [Seguridad §8](SEGURIDAD.md#8-importación-del-archivo-de-progreso).

## 7. Retención y borrado

Lanna no borra nada por antigüedad: no hay ninguna tarea que caduque sesiones, notas ni libros. Los
datos se quedan hasta que tú los borras.

| Acción | Qué borra | Qué conserva | Origen |
|---|---|---|---|
| **Archivar** | Nada. Solo oculta el libro de la biblioteca | Todo. Se recupera en **Ajustes › Libros archivados** | `book_repository.dart:125`, `:131` |
| **Quitar subrayado**, borrar un marcador, **Eliminar colección** | Ese subrayado (con su nota), marcador o colección | Los libros | `app_database.dart:348`, `:376`, `:421` |
| **Quitar carpeta** | De cada libro de esa carpeta: su registro, progreso, marcadores, subrayados, notas, entradas en colecciones y sesiones de lectura (en cascada); también su portada y su caché. En Android suelta el permiso sobre la carpeta | Tus archivos, intactos. La interfaz avisa antes | `book_repository.dart:61-70`; `ON DELETE CASCADE` en `tables.dart` |
| **Eliminar del dispositivo** | El archivo del libro y todos sus datos en Lanna, como al quitar carpeta | Nada de ese libro. No se puede deshacer; pide confirmación | `book_repository.dart:281-288` |
| Borrar un libro importado en una versión antigua (**Eliminar** en su ficha) | Su copia interna, su portada, su caché y todos sus datos en Lanna, en cascada, como al quitar carpeta. En un libro que está en una carpeta, ese mismo botón solo lo archiva | — | `book_repository.dart:267-279` |
| Desinstalar en Android | El sistema borra el almacenamiento privado de la app: base de datos, portadas y caché | Tus libros. Al reinstalar no vuelve nada: Android no copia los datos de Lanna | Comportamiento de Android y `AndroidManifest.xml` |
| Desinstalar en Windows | Los archivos del programa y la caché. Si respondes **Sí** a "¿Borrar también tus datos de Lanna?", también `lanna.sqlite` en Documentos y las portadas en `%APPDATA%\Lanna\Lanna` | Tus libros. Si respondes **No** (lo propuesto), la base de datos y las portadas | `windows/installer/lanna.iss` (`[UninstallDelete]`, `CurUninstallStepChanged`) |
| Quitar Lanna en Linux | Lo que borres tú (se distribuye como `.tar.gz` y AppImage, sin desinstalador) | La base de datos y los datos en los directorios XDG | `scripts/release-linux.sh` |

Lo que no se puede hacer desde la app hoy:

- Borrar solo las estadísticas o las sesiones de lectura de un libro sin quitar el libro.
- Borrar todos los datos de Lanna de una vez. Se hace desde el sistema: en Android con **Borrar datos** de
  la app o desinstalando; en Windows, desinstalando y respondiendo **Sí** a la pregunta; en Linux, a mano
  (decisión del mantenedor, 2026-12-24: sin botón en la app por ahora).
- Borrar de forma segura: SQLite marca como libre el espacio de las filas borradas, pero no lo
  sobrescribe en el acto, y Lanna no ejecuta `VACUUM` ni activa `secure_delete`. Restos de lo borrado
  pueden seguir en el archivo `lanna.sqlite` hasta que se reutilice ese espacio.
- Retirar datos de un archivo de progreso que ya exportaste.

## 8. Permisos del dispositivo

| Plataforma | Qué pide | Para qué | Si lo niegas |
|---|---|---|---|
| Android | Acceso a una carpeta concreta, en el selector del sistema (SAF), con lectura y escritura | Leer los libros de esa carpeta. La escritura solo se usa para **Eliminar del dispositivo** | Sin la carpeta no hay libros. Sin escritura, todo funciona salvo borrar archivos: la app avisa con «Lanna no tiene permiso para borrar en esa carpeta. Vuelve a añadir la carpeta desde la Biblioteca para concederlo.» |
| Android | Nada más: ni almacenamiento general, ni internet, ni cámara, ni ubicación | — | — |
| Android | Mantener la pantalla encendida (`wakelock_plus`), solo si activas la opción en el lector | Que la pantalla no se apague mientras lees | No requiere permiso en tiempo de ejecución |
| Windows y Linux | Ningún permiso: corre con los de tu usuario | — | — |

El detalle del canal que usa Android para las carpetas está en
[Seguridad §7](SEGURIDAD.md#7-permisos-de-android-y-el-canal-lannasaf).

## 9. Funciones planificadas

- **Sincronización con Google Drive:** *Planificado*. Existe el interruptor `driveSyncEnabled = false`
  en `lib/core/features.dart` y una carpeta `lib/data/drive/` vacía. No aparece en la interfaz y no
  hay código que se conecte a Drive.
- La regla 34 de [`AGENTS.md`](../../AGENTS.md) fija cómo tendrá que ser: solo se conectará a internet
  si tú la activas, y solo para esa función. Cuando llegue, este documento tendrá que decir qué datos
  se suben, a qué cuenta y cómo se borran.

## 10. Tus derechos sobre los datos

Como los datos solo están en tu dispositivo, los controlas tú:

- **Ver tus datos:** en la app (biblioteca, marcadores, subrayados, **Estadísticas**) o exportándolos
  con **Exportar progreso**, que da un JSON legible.
- **Corregirlos:** editando notas, colecciones, series y el estado de terminado desde la app.
- **Borrarlos:** con las acciones de [§7](#7-retención-y-borrado). Para borrarlo todo: en Android,
  **Borrar datos** de la app o desinstalar; en Windows, desinstalar y responder **Sí** a la pregunta; en
  Linux, borrar los archivos de [§4](#4-dónde-se-guardan).
- **Llevártelos:** **Exportar progreso** e **Importar progreso** en otro dispositivo.

El mantenedor no tiene tus datos, así que no puede consultarlos ni borrarlos por ti.

## 11. Requisitos legales por confirmar

Ninguna norma se declara cumplida desde el código. Según dónde se distribuya la app, podrían ser
relevantes, por ejemplo, el RGPD en la Unión Europea o, en Chile, la Ley 19.628 y la Ley 21.719.
Algunas tiendas de apps piden además una declaración de datos o un enlace a una política de
privacidad.

No verificable: si se necesita una política de privacidad pública (por ejemplo, para publicar en
Google Play) y si alguien con formación legal revisó qué normas aplican — responde: mantenedor.

## 12. Historial del documento

| Fecha | Versión | Cambio |
|---|---|---|
| 2026-12-19 | `0.1.0+1` | Primera versión, escrita desde el código |
