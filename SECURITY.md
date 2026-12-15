# Seguridad

## Versiones con soporte

Lanna está en desarrollo activo y aún no tiene una versión estable. Los arreglos de seguridad se
hacen sobre `main` y salen en el siguiente release.

| Versión | Soporte |
|---|---|
| Último release y `main` | ✅ |
| Releases anteriores | ❌ (actualiza al último) |

## Cómo reportar una vulnerabilidad

**No abras un issue público.** Usa el reporte privado de GitHub:

1. Ve a la pestaña **Security** del repositorio.
2. Pulsa **Report a vulnerability**.
3. Describe el problema: versión y plataforma (Android, Windows o Linux), pasos para reproducirlo y, si
   puedes, un archivo de ejemplo. No adjuntes libros con derechos de autor; un archivo mínimo
   creado para la prueba es mejor.

Lanna lo mantiene una sola persona: responderé lo antes posible. Cuando el arreglo esté publicado, el aviso se hará
público y, si quieres, se te dará crédito.

## Qué nos interesa especialmente

Lanna abre archivos que vienen de cualquier parte, así que lo más importante es lo que un archivo
preparado puede provocar:

- que la app se cierre, se cuelgue o agote la memoria al abrir un EPUB, PDF, CBZ o CBR;
- que al importar o extraer se escriban archivos fuera de la carpeta de Lanna (rutas `../`,
  enlaces simbólicos);
- que un EPUB ejecute código, cargue recursos de internet o lea archivos locales sin permiso;
- que se pierdan o se corrompan la biblioteca, el progreso o los marcadores.

Los fallos en bibliotecas de terceros (PDFium, libarchive) repórtalos también a su proyecto.
