<p align="center">
  <img src="assets/logo/lanna.png" width="128" alt="Lanna">
</p>

<h1 align="center">Lanna</h1>

<p align="center">
  Lector de libros y cómics para Android, Windows y Linux.
</p>

<p align="center">
  <a href="LICENSE"><img alt="Licencia GPL-3.0-or-later" src="https://img.shields.io/badge/licencia-GPL--3.0--or--later-blue"></a>
  <img alt="Android, Windows y Linux" src="https://img.shields.io/badge/plataformas-Android%20%7C%20Windows%20%7C%20Linux-lightgrey">
</p>

---

Lanna lee tus libros desde las carpetas donde ya los tienes. No copia archivos,
no pide cuenta, no tiene tienda ni anuncios.

> **En desarrollo.** Todavía no hay versiones publicadas.

## Qué hace

- EPUB, PDF, CBZ y CBR en un mismo lector, con las mismas animaciones y
  marcadores. Subrayados y notas en EPUB y PDF.
- Biblioteca desde tus carpetas, con series, favoritos, colecciones y autores.
- Número de página exacto, temas de lectura y paso de hoja animado.
- Meta diaria, racha y calendario de lectura.
- Respaldo del progreso para llevarlo a otro dispositivo.
- Español e inglés.

## Compilar

Necesitas **Flutter 3.47** o superior, con `flutter doctor` sin errores.

```bash
flutter pub get
flutter run -d windows   # o linux, o el id de tu dispositivo Android
```

Antes de proponer cambios: `flutter analyze` y `flutter test`. La preparación de
cada plataforma está en la [guía de desarrollo](docs/05-desarrollo/GUIA-DE-DESARROLLO.md).

## Documentación

La portada está en [docs/](docs/README.md). Lo más usado:

- [Manual de usuario](docs/10-usuario/MANUAL-DE-USUARIO.md)
- [Cómo contribuir](CONTRIBUTING.md) y [reglas del proyecto](AGENTS.md)
- [Arquitectura](docs/02-arquitectura/DOCUMENTO-DE-ARQUITECTURA.md)
- [Reportar una vulnerabilidad](SECURITY.md)

## Licencia

Software libre bajo [GPL-3.0-or-later](LICENSE). Usa PDFium (BSD-3-Clause),
libarchive (BSD-2-Clause) y las tipografías Manrope y Newsreader (SIL Open Font
License 1.1). Todas las licencias están en la app: en Ajustes, toca la línea con la versión
de Lanna en la sección Acerca de.
