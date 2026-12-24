// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get done => 'Listo';

  @override
  String get close => 'Cerrar';

  @override
  String get copy => 'Copiar';

  @override
  String get removeBookmark => 'Quitar marcador';

  @override
  String get removeHighlight => 'Quitar subrayado';

  @override
  String get createCollection => 'Crear colección';

  @override
  String get highlightYellow => 'Subrayar en amarillo';

  @override
  String get highlightGreen => 'Subrayar en verde';

  @override
  String get highlightBlue => 'Subrayar en azul';

  @override
  String get highlightPink => 'Subrayar en rosa';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeBlack => 'Negro';

  @override
  String get lineSpacingTight => 'Interlineado compacto';

  @override
  String get lineSpacingNormal => 'Interlineado normal';

  @override
  String get lineSpacingWide => 'Interlineado amplio';

  @override
  String get viewAsGrid => 'Ver como cuadrícula';

  @override
  String get viewAsList => 'Ver como lista';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get undo => 'Deshacer';

  @override
  String get open => 'Abrir';

  @override
  String get delete => 'Eliminar';

  @override
  String get archive => 'Archivar';

  @override
  String get back => 'Volver';

  @override
  String get rename => 'Renombrar';

  @override
  String get remove => 'Quitar';

  @override
  String get move => 'Mover';

  @override
  String get name => 'Nombre';

  @override
  String get search => 'Buscar';

  @override
  String get refresh => 'Actualizar';

  @override
  String get library => 'Biblioteca';

  @override
  String get favorites => 'Favoritos';

  @override
  String get libraryAll => 'Todos';

  @override
  String get folders => 'Carpetas';

  @override
  String get collections => 'Colecciones';

  @override
  String get authors => 'Autores';

  @override
  String get stats => 'Estadísticas';

  @override
  String get settings => 'Ajustes';

  @override
  String get noAuthor => 'Sin autor';

  @override
  String get noAuthorsTitle => 'Aún no hay autores';

  @override
  String get noAuthorsHint =>
      'Salen de los libros de tu biblioteca. Cuando agregues alguno, aparecerán aquí.';

  @override
  String get goToLibrary => 'Ir a la biblioteca';

  @override
  String get newCollection => 'Nueva colección';

  @override
  String get noCollectionsTitle => 'Aún no tienes colecciones';

  @override
  String get createCollectionHint =>
      'Sirven para agrupar libros a tu manera: una saga, lo que tienes pendiente, lo que quieres releer.';

  @override
  String get noCollectionMatches =>
      'Ninguna colección coincide con la búsqueda';

  @override
  String get collection => 'Colección';

  @override
  String get addBooks => 'Añadir libros';

  @override
  String get renameCollection => 'Renombrar colección';

  @override
  String get deleteCollection => 'Eliminar colección';

  @override
  String deleteCollectionTitle(String name) {
    return '¿Eliminar la colección «$name»?';
  }

  @override
  String get deleteCollectionBody =>
      'Se borrará la colección. Sus libros no se tocan: siguen en la biblioteca con todo lo suyo. No se puede deshacer.';

  @override
  String get emptyCollection => 'Esta colección está vacía';

  @override
  String get emptyCollectionHint =>
      'Añade libros desde aquí o desde el menú de cualquier libro.';

  @override
  String get booksInCollection => 'Libros en la colección';

  @override
  String get libraryEmpty => 'La biblioteca está vacía';

  @override
  String get noFavoritesTitle => 'Aún no tienes favoritos';

  @override
  String get noFavoritesHintTouch =>
      'Mantén presionado un libro y elige «Añadir a favoritos». Así lo tendrás a mano aquí.';

  @override
  String get noFavoritesHintPointer =>
      'Haz clic derecho en un libro y elige «Añadir a favoritos». Así lo tendrás a mano aquí.';

  @override
  String get noFavoritesResults => 'Sin resultados en tus favoritos';

  @override
  String get noFoldersChosen => 'Todavía no elegiste ninguna carpeta';

  @override
  String get chooseFolder => 'Elegir carpeta';

  @override
  String get chooseBooksFolder => 'Elegir carpeta de libros';

  @override
  String get folderNoBooks => 'Esta carpeta no tiene libros';

  @override
  String get noFolderResults => 'Sin resultados en esta carpeta';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterComics => 'Cómics';

  @override
  String get filterUnread => 'Sin empezar';

  @override
  String get filterReading => 'Leyendo';

  @override
  String get filterFinished => 'Terminados';

  @override
  String get libraryUpToDate => 'La biblioteca está al día';

  @override
  String get sortRecent => 'Recientes';

  @override
  String get sortTitle => 'Título';

  @override
  String get sortAuthor => 'Autor';

  @override
  String get selectVolumes => 'Selecciona tomos';

  @override
  String get clearSelection => 'Quitar selección';

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get moveToSeries => 'Mover a serie';

  @override
  String get selectVolumesTooltip => 'Seleccionar tomos';

  @override
  String get sort => 'Ordenar';

  @override
  String get addFolder => 'Añadir carpeta';

  @override
  String get refreshLibrary => 'Actualizar biblioteca';

  @override
  String get scanning => 'Revisando tus carpetas…';

  @override
  String get continueReading => 'Seguir leyendo';

  @override
  String get results => 'Resultados';

  @override
  String get allBooks => 'Todos los libros';

  @override
  String get noFilterMatches => 'Ningún libro coincide con los filtros';

  @override
  String get clearFilters => 'Quitar filtros';

  @override
  String get details => 'Detalles';

  @override
  String get removeFavorite => 'Quitar de favoritos';

  @override
  String get addFavorite => 'Añadir a favoritos';

  @override
  String get markUnfinished => 'Marcar como no terminado';

  @override
  String get markFinished => 'Marcar como terminado';

  @override
  String get addToCollection => 'Añadir a colección';

  @override
  String get seriesEllipsis => 'Serie…';

  @override
  String get select => 'Seleccionar';

  @override
  String get noCollectionsYet => 'Todavía no tienes colecciones';

  @override
  String get archiveBookBody =>
      'Dejará de aparecer en la biblioteca, pero conserva su progreso, marcadores y subrayados. El archivo se queda en su carpeta. Puedes recuperarlo desde Ajustes → Libros archivados.';

  @override
  String get deleteBookBody =>
      'Se quitará de la biblioteca y se borrará el archivo importado, junto con su progreso, marcadores, subrayados, tiempo de lectura, favorito, serie y su lugar en tus colecciones. No se puede deshacer.';

  @override
  String get notStarted => 'Sin empezar';

  @override
  String get read => 'Leer';

  @override
  String get unavailable => 'No disponible';

  @override
  String get pageShort => 'Pág.';

  @override
  String get noBooksInFolders => 'No encontramos libros en tus carpetas';

  @override
  String get yourLibraryEmpty => 'Tu biblioteca está vacía';

  @override
  String get emptyLibraryHintFolders =>
      'Lanna lee EPUB, PDF, CBZ y CBR. Copia tus libros a la carpeta y actualiza la biblioteca.';

  @override
  String get emptyLibraryHint =>
      'Elige la carpeta donde guardas tus libros. Lanna los lee desde ahí, sin copiarlos.';

  @override
  String get closeFilters => 'Cerrar filtros';

  @override
  String get filters => 'Filtros';

  @override
  String get format => 'Formato';

  @override
  String get status => 'Estado';

  @override
  String get searchLibrary => 'Buscar en la biblioteca';

  @override
  String get driveDisconnected => 'Google Drive · Sin conectar';

  @override
  String get renameSeries => 'Renombrar serie';

  @override
  String get moveToASeries => 'Mover a una serie';

  @override
  String get seriesName => 'Nombre de la serie';

  @override
  String get removeFromSeries => 'Quitar de la serie';

  @override
  String get split => 'Separar';

  @override
  String get seriesOptions => 'Opciones de la serie';

  @override
  String get splitVolumes => 'Separar tomos';

  @override
  String get archiveSeries => 'Archivar serie';

  @override
  String get seriesEmpty => 'Esta serie ya no tiene tomos';

  @override
  String get bookNotInLibrary => 'El libro no está en la biblioteca';

  @override
  String get bookFileNotFound => 'No se encontró el archivo del libro';

  @override
  String get bookStructureError => 'No se pudo leer la estructura del libro';

  @override
  String get pdfPasswordProtected => 'PDF protegido con contraseña';

  @override
  String get pdfOpenError => 'No se pudo abrir el PDF';

  @override
  String get pdfProtected => 'PDF protegido';

  @override
  String get password => 'Contraseña';

  @override
  String get bookmarkRemoved => 'Marcador quitado';

  @override
  String get bookmarkAdded => 'Marcador añadido';

  @override
  String get editNote => 'Editar nota';

  @override
  String get addNote => 'Añadir nota';

  @override
  String get note => 'Nota';

  @override
  String get writeNote => 'Escribe una nota';

  @override
  String get textCopied => 'Texto copiado';

  @override
  String get tableOfContents => 'Índice';

  @override
  String get appearance => 'Apariencia';

  @override
  String get bookmark => 'Marcador';

  @override
  String get bookNoPages => 'El libro no tiene páginas';

  @override
  String get bookNoChapters => 'El libro no tiene capítulos legibles';

  @override
  String get theme => 'Tema';

  @override
  String get font => 'Fuente';

  @override
  String get fontBook => 'Libro';

  @override
  String get woff2Unsupported =>
      'Este libro trae su fuente en un formato que Lanna todavía no puede abrir (WOFF2).';

  @override
  String get size => 'Tamaño';

  @override
  String get lineSpacing => 'Interlínea';

  @override
  String get pages => 'Páginas';

  @override
  String get columnsAuto => 'Auto';

  @override
  String get pageNumbers => 'N.º pág.';

  @override
  String get show => 'Mostrar';

  @override
  String get hide => 'Ocultar';

  @override
  String get reading => 'Lectura';

  @override
  String get leftToRight => 'Izq → Der';

  @override
  String get rightToLeft => 'Der → Izq';

  @override
  String get searchInBook => 'Buscar en el libro';

  @override
  String get wordOrPhrase => 'Palabra o frase';

  @override
  String get searching => 'Buscando…';

  @override
  String get typeAndEnter => 'Escribe y pulsa Enter';

  @override
  String get noMatches => 'Sin coincidencias';

  @override
  String searchTooShort(int count) {
    return 'Escribe al menos $count letras';
  }

  @override
  String get noToc => 'Este libro no trae índice';

  @override
  String get noBookmarks => 'Sin marcadores todavía';

  @override
  String get noNotes => 'Sin notas todavía';

  @override
  String get chapters => 'Capítulos';

  @override
  String get bookmarks => 'Marcadores';

  @override
  String get notes => 'Notas';

  @override
  String get archivedBooks => 'Libros archivados';

  @override
  String get archivedBooksHint =>
      'No aparecen en la biblioteca. Al restaurarlos vuelven con su progreso, marcadores y subrayados. También puedes eliminarlos del dispositivo.';

  @override
  String get noArchivedBooks => 'No hay libros archivados';

  @override
  String get restore => 'Restaurar';

  @override
  String get deleteFromDevice => 'Eliminar del dispositivo';

  @override
  String get exportProgressTitle => 'Exportar progreso de lectura';

  @override
  String get progressExported => 'Progreso de lectura exportado';

  @override
  String get exportFailed =>
      'No se pudo exportar el progreso. Inténtalo de nuevo.';

  @override
  String get importProgressTitle => 'Importar progreso de lectura';

  @override
  String get importFailed =>
      'No se pudo importar el progreso. Inténtalo de nuevo.';

  @override
  String get backupNoProgress => 'El respaldo no tiene progreso para importar';

  @override
  String get noNewProgress => 'No había progreso nuevo que importar';

  @override
  String get backupTooLarge => 'El archivo es demasiado grande';

  @override
  String get backupInvalid => 'El archivo no es un respaldo válido';

  @override
  String get backupNotLanna =>
      'El archivo no es un respaldo de progreso de Lanna';

  @override
  String get backupNoBooks => 'El respaldo no contiene libros';

  @override
  String get linkOpenFailed => 'No se pudo abrir el enlace';

  @override
  String get pageAnimation => 'Animación de paso de página';

  @override
  String get pageAnimationHint => 'Efecto al avanzar entre páginas';

  @override
  String get animationCurl => 'Pasar hoja';

  @override
  String get animationSlide => 'Deslizar';

  @override
  String get animationFade => 'Desvanecer';

  @override
  String get animationNone => 'Ninguna';

  @override
  String get edgeTaps => 'Tocar los bordes para pasar página';

  @override
  String get keepAwake => 'Mantener la pantalla encendida al leer';

  @override
  String get dailyGoalSetting => 'Meta diaria de lectura';

  @override
  String get dailyGoalHint => 'La racha cuenta los días en que la cumples';

  @override
  String get syncDrive => 'Sincronización · Google Drive';

  @override
  String get notConnected => 'Sin conectar';

  @override
  String get driveSoon => 'Sincronización con Drive: próximamente';

  @override
  String get connect => 'Conectar';

  @override
  String get backupSection => 'Respaldo';

  @override
  String get exportProgress => 'Exportar progreso';

  @override
  String get exportProgressHint =>
      'Guarda un respaldo para llevarlo a otro dispositivo';

  @override
  String get export => 'Exportar';

  @override
  String get importProgress => 'Importar progreso';

  @override
  String get importProgressHint =>
      'Los libros se reconocen por su contenido; se conserva siempre la lectura más reciente';

  @override
  String get import => 'Importar';

  @override
  String get importProgressConfirmTitle => '¿Importar progreso?';

  @override
  String get importProgressConfirmBody =>
      'Se añaden los marcadores, subrayados, sesiones y colecciones del archivo, sin borrar nada. La posición de lectura solo cambia si la del archivo es más reciente, pero la serie y el archivado de cada libro se toman del archivo, aunque sea antiguo. No se puede deshacer.';

  @override
  String get libraryFolders => 'Carpetas de la biblioteca';

  @override
  String get about => 'Acerca de';

  @override
  String get removeFolderBody =>
      'Sus libros, también los archivados, saldrán de la biblioteca junto con su progreso, marcadores, subrayados, tiempo de lectura, favoritos, series y su lugar en tus colecciones. Los archivos no se tocan, pero si vuelves a añadir la carpeta, los libros empiezan de cero.';

  @override
  String get noFolderHint =>
      'Todavía no elegiste ninguna carpeta. Lanna lee los libros desde ahí, sin copiarlos.';

  @override
  String get foldersHint =>
      'Lanna lee los libros desde estas carpetas, sin copiarlos.';

  @override
  String get removeFolder => 'Quitar carpeta';

  @override
  String get sourceCode => 'Código fuente';

  @override
  String get checkUpdates => 'Buscar actualizaciones';

  @override
  String get licenses => 'Licencias';

  @override
  String get legalNotice =>
      'Copyright © 2026 Lanna contributors.\nSoftware libre bajo la licencia GPL-3.0-or-later. Se distribuye SIN NINGUNA GARANTÍA.';

  @override
  String get originTitle => 'De dónde viene Lanna';

  @override
  String get originNameTitle => 'El nombre';

  @override
  String get originNameText =>
      'Lanna lleva el nombre de una de mis gatas. Su presencia habitual mientras leo terminó convirtiéndose en el nombre de esta aplicación.';

  @override
  String get originNamePhoto => 'Foto de Lanna';

  @override
  String get originLogoTitle => 'La identidad visual';

  @override
  String get originLogoText =>
      'El símbolo de Lanna está inspirado en Zoe, mi otra gata. Su silueta fue el punto de partida para construir la identidad visual de la aplicación.';

  @override
  String get originLogoPhoto => 'Foto de Zoe';

  @override
  String get language => 'Idioma';

  @override
  String get appLanguage => 'Idioma de la aplicación';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get today => 'Hoy';

  @override
  String get dailyGoal => 'Meta diaria';

  @override
  String get statsEmptyHint =>
      'Lanna empieza a medir desde ahora. Cada vez que leas se suma el tiempo, y deja de contar tras 5 minutos sin pasar página ni tocar la pantalla.';

  @override
  String get goalMet => 'Meta cumplida';

  @override
  String get streak => 'Racha';

  @override
  String get noStreak => 'Sin racha';

  @override
  String get streakHint => 'Cumple la meta para empezar una';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get sinceMonday => 'Desde el lunes';

  @override
  String get thisYear => 'Este año';

  @override
  String lastMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ÚLTIMOS $count MESES',
      one: 'ÚLTIMO MES',
    );
    return '$_temp0';
  }

  @override
  String get noReading => 'Sin lectura';

  @override
  String get timePerMonth => 'Tiempo por mes';

  @override
  String get daysWithReading => 'Días con lectura';

  @override
  String get less => 'Menos';

  @override
  String get more => 'Más';

  @override
  String get comicCbrUnsupported =>
      'No se puede abrir el CBR: falta libarchive en este equipo';

  @override
  String get comicInvalid => 'El archivo no es un CBZ ni un CBR válido';

  @override
  String get comicStopped => 'El lector de cómics se detuvo';

  @override
  String get comicNoPages => 'El cómic no tiene páginas';

  @override
  String get comicClosed => 'El cómic está cerrado';

  @override
  String get comicDamaged => 'El CBZ está dañado';

  @override
  String get dateShortPattern => 'dd/MM/yyyy';

  @override
  String get dayPattern => 'EEEE d \'de\' MMMM';

  @override
  String authorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autores',
      one: '1 autor',
    );
    return '$_temp0';
  }

  @override
  String booksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros',
      one: '1 libro',
    );
    return '$_temp0';
  }

  @override
  String volumesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tomos',
      one: '1 tomo',
    );
    return '$_temp0';
  }

  @override
  String collectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count colecciones',
      one: '1 colección',
    );
    return '$_temp0';
  }

  @override
  String foldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas',
      one: '1 carpeta',
    );
    return '$_temp0';
  }

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
    );
    return '$_temp0';
  }

  @override
  String scanNewBooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros nuevos',
      one: '1 libro nuevo',
    );
    return '$_temp0';
  }

  @override
  String scanMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movidos',
      one: '1 movido',
    );
    return '$_temp0';
  }

  @override
  String scanMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count no encontrados',
      one: '1 no encontrado',
    );
    return '$_temp0';
  }

  @override
  String scanFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count no se pudieron leer',
      one: '1 no se pudo leer',
    );
    return '$_temp0';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coincidencias',
      one: '1 coincidencia',
    );
    return '$_temp0';
  }

  @override
  String matchesLimited(int count) {
    return 'Las primeras $count coincidencias; escribe algo más concreto para ver el resto';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String finishedBooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros terminados',
      one: '1 libro terminado',
    );
    return '$_temp0';
  }

  @override
  String backupUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros ya al día',
      one: '1 libro ya al día',
    );
    return '$_temp0';
  }

  @override
  String backupCollections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count colecciones actualizadas',
      one: '1 colección actualizada',
    );
    return '$_temp0';
  }

  @override
  String backupUnmatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros no están en esta biblioteca',
      one: '1 libro no está en esta biblioteca',
    );
    return '$_temp0';
  }

  @override
  String backupInvalidEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas no válidas',
      one: '1 entrada no válida',
    );
    return '$_temp0';
  }

  @override
  String progressImportedIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Progreso importado en $count libros',
      one: 'Progreso importado en 1 libro',
    );
    return '$_temp0';
  }

  @override
  String chaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String seriesReadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leídos',
      one: '1 leído',
    );
    return '$_temp0';
  }

  @override
  String scanNoAccess(String name) {
    return 'sin acceso a «$name»';
  }

  @override
  String get scanFolderFailed =>
      'No se pudo revisar la carpeta. Inténtalo de nuevo.';

  @override
  String get scanFolderUnreadable =>
      'No se pudo revisar la carpeta: no se pudo leer. Comprueba que siga conectada.';

  @override
  String volumesOutOfSeries(String volumes) {
    return '$volumes fuera de su serie';
  }

  @override
  String volumesInSeries(String volumes, String name) {
    return '$volumes en «$name»';
  }

  @override
  String scanningProgress(int count, int total) {
    return 'Revisando tus carpetas… $count de $total';
  }

  @override
  String get addingBooks => 'Añadiendo libros';

  @override
  String addingFromFolder(String name) {
    return 'Carpeta «$name»';
  }

  @override
  String get addingLooking => 'Buscando libros…';

  @override
  String addingProgress(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$count de $total libros',
      one: '$count de 1 libro',
    );
    return '$_temp0';
  }

  @override
  String addingPercent(int percent) {
    return '$percent %';
  }

  @override
  String addingFile(String name) {
    return 'Leyendo «$name»';
  }

  @override
  String get keepInBackground => 'Seguir en segundo plano';

  @override
  String errorDetail(String error) {
    return 'Error: $error';
  }

  @override
  String noResultsFor(String query) {
    return 'Sin resultados para «$query»';
  }

  @override
  String bookMissingInFolder(String title) {
    return 'No se encuentra «$title» en su carpeta. Revisa la carpeta y actualiza la biblioteca.';
  }

  @override
  String bookArchived(String title) {
    return '«$title» archivado';
  }

  @override
  String bookDeleted(String title) {
    return '«$title» eliminado';
  }

  @override
  String archiveBookTitle(String title) {
    return '¿Archivar «$title»?';
  }

  @override
  String deleteBookTitle(String title) {
    return '¿Eliminar «$title»?';
  }

  @override
  String addedOn(String date) {
    return 'Añadido $date';
  }

  @override
  String finishedOn(String date) {
    return 'Terminado $date';
  }

  @override
  String readingProgressPercent(int percent) {
    return 'Progreso de lectura: $percent %';
  }

  @override
  String timeRead(String time) {
    return 'Tiempo leído: $time';
  }

  @override
  String timeReadRemaining(String read, String time) {
    return '$read · faltan ~$time';
  }

  @override
  String seriesOf(String title) {
    return 'Serie de «$title»';
  }

  @override
  String moveVolumesToSeries(int count) {
    return 'Mover $count tomos a una serie';
  }

  @override
  String archiveSeriesTitle(String name) {
    return '¿Archivar «$name»?';
  }

  @override
  String archiveSeriesBody(int count) {
    return 'Los $count tomos dejarán de aparecer en la biblioteca, pero conservan su progreso, marcadores y subrayados. Los archivos se quedan en su carpeta. Puedes recuperarlos desde Ajustes → Libros archivados.';
  }

  @override
  String splitSeriesTitle(String name) {
    return '¿Separar «$name»?';
  }

  @override
  String splitSeriesBody(int count) {
    return 'Los $count tomos volverán a aparecer como libros sueltos en la biblioteca. No se borra ningún archivo ni progreso de lectura.';
  }

  @override
  String seriesSplit(String name, int count) {
    return '«$name» separada en $count tomos';
  }

  @override
  String seriesArchived(String name, int count) {
    return '«$name» archivada · $count tomos';
  }

  @override
  String get bookOpenError => 'No se pudo abrir el libro';

  @override
  String get bookOverLimits =>
      'No se pudo abrir el libro: es demasiado grande o tiene demasiados archivos para abrirlo con seguridad';

  @override
  String get bookDamaged =>
      'No se pudo abrir el libro: el archivo está dañado o no es válido';

  @override
  String get bookFileUnreadable =>
      'No se pudo abrir el libro: no se pudo leer el archivo';

  @override
  String pageRange(int first, int last, int total) {
    return 'Páginas $first–$last de $total';
  }

  @override
  String pageOf(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String pageShortOf(int page, int total) {
    return 'Pág. $page de $total';
  }

  @override
  String chapterReadError(int chapter) {
    return 'No se pudo leer el capítulo $chapter';
  }

  @override
  String minutesLeft(int mins) {
    return 'quedan ~$mins min';
  }

  @override
  String bookDeletedFromDevice(String title) {
    return '«$title» eliminado del dispositivo';
  }

  @override
  String deleteDeniedFolder(String folder) {
    return 'Lanna no tiene permiso para borrar en «$folder». Vuelve a añadir la carpeta desde la Biblioteca para concederlo.';
  }

  @override
  String get deleteDenied =>
      'Lanna no tiene permiso para borrar en esa carpeta. Vuelve a añadir la carpeta desde la Biblioteca para concederlo.';

  @override
  String deleteFailed(String title) {
    return 'No se pudo eliminar «$title». Inténtalo de nuevo.';
  }

  @override
  String deleteFromDeviceTitle(String title) {
    return '¿Eliminar «$title» del dispositivo?';
  }

  @override
  String deleteFromDeviceBody(String file) {
    return 'Se borrará el archivo «$file» y se quitará de Lanna junto con su progreso, marcadores, subrayados, tiempo de lectura, favorito, serie y su lugar en tus colecciones. No se puede deshacer.';
  }

  @override
  String deleteFromFolderBody(String file, String folder) {
    return 'Se borrará el archivo «$file» de la carpeta «$folder» y se quitará de Lanna junto con su progreso, marcadores, subrayados, tiempo de lectura, favorito, serie y su lugar en tus colecciones. No se puede deshacer.';
  }

  @override
  String removeFolderTitle(String name) {
    return '¿Quitar «$name»?';
  }

  @override
  String archivedBooksCount(int count) {
    return 'Libros archivados · $count';
  }

  @override
  String minutesPerDay(int minutes) {
    return '$minutes min al día';
  }

  @override
  String goalMinutes(int goal) {
    return 'Meta: $goal min';
  }

  @override
  String timeMissing(String time) {
    return 'Faltan $time';
  }

  @override
  String bestStreak(String days) {
    return 'Mejor: $days';
  }

  @override
  String get comicReadFailed => 'No se pudo leer el cómic';

  @override
  String get weekdayFirst => 'L';

  @override
  String get weekdayThird => 'X';

  @override
  String get weekdayFifth => 'V';

  @override
  String get home => 'Inicio';

  @override
  String get lastReadMoment => 'Leíste hace un momento';

  @override
  String lastReadHours(int hours) {
    return 'Leíste hace $hours h';
  }

  @override
  String get lastReadYesterday => 'Leíste ayer';

  @override
  String lastReadDays(int days) {
    return 'Leíste hace $days días';
  }

  @override
  String percentRead(int percent) {
    return '$percent % leído';
  }

  @override
  String timeToFinish(String time) {
    return '$time para terminar';
  }

  @override
  String todayMinutes(int done, int goal) {
    return 'Hoy llevas $done de tus $goal minutos';
  }

  @override
  String todayGoalMet(String time) {
    return 'Hoy cumpliste tu meta: $time';
  }

  @override
  String get alsoReading => 'También tienes abiertos';

  @override
  String get recentlyAdded => 'Añadidos hace poco';

  @override
  String seeLibrary(int count) {
    return 'Ver la biblioteca ($count)';
  }

  @override
  String get addedToday => 'añadido hoy';

  @override
  String get addedYesterday => 'añadido ayer';

  @override
  String addedDaysAgo(int days) {
    return 'añadido hace $days días';
  }

  @override
  String weekSummary(String time, int days) {
    return '$time, en $days de los 7 días';
  }

  @override
  String get seeStats => 'Ver tus estadísticas';

  @override
  String get pickBookToStart => 'Elige un libro para empezar a leer.';

  @override
  String get statsView => 'Vista';

  @override
  String get statsDiary => 'Diario';

  @override
  String get statsSummary => 'Resumen';

  @override
  String diaryWeek(String time, int days) {
    return 'Esta semana leíste $time, en $days de los 7 días.';
  }

  @override
  String get diaryWeekEmpty => 'Esta semana todavía no has leído.';

  @override
  String get diaryGoalLine => 'La línea marca tu meta.';

  @override
  String get whatYouRead => 'Lo que leíste';

  @override
  String get diaryEmpty => 'Aquí aparecerá lo que leas cada día.';

  @override
  String progressGained(int percent) {
    return 'avanzaste $percent %';
  }

  @override
  String readingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días con lectura',
      one: '1 día con lectura',
    );
    return '$_temp0';
  }

  @override
  String yearSummary(String time, String books) {
    return '$time de lectura y $books.';
  }

  @override
  String bestStreakSentence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tu mejor racha: $count días seguidos.',
      one: 'Tu mejor racha: 1 día.',
    );
    return '$_temp0';
  }

  @override
  String get yearByMonth => 'Tu año, mes a mes';

  @override
  String finishedIn(String year) {
    return 'Terminados en $year';
  }

  @override
  String inYear(String year) {
    return 'En $year';
  }
}
