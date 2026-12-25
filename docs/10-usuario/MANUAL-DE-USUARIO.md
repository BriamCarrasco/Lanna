# Manual de usuario — Lanna

**Versión documentada:** `0.1.0`

Lanna es un lector de libros y cómics para Android, Windows y Linux. Lee EPUB, PDF, CBZ y CBR desde las
carpetas donde ya guardas tus libros: no los copia, no te pide una cuenta y no tiene tienda ni anuncios.
Lleva tu progreso, tus marcadores, subrayados y notas, y te muestra cuánto lees cada día.

Este manual es para quien instala y usa Lanna. Describe, pantalla por pantalla, cada botón, cada opción y
cada mensaje que la app puede mostrarte. Para compilar Lanna desde el código, consulta el
[README del proyecto](../../README.md).

### Convenciones de este documento

- **Negrita**: nombre exacto de un botón, pestaña, opción o menú, tal como aparece en Lanna. Las rutas de
  menú van separadas por `›`: **Ajustes › Libros archivados**.
- `Monoespaciada`: nombres de archivo, carpetas, teclas, datos de ejemplo y textos de otros programas
  (Android, Windows, tu explorador de archivos).
- Entre comillas: mensajes que Lanna muestra tal cual. Las partes en *cursiva* cambian según el caso
  (un título, un número).
- *Toca* vale también para *haz clic* con el ratón. Cuando algo solo funciona con el dedo o solo con
  teclado, se dice.

## Índice

1. [Introducción](#1-introducción)
2. [Requisitos e instalación](#2-requisitos-e-instalación)
3. [Primeros pasos](#3-primeros-pasos)
4. [Guía por funcionalidad](#4-guía-por-funcionalidad)
   4.1. [Inicio](#41-inicio)
   4.2. [Biblioteca](#42-biblioteca)
   4.3. [Favoritos](#43-favoritos)
   4.4. [Carpetas](#44-carpetas)
   4.5. [Colecciones](#45-colecciones)
   4.6. [Autores](#46-autores)
   4.7. [El lector](#47-el-lector)
   4.8. [Estadísticas](#48-estadísticas)
   4.9. [Ajustes](#49-ajustes)
   4.10. [Archivar, quitar y eliminar: qué se conserva](#410-archivar-quitar-y-eliminar-qué-se-conserva)
   4.11. [Respaldar tu progreso y llevarlo a otro dispositivo](#411-respaldar-tu-progreso-y-llevarlo-a-otro-dispositivo)
   4.12. [Dónde guarda Lanna tus datos](#412-dónde-guarda-lanna-tus-datos)
5. [Configuración](#5-configuración)
6. [Roles y permisos](#6-roles-y-permisos)
7. [Referencia de errores](#7-referencia-de-errores)
8. [Solución de problemas y preguntas frecuentes](#8-solución-de-problemas-y-preguntas-frecuentes)
9. [Glosario](#9-glosario)

---

## 1. Introducción

### 1.1. Qué es Lanna

Lanna junta en un mismo lector tus libros (EPUB y PDF) y tus cómics (CBZ y CBR). Todos se leen con la
misma pantalla, los mismos gestos, los mismos marcadores y las mismas animaciones de paso de página.

Lo que la diferencia:

- **Lee en su sitio.** Eliges una o varias carpetas y Lanna muestra lo que hay dentro. Tus archivos se
  quedan donde están: Lanna nunca los mueve, los renombra ni los modifica. Solo borra un archivo si tú lo
  pides con un botón y lo confirmas ([§4.10](#410-archivar-quitar-y-eliminar-qué-se-conserva)).
- **Sin nada en medio.** No hay cuentas, ni anuncios, ni envío de datos. Todo lo que Lanna sabe de tu
  lectura se queda en tu dispositivo.
- **Número de página exacto.** En EPUB, Lanna cuenta las páginas reales del libro con tu tamaño de letra.
  Mientras las cuenta, muestra el porcentaje; no inventa un número.
- **Continuidad entre dispositivos.** Puedes exportar tu progreso a un archivo y llevarlo a otro equipo
  ([§4.11](#411-respaldar-tu-progreso-y-llevarlo-a-otro-dispositivo)).

### 1.2. Qué no hace (todavía)

- No sincroniza por internet. La sincronización con Google Drive está en preparación y hoy no aparece en
  la app. Para pasar tu progreso de un equipo a otro, usa el respaldo ([§4.11](#411-respaldar-tu-progreso-y-llevarlo-a-otro-dispositivo)).
- No tiene tienda ni descarga libros.
- No permite hacer zoom en las páginas de PDF ni de cómics.
- No lee otros formatos (MOBI, AZW, DJVU, TXT…). Los archivos con otra extensión se ignoran.

### 1.3. Idiomas

La app está en español e inglés. Por defecto sigue el idioma de tu sistema: si tu sistema está en
español, Lanna aparece en español; con cualquier otro idioma, en inglés. Puedes elegirlo en
**Ajustes › Idioma** ([§4.9.2](#492-idioma)).

---

## 2. Requisitos e instalación

### 2.1. Requisitos

| Plataforma | Requisitos |
|---|---|
| Android | Un teléfono o tableta Android. Lanna se instala con un archivo APK. |
| Windows | Windows 10 o posterior, de 64 bits. |
| Linux | Un equipo x86_64 (64 bits). Para leer CBR, la biblioteca `libarchive` del sistema (archivo `libarchive.so.13`). |

Lanna no necesita conexión a internet para funcionar. Solo la usa si abres un enlace de **Ajustes ›
Acerca de** (por ejemplo, **Buscar actualizaciones**), y entonces lo abre tu navegador.

### 2.2. Dónde descargar Lanna

Las versiones se publican en la página de versiones del proyecto en GitHub
(`https://github.com/BriamCarrasco/Lanna/releases`), la misma que abre **Buscar actualizaciones**.

> **Nota:** Lanna está en desarrollo y todavía no hay versiones publicadas. Cuando se publique una, la
> página tendrá estos archivos (donde `<versión>` es, por ejemplo, `0.1.0`):

| Archivo | Para |
|---|---|
| `lanna-<versión>-android.apk` | Android |
| `lanna-<versión>-windows-x64-setup.exe` | Windows, con instalador |
| `lanna-<versión>-windows-x64.zip` | Windows, portable (sin instalar) |
| `lanna-<versión>-linux-x86_64.AppImage` | Linux, un solo archivo ejecutable |
| `lanna-<versión>-linux-x64.tar.gz` | Linux, carpeta portable |
| `SHA256SUMS.txt` y `SHA256SUMS-linux.txt` | Comprobar que lo que descargaste no se dañó |

### 2.3. Instalar en Android

1. Descarga `lanna-<versión>-android.apk` en tu teléfono o tableta.
2. Ábrelo desde las descargas. Android te pedirá permiso para instalar apps de esa fuente, porque Lanna no
   viene de una tienda. Concédelo.
3. Toca `Instalar`.

**Resultado:** el icono de Lanna aparece con tus apps. Al abrirla por primera vez verás la bienvenida
([§3.1](#31-elegir-la-carpeta-de-tus-libros)).

Lanna no pide permisos de almacenamiento al instalarse. El acceso a tus libros lo das carpeta por
carpeta, cuando eliges una ([§3.1](#31-elegir-la-carpeta-de-tus-libros)).

### 2.4. Instalar en Windows

**Con instalador:**

1. Descarga `lanna-<versión>-windows-x64-setup.exe` y ábrelo.
2. Elige el idioma del instalador (español o inglés).
3. Elige si instalas Lanna solo para ti o para todos los usuarios del equipo. Para todos hace falta
   permiso de administrador.
4. Acepta la licencia (GPL-3.0-or-later).
5. Si quieres, marca la casilla para crear un icono en el escritorio. Viene desmarcada.
6. Termina. Al final puedes dejar marcada la opción `Abrir Lanna` para empezar a usarla.

**Resultado:** Lanna aparece en el menú Inicio. El instalador sigue el tema claro u oscuro de tu Windows.

**Portable:** descomprime `lanna-<versión>-windows-x64.zip` donde quieras y abre `lanna.exe` dentro de la
carpeta `Lanna`. No toca el registro ni el menú Inicio.

### 2.5. Instalar en Linux

**AppImage:**

1. Descarga `lanna-<versión>-linux-x86_64.AppImage`.
2. Dale permiso de ejecución (en una terminal: `chmod +x lanna-<versión>-linux-x86_64.AppImage`, o desde
   las propiedades del archivo en tu explorador).
3. Ábrelo.

**Carpeta portable:** descomprime `lanna-<versión>-linux-x64.tar.gz` y abre el programa `lanna` dentro de la
carpeta `Lanna`.

> **Importante:** para leer cómics CBR, tu sistema necesita `libarchive` (el archivo `libarchive.so.13`).
> La mayoría de las distribuciones lo traen; si no, instálalo con el gestor de paquetes de tu sistema. Sin
> esa biblioteca, Lanna no puede abrir el CBR y te avisa con un error ([§7](#7-referencia-de-errores)).

### 2.6. Actualizar

Lanna no se actualiza sola ni te avisa de versiones nuevas. Para ver si hay una:

1. Ve a **Ajustes › Acerca de**.
2. Toca **Buscar actualizaciones**. Se abre la página de versiones en tu navegador.
3. Si hay una versión nueva, descárgala e instálala encima de la que tienes, igual que la primera vez.

**Resultado:** tu biblioteca, tu progreso y tus ajustes se conservan, porque Lanna los guarda fuera de la
carpeta del programa ([§4.12](#412-dónde-guarda-lanna-tus-datos)). Al abrir la versión nueva, Lanna pone al
día sus datos por su cuenta.

> **Nota:** antes de actualizar, conviene exportar tu progreso ([§4.11](#411-respaldar-tu-progreso-y-llevarlo-a-otro-dispositivo)). No hace falta, pero es un respaldo gratis.

### 2.7. Desinstalar

Desinstalar nunca borra tus libros: están en tus carpetas y Lanna no los toca.

| Plataforma | Cómo | Qué pasa con tus datos de lectura |
|---|---|---|
| Android | Desinstala la app como cualquier otra. | Android borra los datos de Lanna (progreso, marcadores, estadísticas). Exporta tu progreso antes si lo quieres conservar. |
| Windows (instalador) | `Configuración` de Windows › `Aplicaciones` › Lanna › `Desinstalar`. | El desinstalador quita el programa y la caché, y pregunta "¿Borrar también tus datos de Lanna?". Si respondes **No** (lo que propone), tus datos de lectura se quedan en tu equipo y vuelven al reinstalar. Si respondes **Sí**, se borran sin vuelta atrás. |
| Windows (portable) y Linux | Borra la carpeta o el archivo AppImage. | Igual: tus datos de lectura se quedan en tu carpeta personal ([§4.12](#412-dónde-guarda-lanna-tus-datos)). |

---

## 3. Primeros pasos

Lanna no tiene inicio de sesión ni contraseña: al abrirla entras directo.

### 3.1. Elegir la carpeta de tus libros

La primera vez, Lanna te da la bienvenida con el mensaje "Tu biblioteca está vacía" y el texto "Elige la
carpeta donde guardas tus libros. Lanna los lee desde ahí, sin copiarlos."

1. Toca **Elegir carpeta**.
2. Se abre el selector de carpetas de tu sistema. Busca la carpeta donde guardas tus libros y elígela
   (los pasos de cada sistema, abajo).
3. Lanna muestra el diálogo **Añadiendo libros**, con el nombre de la carpeta ("Carpeta «*nombre*»"), cuántos
   libros lleva ("*N* de *total* libros"), el porcentaje y el archivo que está leyendo ("Leyendo «*archivo*»").
4. Espera a que termine o toca **Seguir en segundo plano** para cerrar el diálogo; la revisión sigue y
   puedes usar la app mientras tanto.

**Resultado:** al terminar, un aviso abajo resume lo que encontró, por ejemplo "*N* libros nuevos". Los
libros aparecen en **Inicio** y **Biblioteca**.

Lanna busca dentro de la carpeta y de todas sus subcarpetas los archivos `.epub`, `.pdf`, `.cbz` y `.cbr`.
Ignora los demás archivos y las carpetas y archivos ocultos (los que empiezan por un punto).

**En Android.** Se abre el selector de carpetas de Android.

1. Navega hasta la carpeta de tus libros (por ejemplo, `Descargas/Libros`).
2. Toca el botón para usar esa carpeta y acepta el permiso que pide Android.

Con eso, Lanna puede leer esa carpeta y todo lo que tenga dentro, también lo que agregues después. Ese
permiso es solo para esa carpeta: Lanna no ve el resto de tu almacenamiento. El mismo permiso deja a Lanna
borrar un archivo de esa carpeta, pero solo cuando tú lo pides ([§4.9.5](#495-libros-archivados)).

> **Nota:** Android no deja elegir algunas carpetas del sistema, como la raíz del almacenamiento o la
> carpeta `Descargas` entera. Si no puedes elegir una, crea una subcarpeta (por ejemplo,
> `Descargas/Libros`), mueve ahí tus libros y elígela.

**En Windows y Linux.** Se abre el diálogo de carpetas de tu sistema, con el título "Elegir carpeta de
libros". Elige la carpeta y confirma.

Puedes añadir más carpetas cuando quieras: con **Añadir carpeta** en **Biblioteca**, o en **Ajustes ›
Carpetas de la biblioteca** ([§4.9.4](#494-carpetas-de-la-biblioteca)).

### 3.2. La interfaz

Lanna se adapta al ancho de la ventana.

**Ventana ancha (720 px o más: computador, tableta en horizontal):** a la izquierda hay una barra lateral con el logo, el
campo **Buscar** y las secciones **Inicio**, **Biblioteca**, **Favoritos**, **Carpetas**, **Colecciones**,
**Autores** y **Estadísticas**. **Ajustes** queda abajo.

**Ventana estrecha (menos de 720 px, teléfono):** abajo hay una barra con **Inicio**, **Biblioteca**, **Estadísticas** y
**Ajustes**. Dentro de **Biblioteca**, arriba, tienes el campo "Buscar en la biblioteca" y unas pestañas:
**Todos**, **Favoritos**, **Carpetas**, **Colecciones** y **Autores**. Puedes cambiar de pestaña tocándola o
deslizando el dedo hacia los lados.

La búsqueda filtra la sección en la que estás. En ventana ancha, si escribes en **Buscar** desde **Inicio**,
Lanna te lleva a **Biblioteca** con los resultados.

**Abrir el menú de un libro.** En cualquier lista o cuadrícula de libros:

- con el dedo: mantén presionado el libro;
- con el ratón: haz clic derecho sobre el libro.

El menú tiene todo lo que puedes hacer con ese libro ([§4.2.4](#424-menú-de-un-libro)).

### 3.3. Recorrido guiado: de la carpeta a la primera página

Supón que guardas tus libros en la carpeta `Libros` y dentro tienes `La isla del tesoro.epub`.

1. Abre Lanna y toca **Elegir carpeta**. Elige `Libros`.
2. Cuando aparezca el aviso "*N* libros nuevos", ve a **Inicio**. Verás "Elige un libro para empezar a leer."
   y, debajo, **Añadidos hace poco**.
3. Toca la portada de `La isla del tesoro`. Se abre el lector, con los controles visibles arriba y abajo.
4. Toca el centro de la página para ocultar los controles y leer a pantalla completa.
5. Toca el borde derecho de la pantalla para pasar a la página siguiente (o desliza el dedo de derecha a
   izquierda; en el computador, pulsa `→`).
6. Toca el centro otra vez para ver los controles. Toca **Apariencia** (el botón `Aa`) y prueba el tema
   **Sepia** y un tamaño de letra mayor.
7. Toca **Marcador** (el icono de cinta) para guardar la página. Lanna muestra "Marcador añadido".
8. Toca **Volver** (la flecha arriba a la izquierda).

**Resultado:** en **Inicio**, el libro aparece arriba con su barra de progreso, la página o el porcentaje
donde quedaste y el botón **Seguir leyendo**. El tiempo que leíste ya cuenta en **Estadísticas**.

---

## 4. Guía por funcionalidad

### 4.1. Inicio

Es la pantalla con la que abre Lanna. Resume lo que estás leyendo y lo último que añadiste.

**Cómo se accede:** **Inicio** en la barra lateral o en la barra de abajo.

**Qué muestra:**

- **El libro que estás leyendo:** el último que tocaste y que no has terminado: portada, título, autor, una
  barra de progreso y dónde vas ("Pág. *N* · *porcentaje* %" o "*porcentaje* % leído"). Si llevas al menos
  5 minutos leyéndolo y avanzaste al menos un 2 %, también cuánto te falta según tu ritmo ("*tiempo* para
  terminar"). Debajo, el botón **Seguir leyendo** y cuándo leíste por última vez ("Leíste hace un
  momento", "Leíste hace *N* h", "Leíste ayer" o "Leíste hace *N* días").
- **Tu meta de hoy:** "Hoy llevas *N* de tus *meta* minutos" o, si ya la cumpliste, "Hoy cumpliste tu meta:
  *tiempo*".
- **También tienes abiertos:** hasta tres libros más que empezaste y no terminaste.
- **Esta semana:** cuánto leíste en la semana, "*tiempo*, en *N* de los 7 días", con el enlace **Ver tus
  estadísticas**. Aparece solo si tienes un libro empezado: desde 1240 px de ancho, junto al libro que
  estás leyendo; entre 1000 y 1239 px, junto a **También tienes abiertos**, si tienes otros libros
  abiertos. En ventanas más estrechas no aparece.
- **Añadidos hace poco:** los últimos libros que llegaron a tu biblioteca ("añadido hoy", "añadido ayer",
  "añadido hace *N* días"), con el enlace "Ver la biblioteca (*N*)".

Si todavía no empezaste ningún libro, arriba verás "Elige un libro para empezar a leer."

Un libro sale de **Inicio** cuando está terminado (llegaste a la última página o lo marcaste con **Marcar como terminado**) o cuando lo archivas.

**Estado vacío:** si tu biblioteca no tiene libros, **Inicio** muestra la bienvenida ([§3.1](#31-elegir-la-carpeta-de-tus-libros)). Si ya
elegiste una carpeta pero no tiene libros, verás "No encontramos libros en tus carpetas" con el texto
"Lanna lee EPUB, PDF, CBZ y CBR. Copia tus libros a la carpeta y actualiza la biblioteca." y el botón
**Actualizar**.

### 4.2. Biblioteca

Todos tus libros en un solo lugar, con búsqueda, filtros, orden y series.

**Cómo se accede:** **Biblioteca** en la barra lateral, o **Biblioteca › Todos** en el teléfono.

Arriba ves el título **Biblioteca** y, en ventanas de 900 px o más, cuántos libros tienes ("*N* libros").
Los botones de la barra cambian con el ancho de la ventana (por debajo de 900 px, **Ordenar** y **Filtros**
quedan solo como iconos):

| Botón | Qué hace |
|---|---|
| **Ordenar** (con el orden actual: **Recientes**, **Título** o **Autor**) | Cambia el orden. **Recientes** pone primero lo último que se añadió. Sin autor van al final. |
| **Filtros** | Abre el panel de filtros ([§4.2.2](#422-filtros)). Muestra cuántos filtros tienes activos. |
| **Ver como cuadrícula** / **Ver como lista** | Portadas grandes o una lista compacta. Solo en ventanas de 900 px o más. |
| **Más** (`⋯`) | **Seleccionar tomos** (solo si tienes algún PDF o cómic), **Actualizar biblioteca** y, si la ventana mide menos de 1240 px, **Añadir carpeta**. |
| **Añadir carpeta** | Elige otra carpeta de libros ([§3.1](#31-elegir-la-carpeta-de-tus-libros)). Visible como botón desde 1240 px de ancho; si no, está en **Más**. |

Toca un libro para abrirlo. Si el libro es de una carpeta y su archivo ya no está, aparece atenuado con la
etiqueta **No disponible** y, al tocarlo, Lanna te avisa: "No se encuentra «*título*» en su carpeta. Revisa
la carpeta y actualiza la biblioteca."

#### 4.2.1. Buscar

Escribe en **Buscar** (barra lateral) o en "Buscar en la biblioteca" (teléfono). Lanna busca en el título, el
autor y la ruta del archivo dentro de su carpeta. No distingue mayúsculas ni tildes: `garcia marquez`
encuentra `García Márquez`. Si escribes varias palabras, muestra los libros que tienen todas.

Arriba aparece **Resultados** con la cantidad. Si nada coincide: "Sin resultados para «*búsqueda*»".

En el computador:

| Tecla | Qué hace |
|---|---|
| `Ctrl` + `F` o `/` | Lleva el cursor al campo de búsqueda y selecciona lo escrito. |
| `Esc` (con el cursor en la búsqueda) | Borra la búsqueda y sale del campo. |

Para borrar la búsqueda con el ratón o el dedo, toca **Borrar búsqueda** (la `×` del campo). Al cambiar de
sección, la búsqueda se borra.

#### 4.2.2. Filtros

1. Toca **Filtros**.
2. En **Formato**, elige **Todos**, **EPUB**, **PDF** o **Cómics** (CBZ y CBR).
3. En **Estado**, elige **Todos**, **Sin empezar**, **Leyendo** o **Terminados**.
4. Toca **Listo**.

**Resultado:** arriba aparece **Todos los libros** con la cantidad que cumple los filtros y el botón
**Quitar filtros**. Si ninguno cumple: "Ningún libro coincide con los filtros".

| Estado | Incluye |
|---|---|
| **Sin empezar** | Libros que no has abierto o en los que no avanzaste, y que no están terminados. |
| **Leyendo** | Libros empezados que no están terminados. |
| **Terminados** | Libros terminados: llegaste a la última página o los marcaste con **Marcar como terminado**. |

> **Nota:** **Marcar como no terminado** saca el libro de **Terminados** aunque lo hayas leído entero.

Los filtros, el orden y la vista duran mientras estés en **Biblioteca**. Al salir, vuelven a **Todos**,
**Recientes** y cuadrícula.

#### 4.2.3. Actualizar la biblioteca

Lanna revisa tus carpetas cada vez que inicias la app, en segundo plano: puedes leer o moverte por la app
mientras tanto. Si estás en **Biblioteca** mientras revisa, arriba se ve "Revisando tus carpetas…" o
"Revisando tus carpetas… *N* de *total*" con una barra.

Para revisar a mano (por ejemplo, después de copiar libros nuevos a la carpeta):

- toca **Más › Actualizar biblioteca**, o
- en el teléfono, arrastra la lista hacia abajo.

**Resultado:** un aviso resume los cambios, separados por `·`:

| Aviso | Significa |
|---|---|
| "*N* libros nuevos" | Libros que no estaban. |
| "*N* movidos" | Libros que cambiaste de lugar o de nombre. Lanna los reconoce por su contenido y conservan su progreso. |
| "*N* no encontrados" | Archivos que ya no están. Quedan como **No disponible**, con todo su progreso, por si vuelven. |
| "*N* no se pudieron leer" | Archivos dañados o que Lanna no puede abrir. No se añaden. |
| "sin acceso a «*carpeta*»" | Lanna no pudo entrar a esa carpeta (se borró, se desconectó el disco o, en Android, se perdió el permiso). Sus libros quedan como **No disponible**. |
| "La biblioteca está al día" | No hubo cambios. |

Si la revisión falla del todo, verás "No se pudo revisar la carpeta: no se pudo leer. Comprueba que siga conectada." o, si la causa es otra, "No se pudo revisar la carpeta. Inténtalo de nuevo."

#### 4.2.4. Menú de un libro

Mantén presionado un libro (o haz clic derecho) en **Biblioteca**, **Favoritos**, **Carpetas**,
**Colecciones**, **Autores** o dentro de una serie.

| Opción | Qué hace |
|---|---|
| **Abrir** | Abre el libro en el lector. |
| **Detalles** | Abre la ficha del libro ([§4.2.5](#425-detalles-de-un-libro)). |
| **Añadir a favoritos** / **Quitar de favoritos** | Lo pone o lo quita de **Favoritos**. |
| **Marcar como terminado** / **Marcar como no terminado** | Guarda o borra la fecha en que lo terminaste. Decide si el libro está en **Terminados** o en **Leyendo** y en **Inicio**, aparece en **Detalles** y cuenta en los libros terminados del año en **Estadísticas**. No mueve tu posición en el libro. |
| **Añadir a colección** | Abre la lista de colecciones para marcar en cuáles está ([§4.5.3](#453-añadir-un-libro-a-una-colección-desde-su-menú)). |
| **Serie…** | Solo PDF y cómics. Pone el libro en una serie, la cambia o lo saca ([§4.2.6](#426-series)). |
| **Seleccionar** | Solo PDF y cómics, en **Biblioteca**. Empieza a seleccionar tomos con este ya marcado ([§4.2.7](#427-seleccionar-varios-tomos)). |
| **Archivar** | Libros de una carpeta. Lo saca de la biblioteca sin borrar nada ([§4.10](#410-archivar-quitar-y-eliminar-qué-se-conserva)). |
| **Eliminar** | Solo libros importados con versiones antiguas de Lanna (no vienen de una carpeta). Borra su copia interna ([§4.10](#410-archivar-quitar-y-eliminar-qué-se-conserva)). |

**Archivar un libro:**

1. Toca **Archivar**.
2. Lanna pregunta "¿Archivar «*título*»?" y explica: "Dejará de aparecer en la biblioteca, pero conserva su
   progreso, marcadores y subrayados. El archivo se queda en su carpeta. Puedes recuperarlo desde Ajustes →
   Libros archivados."
3. Toca **Archivar** (o **Cancelar**).

**Resultado:** aparece "«*título*» archivado" con el botón **Deshacer** durante unos segundos. Después puedes
recuperarlo en **Ajustes › Libros archivados** ([§4.9.5](#495-libros-archivados)).

El libro archivado desaparece de **Inicio**, **Biblioteca**, **Favoritos**, **Carpetas** y **Autores**, pero
sigue apareciendo dentro de las colecciones en las que estaba.

#### 4.2.5. Detalles de un libro

Muestra la portada, el título, el autor y unas etiquetas: formato, tamaño del archivo, "Añadido *fecha*" y,
si lo terminaste, "Terminado *fecha*". Debajo:

- "Progreso de lectura: *porcentaje* %" o **Sin empezar**;
- si leíste al menos un minuto, "Tiempo leído: *tiempo*" y, si aún no lo terminas y Lanna conoce tu ritmo,
  "*tiempo leído* · faltan ~*tiempo*".

Botones:

| Botón | Qué hace |
|---|---|
| **Archivar** / **Eliminar** | En un libro de carpeta se llama **Archivar**: hace la misma pregunta "¿Archivar «*título*»?" del menú y, al confirmar, cierra la ficha y muestra "«*título*» archivado" con **Deshacer**. En un libro importado antiguo se llama **Eliminar** y lo elimina ([§4.10](#410-archivar-quitar-y-eliminar-qué-se-conserva)). |
| **Cerrar** | Cierra la ficha. |
| **Leer** / **Seguir leyendo** | Abre el libro. |

> **Importante:** en un libro de tus carpetas, **Archivar** no borra el archivo. Para borrarlo, ve a
> **Ajustes › Libros archivados** ([§4.9.5](#495-libros-archivados)).

#### 4.2.6. Series

Las series agrupan tomos de PDF y cómics. Los EPUB no se agrupan en series.

Lanna arma las series sola: usa la serie que trae el cómic (en su archivo `ComicInfo.xml`) o la deduce del
nombre del archivo, quitando el número de tomo (`Astra 01.cbz` y `Astra 02.cbz` van a la serie
`Astra`). Si el nombre es solo un número, usa el nombre de la carpeta. Cuando una serie tiene dos tomos o
más, la biblioteca muestra una sola portada con "*N* tomos".

**Ver una serie:** toca su portada. Se abre la ventana de la serie con el nombre, "*N* tomos · *N* leídos" y
los tomos en orden. Toca un tomo para abrirlo o mantenlo presionado para su menú.

En **Opciones de la serie** (`⋯`):

| Opción | Qué hace |
|---|---|
| **Renombrar serie** | Cambia el nombre de toda la serie. Escribe el nuevo nombre y toca **Renombrar**. |
| **Separar tomos** | Pregunta "¿Separar «*serie*»?": "Los *N* tomos volverán a aparecer como libros sueltos en la biblioteca. No se borra ningún archivo ni progreso de lectura." Toca **Separar**. Luego aparece "«*serie*» separada en *N* tomos" con **Deshacer**. |
| **Archivar serie** | Pregunta "¿Archivar «*serie*»?": "Los *N* tomos dejarán de aparecer en la biblioteca, pero conservan su progreso, marcadores y subrayados. Los archivos se quedan en su carpeta. Puedes recuperarlos desde Ajustes → Libros archivados." Toca **Archivar**. Luego aparece "«*serie*» archivada · *N* tomos" con **Deshacer**. |

Si archivas o separas todos los tomos con la ventana abierta, verás "Esta serie ya no tiene tomos".

**Poner un libro en una serie (o cambiarla):**

1. En el menú del libro, toca **Serie…**.
2. En la ventana "Serie de «*título*»", escribe el nombre en **Nombre de la serie**. Lanna te sugiere las
   series que ya tienes mientras escribes.
3. Toca **Guardar**.

Para sacar el libro de su serie, toca **Quitar de la serie** en esa misma ventana.

#### 4.2.7. Seleccionar varios tomos

Sirve para mover varios PDF o cómics a una serie de una vez.

1. En **Biblioteca**, toca **Más › Seleccionar tomos** (o **Seleccionar** en el menú de un tomo).
2. Toca los tomos o las series que quieras. Los EPUB aparecen atenuados: no se pueden seleccionar. Arriba
   ves "Selecciona tomos" o "*N* seleccionados".
3. Si quieres, usa **Seleccionar todo** o **Quitar selección**.
4. Toca **Mover a serie**.
5. Escribe el nombre de la serie (ventana "Mover *N* tomos a una serie", o "Mover a una serie" si elegiste uno
   solo) y toca **Mover**. Para sacarlos de
   su serie, toca **Quitar de la serie**.

**Resultado:** aparece "*N tomos* en «*serie*»" (o "*N tomos* fuera de su serie") con **Deshacer**.

Para salir sin cambiar nada, toca **Cancelar** (la `×` arriba) o usa el gesto de volver de tu teléfono.

### 4.3. Favoritos

Los libros que marcaste con **Añadir a favoritos**, el último marcado primero.

**Cómo se accede:** **Favoritos** en la barra lateral, o **Biblioteca › Favoritos** en el teléfono.

**Estado vacío:** "Aún no tienes favoritos". En el teléfono: "Mantén presionado un libro y elige «Añadir a
favoritos». Así lo tendrás a mano aquí." En el computador: "Haz clic derecho en un libro y elige «Añadir a
favoritos». Así lo tendrás a mano aquí." Con el botón **Ir a la biblioteca**.

Si buscas y nada coincide: "Sin resultados en tus favoritos". Los libros archivados no aparecen en
**Favoritos**, pero no pierden la marca: vuelven si los restauras.

### 4.4. Carpetas

Explora tus libros tal como están ordenados en tus carpetas.

**Cómo se accede:** **Carpetas** en la barra lateral, o **Biblioteca › Carpetas** en el teléfono.

- Si tienes una sola carpeta, entras directo en ella.
- Si tienes varias, ves la lista ("*N* carpetas") con cuántos libros tiene cada una. Toca una para entrar.

Dentro de una carpeta ves primero sus subcarpetas y después sus libros. Arriba está la ruta
(`Libros › Novela › Clásicos`). Para subir un nivel, toca **Volver** o usa el gesto de volver.

Si buscas, Lanna busca en la carpeta donde estás y en todas sus subcarpetas. Si nada coincide: "Sin
resultados en esta carpeta".

| Estado vacío | Mensaje |
|---|---|
| No elegiste ninguna carpeta | "Todavía no elegiste ninguna carpeta", con **Elegir carpeta**. |
| La carpeta no tiene libros | "Esta carpeta no tiene libros" |

Para añadir o quitar carpetas, ve a **Ajustes › Carpetas de la biblioteca** ([§4.9.4](#494-carpetas-de-la-biblioteca)).

### 4.5. Colecciones

Agrupan libros a tu manera: una saga, lo pendiente, lo que quieres releer. Un libro puede estar en varias
colecciones.

**Cómo se accede:** **Colecciones** en la barra lateral, o **Biblioteca › Colecciones** en el teléfono.

La lista muestra cada colección con cuántos libros tiene ("*N* colecciones" arriba). Toca una para verla.

Los libros archivados no se ven ni cuentan en sus colecciones, pero no pierden su sitio: al restaurarlos
vuelven a ellas.

**Estado vacío:** "Aún no tienes colecciones", con "Sirven para agrupar libros a tu manera: una saga, lo que
tienes pendiente, lo que quieres releer." y el botón **Nueva colección**. Si buscas y nada coincide:
"Ninguna colección coincide con la búsqueda".

#### 4.5.1. Crear una colección

1. Toca **Nueva colección** (en el teléfono, el `+`).
2. Escribe el nombre en **Nombre**, por ejemplo `Pendientes`.
3. Toca **Guardar**.

Si dejas el nombre vacío, no se crea nada.

#### 4.5.2. Ver, llenar, renombrar o eliminar una colección

Dentro de una colección:

- **Añadir libros** abre **Libros en la colección**: marca o desmarca libros y toca **Listo**. Los cambios se
  guardan al marcar.
- El menú `⋯` tiene **Renombrar** (abre "Renombrar colección") y **Eliminar colección**.
- **Volver** te lleva a la lista de colecciones.

**Estado vacío:** "Esta colección está vacía", con "Añade libros desde aquí o desde el menú de cualquier
libro." y **Añadir libros**. Si no tienes libros en la biblioteca, la ventana de añadir muestra "La
biblioteca está vacía".

> **Importante:** **Eliminar colección** pregunta antes "¿Eliminar la colección «*nombre*»?": "Se borrará la
> colección. Sus libros no se tocan: siguen en la biblioteca con todo lo suyo. No se puede deshacer." Toca
> **Eliminar** (o **Cancelar**). Solo se pierde la agrupación.

#### 4.5.3. Añadir un libro a una colección desde su menú

1. En el menú del libro, toca **Añadir a colección**.
2. Marca las colecciones donde lo quieres (o desmarca para sacarlo). Si no tienes ninguna, verás "Todavía no
   tienes colecciones".
3. Para crear una nueva, escribe el nombre en el campo **Nueva colección** y toca **Crear colección** (el
   `+`) o pulsa `Enter`. El libro entra en ella.
4. Toca **Listo**.

### 4.6. Autores

Tus libros agrupados por autor, en orden alfabético.

**Cómo se accede:** **Autores** en la barra lateral, o **Biblioteca › Autores** en el teléfono.

La lista muestra cada autor con cuántos libros tiene ("*N* autores" arriba). Los libros sin autor van
juntos bajo **Sin autor**. Toca un autor para ver sus libros; **Volver** regresa a la lista. La búsqueda
filtra por nombre de autor.

**Estado vacío:** "Aún no hay autores", con "Salen de los libros de tu biblioteca. Cuando agregues alguno,
aparecerán aquí." y **Ir a la biblioteca**.

El autor sale de los datos del libro (del EPUB, del PDF o del `ComicInfo.xml` del cómic). Lanna no permite
editarlo.

### 4.7. El lector

Una sola pantalla para EPUB, PDF, CBZ y CBR. Lanna abre el libro donde lo dejaste.

**Cómo se accede:** toca un libro, **Seguir leyendo** en **Inicio**, **Leer** en **Detalles** o **Abrir**
en el menú de un libro.

#### 4.7.1. Qué funciona en cada formato

No todos los formatos permiten lo mismo. Cuando un formato no admite algo, la opción no aparece.

| Función | EPUB | PDF | CBZ / CBR |
|---|---|---|---|
| Tema, columnas, animación | Sí | Sí | Sí |
| Fuente, tamaño de letra, interlínea, número de página en la hoja | Sí | No | No |
| Buscar en el libro | Sí | Sí | No |
| Seleccionar texto, subrayar, notas, copiar | Sí | Sí | No |
| Marcadores | Sí | Sí | Sí |
| Índice (pestaña **Capítulos**) | Si el libro lo trae | Si el PDF lo trae | No (los marcadores sí) |
| Cambiar la dirección de lectura | No (sigue la del libro) | Sí | Sí |
| Tiempo restante del libro en la barra | Sí | No | No |

#### 4.7.2. Los controles

Al abrir un libro, los controles están visibles. Toca el centro de la página para ocultarlos o mostrarlos.
En Android, al ocultarlos también se ocultan las barras del sistema.

**Barra de arriba (de izquierda a derecha):**

| Control | Qué hace |
|---|---|
| **Volver** (`‹`) | Cierra el libro. Tu posición queda guardada. |
| Título · autor | Solo informa. |
| **Índice** | Abre el panel de capítulos, marcadores y notas ([§4.7.6](#476-índice-marcadores-y-notas)). |
| **Apariencia** (`Aa`) | Abre el panel de apariencia ([§4.7.5](#475-apariencia)). |
| **Marcador** | Pone o quita un marcador en la página actual ([§4.7.7](#477-marcadores)). Se rellena cuando la página tiene marcador. |
| **Buscar** | Abre la búsqueda ([§4.7.9](#479-buscar-en-el-libro)). Solo en EPUB y PDF. |

**Barra de abajo:**

- a la izquierda, dónde estás: el capítulo en EPUB, o "Página *N* de *total*" ("Páginas *N*–*M* de *total*"
  cuando ves dos páginas) en PDF y cómics;
- en el centro, la barra de avance. Arrástrala para saltar a otra parte; mientras arrastras, una burbuja
  dice adónde vas (el porcentaje, como `48 %`, o "Pág. *N* de *total*"). A su derecha, en EPUB, el número de
  página (`48 / 312`) cuando Lanna ya contó las páginas y el porcentaje mientras las cuenta; en PDF y
  cómics, el porcentaje;
- a la derecha, en EPUB, una estimación del tiempo que te falta: "quedan ~*N* min". Es aproximada: se basa
  en el largo del texto que queda, no en tu ritmo.

#### 4.7.3. Pasar página: gestos, ratón y teclado

| Cómo | Qué hace |
|---|---|
| Tocar el borde derecho o izquierdo (una franja estrecha junto a cada borde) | Página siguiente o anterior. Se puede apagar en **Ajustes › Lectura** ([§4.9.1](#491-lectura)). |
| Deslizar el dedo o el lápiz hacia un lado | Pasa la página. Con **Pasar hoja** o **Deslizar**, la página sigue tu dedo; si la sueltas antes de la mitad, vuelve a su sitio. |
| Tocar el centro | Muestra u oculta los controles. |
| Arrastrar la barra de avance | Salta a cualquier parte del libro. |

Con el ratón, el arrastre no pasa página: usa clic en los bordes, la barra de avance o el teclado. La rueda
del ratón no pasa página.

**Teclado (Windows y Linux, o Android con teclado):**

| Tecla | Qué hace |
|---|---|
| `→` / `←` | Página siguiente / anterior. En libros de derecha a izquierda, al revés: la flecha va hacia donde avanza la lectura. Las demás teclas de paso de página no cambian. |
| `Av Pág` / `Re Pág` | Página siguiente / anterior, sin importar la dirección. |
| `Espacio` | Página siguiente. |
| `Enter` | Muestra u oculta los controles. |
| `Esc` | Cierra el panel abierto. Si no hay panel, vuelve a la página. Si ya estás en la página, cierra el libro. |
| `Tab` | Recorre los botones y paneles. |

`Espacio` y `Enter` funcionan cuando el foco está en la página (no en un botón). Con un panel abierto, las
flechas y las teclas de página no pasan página: primero cierra el panel con `Esc`.

#### 4.7.4. Animación de paso de página

Elige cómo cambia la página. La opción es la misma en el lector (**Apariencia**) y en **Ajustes ›
Lectura**:

| Opción | Efecto |
|---|---|
| **Pasar hoja** | La hoja se curva como una página de papel. Sigue tu dedo al arrastrar. |
| **Deslizar** | La página se desliza hacia un lado. Sigue tu dedo al arrastrar. Es la opción por defecto. |
| **Desvanecer** | Una página se funde con la siguiente. |
| **Ninguna** | Cambio instantáneo. |

#### 4.7.5. Apariencia

Toca **Apariencia** (`Aa`). El panel aparece en una esquina; tócalo fuera o pulsa `Esc` para cerrarlo. Los
cambios se aplican al momento y valen para todos tus libros.

| Opción | Valores | Formatos |
|---|---|---|
| **Tema** | **Claro**, **Sepia**, **Oscuro** (por defecto) o **Negro**. | Todos |
| **Fuente** | **Serif** (por defecto), **Sans** o **Libro** (la fuente que trae el propio libro; solo aparece si la trae). | EPUB |
| **Tamaño** | De `A` a `A`: del 70 % al 220 %, de 5 en 5. Por defecto, 110 %. | EPUB |
| **Interlínea** | **Interlineado compacto**, **Interlineado normal** (por defecto) o **Interlineado amplio**. | EPUB |
| **Páginas** | **Auto** (por defecto), **1** o **2**. **Auto** muestra dos páginas lado a lado si la ventana mide 820 px de ancho o más. | Todos |
| **N.º pág.** | **Mostrar** (por defecto) u **Ocultar** el número de página dentro de la hoja. | EPUB |
| **Lectura** | "Izq → Der" o "Der → Izq" ([§4.7.10](#4710-dirección-de-lectura)). | PDF y cómics |
| **Animación de paso de página** | Ver [§4.7.4](#474-animación-de-paso-de-página). | Todos |

En PDF y cómics con **2** páginas, una página apaisada (una doble página escaneada) se muestra sola.

Si el libro trae su fuente en un formato que Lanna no sabe abrir, verás bajo **Fuente**: "Este libro trae
su fuente en un formato que Lanna todavía no puede abrir (WOFF2)." En ese caso la opción **Libro** no
aparece y el texto se muestra con **Serif** o **Sans**.

Cambiar el tamaño, la interlínea, la fuente, las columnas o el tamaño de la ventana vuelve a contar las
páginas; mientras tanto, la barra muestra el porcentaje.

#### 4.7.6. Índice, marcadores y notas

Toca **Índice**. Se abre un panel lateral con tres pestañas (en un cómic, dos: no tiene **Notas**, porque en sus páginas no se puede subrayar):

| Pestaña | Muestra | Si está vacía |
|---|---|---|
| **Capítulos** | El índice del libro, con el capítulo actual resaltado. Abajo, el total de capítulos y de páginas ("*N* capítulos", "*N* páginas"). | "Este libro no trae índice" |
| **Marcadores** | Tus marcadores, con el nombre del capítulo (o **Marcador** si no tiene) y el porcentaje del libro. | "Sin marcadores todavía" |
| **Notas** | Tus subrayados, con su color, el texto subrayado y la nota si la tiene. | "Sin notas todavía" |

Toca una entrada para ir ahí; el panel se cierra. Para borrar un marcador o un subrayado desde aquí, toca
**Quitar marcador** o **Quitar subrayado** junto a él. Se borra sin confirmación. Para cerrar el panel,
toca **Cerrar**, toca fuera o pulsa `Esc`.

#### 4.7.7. Marcadores

1. Ve a la página que quieres guardar.
2. Toca **Marcador**.

**Resultado:** "Marcador añadido". El icono se rellena. Para quitarlo, toca **Marcador** otra vez en esa
página: "Marcador quitado". Encuentras tus marcadores en **Índice › Marcadores**.

#### 4.7.8. Subrayados y notas

Disponible en EPUB y PDF.

**Subrayar:**

1. Selecciona el texto. Con el dedo: mantén presionado y arrastra. Con el ratón: haz clic y arrastra (en
   PDF, mantén pulsado el botón un momento antes de arrastrar).
2. Aparece una barra sobre el texto. Toca un color: **Subrayar en amarillo**, **Subrayar en verde**,
   **Subrayar en azul** o **Subrayar en rosa**.

Para copiar el texto en vez de subrayarlo, toca **Copiar** en esa misma barra: "Texto copiado".

**Cambiar el color, añadir una nota o borrar un subrayado:**

1. Toca el texto subrayado. Se abre un panel con el texto y los colores.
2. Toca otro color para cambiarlo, o:
   - **Añadir nota** (o **Editar nota** si ya tiene): escribe en **Nota** ("Escribe una nota") y toca
     **Guardar**;
   - **Eliminar**: borra el subrayado y su nota, sin confirmación.

Los subrayados y sus notas aparecen en **Índice › Notas**.

#### 4.7.9. Buscar en el libro

Disponible en EPUB y PDF.

1. Toca **Buscar**. Se abre el panel **Buscar en el libro**.
2. Escribe una palabra o frase en "Palabra o frase" (al menos 2 letras) y pulsa `Enter`. Antes de buscar,
   el panel dice "Escribe y pulsa Enter"; con una sola letra, "Escribe al menos 2 letras".
3. Mientras busca, verás "Buscando…". Luego, "*N* coincidencias" y la lista de fragmentos, o "Sin
   coincidencias".
4. Toca un fragmento para ir a esa parte del libro. El panel se cierra.

La búsqueda no distingue mayúsculas ni tildes. Muestra como máximo 400 coincidencias en EPUB y 200 en PDF; si llega a ese tope, el panel dice "Las primeras *N* coincidencias; escribe algo más concreto para ver el resto".

#### 4.7.10. Dirección de lectura

Algunos cómics y mangas se leen de derecha a izquierda.

- **Cómics:** si el cómic lo indica en su `ComicInfo.xml`, Lanna lo abre de derecha a izquierda.
- **PDF y cómics:** puedes cambiarlo en **Apariencia › Lectura**: "Izq → Der" o "Der → Izq". Lanna
  recuerda la elección para ese libro.
- **EPUB:** sigue la dirección que trae el libro; no se cambia a mano.

Con "Der → Izq", todo se invierte: el borde izquierdo avanza, se desliza de izquierda a derecha para
avanzar, `←` pasa a la página siguiente y la barra de avance crece hacia la izquierda.

#### 4.7.11. PDF con contraseña

Si el PDF está protegido, Lanna muestra **PDF protegido** y pide la **Contraseña**.

1. Escríbela.
2. Toca **Abrir** (o pulsa `Enter`).

Si la contraseña no es correcta, Lanna la vuelve a pedir. Si tocas **Cancelar** o la dejas vacía, verás
"PDF protegido con contraseña". Lanna no guarda la contraseña: la pide cada vez que abres el libro.

#### 4.7.12. Qué guarda Lanna mientras lees

- **Tu posición:** poco después de cada cambio de página y al salir del libro o de la app.
- **El tiempo de lectura:** para **Estadísticas** ([§4.8](#48-estadísticas)).
- **Que terminaste el libro:** cuando llegas a la última página: guarda la fecha, igual que **Marcar como
  terminado**, si el libro no tenía ya una.

Si activaste **Mantener la pantalla encendida al leer**, la pantalla no se apaga mientras el libro está
abierto.

### 4.8. Estadísticas

Cuánto lees, tu meta diaria y tu racha.

**Cómo se accede:** **Estadísticas** en la barra lateral o en la barra de abajo.

#### 4.8.1. Cómo mide Lanna el tiempo

Lanna suma el tiempo con un libro abierto mientras haces algo: pasar página, tocar la pantalla. Si pasan
5 minutos sin actividad, deja de contar hasta que vuelvas a tocar. Los ratos de menos de 10 segundos no
cuentan. Si lees pasada la medianoche, el tiempo se reparte entre los dos días.

Antes de tu primera lectura, verás: "Lanna empieza a medir desde ahora. Cada vez que leas se suma el tiempo,
y deja de contar tras 5 minutos sin pasar página ni tocar la pantalla."

#### 4.8.2. Meta diaria y racha

- **Meta diaria**: los minutos que quieres leer cada día. Por defecto, 20. Cámbiala con el botón "Meta:
  *N* min" (arriba a la derecha) eligiendo "*N* min al día", o en **Ajustes › Lectura** ([§4.9.1](#491-lectura)).
  Valores: 10, 20, 30, 45 o 60 minutos.
- **Racha**: cuántos días seguidos cumpliste la meta. Si hoy todavía no la cumples, la racha que viene de
  ayer sigue viva hasta que termine el día.

> **Nota:** la racha se calcula con la meta que tienes ahora. Si subes la meta, los días pasados que no la
> alcanzan dejan de contar para la racha.

#### 4.8.3. Vistas: Diario y Resumen

Elige la vista con **Diario** o **Resumen** (arriba a la derecha desde 1000 px de ancho; bajo el título en ventanas más estrechas).
Lanna recuerda la que usaste.

**Diario:**

- **Esta semana**: barras por día con la línea de tu meta. Dice "Esta semana leíste *tiempo*, en *N* de los 7
  días." (o "Esta semana todavía no has leído.") y "La línea marca tu meta." junto con tu meta de hoy.
- **El mes**: un calendario del mes actual con los días que leíste ("*N* días con lectura").
- **Tu año, mes a mes**: tiempo leído en cada mes.
- **Lo que leíste**: tus últimas sesiones por libro y día: cuándo, cuánto tiempo, "*N* páginas" o
  "avanzaste *porcentaje* %". Toca una para abrir el libro. Sin lecturas: "Aquí aparecerá lo que leas cada
  día."
- **Resumen del año:** con el título "En *año*", dice "*tiempo* de lectura y *N libros terminados*." y, si
  tienes, "Tu mejor racha: *N* días seguidos."
- **Libros terminados:** con el título "Terminados en *año*", las portadas de los libros que terminaste este año. Toca una para abrirlo.

**Resumen:**

| Tarjeta | Muestra |
|---|---|
| **Hoy** | Tiempo de hoy, con un anillo de avance hacia la meta. Debajo, "Faltan *tiempo*" o "Meta cumplida". |
| **Racha** | "*N* días" o "Sin racha". Debajo, "Mejor: *N* días" o "Cumple la meta para empezar una". |
| **Esta semana** | Tiempo desde el lunes ("Desde el lunes"). |
| **Este año** | Tiempo del año y "*N* libros terminados". |

Debajo, un calendario de los últimos meses ("ÚLTIMOS *N* MESES"): cada cuadro es un día, más oscuro cuanto
más leíste (leyenda de **Menos** a **Más**). Toca un día para ver cuánto leíste ("Sin lectura" si nada) y si
cumpliste la meta. Al lado, **Tiempo por mes** y **Días con lectura**.

Con teclado, cuando el calendario tiene el foco: `↑` / `↓` cambian de día y `←` / `→` saltan una semana.

### 4.9. Ajustes

**Cómo se accede:** **Ajustes** en la barra lateral (abajo) o en la barra de abajo.

#### 4.9.1. Lectura

| Opción | Qué hace |
|---|---|
| **Animación de paso de página** ("Efecto al avanzar entre páginas") | **Pasar hoja**, **Deslizar**, **Desvanecer** o **Ninguna** ([§4.7.4](#474-animación-de-paso-de-página)). |
| **Tocar los bordes para pasar página** | Si la apagas, tocar los bordes muestra u oculta los controles en vez de pasar página. Deslizar y el teclado siguen funcionando. |
| **Mantener la pantalla encendida al leer** | Evita que la pantalla se apague con un libro abierto. |
| **Meta diaria de lectura** ("La racha cuenta los días en que la cumples") | `10 min`, `20 min`, `30 min`, `45 min` o `60 min` ([§4.8.2](#482-meta-diaria-y-racha)). |

#### 4.9.2. Idioma

**Idioma de la aplicación**: **Sistema** (por defecto), **Español** o **English**. El cambio se aplica al
momento.

#### 4.9.3. Respaldo

**Exportar progreso** ("Guarda un respaldo para llevarlo a otro dispositivo") con el botón **Exportar**, e
**Importar progreso** ("Los libros se reconocen por su contenido; se conserva siempre la lectura más
reciente") con el botón **Importar**. Ver [§4.11](#411-respaldar-tu-progreso-y-llevarlo-a-otro-dispositivo).

#### 4.9.4. Carpetas de la biblioteca

Dice "Lanna lee los libros desde estas carpetas, sin copiarlos." (o, sin carpetas, "Todavía no elegiste
ninguna carpeta. Lanna lee los libros desde ahí, sin copiarlos.") y lista tus carpetas. En Windows y Linux
se ve también la ruta de cada una.

**Añadir una carpeta:** toca **Añadir carpeta** ([§3.1](#31-elegir-la-carpeta-de-tus-libros)).

**Quitar una carpeta:**

> **Importante:** quitar una carpeta borra de Lanna todo lo de sus libros, también los que tenías
> archivados: progreso, marcadores, subrayados, notas, tiempo de lectura, fecha de terminado, favoritos,
> serie y su lugar en colecciones. Tus archivos no se tocan. Si después vuelves a añadir la carpeta, los libros vuelven como nuevos. Exporta tu progreso antes
> si quieres poder recuperarlo ([§4.11](#411-respaldar-tu-progreso-y-llevarlo-a-otro-dispositivo)).

1. Toca **Quitar carpeta** (la `×` junto a la carpeta). No está disponible mientras Lanna revisa tus
   carpetas.
2. Lanna pregunta "¿Quitar «*carpeta*»?": "Sus libros, también los archivados, saldrán de la biblioteca
   junto con su progreso, marcadores, subrayados, tiempo de lectura, favoritos, series y su lugar en tus
   colecciones. Los archivos no se tocan, pero si vuelves a añadir la carpeta, los libros empiezan de cero."
3. Toca **Quitar** (o **Cancelar**).

En Android, quitar la carpeta también le devuelve a Android el permiso que le diste a Lanna sobre ella.

Si tienes libros archivados, debajo aparece el enlace "Libros archivados · *N*" ([§4.9.5](#495-libros-archivados)).

#### 4.9.5. Libros archivados

Toca "Libros archivados · *N*" en **Ajustes › Carpetas de la biblioteca**. Se abre **Libros archivados**:
"No aparecen en la biblioteca. Al restaurarlos vuelven con su progreso, marcadores y subrayados. También
puedes eliminarlos del dispositivo."

Cada libro muestra su carpeta y su ruta. Junto a cada uno:

- **Restaurar**: vuelve a la biblioteca y a sus colecciones con todo lo que tenía.
- **Eliminar del dispositivo** (el icono de papelera): borra el archivo de tu carpeta.

Sin libros archivados: "No hay libros archivados". **Cerrar** cierra la ventana.

**Eliminar un libro del dispositivo:**

> **Importante:** esto borra el archivo del libro de tu carpeta y, de Lanna, su progreso, marcadores,
> subrayados, notas, tiempo de lectura, fecha de terminado, favorito, serie y su lugar en colecciones. No
> se puede deshacer.

1. Archiva el libro ([§4.2.4](#424-menú-de-un-libro)).
2. En **Libros archivados**, toca **Eliminar del dispositivo** junto al libro.
3. Lanna pregunta "¿Eliminar «*título*» del dispositivo?" y dice qué archivo borra: "Se borrará el archivo
   «*archivo*» de la carpeta «*carpeta*» y se quitará de Lanna junto con su progreso, marcadores, subrayados,
   tiempo de lectura, favorito, serie y su lugar en tus colecciones. No se puede deshacer." Si Lanna no conoce
   la carpeta, el texto omite esa parte: "Se borrará el archivo «*archivo*» y se quitará de Lanna junto con su
   progreso, marcadores, subrayados, tiempo de lectura, favorito, serie y su lugar en tus colecciones. No se
   puede deshacer."
4. Toca **Eliminar** (o **Cancelar**).

**Resultado:** "«*título*» eliminado del dispositivo".

| Si pasa esto | Verás |
|---|---|
| Lanna no tiene permiso para borrar en esa carpeta (en Android, por el permiso de la carpeta; en Windows y Linux, porque tu usuario no puede borrar el archivo) | "Lanna no tiene permiso para borrar en «*carpeta*». Vuelve a añadir la carpeta desde la Biblioteca para concederlo." |
| Otro problema al borrar | "No se pudo eliminar «*título*». Inténtalo de nuevo." |

> **Nota:** las carpetas que añadiste en Android con versiones anteriores de Lanna pueden tener solo permiso
> de lectura. Para borrar en ellas, vuelve a elegir la misma carpeta con **Añadir carpeta**: Android pedirá
> el permiso de nuevo y tus libros siguen ahí.

#### 4.9.6. Acerca de

| Elemento | Qué hace |
|---|---|
| `Lanna 0.1.0 · GPL-3.0-or-later` | Abre la pantalla de licencias: el aviso legal de Lanna y las licencias de todo lo que incluye (PDFium, libarchive, las tipografías Manrope y Newsreader y los componentes de Flutter). |
| **De dónde viene Lanna** | Abre la historia del nombre y del logo ([§4.9.7](#497-de-dónde-viene-lanna)). |
| **Código fuente** | Abre la página del proyecto en tu navegador. |
| **Buscar actualizaciones** | Abre la página de versiones en tu navegador ([§2.6](#26-actualizar)). |

Si el navegador no se abre: "No se pudo abrir el enlace".

El aviso legal dice: "Copyright © 2026 Lanna contributors. Software libre bajo la licencia GPL-3.0-or-later.
Se distribuye SIN NINGUNA GARANTÍA."

#### 4.9.7. De dónde viene Lanna

Cuenta de dónde salen el nombre y el logo, en dos apartados: **El nombre** y **La identidad visual**,
cada uno con su foto ("Foto de Lanna" y "Foto de Zoe"). **Volver** regresa a **Ajustes**.

### 4.10. Archivar, quitar y eliminar: qué se conserva

Lanna distingue entre sacar un libro de la vista y borrar algo de verdad.

| Acción | Dónde | El archivo del libro | Progreso, marcadores, subrayados, notas | Tiempo de lectura (estadísticas) | Favorito, serie, colecciones | Se recupera |
|---|---|---|---|---|---|---|
| **Archivar** | Menú del libro o **Detalles** de un libro de carpeta | Se queda | Se conservan | Se conserva | Se conservan | Sí: **Deshacer** o **Restaurar** |
| **Archivar serie** | Ventana de la serie | Se quedan | Se conservan | Se conserva | Se conservan | Sí: **Deshacer** o **Restaurar** |
| **Quitar carpeta** | **Ajustes › Carpetas de la biblioteca** | Se quedan | Se borran | Se borra | Se borran | No (solo con un respaldo previo, [§4.11](#411-respaldar-tu-progreso-y-llevarlo-a-otro-dispositivo)) |
| **Eliminar del dispositivo** | **Ajustes › Libros archivados** | Se borra | Se borran | Se borra | Se borran | No |
| **Eliminar** (libro importado antiguo) | Menú del libro o **Detalles** | Se borra la copia interna | Se borran | Se borra | Se borran | No |
| **Eliminar colección** | Dentro de la colección | No se toca | No se tocan | No se toca | Se pierde solo esa colección | No |

Lanna nunca borra un archivo por un gesto (como deslizar): siempre hay un botón y una confirmación.

Sobre los libros importados antiguos: las primeras versiones de Lanna copiaban cada libro dentro de la
app. Si tienes alguno así, su menú dice **Eliminar** en vez de **Archivar**. Al pedirlo, Lanna pregunta
"¿Eliminar «*título*»?" ("Se quitará de la biblioteca y se borrará el archivo importado, junto con su
progreso, marcadores, subrayados, tiempo de lectura, favorito, serie y su lugar en tus colecciones. No se
puede deshacer.") y, al confirmar, muestra "«*título*» eliminado". Las notas van con los subrayados y
también se borran.
Si ese mismo libro aparece en una de tus carpetas, Lanna lo enlaza con el archivo de la carpeta y borra la
copia interna sola, sin perder nada.

### 4.11. Respaldar tu progreso y llevarlo a otro dispositivo

Lanna guarda todo en tu dispositivo. Para tener un respaldo, o para seguir leyendo en otro equipo, exporta
tu progreso a un archivo y llévalo donde quieras (una memoria USB, tu nube, un correo a ti mismo).

**Qué incluye el archivo (por cada libro con algo que guardar, también los archivados):**

- dónde vas y el porcentaje;
- si lo terminaste y cuándo;
- tus sesiones de lectura (para las estadísticas);
- tus marcadores, subrayados y notas;
- si es favorito, si está archivado y su serie;
- tus colecciones.

**Qué no incluye:** los libros (los archivos), tus carpetas ni tus ajustes (tema, tamaño de letra, meta,
idioma). En el otro equipo tienes que tener los mismos libros en una carpeta de Lanna.

> **Nota:** el archivo contiene los títulos y autores de tus libros, tus subrayados y tus notas. Guárdalo
> donde no lo vean otros.

> **Importante:** en Android, la copia de seguridad del sistema y la transferencia a un móvil nuevo no
> llevan nada de Lanna, para que tus datos no salgan del dispositivo sin que lo decidas. Antes de cambiar
> de móvil o de desinstalar, exporta tu progreso.

#### 4.11.1. Exportar

1. Ve a **Ajustes › Respaldo**.
2. En **Exportar progreso**, toca **Exportar**.
3. Elige dónde guardarlo (ventana "Exportar progreso de lectura"). El nombre propuesto es
   `lanna-progreso-<fecha>.json`, por ejemplo `lanna-progreso-2026-12-19.json`.

**Resultado:** "Progreso de lectura exportado". Si cancelas, no pasa nada. Si falla: "No se pudo exportar el
progreso. Inténtalo de nuevo."

#### 4.11.2. Importar

1. En el otro equipo, instala Lanna y añade la carpeta con tus libros ([§3.1](#31-elegir-la-carpeta-de-tus-libros)). Espera a que termine la revisión.
2. Ve a **Ajustes › Respaldo**.
3. En **Importar progreso**, toca **Importar**. Lanna pregunta "¿Importar progreso?": "Se añaden los
   marcadores, subrayados, sesiones y colecciones del archivo, sin borrar nada. La posición de lectura solo
   cambia si la del archivo es más reciente, pero la serie y el archivado de cada libro se toman del archivo,
   aunque sea antiguo. No se puede deshacer." Toca **Importar** (o **Cancelar**).
4. Elige el archivo `.json` (ventana "Importar progreso de lectura").

> **Importante:** importar un archivo antiguo no deshace una importación. Si te equivocas de archivo, solo
> puedes volver atrás con una copia de la base de datos.

**Resultado:** un aviso resume lo que pasó, separado por `·`:

| Aviso | Significa |
|---|---|
| "Progreso importado en *N* libros" | Libros que recibieron algo nuevo. |
| "*N* colecciones actualizadas" | Colecciones creadas o completadas. |
| "*N* libros ya al día" | Libros donde ya tenías todo lo del archivo. |
| "*N* libros no están en esta biblioteca" | Libros del respaldo que no están en este equipo. |
| "*N* entradas no válidas" | Partes del archivo que Lanna no pudo leer. |
| "No había progreso nuevo que importar" | Nada que agregar. |
| "El respaldo no tiene progreso para importar" | El archivo no trae libros ni colecciones. |

**Cómo combina Lanna los datos:**

- Reconoce cada libro por su contenido, no por su nombre ni su ubicación: puedes tenerlo en otra carpeta o
  con otro nombre de archivo. Si el archivo del libro es distinto (otra edición), lo busca por título,
  autor y formato, y solo si en este equipo hay un único libro que coincide. En ese caso trae el
  porcentaje (sin la posición exacta), la fecha de terminado, las sesiones, el favorito y las colecciones,
  pero no los marcadores, los subrayados, la serie ni si está archivado.
- Si los dos equipos tienen posición para un libro, se queda la lectura más reciente.
- La fecha de terminado del archivo solo se usa si en este equipo el libro no la tiene.
- Solo agrega: nunca borra marcadores, subrayados, sesiones ni colecciones que ya tienes. No duplica lo que
  ya existe.
- Si el libro es favorito en cualquiera de los dos, queda como favorito.
- Cuando el libro es exactamente el mismo, la serie (si el archivo trae una) y si está archivado se toman
  del archivo y reemplazan lo de este equipo: importar puede archivar un libro que aquí tenías a la vista,
  o devolver a la biblioteca uno que tenías archivado.

Importar el mismo archivo dos veces no cambia nada la segunda vez.

### 4.12. Dónde guarda Lanna tus datos

Tus libros se quedan en tus carpetas. Lanna guarda aparte su propia información:

| Qué | Android | Windows | Linux |
|---|---|---|---|
| Tu biblioteca, progreso, marcadores, subrayados, notas, estadísticas y ajustes (un archivo `lanna.sqlite`) | En el espacio privado de la app; no se ve desde un explorador de archivos | En tu carpeta `Documentos` | En tu carpeta de documentos (normalmente `~/Documentos` o `~/Documents`) |
| Portadas | En el espacio privado de la app | `%APPDATA%\Lanna\Lanna\library\covers` | `~/.local/share/com.lanna.reader/library/covers` |
| Archivos temporales del lector (libros abiertos descomprimidos) | En la caché de la app | En la caché de la app | En la caché de la app |

> **Importante:** no borres ni muevas `lanna.sqlite` en Windows o Linux: ahí está todo tu progreso. Si lo
> borras, Lanna empieza de cero. Para respaldar, usa **Exportar progreso**
> ([§4.11](#411-respaldar-tu-progreso-y-llevarlo-a-otro-dispositivo)).

La caché se puede borrar sin perder nada: Lanna la vuelve a crear al abrir cada libro.

**Borrar todos tus datos de Lanna:** la app no tiene un botón para esto. Tus libros nunca se borran.

- **Android:** `Ajustes` del sistema › `Aplicaciones` › Lanna › `Almacenamiento` › `Borrar datos`, o
  desinstala la app.
- **Windows (instalador):** desinstala Lanna y responde **Sí** a "¿Borrar también tus datos de Lanna?".
- **Windows (portable) y Linux:** cierra Lanna y borra `lanna.sqlite` y las carpetas de portadas y caché
  de la tabla de arriba.

---

## 5. Configuración

Todas las opciones viven en la app. Lanna no tiene archivos de configuración ni variables que debas
editar.

### 5.1. Ajustes generales

| Nombre | Dónde | Tipo | Valor por defecto | Descripción |
|---|---|---|---|---|
| **Animación de paso de página** | **Ajustes › Lectura** y **Apariencia** | Una de cuatro | **Deslizar** | [§4.7.4](#474-animación-de-paso-de-página) |
| **Tocar los bordes para pasar página** | **Ajustes › Lectura** | Sí / No | Sí | [§4.9.1](#491-lectura) |
| **Mantener la pantalla encendida al leer** | **Ajustes › Lectura** | Sí / No | No | [§4.9.1](#491-lectura) |
| **Meta diaria de lectura** | **Ajustes › Lectura** y **Estadísticas** | 10, 20, 30, 45 o 60 min | 20 min | [§4.8.2](#482-meta-diaria-y-racha) |
| **Idioma de la aplicación** | **Ajustes › Idioma** | **Sistema**, **Español**, **English** | **Sistema** | [§1.3](#13-idiomas) |
| Vista de estadísticas | **Estadísticas** | **Diario** / **Resumen** | **Diario** | [§4.8.3](#483-vistas-diario-y-resumen) |

### 5.2. Apariencia del lector

Valen para todos los libros.

| Nombre | Tipo | Valor por defecto | Descripción |
|---|---|---|---|
| **Tema** | **Claro**, **Sepia**, **Oscuro**, **Negro** | **Oscuro** | Colores de la página y de los controles del lector. |
| **Fuente** | **Serif**, **Sans**, **Libro** | **Serif** | Solo EPUB. |
| **Tamaño** | 70 % a 220 %, de 5 en 5 | 110 % | Solo EPUB. |
| **Interlínea** | Compacto, normal, amplio | Normal | Solo EPUB. |
| **Páginas** | **Auto**, **1**, **2** | **Auto** | Dos páginas desde 820 px de ancho. |
| **N.º pág.** | **Mostrar** / **Ocultar** | **Mostrar** | Solo EPUB. |

### 5.3. Ajustes por libro

| Nombre | Tipo | Valor por defecto | Descripción |
|---|---|---|---|
| **Lectura** (dirección) | "Izq → Der" / "Der → Izq" | La del libro (de izquierda a derecha si no indica otra) | Solo PDF y cómics ([§4.7.10](#4710-dirección-de-lectura)). |
| Serie | Texto | Deducida del archivo | Solo PDF y cómics ([§4.2.6](#426-series)). |

### 5.4. Configuración avanzada

No hay. La interfaz de Lanna (fuera del lector) usa siempre un tema oscuro.

---

## 6. Roles y permisos

Lanna no tiene usuarios, cuentas ni roles: quien abre la app puede hacer todo. No hay contraseña de la
app ni inicio de sesión.

Los únicos permisos son los que da tu sistema:

| Permiso | Plataforma | Cuándo se pide | Para qué |
|---|---|---|---|
| Acceso a una carpeta | Android | Al elegir cada carpeta | Leer los libros de esa carpeta y, solo si tú lo pides, borrar uno ([§3.1](#31-elegir-la-carpeta-de-tus-libros)). |
| Instalar apps de fuentes externas | Android | Al instalar el APK | Instalar Lanna fuera de una tienda ([§2.3](#23-instalar-en-android)). |
| Administrador | Windows | Solo si instalas para todos los usuarios | Instalar en `Archivos de programa` ([§2.4](#24-instalar-en-windows)). |

En Windows y Linux, Lanna lee y borra con los permisos de tu usuario: puede leer cualquier carpeta que tú
puedas abrir.

---

## 7. Referencia de errores

Todos los mensajes que Lanna puede mostrarte, ordenados por dónde aparecen.

### 7.1. Biblioteca y carpetas

| Mensaje | Dónde aparece | Causa | Solución |
|---|---|---|---|
| "*N* no encontrados" | Aviso al actualizar ([§4.2.3](#423-actualizar-la-biblioteca)) | Archivos que ya no están en su carpeta. | Si los moviste fuera de tus carpetas, devuélvelos o añade la carpeta nueva y actualiza. Conservan su progreso. |
| "*N* no se pudieron leer" | Aviso al actualizar | Archivos dañados, vacíos, demasiado grandes o con un formato interno que Lanna no entiende. | Prueba el archivo en otro programa; si está dañado, consigue otra copia. |
| "sin acceso a «*carpeta*»" | Aviso al actualizar | La carpeta se borró, cambió de nombre, el disco se desconectó o, en Android, se perdió el permiso. | Conecta el disco o vuelve a añadir la carpeta con **Añadir carpeta**. |
| "No se pudo revisar la carpeta: no se pudo leer. Comprueba que siga conectada." | Aviso al actualizar | El sistema no dejó leer la carpeta (disco desconectado, permiso perdido). | Conecta el disco o vuelve a añadir la carpeta. |
| "No se pudo revisar la carpeta. Inténtalo de nuevo." | Aviso al actualizar | Falló la revisión completa por otra causa. | Inténtalo de nuevo; si sigue, revisa que la carpeta exista. |
| "No se encuentra «*título*» en su carpeta. Revisa la carpeta y actualiza la biblioteca." | Al tocar un libro **No disponible** | El archivo ya no está donde estaba. | Devuélvelo a su carpeta y toca **Más › Actualizar biblioteca**. |
| "Error: *detalle*" | **Biblioteca** | Lanna no pudo cargar la biblioteca. | Cierra y vuelve a abrir Lanna. |

### 7.2. Archivar, eliminar y series

| Mensaje | Dónde aparece | Causa | Solución |
|---|---|---|---|
| "«*título*» archivado" | Tras **Archivar** | Confirmación. | **Deshacer** si fue un error. |
| "«*título*» eliminado" | Tras **Eliminar** un libro importado antiguo | Confirmación. | No se puede deshacer. |
| "«*título*» eliminado del dispositivo" | **Libros archivados** | Confirmación: el archivo se borró. | No se puede deshacer. |
| "Lanna no tiene permiso para borrar en «*carpeta*». Vuelve a añadir la carpeta desde la Biblioteca para concederlo." | **Libros archivados** | En Android, la carpeta se añadió solo con permiso de lectura. En Windows y Linux, tu usuario no puede borrar ese archivo. | En Android, vuelve a elegir la carpeta con **Añadir carpeta** y acepta el permiso ([§4.9.5](#495-libros-archivados)). En Windows o Linux, revisa los permisos del archivo. |
| "Lanna no tiene permiso para borrar en esa carpeta. Vuelve a añadir la carpeta desde la Biblioteca para concederlo." | **Libros archivados** | Igual que arriba, cuando Lanna no conoce el nombre de la carpeta. | Igual que arriba. |
| "No se pudo eliminar «*título*». Inténtalo de nuevo." | **Libros archivados** | Otro problema al borrar (archivo abierto en otro programa, disco desconectado). | Cierra otros programas que usen el archivo y vuelve a intentarlo. |
| "«*serie*» separada en *N* tomos" | Tras **Separar tomos** | Confirmación. | **Deshacer** si fue un error. |
| "«*serie*» archivada · *N* tomos" | Tras **Archivar serie** | Confirmación. | **Deshacer** o **Restaurar**. |
| "*N tomos* en «*serie*»" / "*N tomos* fuera de su serie" | Tras **Mover a serie** | Confirmación. | **Deshacer** si fue un error. |

### 7.3. Abrir un libro

Estos mensajes aparecen en lugar de la página, con el botón **Volver**.

| Mensaje | Causa | Solución |
|---|---|---|
| "El libro no está en la biblioteca" | El libro se quitó de la biblioteca mientras intentabas abrirlo. | Vuelve y actualiza la biblioteca. |
| "No se encontró el archivo del libro" | El archivo ya no está o no se puede abrir (disco desconectado, permiso perdido en Android). | Revisa la carpeta y actualiza la biblioteca. |
| "No se pudo leer la estructura del libro" | El EPUB está dañado o mal formado. | Prueba otra copia del libro. |
| "No se pudo abrir el libro: es demasiado grande o tiene demasiados archivos para abrirlo con seguridad" | El libro supera los límites con los que Lanna se protege de archivos preparados para hacer daño. | Prueba otra copia o divide el libro con otro programa. |
| "No se pudo abrir el libro: el archivo está dañado o no es válido" | El archivo está roto o no es del formato que dice su extensión. | Prueba otra copia. |
| "No se pudo abrir el libro: no se pudo leer el archivo" | El sistema no dejó leer el archivo (disco desconectado, permiso perdido). | Revisa la carpeta y vuelve a intentarlo. |
| "No se pudo abrir el libro" | Error inesperado al preparar el libro. | Prueba otra copia. Si el error se repite con un archivo sano, repórtalo ([§8](#8-solución-de-problemas-y-preguntas-frecuentes)). |
| "El libro no tiene capítulos legibles" | El EPUB no trae contenido que mostrar. | Prueba otra copia. |
| "No se pudo leer el capítulo *N*" | Un capítulo del EPUB está dañado. | Prueba otra copia del libro. |
| "El libro no tiene páginas" | El PDF o el cómic está vacío. | Prueba otra copia. |
| "PDF protegido con contraseña" | Cancelaste o dejaste vacía la contraseña. | Vuelve a abrirlo y escribe la contraseña ([§4.7.11](#4711-pdf-con-contraseña)). |
| "No se pudo abrir el PDF" | El PDF está dañado o Lanna no sabe abrirlo. | Prueba otra copia o ábrelo en otro programa para comprobarlo. |
| "El archivo no es un CBZ ni un CBR válido" | El archivo no es un ZIP ni un RAR, aunque su extensión lo diga. | Prueba otra copia. |
| "El CBZ está dañado" | El ZIP del cómic está roto. | Prueba otra copia. |
| "El cómic no tiene páginas" | El cómic no tiene imágenes. | Prueba otra copia. |
| "No se puede abrir el CBR: falta libarchive en este equipo" | Lanna no encontró la biblioteca con la que lee los RAR. | En Linux, instala `libarchive` ([§2.5](#25-instalar-en-linux)). Si no, convierte el CBR a CBZ con otro programa. |
| "No se pudo leer el cómic" | Error al leer el archivo del cómic. | Prueba otra copia. |
| "El lector de cómics se detuvo" | El proceso que lee el cómic terminó de forma inesperada. | Vuelve a abrir el cómic. |
| "El cómic está cerrado" | Se pidió una página después de cerrar el cómic. | Vuelve a abrirlo. |

Lanna pone límites a lo que lee para que un archivo dañado o malicioso no la cuelgue: EPUB de hasta
512 MB, hasta 20 000 archivos dentro de un EPUB o un cómic, 256 MB por archivo interno y 2 GB en total
descomprimido, e imágenes de hasta 8192 × 8192 píxeles de superficie. Una página de cómic cuyo tamaño
no se puede leer también da error. Un libro que supera los límites de archivos no
se abre; una imagen demasiado grande no se muestra (en un EPUB se omite, y en un cómic esa página da
error).

### 7.4. Dentro del lector

| Mensaje | Dónde aparece | Causa | Solución |
|---|---|---|---|
| "Marcador añadido" / "Marcador quitado" | Al tocar **Marcador** | Confirmación. | Ninguna. |
| "Texto copiado" | Al tocar **Copiar** | Confirmación. | Ninguna. |
| "Este libro trae su fuente en un formato que Lanna todavía no puede abrir (WOFF2)." | **Apariencia** | El EPUB trae su fuente en WOFF2. | Usa **Serif** o **Sans**. |
| "Escribe y pulsa Enter" | **Buscar en el libro** | Todavía no buscaste. | Escribe al menos 2 letras y pulsa `Enter`. |
| "Buscando…" | **Buscar en el libro** | Búsqueda en curso. | Espera. |
| "Sin coincidencias" | **Buscar en el libro** | No se encontró el texto. | Revisa lo que escribiste. |
| "Escribe al menos 2 letras" | **Buscar en el libro** | Escribiste una sola letra. | Escribe al menos dos. |
| "Las primeras *N* coincidencias; escribe algo más concreto para ver el resto" | **Buscar en el libro** | Hay más coincidencias de las que se muestran (400 en EPUB, 200 en PDF). | Busca una frase más larga. |

### 7.5. Respaldo

| Mensaje | Causa | Solución |
|---|---|---|
| "Progreso de lectura exportado" | Confirmación. | Ninguna. |
| "No se pudo exportar el progreso. Inténtalo de nuevo." | No se pudo escribir el archivo. | Elige otra ubicación con espacio y permiso de escritura. |
| "No se pudo importar el progreso. Inténtalo de nuevo." | Error al leer el archivo. | Vuelve a intentarlo; si sigue, exporta de nuevo en el otro equipo. |
| "El archivo es demasiado grande" | El archivo pesa más de 32 MB. | Elige el archivo correcto (un respaldo de Lanna pesa mucho menos). |
| "El archivo no es un respaldo válido" | El archivo no es JSON o está dañado. | Exporta de nuevo. |
| "El archivo no es un respaldo de progreso de Lanna" | Es un JSON, pero de otro programa. | Elige el archivo `lanna-progreso-<fecha>.json`. |
| "El respaldo no contiene libros" | Al archivo le falta la lista de libros. | Exporta de nuevo. |
| "El respaldo no tiene progreso para importar" | El respaldo está vacío. | Exporta desde un equipo donde hayas leído. |
| "No había progreso nuevo que importar" | Ya tenías todo. | Ninguna. |
| "*N* libros no están en esta biblioteca" | Esos libros no están en este equipo. | Añade la carpeta con esos libros y vuelve a importar. |
| "*N* entradas no válidas" | Partes del archivo dañadas. | Exporta de nuevo. |

### 7.6. Otros

| Mensaje | Dónde aparece | Causa | Solución |
|---|---|---|---|
| "No se pudo abrir el enlace" | **Ajustes › Acerca de** | No hay navegador o el sistema no pudo abrirlo. | Abre la dirección a mano: `https://github.com/BriamCarrasco/Lanna`. |

---

## 8. Solución de problemas y preguntas frecuentes

**¿Por qué no aparece un libro que acabo de copiar a la carpeta?**

Lanna revisa tus carpetas al iniciar la app. Si copiaste el libro
después, toca **Más › Actualizar biblioteca** (o arrastra la lista hacia abajo en el teléfono). Revisa
también que la extensión sea `.epub`, `.pdf`, `.cbz` o `.cbr` y que no esté dentro de una carpeta oculta.

**Moví o renombré un libro. ¿Pierdo mi progreso?**

No. Lanna reconoce el libro por su contenido. Al actualizar, verás "*N* movidos" y el libro sigue con su
progreso, siempre que la nueva ubicación esté dentro de una de tus carpetas.

**Un libro aparece como No disponible.**

Su archivo no está donde estaba. Devuélvelo o añade la carpeta donde lo pusiste, y actualiza. Mientras
tanto, conserva todo su progreso.

**Desconecté el disco externo y mis libros desaparecieron.**

No desaparecieron: quedan como **No disponible**, con todo su progreso. Al conectar el disco y actualizar,
vuelven.

**Tengo el mismo libro dos veces en mis carpetas.**

Lanna los trata como un solo libro (tienen el mismo contenido) y muestra uno.

**¿Cómo borro un libro de mi carpeta?**

Archívalo y luego, en **Ajustes › Libros archivados**, toca **Eliminar del dispositivo**
([§4.9.5](#495-libros-archivados)). Lanna no borra archivos desde ningún otro lugar.

**No veo los botones de fuente, tamaño o interlínea.**

Solo existen en EPUB. Los PDF y los cómics tienen el diseño fijo de sus páginas ([§4.7.1](#471-qué-funciona-en-cada-formato)).

**No veo el botón Buscar en el lector.**

Los cómics no tienen texto que buscar. La búsqueda está en EPUB y PDF.

**El número de página no aparece, solo el porcentaje.**

Lanna está contando las páginas del libro con tu tamaño de letra. En libros largos tarda un poco. Al
cambiar el tamaño, la fuente, la interlínea, las columnas o el tamaño de la ventana, vuelve a contarlas.

**¿Por qué el tiempo de hoy es menor que el que estuve con el libro abierto?**

Lanna deja de contar tras 5 minutos sin pasar página ni tocar la pantalla ([§4.8.1](#481-cómo-mide-lanna-el-tiempo)).

**Perdí mi racha aunque leí ayer.**

La racha cuenta los días en que cumpliste la meta completa. Si subiste la meta, los días anteriores se
miden con la nueva ([§4.8.2](#482-meta-diaria-y-racha)).

**En el computador no puedo pasar página arrastrando con el ratón.**

El arrastre funciona con el dedo o un lápiz. Con el ratón, haz clic en los bordes o usa el teclado
([§4.7.3](#473-pasar-página-gestos-ratón-y-teclado)).

**¿Lanna se conecta a internet o envía mis datos?**

No. Lanna no tiene cuentas, anuncios ni estadísticas de uso, y no envía nada fuera de tu dispositivo. Solo
abre tu navegador si tocas un enlace de **Ajustes › Acerca de**.

**¿Cómo paso mi lectura del teléfono al computador?**

Exporta en uno e importa en el otro ([§4.11](#411-respaldar-tu-progreso-y-llevarlo-a-otro-dispositivo)). Necesitas los mismos libros en los dos.

**¿Cambiar de teléfono borra mi progreso?**

Si desinstalas Lanna en Android, sí. Exporta tu progreso antes e impórtalo en el teléfono nuevo.

**En Android no puedo elegir la carpeta Descargas.**

Android no deja elegir algunas carpetas enteras. Crea una subcarpeta y elígela ([§3.1](#31-elegir-la-carpeta-de-tus-libros)).

**¿Dónde reporto un error o propongo una mejora?**

En la página del proyecto (**Ajustes › Acerca de › Código fuente**). Si encontraste un problema de
seguridad, no lo publiques: sigue las instrucciones de [SECURITY.md](../../SECURITY.md).

---

## 9. Glosario

| Término | Definición |
|---|---|
| Archivar | Sacar un libro de la biblioteca sin borrar nada. Se recupera en **Ajustes › Libros archivados**. |
| Carpeta de la biblioteca | Una carpeta de tu dispositivo que elegiste para que Lanna lea sus libros. |
| CBZ / CBR | Cómics empaquetados en un archivo ZIP (CBZ) o RAR (CBR). |
| Colección | Un grupo de libros que armas tú. Un libro puede estar en varias. |
| Dirección de lectura | Si las páginas avanzan de izquierda a derecha o de derecha a izquierda (habitual en manga). |
| Eliminar del dispositivo | Borrar el archivo del libro de tu carpeta. No se puede deshacer. |
| EPUB | Formato de libro electrónico cuyo texto se adapta a la pantalla. |
| Favorito | Un libro que marcaste para tener a mano en **Favoritos**. |
| Importado antiguo | Un libro que las primeras versiones de Lanna copiaron dentro de la app, en vez de leerlo desde una carpeta. |
| Marcador | Una página guardada para volver a ella. |
| Meta diaria | Los minutos que quieres leer cada día. |
| No disponible | Un libro cuyo archivo ya no está en su carpeta. Conserva su progreso. |
| Nota | Un texto tuyo asociado a un subrayado. |
| Paso de página | La animación al cambiar de página: **Pasar hoja**, **Deslizar**, **Desvanecer** o **Ninguna**. |
| PDF | Documento con páginas de diseño fijo. |
| Quitar carpeta | Dejar de leer una carpeta. Borra de Lanna los datos de sus libros, no los archivos. |
| Racha | Días seguidos en que cumpliste la meta diaria. |
| Respaldo | El archivo `lanna-progreso-<fecha>.json` con tu progreso, para guardarlo o llevarlo a otro equipo. |
| Serie | Un grupo de tomos de PDF o cómic que Lanna muestra como una sola portada. |
| Sesión de lectura | Un rato de lectura continua de un libro, que Lanna registra para las estadísticas. |
| Subrayado | Un fragmento de texto marcado con un color. |
| Tomo | Un libro (PDF o cómic) que forma parte de una serie. |
