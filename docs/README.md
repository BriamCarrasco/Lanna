# Documentación de Lanna

**Versión documentada:** `0.1.0+1` (sin releases publicados todavía)

Lanna es un lector de EPUB, PDF y cómics (CBZ y CBR) de código abierto para Android, Windows y Linux. Esta carpeta reúne su documentación, ordenada por tema. Las reglas que siguen personas y agentes al contribuir están en [`AGENTS.md`](../AGENTS.md): mandan sobre cualquier documento de aquí.

## Para quien usa la app

| Documento | Qué encuentras |
|---|---|
| [Manual de usuario](10-usuario/MANUAL-DE-USUARIO.md) | Cómo agregar tus carpetas, leer, marcar, subrayar, organizar la biblioteca y ver tus estadísticas. |
| [Respaldos y recuperación](07-operacion/PLAN-DE-RESPALDOS-Y-RECUPERACION.md) | Dónde quedan tus datos, cómo llevar tu progreso a otro dispositivo y qué se pierde con cada acción. |
| [Privacidad y datos personales](09-seguridad/PRIVACIDAD-Y-DATOS-PERSONALES.md) | Qué guarda Lanna, dónde, qué puede salir de tu dispositivo (nunca por iniciativa de la app) y cómo se borra. |

## Para quien quiere contribuir

| Documento | Qué encuentras |
|---|---|
| [Cómo contribuir](../CONTRIBUTING.md) | Cómo reportar un bug, proponer un cambio y qué se revisa en un PR. |
| [Guía de desarrollo](05-desarrollo/GUIA-DE-DESARROLLO.md) | Preparar el entorno en cada plataforma, ejecutar, generar código, traducir y probar. |
| [Documento de arquitectura](02-arquitectura/DOCUMENTO-DE-ARQUITECTURA.md) | Capas, motor de lectura, paginación, biblioteca desde carpetas y las decisiones detrás. |
| [Modelo y diccionario de datos](03-datos/MODELO-Y-DICCIONARIO-DE-DATOS.md) | Tablas de la base local, migraciones y formato del archivo de progreso. |
| [Plan de pruebas](08-pruebas/PLAN-DE-PRUEBAS.md) | Qué protege cada prueba, cómo se corren y qué se revisa a mano antes de un release. |
| [Seguridad](09-seguridad/SEGURIDAD.md) | Cómo se defiende Lanna de archivos hostiles y qué superficie tiene. Para reportar una vulnerabilidad, [`SECURITY.md`](../SECURITY.md). |
| [Guía de publicación](06-despliegue/GUIA-DE-PUBLICACION.md) | Cómo se versiona, firma y empaqueta un release para cada plataforma. |

## Qué no hay, y por qué

Lanna no tiene servidor, cuentas ni roles. Por eso no hay guía de despliegue, manual de operación, referencia de API ni matriz de permisos.
