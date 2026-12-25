# Guía de publicación — Lanna

**Versión documentada:** `0.1.0+1` (`pubspec.yaml`). Todavía no hay ninguna versión publicada ni ningún tag de git.

Esta guía explica cómo se genera y se publica una versión de Lanna para Android, Windows y Linux:
qué produce cada script, cómo se firma, qué licencias viajan con cada paquete y qué pasos necesitan
permiso del mantenedor. Es para el mantenedor y para quien quiera compilar un paquete por su cuenta.

Lanna no tiene servidor: no hay nada que desplegar, solo paquetes que publicar. Compilar en local
para desarrollar está en la [guía de desarrollo](../05-desarrollo/GUIA-DE-DESARROLLO.md). Las
reglas del proyecto que se citan aquí (regla 3, 6, 9…) son las de [`AGENTS.md`](../../AGENTS.md).

**Evidencia:** todo lo de este documento es *Observado* en los archivos que se citan, salvo lo
marcado. Para escribirlo no se ejecutó ningún script, compilación ni prueba: que un paso exista en
un script no prueba que funcione.

## Índice

1. [Qué se publica](#1-qué-se-publica)
2. [Versionado](#2-versionado)
3. [Requisitos de la máquina que publica](#3-requisitos-de-la-máquina-que-publica)
4. [Firma y configuración](#4-firma-y-configuración)
5. [Generar los artefactos](#5-generar-los-artefactos)
6. [Publicar](#6-publicar)
7. [Verificar después de publicar](#7-verificar-después-de-publicar)
8. [Retirar o volver atrás](#8-retirar-o-volver-atrás)
9. [Licencias que viajan con cada plataforma](#9-licencias-que-viajan-con-cada-plataforma)
10. [Pasos que necesitan permiso del mantenedor](#10-pasos-que-necesitan-permiso-del-mantenedor)
11. [Lista de verificación de una versión](#11-lista-de-verificación-de-una-versión)
12. [Riesgos y mejoras propuestas](#12-riesgos-y-mejoras-propuestas)

## 1. Qué se publica

Canal de publicación: GitHub Releases del repositorio. No hay tienda (ni Google Play ni
Microsoft Store), ni repositorio de paquetes de Linux, ni actualización automática: en la app,
**Ajustes › Buscar actualizaciones** abre la página de releases en el navegador
(`_releasesUrl` en `lib/features/settings/settings_screen.dart`).

`<v>` es la versión sin número de compilación (por ejemplo, `0.1.0`).

| Archivo | Plataforma | Formato | Lo genera | Se publica |
|---|---|---|---|---|
| `lanna-<v>-android.apk` | Android | APK universal (todas las ABI), firmado con la clave de release | `scripts/release.ps1` | Sí |
| `lanna-<v>-windows-x64-setup.exe` | Windows 10 o superior, x64 | Instalador Inno Setup | `scripts/release.ps1` | Sí |
| `lanna-<v>-windows-x64.zip` | Windows x64 | Portable: carpeta `Lanna/` con `lanna.exe` y sus DLL | `scripts/release.ps1` | Sí |
| `SHA256SUMS.txt` | — | SHA-256 del APK, el zip y el instalador | `scripts/release.ps1` | Sí |
| `lanna-<v>-linux-x86_64.AppImage` | Linux x86_64 | AppImage | `scripts/release-linux.sh` | Sí |
| `lanna-<v>-linux-x64.tar.gz` | Linux x64 | Portable: carpeta `Lanna/` con el binario `lanna` | `scripts/release-linux.sh` | Sí |
| `SHA256SUMS-linux.txt` | — | SHA-256 del tarball y el AppImage | `scripts/release-linux.sh` | Sí |
| `lanna-<v>-symbols.zip` | Android y Windows | Símbolos de depuración (`android/`, `windows/`) | `scripts/release.ps1` | No: se guarda |
| `lanna-<v>-linux-symbols.tar.gz` | Linux | Símbolos de depuración | `scripts/release-linux.sh` | No: se guarda |

Todo queda en `dist/<v>/` (carpeta ignorada por git). Al terminar, cada script imprime la lista de
lo que hay que publicar (`Publicar: …`) y de lo que hay que guardar (`Guardar sin publicar: …`).

Plataformas que no se publican:

- **macOS:** la carpeta `macos/` existe, pero no hay script, instalador ni CI para ella. Antes de publicar en una plataforma nueva hay que revisar las licencias de lo
  que se incluye (regla 6).
- **iOS y web:** no hay carpetas `ios/` ni `web/`.
- **Android App Bundle (AAB):** ningún script lo genera; solo hay APK.

## 2. Versionado

El formato es `x.y.z+n` (SemVer más número de compilación). Los dos scripts lo exigen: si
`version:` de `pubspec.yaml` no tiene esa forma, paran con
`pubspec.yaml no tiene una versión con el formato x.y.z+n`.

### 2.1. Dónde está la versión

| Lugar | Qué guarda | Lo usa |
|---|---|---|
| `pubspec.yaml`, `version: 0.1.0+1` | `x.y.z` y el número de compilación `n` | Flutter: Android `versionName = x.y.z` y `versionCode = n` (`android/app/build.gradle.kts`); Windows `FileVersion` y `ProductVersion` (`windows/runner/Runner.rc`); los nombres de archivo de `dist/` |
| `windows/installer/lanna.iss`, `AppVersion` | `x.y.z` | Lo pasa `release.ps1` con `/DAppVersion`; si se compila el `.iss` a mano sin ese parámetro, el instalador sale como `0.0.0` |

**Ajustes** no tiene la versión escrita: `appVersionProvider` (`lib/features/settings/app_version.dart`)
la pide a la plataforma con `package_info_plus`, que en Android la lee de `versionName`, en Windows
del `ProductVersion` del `.exe` y en Linux del `version.json` que Flutter deja en `flutter_assets`.
Las tres salen de `pubspec.yaml`, así que solo se cambia allí.

El paquete de Linux no lleva la versión dentro (`linux/packaging/com.lanna.reader.desktop` no tiene
campo de versión): solo aparece en el nombre de los archivos.

### 2.2. Cómo se sube

1. Cambia `version:` en `pubspec.yaml`.
2. Sube siempre el número de compilación `n` en cada versión que se publique. Android no instala
   una actualización con un `versionCode` menor o igual al instalado, así que `n` no puede repetirse
   ni bajar.
3. Haz commit del cambio (una persona: regla 3). Los scripts no aceptan cambios sin commit, salvo
   para builds de prueba (§5.4).

Política de versiones (decisión del mantenedor, 2026-12-24): SemVer, en beta mientras la versión
empiece por `0.`. El número menor (`0.2.0`) sube con funciones nuevas o cambios que se notan; el
parche (`0.1.1`), solo con arreglos. `n` sube de uno en uno con cada versión publicada.

### 2.3. Tags

No hay tags todavía. El workflow de Linux se dispara con tags que empiezan por `v`
(`.github/workflows/linux.yml`, `tags: ['v*']`), así que el código sugiere tags como `v0.1.0`.
Crear un tag necesita permiso del mantenedor (regla 3) y un agente de IA no los crea.

### 2.4. CHANGELOG

Los cambios de cada versión van en `CHANGELOG.md`, en la raíz (decisión del mantenedor,
2026-12-24). Su sección se escribe en el mismo commit que sube la versión en `pubspec.yaml`, y las
notas del release en GitHub copian esa sección.

## 3. Requisitos de la máquina que publica

Hacen falta dos máquinas, o una máquina y el CI: `release.ps1` corre en Windows y genera Android y
Windows; `release-linux.sh` corre en Linux (o en el CI) y genera Linux.

### 3.1. Windows (Android + Windows)

| Requisito | Detalle | De dónde sale |
|---|---|---|
| Windows x64 con PowerShell | El script usa `Compress-Archive`, `Get-FileHash` y copia `msvcp140.dll`, `vcruntime140.dll` y `vcruntime140_1.dll` desde `%SystemRoot%\System32` | `scripts/release.ps1` |
| Flutter 3.47 o superior | El CI usa 3.47.2 stable; Dart SDK `^3.13.2` | `.github/workflows/linux.yml`, `README.md`, `pubspec.yaml` |
| Herramientas de C++ de Visual Studio | Las pide `flutter build windows` (comprueba con `flutter doctor`) | Flutter |
| Modo de desarrollador de Windows | El build de `pdfrx` usa enlaces simbólicos y falla sin él; después de activarlo hay que reiniciar | README de `pdfrx` 2.5.0 (versión de `pubspec.lock`) |
| Android SDK con `build-tools` | En `ANDROID_HOME` o, si no está, en `%LOCALAPPDATA%\Android\Sdk`. El script usa el `apksigner.bat` de la versión de `build-tools` más alta | `scripts/release.ps1` |
| JDK 17 o superior | Java 17 en `compileOptions` y `jvmTarget`; Android Gradle Plugin 9.1.0 y Gradle 9.3.1 | `android/app/build.gradle.kts`, `android/settings.gradle.kts`, `android/gradle/wrapper/gradle-wrapper.properties` |
| Memoria | Gradle arranca con `-Xmx8G` | `android/gradle.properties` |
| `android/local.properties` con `flutter.sdk` | Lo genera Flutter. Sin el archivo, Gradle falla al leerlo; si no tiene la clave, para con `flutter.sdk not set in local.properties` | `android/settings.gradle.kts` |
| `android/key.properties` y el keystore | Sin ellos el script para (§4) | `scripts/release.ps1` |
| Inno Setup 6.7.0 o posterior (`ISCC.exe`) | En el `PATH` o en una de estas rutas: `%LOCALAPPDATA%\Programs\Inno Setup 6`, `%ProgramFiles(x86)%\Inno Setup 6`, `%ProgramFiles%\Inno Setup 6`. Si no, para con `No se encontró ISCC.exe` | `scripts/release.ps1` |
| git | El script comprueba el árbol con `git status --porcelain` | `scripts/release.ps1` |
| Internet | Gradle descarga dependencias y el paquete `pdfium_dart` descarga PDFium al compilar (§9) | `android/build.gradle.kts`, `pdfium_dart` |

Hace falta **Inno Setup 6.7.0 o posterior**: es la versión que añadió `WizardBackColor` y
`WizardBackColorDynamicDark` (las otras opciones de tema oscuro, como `WizardStyle=modern dynamic`,
son de la 6.6.0). Con una versión anterior, `lanna.iss` para con `Lanna necesita Inno Setup 6.7.0 o
posterior`. Probado con la 6.7.3.

### 3.2. Linux

| Requisito | Detalle | De dónde sale |
|---|---|---|
| Linux x86_64 con bash | El CI usa `ubuntu-22.04` | `.github/workflows/linux.yml` |
| Paquetes del sistema | `clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev libarchive13` (esta última, para que corran los tests de CBR) | `.github/workflows/linux.yml` |
| Flutter 3.47.2 stable | El mismo que el CI | `.github/workflows/linux.yml` |
| `appimagetool` y el runtime del AppImage | El script descarga versiones fijas desde GitHub (appimagetool `1.9.1` y el runtime `type2-runtime` `20251108`) a `build/tools/`, comprueba su SHA-256 y para si no coincide (necesita `curl`). Si ya están en `build/tools/` con la huella correcta, no los vuelve a bajar. Corre con `APPIMAGE_EXTRACT_AND_RUN=1`, así que no necesita FUSE | `scripts/release-linux.sh` |
| `git`, `tar`, `sha256sum` | Comprobación del árbol, tarball y checksums | `scripts/release-linux.sh` |
| Internet | Descarga de PDFium al compilar y, si faltan, de `appimagetool` y del runtime | `scripts/release-linux.sh`, `pdfium_dart` |

El Linux de un release se compila en el CI (decisión del mantenedor, 2026-12-24): al subir el tag
`v<x.y.z>`, `linux.yml` corre `release-linux.sh` y deja el artefacto `lanna-linux`. Correr el
script en un Linux propio sirve para probar, no para publicar.

## 4. Firma y configuración

No se escriben aquí valores, contraseñas ni rutas reales. Solo nombres.

| Elemento | Para qué | Dónde se configura | Quién lo custodia |
|---|---|---|---|
| `android/key.properties` | Configura la firma de release del APK. Está ignorado por git (`android/.gitignore`) y nunca se sube (regla 11) | Lo lee `android/app/build.gradle.kts` | Mantenedor (ver abajo) |
| Clave `storeFile` | Ruta del keystore, relativa a `android/app/` (se resuelve con `file(...)` del módulo `app`) | `android/key.properties` | Mantenedor |
| Clave `storePassword` | Contraseña del keystore | `android/key.properties` | Mantenedor |
| Clave `keyAlias` | Alias de la clave dentro del keystore | `android/key.properties` | Mantenedor |
| Clave `keyPassword` | Contraseña de la clave | `android/key.properties` | Mantenedor |
| Keystore (`*.jks` o `*.keystore`) | La clave privada de firma de Android. Ignorado por git (`android/.gitignore`) | Ruta en `storeFile` | Mantenedor |
| `$releaseCertificate` en `scripts/release.ps1` | Huella SHA-256 del certificado de release. No es secreta (se lee de cualquier APK firmado): sirve para comprobar que el APK salió con la clave buena | `scripts/release.ps1` | En el repositorio |
| Secretos del CI | Ninguno: el workflow no usa `secrets.*` y solo tiene permiso `contents: read` | `.github/workflows/linux.yml` | — |

### 4.1. Android: qué pasa si falta `key.properties`

- Gradle no falla: avisa con
  `android/key.properties no existe: el build de release se firma con la clave de debug` y firma con
  la clave de debug (`android/app/build.gradle.kts`). Ese APK no sirve para publicar: no se puede
  instalar encima de uno firmado con la clave de release.
- `release.ps1` para antes de compilar nada:
  `Falta android\key.properties: el APK saldría firmado con la clave de debug`.
- Después de compilar, `release.ps1` verifica el APK con `apksigner verify --print-certs` y compara
  la huella SHA-256 con `$releaseCertificate`. Si no coincide, para con
  `El APK no está firmado con la clave de release (huella: …)`.

> **Importante:** si se pierde el keystore o su contraseña, las versiones nuevas no podrán
> instalarse encima de las anteriores: Android exige la misma firma para actualizar. Quien tenga
> Lanna instalada tendría que desinstalarla, y en Android eso borra la base de datos (está en el
> directorio privado de la app). Si algún día se cambia la clave, hay que actualizar
> `$releaseCertificate` en un commit propio (regla 31).

El keystore y `key.properties` los custodia solo el mantenedor, en su equipo y con un respaldo
privado; nadie más publica builds firmados. *Confirmado* (mantenedor, 2026-12-19).

### 4.2. Windows y Linux: sin firma

- **Windows:** ni `release.ps1` ni `lanna.iss` firman nada (no hay `signtool` ni `SignTool=`). El
  instalador, `lanna.exe` y el zip salen sin firma de código, así que Windows SmartScreen puede
  avisar al abrirlos.
- **Linux:** el AppImage se genera sin firma (`appimagetool` sin `--sign`).
- La integridad se comprueba solo con `SHA256SUMS.txt` y `SHA256SUMS-linux.txt`, que se publican
  junto a los archivos.

Por ahora Windows y Linux se publican sin firmar. *Confirmado* (mantenedor, 2026-12-19).

### 4.3. Identidad de la app

| Dato | Valor | Dónde |
|---|---|---|
| Nombre | Lanna | `AndroidManifest.xml` (`android:label`), `Runner.rc` (`ProductName`), `lanna.iss` (`AppName`), `.desktop` (`Name`) |
| Application ID / bundle | `com.lanna.reader` | `android/app/build.gradle.kts`, `linux/CMakeLists.txt` (`APPLICATION_ID`) |
| Binario | `lanna.exe` (Windows), `lanna` (Linux) | `Runner.rc`, `linux/CMakeLists.txt` (`BINARY_NAME`) |
| `AppId` del instalador | Un GUID fijo en `lanna.iss` | `windows/installer/lanna.iss` |

> **Importante:** no cambies el `AppId` de `lanna.iss` ni el `applicationId` de Android. Con otro
> `AppId`, Windows trataría la versión nueva como otro programa y no actualizaría la instalada; con
> otro `applicationId`, Android la instalaría como una app distinta, sin los datos de la anterior.

## 5. Generar los artefactos

> **Nota:** los dos scripts escriben en `dist/<v>/` y cada uno borra solo sus propios archivos
> antes de empezar, así que los de las dos plataformas pueden juntarse en la misma carpeta en
> cualquier orden.

Antes de cualquiera de los dos, el árbol tiene que estar limpio y en el commit que se va a
publicar, con la versión ya subida (§2.2).

### 5.1. Android y Windows (`scripts/release.ps1`)

```powershell
.\scripts\release.ps1
```

Lo que hace, en orden:

1. Lee la versión de `pubspec.yaml`.
2. Comprueba que no hay cambios sin commit (`git status --porcelain`).
3. Comprueba que existe `android/key.properties` y localiza `apksigner` (para con `No hay build-tools en …` si falta la carpeta) e `ISCC.exe`.
4. Corre `flutter analyze` y `flutter test`. Si fallan, para.
5. Borra de `dist/<v>/` sus propios archivos de una ejecución anterior (APK, zip, instalador, símbolos y `SHA256SUMS.txt`) y vacía `build/symbols/<v>/`.
6. `flutter build apk --release --obfuscate --split-debug-info=build/symbols/<v>/android`, verifica
   la firma (§4.1) y copia `build/app/outputs/flutter-apk/app-release.apk` como
   `lanna-<v>-android.apk`.
7. `flutter build windows --release --obfuscate --split-debug-info=build/symbols/<v>/windows` y
   copia las tres DLL del runtime de Visual C++ del sistema dentro de
   `build/windows/x64/runner/Release`.
8. Comprime esa carpeta, con `LICENSE`, como `Lanna/` en `lanna-<v>-windows-x64.zip`.
9. Compila el instalador con `ISCC.exe` (§5.3) a `lanna-<v>-windows-x64-setup.exe`.
10. Comprime los símbolos en `lanna-<v>-symbols.zip`.
11. Escribe `SHA256SUMS.txt` con el APK, el zip y el instalador (no los símbolos).

Opciones: `-SkipChecks` salta el paso 4 y `-AllowDirty` permite cambios sin commit (§5.4).

### 5.2. Linux (`scripts/release-linux.sh`)

```bash
bash scripts/release-linux.sh
```

1. Lee la versión igual que `release.ps1` y comprueba que no haya cambios sin commit.
2. Descarga, si faltan, `appimagetool` y el runtime del AppImage, y comprueba su huella (§3.2).
3. Corre `flutter analyze` y `flutter test`. Como el script usa `set -euo pipefail`, si fallan,
   para.
4. `flutter build linux --release --obfuscate --split-debug-info=build/symbols/<v>/linux`.
5. Empaqueta `build/linux/x64/release/bundle`, con `LICENSE`, como `Lanna/` en `lanna-<v>-linux-x64.tar.gz`.
6. Arma el AppImage en `build/release-linux/Lanna.AppDir`:
   - el bundle va a `usr/lib/lanna/`, con `LICENSE`;
   - las licencias del runtime (`linux/packaging/licenses/`) van a `usr/share/licenses/appimage-runtime/`;
   - `linux/packaging/AppRun` lanza `usr/lib/lanna/lanna` con los argumentos recibidos;
   - `linux/packaging/com.lanna.reader.desktop` y `linux/packaging/com.lanna.reader.png` (icono de
     256×256, también como `.DirIcon`);
   - `appimagetool --no-appstream --runtime-file <runtime fijo>` genera `lanna-<v>-linux-x86_64.AppImage`.
7. Comprime los símbolos en `lanna-<v>-linux-symbols.tar.gz`.
8. Escribe `SHA256SUMS-linux.txt` con el tarball y el AppImage.

Opciones: `--skip-checks` y `--allow-dirty`, con el mismo sentido que en Windows.

### 5.3. Instalador de Windows (`windows/installer/lanna.iss`)

| Aspecto | Cómo es |
|---|---|
| Instalación | Por defecto solo para el usuario (`PrivilegesRequired=lowest`), sin pedir administrador; un diálogo permite instalar para todos (`PrivilegesRequiredOverridesAllowed=dialog`). Carpeta `{autopf}\Lanna` |
| Requisitos | Windows 10 o superior (`MinVersion=10.0`), solo x64 (`ArchitecturesAllowed=x64compatible`) |
| Idiomas | Español e inglés, con los textos del asistente en español reescritos de tú (sección `[Messages]`) |
| Licencia | Muestra `LICENSE` (GPL-3.0-or-later) antes de instalar |
| Accesos | Menú Inicio siempre; escritorio opcional y desmarcado; al terminar ofrece abrir Lanna |
| Actualizar | `CloseApplications=yes` cierra Lanna si está abierta. El `AppId` fijo hace que una versión nueva se instale encima de la anterior |
| Tema | Sigue el tema claro u oscuro del equipo: `WizardStyle=modern dynamic`, con colores, imágenes y botones propios en versión clara y oscura (`IsDarkInstallMode` en la sección `[Code]`) |
| Tipografía | Carga Manrope y Newsreader de `assets/fonts/` solo para el asistente (`AddFontResourceEx` privado); no las instala en el sistema |
| Botones | Botones dibujados con imágenes propias por escala de pantalla (100 % a 250 %), con teclado (Intro y Esc) y el foco fuera de los botones nativos ocultos |
| Icono | `windows/runner/resources/app_icon.ico` |

Valores por defecto del `.iss` si se compila a mano sin `release.ps1`: `AppVersion=0.0.0`,
`SourceDir=..\..\build\windows\x64\runner\Release`, `OutputDir=..\..\dist`,
`OutputName=lanna-setup`. Para un release, usa siempre el script.

**Imágenes del instalador.** Las 60 imágenes de `windows/installer/images/` (laterales, cabecera y
fondos de botón, en claro y oscuro y por escala) se generan con:

```powershell
.\windows\installer\make-images.ps1
```

El script borra `images/` y la vuelve a crear desde `assets/logo/lanna.png` y la fuente
Newsreader. Hay que correrlo si cambia el logo o los colores, y su procedencia ya está en
`ATTRIBUTION.md`.

**Iconos de la app y splash.** Los iconos de Android y Windows salen de `flutter_launcher_icons` y el
splash de Android de `flutter_native_splash` (secciones del mismo nombre en `pubspec.yaml`). Se
regeneran solo si cambia el logo: `dart run flutter_launcher_icons` (comando que indica
`pubspec.yaml`) y `dart run flutter_native_splash:create`. El icono de Linux
(`linux/packaging/com.lanna.reader.png`) no se genera con estas herramientas: es un archivo aparte.

### 5.4. Builds de prueba

`-AllowDirty` / `--allow-dirty` permite compilar con cambios sin commit. El script lo avisa con
`Build de prueba con cambios sin commit: no publicar`: ese paquete no corresponde a ningún commit y
no se publica. `-SkipChecks` / `--skip-checks` tampoco sirve para un release: regla 28.

### 5.5. Símbolos de depuración

Los builds se compilan con `--obfuscate`, así que una traza de error de un usuario solo se puede leer
con los símbolos de esa misma versión (`flutter symbolize`). Por eso
`lanna-<v>-symbols.zip` y `lanna-<v>-linux-symbols.tar.gz` se guardan sin publicar.

Los guarda el mantenedor en una carpeta privada fuera del repositorio, una por versión (decisión
del mantenedor, 2026-12-24): `lanna-<v>-symbols.zip` de `dist/<v>/` y `lanna-<v>-linux-symbols.tar.gz`
del artefacto `lanna-linux-symbols` del CI.

## 6. Publicar

### 6.1. Qué hace el CI y qué se hace a mano

| Paso | Automático o manual | Dónde |
|---|---|---|
| Subir la versión y hacer commit | Manual (persona) | §2.2 |
| Android y Windows | Manual, en la máquina Windows | `scripts/release.ps1` |
| Linux | Automático al subir un tag `v*`, o manual desde la pestaña Actions de GitHub (`workflow_dispatch`) | `.github/workflows/linux.yml` |
| Crear el tag | Manual, con permiso del mantenedor | §10 |
| Crear el release en GitHub y subir los archivos | Manual: ningún workflow crea releases | §6.3 |

### 6.2. Workflow de Linux (`.github/workflows/linux.yml`)

1. Corre en `ubuntu-22.04` al subir un tag `v*` o a mano.
2. Instala los paquetes del sistema (§3.2, con `libarchive13`) y Flutter 3.47.2 stable con caché.
3. Corre `bash scripts/release-linux.sh` sin opciones: pasan `flutter analyze` y `flutter test`
   antes de compilar.
4. Sube el tarball, el AppImage y `SHA256SUMS-linux.txt` como artefacto `lanna-linux`, y los símbolos aparte, como `lanna-linux-symbols`. Falla si falta alguno.

No publica nada en Releases. Que una ejecución haya salido bien solo consta en el log de Actions:
para esta documentación no se revisó ninguno (*No verificable*).

El artefacto `lanna-linux` tiene justo lo que se publica: se puede subir entero al release.

### 6.2.1. Comprobaciones en cada PR (`.github/workflows/ci.yml`)

En cada pull request y en cada push a `main`, en `ubuntu-22.04` con `libarchive13` y Flutter
3.47.2: `dart format --output=none --set-exit-if-changed lib test integration_test`,
`flutter analyze` y `flutter test` (regla 28). No compila ni publica nada.

Los cambios en `.github/workflows/` y en `scripts/release*` van en commits o PRs propios
(regla 31).

### 6.3. Crear el release en GitHub

Se crea a mano (decisión del mantenedor, 2026-12-24), en la web de GitHub Releases o con
`gh release create`, como prerelease mientras no haya versión estable (`SECURITY.md`):

1. Comprueba que el tag `v<x.y.z>` apunta al mismo commit desde el que se corrió `release.ps1`: el
   CI compila Linux desde el tag y Windows y Android salen de la copia local.
2. Crea el release sobre ese tag.
3. Sube los archivos que listan las líneas `Publicar:` de los dos scripts: el APK, el instalador, el
   zip, `SHA256SUMS.txt`, el AppImage, el tarball y `SHA256SUMS-linux.txt`.
4. Pega como notas la sección de la versión de `CHANGELOG.md`.
5. No subas los dos archivos de símbolos: se guardan aparte (§5.5).

## 7. Verificar después de publicar

Hazlo con los archivos descargados del release, no con los de `dist/`:

1. Comprueba los checksums: `sha256sum -c SHA256SUMS-linux.txt` en Linux; en Windows,
   `Get-FileHash -Algorithm SHA256` y compara con `SHA256SUMS.txt`.
2. **Android:** instala el APK en un dispositivo. Si había una versión anterior instalada, comprueba
   que se actualiza sin desinstalar y que conserva la biblioteca y el progreso.
3. **Windows:** instala con el instalador (en claro y en oscuro, si puedes) y abre el zip portable
   en otra carpeta.
4. **Linux:** da permiso de ejecución al AppImage y ábrelo; descomprime el tarball y abre
   `Lanna/lanna`.
5. En cada plataforma: en **Ajustes**, el texto `Lanna <v> · GPL-3.0-or-later` muestra la versión
   nueva; ese texto abre la pantalla de licencias, que debe listar PDFium, libarchive, Manrope y
   Newsreader (§9).
6. Prueba rápida: abre un EPUB, un PDF, un CBZ y un CBR, y pasa unas páginas.

> **Nota:** en Linux, los CBR dependen de que el sistema tenga `libarchive.so.13` (§9). Pruébalo
> en una instalación limpia de la distribución de referencia.

## 8. Retirar o volver atrás

- **Retirar un release:** en GitHub se puede volver a borrador, marcar como prerelease o borrar.
  Borrar un release o su tag necesita permiso del mantenedor (regla 3).
- **Publicar un arreglo:** sube la versión con un número de compilación `n` mayor (§2.2). No
  reutilices un `versionCode` ya publicado, ni siquiera de una versión retirada.
- **Volver atrás en Android:** no se puede sin desinstalar (su `versionCode` es
  menor), y desinstalar borra los datos de la app. Antes, pide al usuario que use
  **Ajustes › Exportar progreso** y, después de reinstalar, **Importar progreso**.
- **Volver atrás en Windows o Linux:** la base de datos (`lanna.sqlite`) queda en la carpeta de
  documentos del usuario, fuera de la carpeta de instalación. Las migraciones de
  `lib/data/local/app_database.dart` solo suben de versión (`onUpgrade`): qué hace una versión vieja
  con una base de datos de esquema más nuevo es *No verificable*. Recomienda exportar el progreso
  antes.

Las versiones nuevas o retiradas solo se anuncian en GitHub Releases (decisión del mantenedor,
2026-12-24): la app no consulta nada por su cuenta (regla 34), y quien quiera comprobarlo pulsa
**Buscar actualizaciones**. Una versión retirada se marca en las notas de su release.

## 9. Licencias que viajan con cada plataforma

Lanna es GPL-3.0-or-later y todo lo que se distribuye con ella tiene que poder distribuirse así
(regla 6). Los textos de licencia de terceros que se distribuyen viven en `assets/licenses/<nombre>/`,
están declarados en `assets:` de `pubspec.yaml` y `lib/core/bundled_licenses.dart` los añade a la
pantalla de licencias. Como son assets de Flutter, viajan dentro de la app en las tres
plataformas. Las licencias de los paquetes de Dart las añade Flutter a la misma pantalla.

| Componente | Android | Windows | Linux | Licencia y texto |
|---|---|---|---|---|
| PDFium (binarios de pdfium-binaries) y sus dependencias | Incluido | Incluido | Incluido | BSD-3-Clause, MIT, Apache-2.0 y otras; 19 textos en `assets/licenses/pdfium/` |
| libarchive | Incluida: 3.8.11, compilada por Lanna como `liblanna_archive.so` (`android/app/src/main/cpp/CMakeLists.txt`) | No se incluye: usa `archiveint.dll` del sistema (Windows 10/11) | No se incluye: usa `libarchive.so.13` del sistema | BSD-2-Clause; `assets/licenses/libarchive/COPYING.txt` |
| Manrope y Newsreader | En la app | En la app y en el instalador (solo para el asistente) | En la app | SIL OFL 1.1; `assets/licenses/Manrope/OFL.txt`, `assets/licenses/Newsreader/OFL.txt` |
| Runtime de Visual C++ (`msvcp140.dll`, `vcruntime140.dll`, `vcruntime140_1.dll`) | — | Copiado del sistema de la máquina que compila al zip y al instalador | — | Licencia de Microsoft para el «código distribuible» de Visual Studio, aprobada por el mantenedor (2026-12-24, `ATTRIBUTION.md`) |
| Logo de Lanna | En la app | En la app y en el instalador | En la app y en el AppImage | Marca del proyecto, fuera de la GPL (`ATTRIBUTION.md`) |
| Runtime del AppImage (`type2-runtime` `20251108`, con squashfuse, zstd, zlib, libfuse3, mimalloc y musl enlazados de forma estática) | — | — | En el AppImage | MIT el runtime; BSD-2-Clause, BSD-3-Clause, zlib, LGPL-2.1 y MIT sus partes. Textos en `linux/packaging/licenses/`, copiados al AppImage en `usr/share/licenses/appimage-runtime/` |
| `LICENSE` (GPL-3.0-or-later) | En `NOTICES`, dentro de la app (pantalla de licencias, entrada `lanna`) | El instalador lo muestra antes de instalar; el zip lo lleva en `Lanna/LICENSE`; también en `NOTICES` | En el tarball (`Lanna/LICENSE`) y en el AppImage (`usr/lib/lanna/LICENSE`); también en `NOTICES` | Texto de la licencia de Lanna |

**PDFium se descarga al compilar.** El paquete `pdfium_dart` (dependencia de `pdfrx`) trae un *build
hook* que descarga los binarios de PDFium de `github.com/bblanchon/pdfium-binaries` (release
`chromium/7811` en la versión 0.2.5 que fija `pubspec.lock`) y los incluye en el paquete. Si se
actualiza `pdfrx`, revisa que los textos de `assets/licenses/pdfium/` sigan correspondiendo a lo
que se incluye (regla 6).

**Componentes nuevos.** Si un build empieza a incluir algo nuevo (su propia libarchive, otra librería nativa), su
licencia y la de sus dependencias van a `assets/licenses/`, se declaran en `pubspec.yaml` y se
anotan en `ATTRIBUTION.md` en el mismo cambio (regla 9).

Si se actualiza el runtime del AppImage (`runtime_version` en `release-linux.sh`), revisa que los
textos de `linux/packaging/licenses/` y su `LEEME.txt` sigan correspondiendo a sus partes.

## 10. Pasos que necesitan permiso del mantenedor

Según la regla 3 de `AGENTS.md`, hay que preguntar al mantenedor antes de cualquier paso que un
commit nuevo no deshace. Los agentes de IA no ejecutan git que modifique el repositorio ni abren,
fusionan o cierran PRs: preparan el cambio y proponen el mensaje de commit.

| Paso | Por qué |
|---|---|
| Publicar un release en GitHub | No se deshace con un commit: otros ya pueden haberlo descargado |
| Firmar el APK con la clave de release (correr `release.ps1` con `key.properties`) | Usa el certificado de firma |
| Usar cualquier secreto (`key.properties`, el keystore, sus contraseñas) | Regla 3 y regla 11 |
| Crear, mover o borrar un tag `v*` | Un tag dispara el workflow de Linux y es la referencia del release |
| Lanzar el workflow de Linux a mano | Genera artefactos con la versión del commit elegido |
| Force-push sobre `main`, borrar ramas o tags | Regla 3 |
| Retirar o borrar un release | §8 |

Compilar un paquete sin firma de release (por ejemplo, `flutter build windows` o
`release-linux.sh --allow-dirty` para probar) no necesita permiso, siempre que no se publique.

## 11. Lista de verificación de una versión

- [ ] El trabajo de la versión está en `main` y no hay nada pendiente que deba entrar.
- [ ] `version:` de `pubspec.yaml` tiene la `x.y.z` nueva y el número de compilación `n` es mayor
      que el de la última versión publicada.
- [ ] Los cambios de la versión están escritos en `CHANGELOG.md` (§2.4).
- [ ] El commit de versión está hecho y el árbol está limpio.
- [ ] Corrieron, sin errores:
      `dart format --output=none --set-exit-if-changed lib test integration_test`,
      `flutter analyze` y `flutter test` (regla 28; los dos scripts corren los dos últimos y el CI
      de PR los tres).
- [ ] Si se añadió alguna dependencia o recurso desde la última versión: su licencia es compatible,
      está en `assets/licenses/` si hay que distribuirla y está en `ATTRIBUTION.md` (reglas 6 y 9).
- [ ] Permiso del mantenedor para firmar, crear el tag y publicar (§10).
- [ ] `.\scripts\release.ps1` terminó con `Firma correcta` y generó APK, zip, instalador,
      `SHA256SUMS.txt` y `lanna-<v>-symbols.zip`.
- [ ] Linux generado (CI con el tag `v<x.y.z>` o `release-linux.sh`) desde el mismo commit:
      AppImage, tarball, `SHA256SUMS-linux.txt` y `lanna-<v>-linux-symbols.tar.gz`.
- [ ] Release creado en GitHub con los siete archivos publicables y sin los símbolos.
- [ ] Símbolos guardados en la carpeta privada de versiones (§5.5).
- [ ] Verificación con los archivos descargados (§7) en Android, Windows y Linux.

## 12. Riesgos y mejoras propuestas

Todo lo de esta sección es *Propuesto*: no describe el sistema actual.

| Riesgo | Por qué importa | Propuesta |
|---|---|---|
| PDFium se descarga al compilar desde el *build hook* de `pdfium_dart`, sin checksum | Depende de la red y de un tercero en cada build limpio | Revisar la versión de PDFium al actualizar `pdfrx` y anotarla en el release |
| Windows sin firma de código | SmartScreen avisa al instalar | Decidir si se firma (§4.2) |
