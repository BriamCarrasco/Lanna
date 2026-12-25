# Guía de desarrollo — Lanna

**Versión documentada:** `0.1.0+1` (`pubspec.yaml`; todavía no hay versiones publicadas)

Esta guía es para quien quiere programar en Lanna: preparar el equipo, compilar y ejecutar la app, entender dónde va cada cosa y hacer un cambio que cumpla las reglas del proyecto. Antes de tocar el lector o la base de datos, lee el [documento de arquitectura](../02-arquitectura/DOCUMENTO-DE-ARQUITECTURA.md). Las reglas obligatorias están en [`AGENTS.md`](../../AGENTS.md), que manda sobre esta guía. Cómo proponer un cambio está en [`CONTRIBUTING.md`](../../CONTRIBUTING.md). Cómo se compila y se firma un release está en la [guía de publicación](../06-despliegue/GUIA-DE-PUBLICACION.md). El detalle de cada prueba está en el [plan de pruebas](../08-pruebas/PLAN-DE-PRUEBAS.md).

**Evidencia:** todo lo de este documento es *Observado* en el código y la configuración del repositorio, salvo lo marcado. Nadie siguió estos pasos en un equipo limpio para escribir esta guía, y no hay ejecuciones de las pruebas registradas.

## Índice

1. [Requisitos del equipo de desarrollo](#1-requisitos-del-equipo-de-desarrollo)
2. [Levantar el proyecto en local](#2-levantar-el-proyecto-en-local)
3. [Estructura del repositorio](#3-estructura-del-repositorio)
4. [Comandos del día a día](#4-comandos-del-día-a-día)
5. [Convenciones](#5-convenciones)
6. [Cómo hacer un cambio](#6-cómo-hacer-un-cambio)
7. [Pruebas y calidad](#7-pruebas-y-calidad)
8. [Rendimiento del paso de página](#8-rendimiento-del-paso-de-página)
9. [Definición de terminado](#9-definición-de-terminado)
10. [Depuración](#10-depuración)
11. [Problemas frecuentes al desarrollar](#11-problemas-frecuentes-al-desarrollar)

## 1. Requisitos del equipo de desarrollo

Lanna se publica para Android, Windows y Linux. La carpeta `macos/` existe, pero no se publica ni se prueba, y no hay carpetas `ios/` ni `web/`. Necesitas Flutter y las herramientas de al menos una de esas plataformas.

### 1.1. Comunes a todas las plataformas

| Herramienta | Versión | Para qué | Cómo comprobarla |
|---|---|---|---|
| Flutter (canal stable) | 3.47 o superior. El CI de Linux usa 3.47.2 (`.github/workflows/linux.yml`) | Compilar, ejecutar, analizar y probar | `flutter --version` |
| Dart | ^3.13.2 (`pubspec.yaml`, `environment.sdk`). Viene con Flutter | Formato y generación de código | `dart --version` |
| Git | Cualquiera reciente | Clonar el repositorio | `git --version` |
| Conexión a internet en el primer build | — | `pdfium_dart`, que llega con `pdfrx`, descarga los binarios de PDFium desde `github.com/bblanchon/pdfium-binaries` al compilar para Android, Windows y Linux | — |

Ejecuta `flutter doctor` y deja sin errores la plataforma que vayas a usar (`README.md` lo pide así).

### 1.2. Windows

| Requisito | Por qué |
|---|---|
| Visual Studio 2022 (o Build Tools 2022) con la carga de trabajo de desarrollo para el escritorio con C++ | Es lo que Flutter usa para compilar apps de escritorio en Windows. `flutter doctor` dice si falta algo |
| Modo de desarrollador de Windows activado | El README de `pdfrx` 2.5.0 lo exige: el build usa enlaces simbólicos y falla sin él. Después de activarlo hay que reiniciar el equipo |

No hace falta NuGet: los únicos plugins nativos de Windows son `url_launcher_windows` y `jni` (`windows/flutter/generated_plugins.cmake`), y ninguno lo usa.

Para leer CBR, Lanna usa la libarchive que trae Windows 10 y 11 (`archiveint.dll`, `lib/data/comic/libarchive.dart`). No hay que instalar nada.

### 1.3. Linux

Los paquetes que instala el CI en Ubuntu 22.04 (`.github/workflows/linux.yml`):

```bash
sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev
```

| Paquete | Para qué |
|---|---|
| `clang`, `cmake`, `ninja-build`, `pkg-config` | Compilar el ejecutable de escritorio |
| `libgtk-3-dev` | La ventana de la app (`pkg_check_modules(GTK REQUIRED … gtk+-3.0)` en `linux/CMakeLists.txt`) |
| `liblzma-dev`, `libstdc++-12-dev` | Los instala el CI para el build |
| libarchive (`libarchive.so.13`) | Leer CBR. Lanna carga la del sistema en tiempo de ejecución, no la incluye. Sin ella la app arranca, pero no abre CBR, y los dos casos CBR (RAR4 y RAR5) de `test/data/comic_book_test.dart` se saltan con el motivo `sin libarchive` |

En otras distribuciones busca los paquetes equivalentes. El ejecutable se llama `lanna` y el identificador de la app es `com.lanna.reader` (`linux/CMakeLists.txt`).

### 1.4. Android

| Requisito | Detalle |
|---|---|
| Android SDK (por ejemplo, con Android Studio) | `compileSdk`, `minSdk`, `targetSdk` y la versión del NDK salen de Flutter (`flutter.compileSdkVersion`, etc., en `android/app/build.gradle.kts`). Con Flutter 3.47.2, `minSdk` es 24 (Android 7.0): Lanna no fija uno propio |
| JDK 17 o superior | El proyecto compila Java y Kotlin para la versión 17 (`JavaVersion.VERSION_17`, `JvmTarget.JVM_17`). `flutter doctor` dice qué JDK usa |
| Gradle | Lo descarga el wrapper: `android/gradle/wrapper/gradle-wrapper.properties` apunta a Gradle 9.3.1. Android Gradle Plugin 9.1.0 y Kotlin 2.4.0 (`android/settings.gradle.kts`) |
| Un dispositivo o emulador | Para ejecutar. Las mediciones de rendimiento se hacen en un dispositivo real (ver [§8](#8-rendimiento-del-paso-de-página)) |

No necesitas ninguna clave para desarrollar. Los builds de debug usan la clave de debug. Si un build de release no encuentra la configuración de firma del mantenedor, Gradle avisa y lo firma con la de debug (`android/app/build.gradle.kts`). La firma de release es del mantenedor y está fuera de esta guía (ver la [guía de publicación](../06-despliegue/GUIA-DE-PUBLICACION.md)).

En Android los CBR se leen con libarchive 3.8.11, que el build compila como `liblanna_archive.so` desde `android/app/src/main/cpp/CMakeLists.txt`. El primer build descarga el código fuente de GitHub y comprueba su SHA-256, así que necesita red. Para cambiar de versión hay que cambiar la URL y la huella a la vez, y actualizar `assets/licenses/libarchive/COPYING.txt` y `ATTRIBUTION.md`.

## 2. Levantar el proyecto en local

1. Clona el repositorio:

   ```bash
   git clone https://github.com/BriamCarrasco/Lanna.git
   cd Lanna
   ```

2. Descarga las dependencias:

   ```bash
   flutter pub get
   ```

3. Comprueba que tienes un destino disponible:

   ```bash
   flutter devices
   ```

4. Ejecuta la app en tu plataforma:

   ```bash
   flutter run -d windows
   flutter run -d linux
   flutter run -d <id-del-dispositivo-android>
   ```

   El primer build tarda más: compila el código nativo y descarga PDFium.

5. Comprueba que funciona. La app abre en **Inicio**, con la barra lateral (en pantallas anchas) o la barra inferior (en el teléfono). Sin libros, la biblioteca está vacía. Para probar la lectura, añade una carpeta con libros desde la biblioteca. Usa libros de dominio público.

No hay variables de entorno que configurar, ni servidor, ni cuentas: Lanna funciona sin conexión y guarda todo en el dispositivo. No hay datos de ejemplo: la base de datos empieza vacía.

El código generado (`lib/data/local/app_database.g.dart` y `lib/l10n/app_localizations*.dart`) está en el repositorio, así que no hace falta generarlo para compilar. Las traducciones se regeneran solas al compilar (`generate: true` en `pubspec.yaml`).

> **Importante:** en escritorio, la base de datos de la app (`lanna.sqlite`) está en la carpeta Documentos del usuario en Windows y en el directorio XDG `DOCUMENTS` en Linux, y no depende del modo de compilación. Si tienes Lanna instalada en el mismo equipo, `flutter run` usa la misma base de datos que la app instalada. Haz una copia de `lanna.sqlite` antes de probar migraciones.

| Dato | Dónde se guarda |
|---|---|
| Base de datos | `lanna.sqlite`, en `getApplicationDocumentsDirectory()`. En Android, en el directorio privado de la app |
| Portadas | `<application support>/library/covers`. En Windows `%APPDATA%\Lanna\Lanna`; en Linux `$XDG_DATA_HOME/com.lanna.reader` |
| Caché de lectura (EPUB y CBR extraídos) | `<application cache>/reader/<bookId>` |
| Libros del usuario | Donde estén. Lanna los lee en su sitio y nunca los modifica (regla 35) |

## 3. Estructura del repositorio

```
.
├── lib/
│   ├── main.dart              punto de entrada: licencias incluidas, sonda de rendimiento y ProviderScope
│   ├── app.dart               LannaApp: tema, idioma y router
│   ├── perf_probe.dart        sonda de tiempos de frame (LANNA_PERF, §8.1)
│   ├── core/                  sin dependencias de data/ ni features/ (salvo router/)
│   │   ├── router/            app_router.dart: todas las rutas de go_router
│   │   ├── theme/             tokens.dart (espaciado, radios, tipografía, sombras, movimiento)
│   │   │                      y app_theme.dart (colores de la interfaz, fuentes y tema)
│   │   ├── widgets/           widgets compartidos: FocusTap, Pressable, TapSemantics, diálogos y menús
│   │   ├── bundled_licenses.dart   muestra las licencias de assets/licenses/
│   │   ├── features.dart      interruptores de funciones (driveSyncEnabled = false)
│   │   └── text_search.dart   búsqueda de texto sin tildes ni mayúsculas
│   ├── data/                  sin Flutter de interfaz ni features/
│   │   ├── epub/              lectura propia de EPUB (paquete, estilos, fuentes, WOFF)
│   │   ├── comic/             CBZ y CBR (libarchive por FFI)
│   │   ├── import/            huella del contenido (fingerprint.dart)
│   │   ├── library/           carpetas, escaneo, metadatos y series; SAF en Android
│   │   ├── local/             base de datos Drift: tables.dart, app_database.dart y su .g.dart
│   │   ├── models/            book_format.dart (formatos de libro)
│   │   ├── storage/           lectura por rangos de archivos
│   │   ├── transfer/          exportar e importar el progreso
│   │   ├── book_repository.dart    acceso a la biblioteca y providers de Riverpod
│   │   └── read_limits.dart   límites para archivos hostiles
│   ├── features/              pantallas, una carpeta por área
│   │   ├── home/  library/  settings/  stats/
│   │   └── reader/            una sola pantalla de lectura (reader_screen.dart) y un motor por formato:
│   │                          native/ (EPUB), pdf/, comic/, fixed/; widgets/ con paneles y barras
│   └── l10n/                  app_es.arb (plantilla), app_en.arb y el código generado
├── test/                      pruebas por área; test/support/ con los ayudantes (§7.3)
├── integration_test/          prueba de rendimiento del paso de página (§8.2)
├── test_driver/               perf_driver.dart, el driver de flutter drive
├── assets/                    logo, fuentes (Manrope, Newsreader) y licencias de terceros
├── shaders/                   page_curl.frag, el paso de página con curl
├── android/ windows/ linux/   proyectos nativos; instalador de Windows en windows/installer/,
│                              empaquetado de Linux en linux/packaging/
├── macos/                     existe, pero no se publica
├── scripts/                   release.ps1, release-linux.sh y sonar.ps1
└── .github/workflows/         linux.yml (build de Linux en tags v* o a mano)
```

| Quieres añadir… | Va en |
|---|---|
| Una pantalla | `lib/features/<área>/`, con su ruta en `lib/core/router/app_router.dart` |
| Lectura de un formato o de un archivo | `lib/data/` (`epub/`, `comic/`…), acotada con `ReadLimits` |
| Una tabla o una columna | `lib/data/local/tables.dart` y la migración en `app_database.dart` ([§6.4](#64-añadir-una-tabla-o-una-columna)) |
| Un texto visible | `lib/l10n/app_es.arb` y `app_en.arb` ([§6.3](#63-añadir-un-texto-traducido)) |
| Un color, tamaño o estilo | `lib/core/theme/` ([§5.2](#52-tema-y-tokens)) |
| Una función del lector | Al motor, como capacidad. La pantalla la muestra si el motor la ofrece (regla 40; ver la [arquitectura](../02-arquitectura/DOCUMENTO-DE-ARQUITECTURA.md)) |
| Una prueba | `test/<área>/<nombre>_test.dart`, con los ayudantes de `test/support/` |

## 4. Comandos del día a día

| Comando | Qué hace | Cuándo se usa |
|---|---|---|
| `flutter pub get` | Descarga las dependencias de `pubspec.yaml` | Al clonar y al cambiar dependencias |
| `flutter run -d <destino>` | Compila en modo debug y ejecuta | Para desarrollar |
| `dart format lib test integration_test` | Da formato al código | Antes de cada commit |
| `dart format --output=none --set-exit-if-changed lib test integration_test` | Comprueba el formato sin cambiar nada | Antes de cada commit o PR (regla 28) |
| `flutter analyze` | Analizador y lints de `analysis_options.yaml` | Antes de cada commit o PR (regla 28) |
| `flutter test` | Todas las pruebas unitarias y de widgets de `test/` | Antes de cada commit o PR (regla 28) |
| `flutter test test/data/migration_test.dart` | Las pruebas de un archivo | Mientras trabajas en un área |
| `flutter test --name "<texto>"` | Las pruebas cuyo nombre coincide | Para repetir una prueba concreta |
| `dart run build_runner build --delete-conflicting-outputs` | Regenera el código de Drift (`app_database.g.dart`) | Después de tocar tablas o la base de datos |
| `flutter gen-l10n` | Regenera `lib/l10n/app_localizations*.dart` desde los ARB | Después de tocar un ARB (también corre al compilar) |
| `flutter clean` | Borra `build/` y lo generado por Flutter | Cuando un build nativo queda en mal estado |
| `dart run flutter_launcher_icons` | Regenera los iconos de Android y Windows desde `assets/logo/lanna.png` | Solo si cambia el logo |
| `dart run flutter_native_splash:create` | Regenera la pantalla de arranque de Android | Solo si cambia el logo o el color de arranque |
| `.\scripts\sonar.ps1` | Análisis con un SonarQube local ([§7.5](#75-sonarqube-opcional)) | Opcional |

Los scripts de release (`scripts/release.ps1` y `scripts/release-linux.sh`) son del mantenedor y están en la [guía de publicación](../06-despliegue/GUIA-DE-PUBLICACION.md).

## 5. Convenciones

Las reglas completas están en [`AGENTS.md`](../../AGENTS.md). Esta sección dice cómo se aplican en el código. Lo que comprueba el analizador no se repite aquí.

### 5.1. Código

- Cabecera SPDX en cada archivo de código: `// SPDX-License-Identifier: GPL-3.0-or-later` (`#` en scripts y YAML).
- Sin comentarios salvo esa cabecera y, como mucho, uno que explique un "por qué" que no se deduce del código (regla 19), como un límite de la plataforma o un error de una librería.
- Sin `// ignore:` ni cambios en `analysis_options.yaml` para que pase el analizador (regla 13). Las únicas excepciones son los archivos generados.
- Lints estrictos (`analysis_options.yaml`): `strict-casts`, `strict-inference` y `strict-raw-types`, más reglas como `prefer_single_quotes`, `prefer_relative_imports`, `require_trailing_commas`, `unawaited_futures`, `discarded_futures` y `avoid_dynamic_calls`. Dentro de `lib/` los imports son relativos.
- Capas (regla 17): `lib/data/` no importa de `lib/features/` ni de `material`, `widgets` o `cupertino`. `lib/core/` no importa de `lib/data/` ni de `lib/features/`, salvo `lib/core/router/`. `test/architecture_test.dart` lo comprueba en cada `flutter test`.
- **Estado y navegación:** Riverpod 2 (`flutter_riverpod`) para el estado y go_router para las rutas. Los providers de la biblioteca están en `lib/data/book_repository.dart`.
- Archivos de entrada (regla 12): todo lo que lee un EPUB, PDF, CBZ o CBR se acota con `ReadLimits` (`lib/data/read_limits.dart`): 512 MB por archivo EPUB (`readAllWithin`), 20 000 entradas por archivo comprimido, 256 MB por entrada, 2 GB en total, 256 niveles de XML e imágenes de hasta 8192 × 8192 píxeles de área (ancho por alto, no por lado). Un archivo dañado devuelve un error que la interfaz muestra, nunca cierra la app.
- Nada a medias (regla 16): si una función no está lista, no aparece. Ejemplo: la sincronización con Google Drive está apagada con `driveSyncEnabled = false` en `lib/core/features.dart` y no sale en la interfaz.
- Privacidad (reglas 34 a 36): sin telemetría ni librerías que envíen datos fuera del dispositivo; nunca se modifican los archivos del usuario; ningún cambio pierde datos en silencio.

### 5.2. Tema y tokens

Colores, tamaños, espaciados y tipografías salen del tema, no se escriben en los widgets (regla 14):

| Clase | Archivo | Qué tiene |
|---|---|---|
| `LannaSpacing` | `lib/core/theme/tokens.dart` | Espaciados (`s1` = 4 … `s10` = 40) y medidas fijas (`barHeight`, `fieldHeight`…) |
| `LannaRadii` | `tokens.dart` | Radios (`xs` … `xl`, `pill`) y sus `BorderRadius` (`brMd`…) |
| `LannaType` | `tokens.dart` | Estilos de texto (`headline`, `title`, `base`, `caption`…) |
| `LannaElevation` | `tokens.dart` | Sombras |
| `LannaScrim` | `tokens.dart` | Velos translúcidos |
| `LannaMotion` | `tokens.dart` | Duraciones (`fast`, `base`, `slow`) y curva (`ease`) |
| `LannaColors`, `AppFonts`, `AppTheme` | `lib/core/theme/app_theme.dart` | Colores de la interfaz, fuentes (Manrope y Newsreader) y el `ThemeData` |
| `ReaderThemePreset`, `ReaderChrome` | `lib/features/reader/reader_theme.dart` | Los cuatro temas de lectura (claro, sepia, oscuro y negro) y los colores de las barras del lector derivados de cada uno |

La interfaz de la app es siempre oscura (`AppTheme.dark()` en `lib/app.dart`, decisión del mantenedor): no hay tema claro de la app. Los cuatro temas son del lector: un cambio en el lector tiene que verse bien en los cuatro sin casos especiales.

### 5.3. Accesibilidad

Las reglas 20 a 22 son obligatorias en toda la app. En la práctica:

- Etiqueta para el lector de pantalla en cada control, traducida y empezando por su texto visible: `tooltip`, `semanticLabel` o `Semantics`. Para controles propios, usa `FocusTap` (`label`), `Pressable` (`semanticLabel`) o `TapSemantics` (`label`), de `lib/core/widgets/`.
- **Teclado en escritorio:** todo se alcanza con Tab y se activa con Enter o Espacio. `FocusTap` y `Pressable` ya lo hacen y dibujan el contorno de foco. Al abrir un panel, el foco se mueve con `FocusNode.requestFocus`; al cerrarlo, vuelve.
- **Contraste:** 4.5:1 para texto y 3:1 para controles, en la interfaz y en los cuatro temas del lector. `test/reader/reader_settings_test.dart` lo comprueba para las barras del lector. El color nunca es la única señal.

`test/accessibility_test.dart` recorre las secciones de la app a 1400 y 400 px y falla si algo que se puede tocar no tiene nombre. Para tus pruebas, usa los ayudantes de `test/support/semantics.dart` y `test/support/keyboard.dart` ([§7.3](#73-ayudantes-de-testsupport)).

### 5.4. Anchos de ventana

La interfaz llena el espacio disponible en cualquier ancho (regla 29). Los cambios de interfaz se prueban a 400, 1275, 1919 y 2560 px. `test/layout_test.dart` comprueba que el contenido llena la ventana a 400, 760, 1275, 1919 y 2560 px, y `test/narrow_window_test.dart` que la barra y el calendario caben entre 320 y 600 px. Para ver cómo queda, puedes guardar capturas con `LANNA_SHOTS` ([§7.4](#74-capturas-de-pantalla-con-lanna_shots)).

## 6. Cómo hacer un cambio

### 6.1. Ramas y commits

- La rama principal es `main`. El historial no muestra una convención de nombres para ramas.
- Un cambio, un tema (regla 5): un commit o PR resuelve una sola cosa. Mover código y cambiar comportamiento van por separado. Si encuentras otro bug, abre un issue en vez de arreglarlo de paso.
- Mensajes en español, en presente y con prefijo (regla 30): `Feat:`, `Fix:`, `Refactor:`, `Test:`, `Docs:`, `Build:`, `CI:`, `Chore:`. La primera línea dice qué cambia para quien usa la app. Ejemplos del historial:

  ```
  Fix: el panel de búsqueda del lector se abre sin salirse de la pantalla
  Test: la búsqueda del lector se puede usar solo con el teclado
  Build: Android compila con la versión de Gradle que trae Flutter
  ```

- Los cambios de `.github/workflows/` y de `scripts/release*` van en commits o PRs propios (regla 31).
- No subas archivos de trabajo ni de herramientas (`.claude/`, `.cursor/`, `.idea/`, `build/`, notas sueltas) y no uses `--no-verify` (regla 32).
- Si una idea viene de otro proyecto, escribe tu propia solución y cita la fuente en el commit (regla 7).

### 6.2. Añadir una pantalla

Ejemplo real: el commit `ea7ba75` (*Feat: pantalla de inicio, estadísticas con vista Diario o Resumen…*) añadió la pantalla de inicio. Tocó, en este orden:

1. `lib/features/home/home_screen.dart`: la pantalla, con los textos por `context.l10n` y las medidas de `tokens.dart`.
2. `lib/core/router/app_router.dart`: la ruta `/` dentro del `ShellRoute` que envuelve las pantallas de la biblioteca con `LibraryShell`.
3. `lib/features/library/widgets/library_sidebar.dart`: la entrada en la navegación.
4. `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb` y el código generado de `lib/l10n/`.
5. `test/home/home_screen_test.dart`: la prueba de la pantalla, a varios anchos y con la opción de guardar capturas.
6. `test/narrow_window_test.dart` y `test/widget_test.dart`: los ajustes para la nueva sección.

Comprueba también que `test/layout_test.dart` y `test/accessibility_test.dart` siguen pasando con la pantalla nueva.

### 6.3. Añadir un texto traducido

Todo texto visible pasa por `lib/l10n/` (regla 15). `app_es.arb` es la plantilla (`l10n.yaml`).

1. Añade la clave en `lib/l10n/app_es.arb`. Si lleva parámetros, decláralos en su entrada `@`:

   ```json
   "booksCount": "{count, plural, =1{1 libro} other{{count} libros}}",
   "@booksCount": {
     "placeholders": {
       "count": {
         "type": "int"
       }
     }
   },
   ```

2. Añade la misma clave en `lib/l10n/app_en.arb` con el texto en inglés. Los dos archivos tienen hoy las mismas 359 claves.
3. Regenera: `flutter gen-l10n` (también corre al compilar). El código generado (`lib/l10n/app_localizations*.dart`) va en el commit y no se edita a mano.
4. Úsalo en el widget con la extensión de `lib/l10n/l10n.dart`: `context.l10n.booksCount(n)`.

Los textos tutean y son directos y breves, como el resto de la app. Si el texto es la etiqueta de un control, también sirve para el lector de pantalla ([§5.3](#53-accesibilidad)).

### 6.4. Añadir una tabla o una columna

La base de datos usa Drift. Hoy está en `schemaVersion` 22 (`lib/data/local/app_database.dart`), con migraciones incrementales desde la versión 1 en `onUpgrade`. Ejemplo real: el mismo commit `ea7ba75` pasó de la versión 19 a la 20 para añadir la columna `stats_view`:

1. **Tabla:** en `lib/data/local/tables.dart`, añade la columna o la clase de la tabla. Una columna nueva lleva un valor por defecto o es anulable, para que las filas que ya existen sigan siendo válidas:

   ```dart
   TextColumn get statsView => text().withDefault(const Constant('diary'))();
   ```

   Una tabla nueva también se añade a la lista `tables:` de `@DriftDatabase` en `app_database.dart`.

2. **Versión y migración:** en `app_database.dart`, sube `schemaVersion` en uno y añade un bloque al final de `onUpgrade`:

   ```dart
   if (step(20)) {
     await _addMissing(m, readerPrefs, readerPrefs.statsView);
   }
   ```

   `step(N)` solo corre el bloque si la subida pasa por la versión N, y `_addMissing` no hace nada si la columna ya existe. Para una tabla nueva, `await m.createTable(<tabla>)`. **Nunca edites un bloque que ya existe:** una migración publicada no se cambia (regla 18).

3. Regenera el código de Drift:

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

   `app_database.g.dart` cambia y va en el commit.

4. Prueba de migración en `test/data/migration_test.dart`:
   - En `atSchema`, quita lo nuevo cuando la versión pedida es anterior (`if (version < 20) … DROP COLUMN stats_view`). Si es una columna de `books`, añádela al mapa `_bookColumnsSince`.
   - Añade un caso que parte de la versión anterior, migra y comprueba que el dato llega y que no se pierde nada:

   ```dart
   test('de v19 a v20 llega la vista de estadísticas, en Diario', () async {
     final db = await atSchema(19);
     addTearDown(db.close);
     await db.customStatement('INSERT INTO reader_prefs (id) VALUES (0)');
     await db.migration.onUpgrade(Migrator(db), 19, 20);
     expect(await columns(db, 'reader_prefs'), contains('stats_view'));
   });
   ```

5. **Respaldo:** si el dato nuevo es del usuario (progreso, marcadores, colecciones…), decide si entra en **Exportar progreso** (`lib/data/transfer/progress_transfer.dart`). Ningún cambio debe perder datos en silencio (regla 36).

Las claves foráneas están activas (`PRAGMA foreign_keys = ON` en `beforeOpen`) y las tablas de un libro se borran en cascada con él. Una tabla nueva que cuelga de un libro sigue ese patrón (`references(Books, #id, onDelete: KeyAction.cascade)` en `tables.dart`).

### 6.5. Añadir una dependencia, una fuente o un recurso

Lanna es GPL-3.0-or-later: todo lo que entra tiene que poder distribuirse con ella (reglas 6 a 10).

1. Revisa la licencia del paquete y de lo que trae dentro (código nativo, binarios, lo que usa en cada plataforma). Se aceptan MIT, BSD, Apache-2.0, ISC, zlib, LGPL, MPL-2.0, GPL-3.0 y OFL para fuentes. Cualquier otra necesita la aprobación del mantenedor antes de entrar. Caso real: el paquete `rar` traía junrar en Android y UnrarKit en macOS, los dos con la licencia de UnRAR; acabó retirándose.
2. Añádela en `pubspec.yaml` y corre `flutter pub get`. Las licencias de los paquetes de Dart las recoge Flutter solas y aparecen en la pantalla de licencias.
3. Si distribuye algo que Flutter no recoge (binarios nativos, fuentes, recursos):
   - Anota el origen y la licencia en [`ATTRIBUTION.md`](../../ATTRIBUTION.md), en el mismo cambio.
   - Copia los textos de licencia a `assets/licenses/<nombre>/` y añade esa carpeta a `assets:` en `pubspec.yaml`. `lib/core/bundled_licenses.dart` la muestra sola en la pantalla de licencias.
   - Actualiza `test/core/bundled_licenses_test.dart`: comprueba el conjunto exacto de carpetas (`pdfium`, `libarchive`, `Manrope`, `Newsreader`) y falla si añades una sin incluirla ahí.
4. Imágenes, iconos, sonidos y archivos de prueba también van en `ATTRIBUTION.md`. Los libros de prueba son de dominio público o creados para el test. Hoy los tests generan sus archivos en memoria (por ejemplo, `buildReaderEpub` en `test/support/reader_harness.dart`).

### 6.6. Tocar el lector

El lector tiene reglas propias (37 a 41) y es donde un cambio razonable rompe más cosas:

- Una sola pantalla de lectura (`lib/features/reader/reader_screen.dart`) para todos los formatos. Las funciones se piden al motor según sus capacidades (`reader_engine.dart`, `engine_support.dart`), no con comprobaciones de formato en la pantalla.
- Mostrar u ocultar los controles no vuelve a paginar el libro.
- Durante la animación de paso de página no se hace trabajo costoso (capturas, maquetado, disco ni base de datos). Un cambio que toque el paso de página se mide antes y después ([§8](#8-rendimiento-del-paso-de-página)).
- `Paragraph` y `TextPainter` solo en el isolate principal; el maquetado largo se reparte entre frames.
- El número de página, el tiempo restante y las estadísticas son exactos o dicen que se están calculando.

## 7. Pruebas y calidad

El detalle de qué cubre cada archivo está en el [plan de pruebas](../08-pruebas/PLAN-DE-PRUEBAS.md). Aquí está cómo se corren y qué se espera de una prueba nueva.

### 7.1. Qué hay

| Tipo | Dónde | Cómo se corre |
|---|---|---|
| Unitarias y de widgets | `test/` (54 archivos de prueba, 524 casos, y 3 ayudantes en `test/support/`) | `flutter test` |
| Rendimiento del paso de página | `integration_test/page_turn_perf_test.dart` | `flutter drive`, a mano ([§8.2](#82-prueba-de-rendimiento-con-flutter-drive)) |

Los dos casos CBR de `test/data/comic_book_test.dart` se saltan si libarchive no carga en el equipo. Estas cifras son las de un clon limpio: una carpeta de trabajo puede tener pruebas ignoradas por git, y entonces sus totales no coinciden.

No hay CI que corra las pruebas en cada PR: el único workflow (`.github/workflows/linux.yml`) compila Linux al subir un tag `v*` o a mano. Por eso las comprobaciones de la regla 28 las corres tú, y dices en el PR cuáles corriste.

### 7.2. Qué se espera de una prueba

- Protege un comportamiento que un cambio razonable podría romper y que ninguna otra prueba cubre (regla 23). No se prueba el cableado, constantes ni el comportamiento de Flutter o de una librería.
- Comprueba relaciones ("cabe en el ancho", "la posición avanzó"), no valores exactos elegidos por nosotros ni tiempos (regla 24).
- Un arreglo de bug trae una prueba que falla sin el arreglo. Si el bug era un cierre con un archivo de entrada, ese archivo (generado en el test) se añade a `test/data/hostile_files_test.dart` (regla 25).
- Nunca se borra, se debilita ni se salta una prueba para que pase (regla 26).
- Las bases de datos de prueba son en memoria: `AppDatabase.forTesting(NativeDatabase.memory())`, y se inyectan con `appDatabaseProvider.overrideWithValue(db)`.

### 7.3. Ayudantes de `test/support/`

Las pruebas de pantalla usan estos ayudantes (regla 27):

| Archivo | Ayudante | Para qué |
|---|---|---|
| `reader_harness.dart` | `readerTest(descripción, (tester, h) async {…})` | Prueba de widget del lector: prepara el entorno, ejecuta y desmonta |
| | `setUpReader()` → `ReaderHarness` | Carpeta temporal, base de datos en memoria y falsos de `path_provider` (`FakePathProvider`) y `wakelock_plus` (`FakeWakelock`); lo deshace al terminar |
| | `h.seedBook(chapters: […])`, `h.seedComic(pages: […])` | Crea un EPUB o un CBZ de prueba y lo registra en la base de datos |
| | `h.pumpReader(tester, size: …)` | Monta `ReaderScreen` en español con el tamaño pedido y espera a que pagine |
| | `h.turnForward(tester, back: …)`, `h.setAnimation(modo)`, `h.corrupt()`, `h.bookmarks()` | Pasar página con el teclado, elegir la animación, dañar el archivo y leer los marcadores |
| | `buildReaderEpub(…)`, `buildComicZip(…)`, `chapterXhtml(…)`, `solidPng(w, h)`, `tinyPng` | Generar archivos de prueba en memoria |
| | `settleReader(tester)` | Esperar a que el lector termine el trabajo asíncrono |
| `keyboard.dart` | `tabTo(tester, finder)`, `press(tester, tecla)`, `focusIsIn(finder)` | Recorrer con Tab hasta un control, pulsar una tecla y comprobar dónde está el foco |
| `semantics.dart` | `unlabeledTapTargets(tester)`, `tappableNodes(tester)`, `tapBySemantics(tester, nodo)` | Encontrar lo que se puede tocar sin nombre y tocar a través del árbol de accesibilidad |

`integration_test/page_turn_perf_test.dart` también reutiliza `buildReaderEpub` de `reader_harness.dart`.

### 7.4. Capturas de pantalla con `LANNA_SHOTS`

`LANNA_SHOTS` es una variable de entorno que leen algunas pruebas de widgets (`Platform.environment['LANNA_SHOTS']`). Si existe, la prueba guarda un PNG de la pantalla en esa carpeta. Si no existe, la prueba corre igual y no guarda nada.

La leen `test/home/home_screen_test.dart`, `test/library/library_tabs_test.dart`, `test/reader/appearance_panel_test.dart`, `test/settings/origin_screen_test.dart`, `test/settings/settings_screen_test.dart` y `test/stats/diary_view_test.dart`. Cargan las fuentes reales (Manrope y Newsreader) para que el texto se vea como en la app, y guardan PNG con nombres fijos: casi todas una por ancho probado (por ejemplo, `diario-400.png`); `appearance_panel_test.dart` guarda `appearance_panel.png` y `appearance_panel_336.png`.

La carpeta tiene que existir: las pruebas escriben el archivo, pero no crean la carpeta.

```bash
mkdir -p /tmp/lanna-shots
LANNA_SHOTS=/tmp/lanna-shots flutter test test/settings/settings_screen_test.dart
```

```powershell
New-Item -ItemType Directory -Force C:\temp\lanna-shots
$env:LANNA_SHOTS = 'C:\temp\lanna-shots'; flutter test test/settings/settings_screen_test.dart
```

Sirve para revisar un cambio de interfaz a varios anchos sin abrir la app ([§5.4](#54-anchos-de-ventana)). Las capturas no se suben al repositorio.

### 7.5. SonarQube (opcional)

`scripts/sonar.ps1` analiza el proyecto con un SonarQube local. No es obligatorio para contribuir. Necesita:

- SonarQube corriendo en `http://localhost:9000` (el script sugiere `docker start sonarqube` si no responde).
- Docker, porque el escáner corre en el contenedor `sonarsource/sonar-scanner-cli`.
- Un token de SonarQube en `$env:SONAR_TOKEN` o en el archivo `.sonar-token` de la raíz, que está en `.gitignore`. No lo subas.

```powershell
.\scripts\sonar.ps1             # pruebas con cobertura + análisis
.\scripts\sonar.ps1 -SkipTests  # solo análisis
```

El script corre `dart analyze` y, salvo con `-SkipTests`, `flutter test --coverage`; deja los informes en `build/sonar/` y lanza el escáner con `sonar-project.properties` (fuentes en `lib`, pruebas en `test` e `integration_test`, sin el código generado). El resultado queda en `http://localhost:9000/dashboard?id=lanna`.

`analysis_options.yaml` también tiene una sección `dcm:` con métricas (complejidad ciclomática 20, anidamiento 5, 5 parámetros, 80 líneas por función) y reglas. `flutter analyze` no la usa: es para la herramienta DCM.

## 8. Rendimiento del paso de página

El paso de página tiene que ir a la frecuencia de la pantalla. Un cambio que lo toque se mide antes y después en un dispositivo real y en modo profile (regla 37). Hay dos herramientas.

### 8.1. Sonda en la app con `LANNA_PERF`

`LANNA_PERF` es una constante de compilación (`bool.fromEnvironment('LANNA_PERF')` en `lib/perf_probe.dart`), no una variable de entorno: se pasa con `--dart-define`. Si no se pasa, la sonda no existe en el binario.

```bash
flutter run --profile --dart-define=LANNA_PERF=true -d <id-del-dispositivo>
```

Con la sonda activa, `main.dart` llama a `startPerfProbe()` de `lib/perf_probe.dart`, que registra un `addTimingsCallback` y cada 2 segundos, si hubo frames, escribe en la consola una línea como esta:

```
[lanna-perf] 120 Hz · frames 236 lentos 3 · build p50 2.1 p90 3.4 max 7.9 · raster p50 4.0 p90 6.2 max 11.3
```

| Campo | Significa |
|---|---|
| `120 Hz` | Frecuencia de la pantalla. El presupuesto de un frame es 1/frecuencia (60 Hz si la plataforma no la informa) |
| `frames` | Frames dibujados en esos 2 segundos |
| `lentos` | Frames cuyo build o raster pasó del presupuesto |
| `build`, `raster` | Percentil 50, percentil 90 y máximo, en milisegundos |

Úsala para medir a mano: abre un libro, pasa páginas con cada animación y compara las líneas antes y después del cambio.

### 8.2. Prueba de rendimiento con `flutter drive`

`integration_test/page_turn_perf_test.dart` mide el paso de página de forma repetible. No corre con `flutter test` (regla 27).

```bash
flutter drive --profile \
  --driver=test_driver/perf_driver.dart \
  --target=integration_test/page_turn_perf_test.dart \
  -d <id-del-dispositivo>
```

Qué hace:

1. Crea un EPUB de 6 capítulos de 1200 palabras en la carpeta de soporte de la app y una base de datos en memoria.
2. Para cada animación (`slide`, `fade` y `none`), abre el libro en `ReaderScreen`, espera a que pagine y pasa 14 páginas arrastrando 260 px hacia la izquierda en 320 ms.
3. Escribe una línea por animación:

   ```
   MEDIDA[slide] frames=… build p50=… p90=… p99=… max=… | raster p50=… p90=… p99=… max=… | total p90=… fuera_de_presupuesto=N (x%)
   ```

   `fuera_de_presupuesto` cuenta los frames cuyo tiempo total pasa de 16,67 ms, el presupuesto a 60 Hz, aunque la pantalla vaya más rápido.

La prueba no mide la animación con curl (`curl`).

Corre la prueba antes y después del cambio en el mismo dispositivo y compara las líneas `MEDIDA`. Pon las dos mediciones en el PR. `test/reader/reader_frame_cost_test.dart` complementa esto en `flutter test`: comprueba, sin medir tiempos, que el paso de página no hace trabajo de más (por ejemplo, que el arrastre no reconstruye la página bajo la transición).

## 9. Definición de terminado

Antes de abrir un PR:

- [ ] El cambio resuelve una sola cosa (regla 5).
- [ ] `dart format --output=none --set-exit-if-changed lib test integration_test` no da error.
- [ ] `flutter analyze` sin avisos, sin `// ignore:` nuevos.
- [ ] `flutter test` pasa entero, sin pruebas saltadas ni debilitadas a propósito. El único salto esperado es el de los dos casos CBR si libarchive no carga ([§7.1](#71-qué-hay)).
- [ ] Hay una prueba nueva si el cambio arregla un bug o añade un comportamiento que se pueda romper.
- [ ] Todo texto nuevo está en `app_es.arb` y en `app_en.arb`, y el código generado está regenerado.
- [ ] Si tocaste tablas: `schemaVersion` subió, hay migración, caso en `migration_test.dart` y `.g.dart` regenerado.
- [ ] Si añadiste una dependencia o un recurso: licencia compatible, entrada en `ATTRIBUTION.md` y, si toca, carpeta en `assets/licenses/`.
- [ ] Si tocaste la interfaz: probada a 400, 1275, 1919 y 2560 px, con teclado, con etiquetas para el lector de pantalla y en los cuatro temas de lectura si es el lector.
- [ ] Si tocaste el paso de página: medición antes y después en un dispositivo real.
- [ ] El mensaje de commit sigue la regla 30.
- [ ] En el PR dices qué comprobaciones corriste y cuáles no.

## 10. Depuración

- **Consola:** `flutter run` muestra los `debugPrint` y los errores de Flutter. En la consola, `r` recarga en caliente, `R` reinicia y `q` sale.
- **DevTools:** `flutter run` imprime el enlace a DevTools, con el inspector de widgets, el rendimiento y la memoria.
- **Rendimiento:** la sonda `LANNA_PERF` en modo profile ([§8.1](#81-sonda-en-la-app-con-lanna_perf)).
- **Problemas que solo pasan en un dispositivo:** ejecuta en ese dispositivo con `flutter run`, añade `debugPrint` temporales y lee la consola. No te quedes solo con la lectura del código.
- **Ver la base de datos:** `lanna.sqlite` es un SQLite normal y se puede abrir con cualquier visor de SQLite. Cierra la app antes de abrirlo ([§2](#2-levantar-el-proyecto-en-local) dice dónde está).
- **Empezar de cero:** con la app cerrada, mueve `lanna.sqlite` a otro sitio. Al abrir, Lanna crea una base de datos vacía. Tus libros no se tocan: viven en sus carpetas.
- **Un libro que no abre:** la caché de lectura de cada libro está en `<application cache>/reader/<bookId>`. Para reproducir el fallo en una prueba, genera un archivo mínimo dentro del test; nunca subas el libro (regla 10).

## 11. Problemas frecuentes al desarrollar

| Síntoma | Causa | Solución |
|---|---|---|
| En Windows, el build falla con un error sobre enlaces simbólicos o pide el modo de desarrollador | `pdfrx` usa enlaces simbólicos al compilar | Activa el modo de desarrollador de Windows y reinicia |
| El primer build falla al descargar algo de GitHub | `pdfium_dart` descarga PDFium al compilar | Compila con conexión a internet; después queda en caché |
| Errores en `app_database.g.dart` o miembros que no existen después de tocar `tables.dart` | El código de Drift no está regenerado | `dart run build_runner build --delete-conflicting-outputs` |
| `context.l10n.<clave>` no existe | Las traducciones no están regeneradas | `flutter gen-l10n`, o compila de nuevo |
| `test/core/bundled_licenses_test.dart` falla después de añadir una licencia | La prueba compara el conjunto exacto de carpetas de `assets/licenses/` | Añade la carpeta nueva al conjunto esperado de la prueba |
| En Linux, la prueba de CBR aparece como saltada (`sin libarchive`) o la app no abre CBR | Falta `libarchive.so.13` en el sistema | Instala la libarchive de tu distribución |
| La app arranca con la biblioteca de otra instalación | En escritorio, debug y la app instalada comparten `lanna.sqlite` | Ver la advertencia de [§2](#2-levantar-el-proyecto-en-local) |
| Un build nativo falla después de cambiar de rama o de versión de Flutter | Caché de CMake o de Gradle desactualizada | `flutter clean` y `flutter pub get` |
| `dart format` cambia archivos que no tocaste | Diferencias de versión del formateador | Da formato solo a los archivos de tu cambio y usa la versión de Flutter del CI (3.47.2) |
