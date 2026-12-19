# Plan de respaldos y recuperación — Lanna

**Versión documentada:** `0.1.0+1` (sin versiones publicadas todavía) · **Última prueba de restauración:** nunca (no hay ninguna registrada)

Lanna es una app local: no tiene servidor ni cuentas, y *no hace copias automáticas de nada*. Todos los datos viven en el dispositivo. El único respaldo que ofrece la app es manual: **Exportar progreso** genera un archivo JSON con el progreso, los marcadores, los subrayados, las estadísticas y las colecciones, y **Importar progreso** lo aplica en otra instalación. El riesgo principal es que quien no exporta lo pierde todo al desinstalar en Android, al perder el dispositivo o al quitar una carpeta de la biblioteca.

Este documento es para contribuyentes y para usuarios avanzados. Explica qué datos hay y dónde, qué cubre el archivo de progreso, cómo se recupera la lectura en cada situación y cómo copiar la base entera a mano. El detalle de cada tabla y del formato del archivo está en el [modelo y diccionario de datos](../03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md). El uso paso a paso desde la interfaz está en el [manual de usuario](../10-usuario/MANUAL-DE-USUARIO.md).

Lo de este documento es *Observado* en el código, salvo lo que se marca de otra forma. Nada se ejecutó para escribirlo: ni la app, ni las pruebas, ni una restauración.

## Índice

1. [Objetivos de recuperación](#1-objetivos-de-recuperación)
2. [Inventario de lo que hay que proteger](#2-inventario-de-lo-que-hay-que-proteger)
3. [Respaldos](#3-respaldos)
4. [Restauración](#4-restauración)
5. [Escenarios de pérdida](#5-escenarios-de-pérdida)
6. [Pruebas de restauración](#6-pruebas-de-restauración)
7. [Riesgos y mejoras pendientes](#7-riesgos-y-mejoras-pendientes)

## 1. Objetivos de recuperación

Lanna no tiene un responsable de sistemas ni un servicio que restaurar: cada usuario decide cuándo respalda. Por eso no hay RPO ni RTO acordados.

| Activo | Cuánto se puede perder | Cuánto tarda en volver | Quién lo definió | ¿Comprobado? |
|---|---|---|---|---|
| Datos de lectura (progreso, marcadores, subrayados, notas, sesiones, colecciones) | Todo lo ocurrido desde el último archivo de progreso exportado. Sin exportación, todo | Lo que tarde el usuario en volver a añadir sus carpetas e importar el archivo | Nadie: no hay objetivo definido | No comprobado |
| Preferencias | Todas: el archivo de progreso no las incluye | Lo que tarde el usuario en volver a elegirlas | Nadie | No comprobado |
| Archivos de los libros | No dependen de Lanna: son del usuario y Lanna no los copia | — | — | — |

## 2. Inventario de lo que hay que proteger

| Activo | Qué contiene | Dónde está | ¿Se puede reconstruir? | Criticidad |
|---|---|---|---|---|
| Base de datos `lanna.sqlite` | Las 9 tablas: biblioteca, carpetas, progreso, marcadores, subrayados, notas, colecciones, sesiones de lectura y preferencias | Directorio de documentos de la app: Windows, la carpeta Documentos del usuario; Linux, el directorio XDG `DOCUMENTS` (por ejemplo `~/Documents`); Android, el directorio privado de la app (`app_flutter`), al que el usuario no tiene acceso | La biblioteca sí (volviendo a escanear las carpetas). Lo demás, solo desde un archivo de progreso o una copia de la base | Alta |
| Portadas | Una imagen por libro | `<application support>/library/covers`. Windows: `%APPDATA%\Lanna\Lanna\library\covers`; Linux: `$XDG_DATA_HOME/com.lanna.reader/library/covers` (por defecto `~/.local/share/...`) | Solo si el libro se vuelve a añadir a la biblioteca: el escaneo extrae la portada al crear el libro, no después | Baja |
| Copias de libros importados en versiones antiguas | Libros que versiones previas copiaban dentro de la app | `<application support>/library/books` | No, salvo que el usuario tenga el original | Media (solo afecta a instalaciones de versiones antiguas) |
| Caché de lectura | EPUB y CBR extraídos, conteo de páginas | `<application cache>/reader/<id del libro>`. Windows: `%LOCALAPPDATA%\Lanna\Lanna`; Linux: `$XDG_CACHE_HOME/com.lanna.reader` | Sí, se regenera al abrir el libro | Ninguna |
| Archivos de los libros | EPUB, PDF, CBZ y CBR | En las carpetas que eligió el usuario. Lanna los lee en su sitio y nunca los modifica (regla 35 de AGENTS.md) | Es responsabilidad del usuario respaldarlos | Alta, pero fuera de Lanna |
| Archivo de progreso exportado | Copia de los datos de lectura (§3.1) | Donde lo guardó el usuario | Es el respaldo | Alta |

No hay secretos ni credenciales que proteger: la app no tiene cuentas, y la sincronización con Google Drive está apagada (`driveSyncEnabled = false` en `lib/core/features.dart`) y no aparece en la interfaz.

## 3. Respaldos

| Activo | Método | Frecuencia | Dónde queda | Cifrado | Responsable | Evidencia |
|---|---|---|---|---|---|---|
| Datos de lectura | **Ajustes › Exportar progreso** (botón **Exportar**): archivo JSON | Cuando el usuario lo pide; no hay recordatorio ni copia programada | Donde elija el usuario en el diálogo de guardado. Nombre propuesto: `lanna-progreso-AAAA-MM-DD.json` | No | El usuario | Observado (`lib/features/settings/progress_backup.dart`, `lib/data/transfer/progress_transfer.dart`) |
| Base completa | Copia manual del archivo `lanna.sqlite` (§4.2) | Cuando el usuario lo haga | Donde la copie | No | El usuario | Propuesto: la app no lo ofrece y el procedimiento no se ha probado |
| Base completa en Android | Copia de seguridad del sistema de Android | La que tenga configurada el sistema | La cuenta del usuario en el sistema | Lo decide Android | El sistema operativo | No verificable: el manifiesto (`android/app/src/main/AndroidManifest.xml`) no declara `android:allowBackup`, así que se aplica el valor por defecto de Android; no se probó si una reinstalación recupera la base |

> **En revisión:** que la copia de seguridad de Android incluya la base de Lanna no es una decisión tomada (mantenedor, 2026-12-19). Hoy rige el valor por defecto del sistema; se decidirá en un cambio propio si se excluye con `android:allowBackup="false"`.

### 3.1. Qué guarda el archivo de progreso

El formato completo (campos, versión 2, validaciones) está en el [modelo de datos, §10](../03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md#10-archivo-de-progreso-lanna-progress).

| Guarda | No guarda |
|---|---|
| De cada libro: huella del contenido, título, autor y formato (para reconocerlo en otra biblioteca) | Los archivos de los libros |
| Posición de lectura, porcentaje y fecha | Las carpetas de la biblioteca |
| Si está terminado, y cuándo | Las preferencias: tema, letra, interlineado, columnas, animación, meta diaria, idioma, vista de estadísticas |
| Las sesiones de lectura (estadísticas) | La dirección de lectura elegida para cada libro |
| Serie, archivado y favorito | Las portadas y la caché |
| Marcadores, subrayados y notas | La fecha en que se añadió cada libro y la última vez que se abrió |
| Las colecciones y qué libros tienen | |

Solo se exportan los libros que tienen algo que guardar (progreso, terminado, sesiones, serie, archivado, favorito, marcadores o subrayados). Los libros archivados también se exportan.

> **Nota:** el archivo no está cifrado y contiene títulos, autores, notas y estadísticas de lectura. Guárdalo donde guardarías otros datos personales.

## 4. Restauración

### 4.1. Importar el archivo de progreso

> **Importante:** importa después de que la biblioteca tenga los libros. La importación solo aplica datos a libros que ya están en la biblioteca; los demás cuentan como «no están en esta biblioteca» y se ignoran.

1. Añade las carpetas con tus libros (**Carpetas**, o **Ajustes › Carpetas de la biblioteca**) y espera a que termine el escaneo.
2. Abre **Ajustes**. En la sección **Respaldo**, junto a **Importar progreso**, pulsa **Importar**.
3. Elige el archivo `.json` que exportaste.
4. Lee el mensaje que aparece abajo (tabla siguiente).
5. Comprueba que un libro que estabas leyendo abre en su posición, y que sus marcadores y subrayados están.
6. Vuelve a elegir tus preferencias en **Ajustes** y en el panel de apariencia del lector: no viajan en el archivo.

Puedes importar el mismo archivo más de una vez: la segunda vez no cambia nada. También puedes importar después de añadir más carpetas, para completar los libros que faltaban.

**Cómo se reconocen los libros.** Primero por su huella: una firma del contenido del archivo (su tamaño y sus primeros y últimos 256 KiB). Si el archivo es el mismo, da igual cómo se llame o en qué carpeta esté. Si no hay huella igual, Lanna prueba con título, autor y formato, solo si hay un único libro que coincida. En ese caso (por ejemplo, otra edición del mismo libro) solo se aplican el porcentaje, el terminado, las sesiones y el favorito: no la posición exacta, ni los marcadores, ni los subrayados, ni la serie, ni el archivado.

*Qué pasa si los dos lados tienen datos* (`ProgressTransfer.import`):

| Dato | Qué se conserva |
|---|---|
| Posición de lectura | La lectura más reciente (por fecha de guardado). Una fecha futura en el archivo cuenta como «ahora». Si el libro se emparejó por título y gana el archivo, la posición exacta que tenías se reemplaza por solo el porcentaje |
| Terminado | Si cualquiera de los dos lo tiene terminado, queda terminado. Importar nunca desmarca |
| Sesiones de lectura | Las de los dos, sin duplicar (una sesión que empieza en el mismo segundo se considera la misma) |
| Favorito | Si cualquiera de los dos lo tiene como favorito, queda como favorito. Importar nunca lo quita |
| Serie | La del archivo, si trae una |
| Archivado | El valor del archivo, en los dos sentidos: puede archivar o desarchivar un libro |
| Marcadores y subrayados | Los de los dos, sin duplicar (mismo identificador o misma posición). Importar no borra ni modifica los que ya tienes: si cambiaste una nota en un dispositivo, el otro conserva la suya |
| Colecciones | Se juntan: una colección se reconoce por su identificador o por su nombre, y se le añaden los libros que falten. Importar nunca quita libros de una colección ni la renombra |

Importar nunca borra filas (marcadores, subrayados, sesiones, colecciones): solo añade o actualiza. Lo que sí puede pisar es la posición de lectura, la serie y el archivado, según la tabla. Una importación no se deshace volviendo a importar un archivo anterior: solo restaurando una copia de la base (§4.2).

*Mensajes* (`lib/features/settings/progress_backup.dart`, textos de `lib/l10n/app_es.arb`):

| Mensaje | Causa | Qué hacer |
|---|---|---|
| **El archivo es demasiado grande** | Pesa más de 32 MiB | Comprueba que es un archivo exportado por Lanna |
| **El archivo no es un respaldo válido** | No es JSON en UTF-8 | El archivo está dañado o no es el exportado |
| **El archivo no es un respaldo de progreso de Lanna** | El JSON no tiene `"kind": "lanna-progress"` | Elige el archivo correcto |
| **El respaldo no contiene libros** | Falta la lista `books` | El archivo está incompleto |
| **El respaldo no tiene progreso para importar** | La lista `books` está vacía y ninguna colección del archivo cambió nada | Nada que hacer: el archivo no aporta datos |
| **No había progreso nuevo que importar** | Ningún libro recibió datos ni cambió ninguna colección. Puede ir junto a los recuentos de abajo (libros ya al día, que no están o entradas no válidas) | Si hay libros que no están, ver esa fila |
| «Progreso importado en N libros» | Se aplicaron datos a N libros | — |
| «N libros ya al día» | Esos libros no tenían nada más reciente en el archivo | — |
| «N libros no están en esta biblioteca» | No se encontró un libro con la misma huella ni un único libro con el mismo título, autor y formato | Añade la carpeta que los contiene, espera el escaneo e importa otra vez |
| «N entradas no válidas» | Entradas de libro dañadas o sin datos útiles. Un marcador, subrayado, sesión o colección dañados se saltan sin contarse aquí | Las demás se importaron igual |
| «N colecciones actualizadas» | Se crearon colecciones o se les añadieron libros | — |
| **No se pudo importar el progreso. Inténtalo de nuevo.** | Error inesperado al leer el archivo o al escribir en la base | Repite; si sigue, ejecuta la app con `flutter run` para ver el error en la consola |

**Evidencia:** Observado (`lib/data/transfer/progress_transfer.dart`). Existen 15 pruebas en `test/data/progress_transfer_test.dart` que cubren estas reglas; no se ejecutaron para este documento.

### 4.2. Copiar la base completa a mano (procedimiento propuesto)

> **Importante:** este procedimiento es *Propuesto*. La app no lo ofrece y nadie lo ha probado. Sirve en Windows y Linux; en Android la base está en el directorio privado de la app y no se puede copiar sin acceso de administrador. Si no estás seguro, usa **Exportar progreso**.

La copia de la base guarda todo lo que el archivo de progreso deja fuera (preferencias, carpetas, dirección de lectura, fechas de alta). Drift crea un único archivo, `lanna.sqlite`, sin modo WAL (drift_flutter 0.3.1 no lo activa), así que basta con copiar ese archivo con la app cerrada.

*Hacer la copia*

1. Cierra Lanna del todo.
2. Copia la base y, si quieres conservar las portadas, la carpeta `library`.

   En Windows (PowerShell):
   ```powershell
   $destino = "D:\respaldo-lanna"
   New-Item -ItemType Directory -Force $destino
   Copy-Item "$([Environment]::GetFolderPath('MyDocuments'))\lanna.sqlite" $destino
   Copy-Item "$env:APPDATA\Lanna\Lanna\library" "$destino\library" -Recurse
   ```

   En Linux:
   ```bash
   destino=~/respaldo-lanna
   mkdir -p "$destino"
   cp "$(xdg-user-dir DOCUMENTS)/lanna.sqlite" "$destino/"
   cp -r "${XDG_DATA_HOME:-$HOME/.local/share}/com.lanna.reader/library" "$destino/"
   ```
3. Comprueba la copia, si tienes `sqlite3` instalado:
   ```bash
   sqlite3 lanna.sqlite "PRAGMA integrity_check; PRAGMA user_version;"
   ```
   Tiene que responder `ok` y la versión del esquema (`20` en esta versión de la app).

*Restaurar la copia*

> **Importante:** restaurar reemplaza la base actual entera. Lo que hayas leído después de hacer la copia se pierde. Si dudas, exporta antes el progreso actual para poder importarlo después.

1. Cierra Lanna del todo.
2. Copia `lanna.sqlite` a su sitio (la carpeta Documentos en Windows, el directorio XDG `DOCUMENTS` en Linux), reemplazando el que haya.
3. Si copiaste las portadas, devuelve la carpeta `library` a `%APPDATA%\Lanna\Lanna\` (Windows) o a `$XDG_DATA_HOME/com.lanna.reader/` (Linux).
4. Abre Lanna y comprueba que la biblioteca, el progreso y las preferencias están.

Limitaciones de este procedimiento:

- **Las rutas son absolutas.** La base guarda la ruta completa de cada carpeta, de cada libro y de cada portada. En la misma máquina y la misma cuenta todo vuelve igual. En otra máquina o con otro nombre de usuario:
  - Las carpetas antiguas no se encuentran y sus libros quedan como **No disponible**, pero conservan sus datos.
  - Si añades la carpeta en su ruta nueva, el escaneo reconoce cada libro por su huella y lo mueve a la carpeta nueva con todo su progreso (`LibraryScanner._relocate`). Después puedes quitar la carpeta antigua, que ya no tendrá libros. No quites la carpeta antigua *antes* de escanear la nueva: borrarías sus libros con todos sus datos.
  - Las portadas no aparecen si la ruta de `%APPDATA%` o de `$XDG_DATA_HOME` cambió, y Lanna no las vuelve a generar.
- **No restaures una base de una versión más nueva de Lanna en una versión más vieja.** El código no define qué hacer al bajar de versión (*No verificable*).
- **No mezcles bases entre Android y escritorio.** Las ubicaciones de Android son URIs `content://` que no valen en otro sistema.

### 4.3. Restaurar los archivos de los libros

Lanna no guarda los libros: los lee en su sitio. Si se pierden, hay que recuperarlos del respaldo propio del usuario. Al devolverlos a una carpeta de la biblioteca (o a otra) y escanear, Lanna los reconoce por su huella y recupera sus datos, siempre que el libro siga en la base (por ejemplo, marcado como **No disponible**).

### 4.4. Reconstruir desde cero

Si no hay ni archivo de progreso ni copia de la base:

1. Instala Lanna.
2. Añade las carpetas con tus libros. El escaneo recrea la biblioteca con títulos, autores, portadas y series.
3. El progreso, los marcadores, los subrayados, las notas, las estadísticas y las colecciones no se pueden reconstruir.

## 5. Escenarios de pérdida

| Escenario | Qué se pierde | Qué se conserva | Cómo se recupera |
|---|---|---|---|
| **Archivar** un libro o una serie | Nada | Todo; el archivo sigue en su carpeta | Restaurarlo desde **Ajustes › Libros archivados** |
| El archivo de un libro se mueve, se renombra o desaparece | Nada | El libro queda como **No disponible** con todos sus datos | Devolver el archivo a cualquier carpeta de la biblioteca y escanear: se reconoce por su huella |
| Una carpeta deja de estar accesible (disco desconectado, permiso perdido) | Nada | Sus libros quedan como **No disponible** | Volver a conectar la carpeta y escanear |
| **Quitar carpeta** | Todos sus libros y, de cada uno, progreso, marcadores, subrayados, notas, sesiones de lectura y pertenencia a colecciones; también portadas y caché. La app avisa antes, aunque el aviso no menciona las sesiones ni las colecciones | Los archivos de los libros (no se tocan) y las colecciones en sí (vacías de esos libros) | Solo con un archivo de progreso exportado antes: volver a añadir la carpeta, escanear e importar |
| **Eliminar del dispositivo** | El archivo del libro y todos sus datos en Lanna (progreso, marcadores, subrayados, sesiones, pertenencia a colecciones). Se pide confirmación | — | El archivo, solo desde el respaldo propio del usuario. Los datos, importando un archivo de progreso después de recuperar el libro |
| Borrar una colección | La colección y la lista de sus libros | Los libros y sus datos | Importar un archivo de progreso que la tenga |
| Actualizar Lanna | Nada: las migraciones añaden columnas y tablas sin tocar los datos (regla 36 de AGENTS.md) | Todo | — |
| Desinstalar en *Android* | Todo: Android borra el directorio privado de la app (base, portadas, caché). Los libros de tus carpetas no se tocan | Los archivos de los libros | Reinstalar, añadir las carpetas e importar el último archivo de progreso. Si la copia de seguridad de Android restaura la app, puede que vuelva la base (*No verificable*, §3) |
| Desinstalar en *Windows* | Nada de los datos: el instalador (`windows/installer/lanna.iss`) no tiene sección `[UninstallDelete]`, así que solo quita los archivos del programa | `Documentos\lanna.sqlite`, `%APPDATA%\Lanna\Lanna` y `%LOCALAPPDATA%\Lanna\Lanna` | Reinstalar: la app vuelve a abrir la misma base. Para borrar todo, eliminar esas tres ubicaciones a mano |
| Quitar Lanna en *Linux* | Nada de los datos: se distribuye como `.tar.gz` y AppImage, sin desinstalador | `lanna.sqlite` en el directorio XDG `DOCUMENTS`, `$XDG_DATA_HOME/com.lanna.reader` y `$XDG_CACHE_HOME/com.lanna.reader` | Volver a instalar: abre la misma base. Para borrar todo, eliminar esas ubicaciones a mano |
| Cambiar de dispositivo | Las preferencias y la dirección de lectura por libro (no viajan en el archivo) | Lo que tenga el archivo de progreso | En el dispositivo viejo: **Exportar progreso**. En el nuevo: añadir las carpetas con *los mismos archivos*, esperar el escaneo e **Importar progreso** (§4.1). Con otra edición de un libro solo viaja el porcentaje |
| Dispositivo perdido o roto | Todo lo de ese dispositivo | Lo que esté en un archivo de progreso o en una copia de la base guardados fuera de él | Como «cambiar de dispositivo», desde el último archivo guardado fuera |
| La base se borra o se daña | Todo lo de la base | Los libros | Lanna crea una base vacía si no encuentra el archivo. Restaurar una copia (§4.2) o reconstruir e importar (§4.4). Qué hace la app con una base dañada no se ha comprobado (*No verificable*) |
| Se borra la caché del sistema | Nada | Todo | Se regenera al abrir cada libro |

> **Pregunta abierta:** ¿desinstalar en Windows debe conservar los datos (como hoy) o preguntar si se borran? El instalador sugiere que se conservan a propósito o por omisión, sin que lo diga en ninguna parte (responde: mantenedor).

## 6. Pruebas de restauración

No hay ninguna restauración probada a mano y registrada: ni la importación de un archivo de progreso entre dos dispositivos reales, ni la copia manual de la base.

Lo que existe son pruebas automáticas de la importación en `test/data/progress_transfer_test.dart` (gana la lectura más reciente, reimportar no cambia nada, emparejamiento por título único, entradas dañadas, sesiones futuras, colecciones, versión futura del archivo…) y de las migraciones en `test/data/migration_test.dart`. Son *Observado*: existen, pero no se ejecutaron para este documento.

| Fecha | Qué se restauró | Resultado | Tiempo | Quién |
|---|---|---|---|---|
| — | Nunca se ha registrado una prueba | — | — | — |

Antes de publicar la primera versión conviene hacer al menos una prueba de cada procedimiento y anotarla en esta tabla (*Propuesto*):

1. Exportar en Android e importar en Windows con los mismos libros: comprobar posición, marcadores, subrayados con nota, sesiones y colecciones.
2. Importar en una biblioteca donde un libro es otra edición: comprobar qué llega.
3. Copiar y restaurar `lanna.sqlite` en la misma máquina (§4.2).

## 7. Riesgos y mejoras pendientes

Todo lo de esta sección es *Propuesto* o *En revisión*: no describe lo que la app hace hoy, sino lo que podría fallar o mejorar.

| Riesgo | Por qué importa | Mejora propuesta |
|---|---|---|
| No hay copias automáticas ni recordatorios | Quien nunca exporta pierde todo al desinstalar en Android o al perder el dispositivo | Recordar exportar cada cierto tiempo, o guardar una copia automática del archivo de progreso en una carpeta que elija el usuario |
| **Quitar carpeta** es irreversible y borra en cascada | Un toque confundido con «dejar de ver» borra todo el historial de esos libros | Ofrecer exportar antes de quitar, y completar el aviso con sesiones y colecciones (regla 36) |
| El archivo de progreso no lleva preferencias ni dirección de lectura | Al cambiar de dispositivo hay que volver a configurar todo | Añadirlas en una versión 3 del formato |
| PDF o cómic emparejado solo por título | El progreso llega sin posición exacta y el motor ignora el porcentaje: abre en la página 1 y puede guardar esa posición encima (*En revisión*, ver el [modelo de datos, §10.5](../03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md#105-posibles-problemas-observados)) | Que los motores de PDF y cómic abran en la página que corresponde al porcentaje cuando no hay localizador |
| Subrayados de PDF de muchas líneas | Su localizador supera los 512 caracteres que acepta la importación y se descartan sin aviso (*En revisión*) | Subir el límite para subrayados, o contarlos como entradas no válidas |
| La carpeta Documentos de Windows puede estar sincronizada con OneDrive | La base quedaría dentro de una carpeta sincronizada. Si dos equipos usan la misma cuenta, el mismo archivo SQLite podría pisarse (*No verificable*: no se probó) | Guardar la base en `%APPDATA%` (cambio de ubicación con migración de archivo) |
| Copia de seguridad de Android sin decidir | No se sabe si una reinstalación recupera la base, ni si se quiere | Decidirlo y declararlo en el manifiesto (§3) |
| Ninguna restauración probada | No se sabe cuánto tarda ni si funciona de punta a punta en dispositivos reales | Hacer las pruebas del §6 y registrarlas |
