# Procedencia de recursos y componentes de terceros

Cada recurso del repositorio y cada componente de terceros que se distribuye con Lanna tiene aquí
su origen y su licencia. Un recurso nuevo se anota **en el mismo cambio** que lo añade
(`AGENTS.md`, regla 9). El código de Lanna es GPL-3.0-or-later (`LICENSE`).

Las entradas marcadas **(por confirmar)** necesitan que el mantenedor confirme su origen.

## Recursos del repositorio

| Archivo | Origen | Licencia | Notas |
|---|---|---|---|
| `assets/logo/lanna.svg`, `assets/logo/lanna.png`, `assets/logo/lanna_adaptive.png`, `linux/packaging/com.lanna.reader.png` | Logo de Lanna, diseñado por Briam Carrasco; el de `linux/packaging/` es el mismo logo a 256 px | Marca del proyecto, fuera de la GPL: todos los derechos reservados | Fuente del icono de la app y del splash (`pubspec.yaml`). Se distribuye con la app, pero una versión modificada no puede usar el nombre ni el logo de Lanna sin permiso. |
| `windows/installer/images/*` | Generadas por `windows/installer/make-images.ps1` desde `assets/logo/lanna.png`; la palabra «Lanna» está escrita con Newsreader | Las del logo (marca del proyecto) y SIL OFL 1.1 para la letra | Imágenes y fondos de botón del instalador de Windows (`windows/installer/lanna.iss`), en versión clara y oscura y una por escala de pantalla. El instalador también usa Manrope y Newsreader de `assets/fonts/`. |
| `shaders/page_curl.frag` | Escrito para Lanna con ayuda de Claude (Anthropic), en el laboratorio de curl del proyecto (commit `cc40f4a`, 2026-09-22). No contiene código de otros proyectos; la curvatura es la proyección estándar sobre un cilindro | GPL-3.0-or-later (cabecera SPDX) | Paso de página con curl. |
| `assets/fonts/Manrope.ttf` | Manrope, The Manrope Project Authors, https://github.com/sharanda/manrope | SIL OFL 1.1 | Texto en `assets/licenses/Manrope/OFL.txt`. |
| `assets/fonts/Newsreader.ttf`, `assets/fonts/Newsreader-Italic.ttf` | Newsreader, The Newsreader Project Authors, https://github.com/productiontype/Newsreader | SIL OFL 1.1 | Texto en `assets/licenses/Newsreader/OFL.txt`. |

Los iconos de lanzador y el splash que hay en `android/` y `windows/` se generan desde el logo con
`flutter_launcher_icons` y `flutter_native_splash`; no son recursos aparte.

Los tests no usan libros guardados en el repositorio: los archivos de prueba se generan dentro de
los propios tests. Si algún día se añade uno, debe ser de dominio público o creado para el test, y
se anota aquí.

## Componentes nativos que se distribuyen con la app

| Componente | Llega por | Licencia | Texto incluido |
|---|---|---|---|
| PDFium (binarios de pdfium-binaries, Benoit Blanchon) y sus dependencias (FreeType, ICU, Little CMS, libjpeg-turbo, OpenJPEG, libpng, libtiff, zlib, Abseil, AGG, fast_float, simdutf, libunwind, llvm-libc, cpu_features, catapult) | Paquete `pdfrx` | BSD-3-Clause / MIT / Apache-2.0 / FreeType / ICU / IJG / zlib, según el componente | `assets/licenses/pdfium/` |
| Runtime de Microsoft Visual C++: `msvcp140.dll`, `vcruntime140.dll`, `vcruntime140_1.dll` (Microsoft) | Windows: `scripts/release.ps1` las copia desde `System32` del equipo que compila al zip portable y al instalador, para que Lanna abra en equipos sin el Visual C++ Redistributable | Licencia de Microsoft para el «código distribuible» de Visual Studio: propietaria, se puede redistribuir junto a una aplicación. No está en la lista de la regla 6: **aprobada por el mantenedor** el 2026-12-24 | No hace falta incluir texto |
| Runtime del AppImage, `type2-runtime` `20251108` (proyecto AppImage), con squashfuse, zstd, zlib, libfuse3, mimalloc y musl enlazados de forma estática | Linux, solo el AppImage: `scripts/release-linux.sh` lo descarga con versión y SHA-256 fijos y se lo pasa a `appimagetool` | MIT; sus partes, BSD-2-Clause (squashfuse), BSD-3-Clause (zstd), zlib, LGPL-2.1 (libfuse3) y MIT (mimalloc, musl) | `linux/packaging/licenses/`, que `release-linux.sh` copia al AppImage en `usr/share/licenses/appimage-runtime/`, con `LEEME.txt` y dónde está el código fuente de cada parte (LGPL-2.1). No van en `assets/licenses/` porque solo se distribuyen en el AppImage |
| libarchive 3.8.11 (Tim Kientzle y colaboradores) | Android: Lanna la compila desde el código fuente oficial, con versión y SHA-256 fijos (`android/app/src/main/cpp/CMakeLists.txt`), como `liblanna_archive.so` | BSD-2-Clause | `assets/licenses/libarchive/COPYING.txt` |

En Windows, macOS y Linux, `lib/data/comic/libarchive.dart` usa la libarchive **del sistema**
(`archiveint.dll` de Windows 10/11, `/usr/lib/libarchive.2.dylib`, `libarchive.so.13`): no se
distribuye con Lanna. Si un build empieza a incluir su propia copia, su licencia y las de sus
dependencias (zlib, bzip2, liblzma, zstd…) van a `assets/licenses/`.

## Dependencias de Dart

Las licencias de los paquetes de `pubspec.yaml` las recoge Flutter y se muestran en la pantalla de
licencias de la app. Antes de añadir un paquete, comprueba que su licencia y la de lo que trae
dentro (código nativo, binarios, lo que usa en cada plataforma) son compatibles con GPL-3.0
(`AGENTS.md`, regla 6). Caso conocido: el paquete `rar`, que Lanna usaba antes, traía
UnrarKit en macOS e iOS y junrar en Android, los dos con la licencia de UnRAR, que no es compatible
con GPL. Se retiró y los RAR se leen solo con libarchive.
