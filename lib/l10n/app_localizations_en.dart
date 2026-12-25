// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get close => 'Close';

  @override
  String get copy => 'Copy';

  @override
  String get removeBookmark => 'Remove bookmark';

  @override
  String get removeHighlight => 'Remove highlight';

  @override
  String get createCollection => 'Create collection';

  @override
  String get highlightYellow => 'Highlight in yellow';

  @override
  String get highlightGreen => 'Highlight in green';

  @override
  String get highlightBlue => 'Highlight in blue';

  @override
  String get highlightPink => 'Highlight in pink';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeBlack => 'Black';

  @override
  String get lineSpacingTight => 'Tight line spacing';

  @override
  String get lineSpacingNormal => 'Normal line spacing';

  @override
  String get lineSpacingWide => 'Wide line spacing';

  @override
  String get viewAsGrid => 'View as grid';

  @override
  String get viewAsList => 'View as list';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get undo => 'Undo';

  @override
  String get open => 'Open';

  @override
  String get delete => 'Delete';

  @override
  String get archive => 'Archive';

  @override
  String get back => 'Back';

  @override
  String get rename => 'Rename';

  @override
  String get remove => 'Remove';

  @override
  String get move => 'Move';

  @override
  String get name => 'Name';

  @override
  String get search => 'Search';

  @override
  String get refresh => 'Refresh';

  @override
  String get library => 'Library';

  @override
  String get favorites => 'Favorites';

  @override
  String get libraryAll => 'All';

  @override
  String get folders => 'Folders';

  @override
  String get collections => 'Collections';

  @override
  String get authors => 'Authors';

  @override
  String get stats => 'Statistics';

  @override
  String get settings => 'Settings';

  @override
  String get noAuthor => 'No author';

  @override
  String get noAuthorsTitle => 'No authors yet';

  @override
  String get noAuthorsHint =>
      'They come from the books in your library. Once you add some, they\'ll show up here.';

  @override
  String get goToLibrary => 'Go to library';

  @override
  String get newCollection => 'New collection';

  @override
  String get noCollectionsTitle => 'No collections yet';

  @override
  String get createCollectionHint =>
      'Use them to group books your way: a series, your to-read pile, the ones you want to reread.';

  @override
  String get noCollectionMatches => 'No collection matches your search';

  @override
  String get collection => 'Collection';

  @override
  String get addBooks => 'Add books';

  @override
  String get renameCollection => 'Rename collection';

  @override
  String get deleteCollection => 'Delete collection';

  @override
  String deleteCollectionTitle(String name) {
    return 'Delete the collection “$name”?';
  }

  @override
  String get deleteCollectionBody =>
      'The collection will be deleted. Its books aren\'t touched: they stay in the library with everything they had. This can\'t be undone.';

  @override
  String get emptyCollection => 'This collection is empty';

  @override
  String get emptyCollectionHint =>
      'Add books from here or from any book\'s menu.';

  @override
  String get booksInCollection => 'Books in the collection';

  @override
  String get libraryEmpty => 'The library is empty';

  @override
  String get noFavoritesTitle => 'No favorites yet';

  @override
  String get noFavoritesHintTouch =>
      'Press and hold a book and choose “Add to favorites” to keep it handy here.';

  @override
  String get noFavoritesHintPointer =>
      'Right-click a book and choose “Add to favorites” to keep it handy here.';

  @override
  String get noFavoritesResults => 'No results in your favorites';

  @override
  String get noFoldersChosen => 'You haven\'t chosen a folder yet';

  @override
  String get chooseFolder => 'Choose folder';

  @override
  String get chooseBooksFolder => 'Choose books folder';

  @override
  String get folderNoBooks => 'This folder has no books';

  @override
  String get noFolderResults => 'No results in this folder';

  @override
  String get filterAll => 'All';

  @override
  String get filterComics => 'Comics';

  @override
  String get filterUnread => 'Not started';

  @override
  String get filterReading => 'Reading';

  @override
  String get filterFinished => 'Finished';

  @override
  String get libraryUpToDate => 'The library is up to date';

  @override
  String get sortRecent => 'Recent';

  @override
  String get sortTitle => 'Title';

  @override
  String get sortAuthor => 'Author';

  @override
  String get selectVolumes => 'Select volumes';

  @override
  String get clearSelection => 'Clear selection';

  @override
  String get selectAll => 'Select all';

  @override
  String get moveToSeries => 'Move to series';

  @override
  String get selectVolumesTooltip => 'Select volumes';

  @override
  String get sort => 'Sort';

  @override
  String get addFolder => 'Add folder';

  @override
  String get refreshLibrary => 'Refresh library';

  @override
  String get scanning => 'Checking your folders…';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get results => 'Results';

  @override
  String get allBooks => 'All books';

  @override
  String get noFilterMatches => 'No books match the filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get details => 'Details';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get markUnfinished => 'Mark as not finished';

  @override
  String get markFinished => 'Mark as finished';

  @override
  String get addToCollection => 'Add to collection';

  @override
  String get seriesEllipsis => 'Series…';

  @override
  String get select => 'Select';

  @override
  String get noCollectionsYet => 'You have no collections yet';

  @override
  String get archiveBookBody =>
      'It will no longer appear in the library, but keeps its progress, bookmarks and highlights. The file stays in its folder. You can restore it from Settings → Archived books.';

  @override
  String get deleteBookBody =>
      'It will be removed from the library and the imported file will be deleted, along with its progress, bookmarks, highlights, reading time, favorite, series and its place in your collections. This can\'t be undone.';

  @override
  String get notStarted => 'Not started';

  @override
  String get read => 'Read';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get pageShort => 'P.';

  @override
  String get noBooksInFolders => 'We found no books in your folders';

  @override
  String get yourLibraryEmpty => 'Your library is empty';

  @override
  String get emptyLibraryHintFolders =>
      'Lanna reads EPUB, PDF, CBZ and CBR. Copy your books to the folder and refresh the library.';

  @override
  String get emptyLibraryHint =>
      'Choose the folder where you keep your books. Lanna reads them from there, without copying them.';

  @override
  String get closeFilters => 'Close filters';

  @override
  String get filters => 'Filters';

  @override
  String get format => 'Format';

  @override
  String get status => 'Status';

  @override
  String get searchLibrary => 'Search the library';

  @override
  String get driveDisconnected => 'Google Drive · Not connected';

  @override
  String get renameSeries => 'Rename series';

  @override
  String get moveToASeries => 'Move to a series';

  @override
  String get seriesName => 'Series name';

  @override
  String get removeFromSeries => 'Remove from series';

  @override
  String get split => 'Split';

  @override
  String get seriesOptions => 'Series options';

  @override
  String get splitVolumes => 'Split volumes';

  @override
  String get archiveSeries => 'Archive series';

  @override
  String get seriesEmpty => 'This series has no volumes left';

  @override
  String get bookNotInLibrary => 'The book isn\'t in the library';

  @override
  String get bookFileNotFound => 'The book\'s file wasn\'t found';

  @override
  String get bookStructureError => 'The book\'s structure couldn\'t be read';

  @override
  String get pdfPasswordProtected => 'Password-protected PDF';

  @override
  String get pdfOpenError => 'The PDF couldn\'t be opened';

  @override
  String get pdfProtected => 'Protected PDF';

  @override
  String get password => 'Password';

  @override
  String get bookmarkRemoved => 'Bookmark removed';

  @override
  String get bookmarkAdded => 'Bookmark added';

  @override
  String get editNote => 'Edit note';

  @override
  String get addNote => 'Add note';

  @override
  String get note => 'Note';

  @override
  String get writeNote => 'Write a note';

  @override
  String get textCopied => 'Text copied';

  @override
  String get tableOfContents => 'Contents';

  @override
  String get appearance => 'Appearance';

  @override
  String get bookmark => 'Bookmark';

  @override
  String get bookNoPages => 'The book has no pages';

  @override
  String get bookNoChapters => 'The book has no readable chapters';

  @override
  String get theme => 'Theme';

  @override
  String get font => 'Font';

  @override
  String get fontBook => 'Book';

  @override
  String get woff2Unsupported =>
      'This book\'s font is in a format Lanna can\'t open yet (WOFF2).';

  @override
  String get size => 'Size';

  @override
  String get lineSpacing => 'Spacing';

  @override
  String get pages => 'Pages';

  @override
  String get columnsAuto => 'Auto';

  @override
  String get pageNumbers => 'Page no.';

  @override
  String get show => 'Show';

  @override
  String get hide => 'Hide';

  @override
  String get reading => 'Reading';

  @override
  String get leftToRight => 'Left → Right';

  @override
  String get rightToLeft => 'Right → Left';

  @override
  String get searchInBook => 'Search in book';

  @override
  String get wordOrPhrase => 'Word or phrase';

  @override
  String get searching => 'Searching…';

  @override
  String get typeAndEnter => 'Type and press Enter';

  @override
  String get noMatches => 'No matches';

  @override
  String searchTooShort(int count) {
    return 'Type at least $count letters';
  }

  @override
  String get noToc => 'This book has no table of contents';

  @override
  String get noBookmarks => 'No bookmarks yet';

  @override
  String get noNotes => 'No notes yet';

  @override
  String get chapters => 'Chapters';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get notes => 'Notes';

  @override
  String get archivedBooks => 'Archived books';

  @override
  String get archivedBooksHint =>
      'They don\'t appear in the library. When restored, they come back with their progress, bookmarks and highlights. You can also delete them from the device.';

  @override
  String get noArchivedBooks => 'There are no archived books';

  @override
  String get restore => 'Restore';

  @override
  String get deleteFromDevice => 'Delete from device';

  @override
  String get exportProgressTitle => 'Export reading progress';

  @override
  String get progressExported => 'Reading progress exported';

  @override
  String get exportFailed => 'The progress couldn\'t be exported. Try again.';

  @override
  String get importProgressTitle => 'Import reading progress';

  @override
  String get importFailed => 'The progress couldn\'t be imported. Try again.';

  @override
  String get backupNoProgress => 'The backup has no progress to import';

  @override
  String get noNewProgress => 'There was no new progress to import';

  @override
  String get backupTooLarge => 'The file is too large';

  @override
  String get backupInvalid => 'The file isn\'t a valid backup';

  @override
  String get backupNotLanna => 'The file isn\'t a Lanna progress backup';

  @override
  String get backupNoBooks => 'The backup contains no books';

  @override
  String get linkOpenFailed => 'The link couldn\'t be opened';

  @override
  String get pageAnimation => 'Page turn animation';

  @override
  String get pageAnimationHint => 'Effect when moving between pages';

  @override
  String get animationCurl => 'Page curl';

  @override
  String get animationSlide => 'Slide';

  @override
  String get animationFade => 'Fade';

  @override
  String get animationNone => 'None';

  @override
  String get edgeTaps => 'Tap the edges to turn the page';

  @override
  String get keepAwake => 'Keep the screen on while reading';

  @override
  String get dailyGoalSetting => 'Daily reading goal';

  @override
  String get dailyGoalHint => 'The streak counts the days you meet it';

  @override
  String get syncDrive => 'Sync · Google Drive';

  @override
  String get notConnected => 'Not connected';

  @override
  String get driveSoon => 'Drive sync: coming soon';

  @override
  String get connect => 'Connect';

  @override
  String get backupSection => 'Backup';

  @override
  String get exportProgress => 'Export progress';

  @override
  String get exportProgressHint => 'Save a backup to take to another device';

  @override
  String get export => 'Export';

  @override
  String get importProgress => 'Import progress';

  @override
  String get importProgressHint =>
      'Books are recognized by their content; the most recent position is always kept';

  @override
  String get import => 'Import';

  @override
  String get importProgressConfirmTitle => 'Import progress?';

  @override
  String get importProgressConfirmBody =>
      'The file\'s bookmarks, highlights, sessions and collections are added, and nothing is deleted. Your reading position only changes if the file\'s is more recent, but each book\'s series and archived state come from the file, even if it\'s old. This can\'t be undone.';

  @override
  String get libraryFolders => 'Library folders';

  @override
  String get about => 'About';

  @override
  String get removeFolderBody =>
      'Its books, archived ones included, will leave the library along with their progress, bookmarks, highlights, reading time, favorites, series and their place in your collections. The files aren\'t touched, but if you add the folder again, the books start from scratch.';

  @override
  String get noFolderHint =>
      'You haven\'t chosen a folder yet. Lanna reads books from there, without copying them.';

  @override
  String get foldersHint =>
      'Lanna reads books from these folders, without copying them.';

  @override
  String get removeFolder => 'Remove folder';

  @override
  String get sourceCode => 'Source code';

  @override
  String get checkUpdates => 'Check for updates';

  @override
  String get licenses => 'Licenses';

  @override
  String get legalNotice =>
      'Copyright © 2026 Lanna contributors.\nFree software under the GPL-3.0-or-later license. Distributed WITHOUT ANY WARRANTY.';

  @override
  String get originTitle => 'Where Lanna comes from';

  @override
  String get originNameTitle => 'The name';

  @override
  String get originNameText =>
      'Lanna is named after one of my cats. Her constant presence while I read ended up becoming the name of this app.';

  @override
  String get originNamePhoto => 'Photo of Lanna';

  @override
  String get originLogoTitle => 'The visual identity';

  @override
  String get originLogoText =>
      'The Lanna symbol is inspired by Zoe, my other cat. Her silhouette was the starting point for building the app\'s visual identity.';

  @override
  String get originLogoPhoto => 'Photo of Zoe';

  @override
  String get language => 'Language';

  @override
  String get appLanguage => 'App language';

  @override
  String get languageSystem => 'System';

  @override
  String get today => 'Today';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String get statsEmptyHint =>
      'Lanna starts measuring from now on. Each time you read, the time adds up, and it stops counting after 5 minutes without turning a page or touching the screen.';

  @override
  String get goalMet => 'Goal met';

  @override
  String get streak => 'Streak';

  @override
  String get noStreak => 'No streak';

  @override
  String get streakHint => 'Meet your goal to start one';

  @override
  String get thisWeek => 'This week';

  @override
  String get sinceMonday => 'Since Monday';

  @override
  String get thisYear => 'This year';

  @override
  String lastMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'LAST $count MONTHS',
      one: 'LAST MONTH',
    );
    return '$_temp0';
  }

  @override
  String get noReading => 'No reading';

  @override
  String get timePerMonth => 'Time per month';

  @override
  String get daysWithReading => 'Days with reading';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get comicCbrUnsupported =>
      'Can\'t open the CBR: libarchive is missing on this device';

  @override
  String get comicInvalid => 'The file isn\'t a valid CBZ or CBR';

  @override
  String get comicStopped => 'The comic reader stopped';

  @override
  String get comicNoPages => 'The comic has no pages';

  @override
  String get comicClosed => 'The comic is closed';

  @override
  String get comicDamaged => 'The CBZ is damaged';

  @override
  String get dateShortPattern => 'MMM d, yyyy';

  @override
  String get dayPattern => 'EEEE, MMMM d';

  @override
  String authorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count authors',
      one: '1 author',
    );
    return '$_temp0';
  }

  @override
  String booksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books',
      one: '1 book',
    );
    return '$_temp0';
  }

  @override
  String volumesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volumes',
      one: '1 volume',
    );
    return '$_temp0';
  }

  @override
  String collectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collections',
      one: '1 collection',
    );
    return '$_temp0';
  }

  @override
  String foldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String scanNewBooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new books',
      one: '1 new book',
    );
    return '$_temp0';
  }

  @override
  String scanMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moved',
      one: '1 moved',
    );
    return '$_temp0';
  }

  @override
  String scanMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count not found',
      one: '1 not found',
    );
    return '$_temp0';
  }

  @override
  String scanFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count couldn\'t be read',
      one: '1 couldn\'t be read',
    );
    return '$_temp0';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String matchesLimited(int count) {
    return 'The first $count matches; type something more specific to see the rest';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String finishedBooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books finished',
      one: '1 book finished',
    );
    return '$_temp0';
  }

  @override
  String backupUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books already up to date',
      one: '1 book already up to date',
    );
    return '$_temp0';
  }

  @override
  String backupCollections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collections updated',
      one: '1 collection updated',
    );
    return '$_temp0';
  }

  @override
  String backupUnmatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books aren\'t in this library',
      one: '1 book isn\'t in this library',
    );
    return '$_temp0';
  }

  @override
  String backupInvalidEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invalid entries',
      one: '1 invalid entry',
    );
    return '$_temp0';
  }

  @override
  String progressImportedIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Progress imported into $count books',
      one: 'Progress imported into 1 book',
    );
    return '$_temp0';
  }

  @override
  String chaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String seriesReadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count read',
      one: '1 read',
    );
    return '$_temp0';
  }

  @override
  String scanNoAccess(String name) {
    return 'no access to “$name”';
  }

  @override
  String get scanFolderFailed => 'The folder couldn\'t be checked. Try again.';

  @override
  String get scanFolderUnreadable =>
      'The folder couldn\'t be checked: it couldn\'t be read. Make sure it\'s still connected.';

  @override
  String volumesOutOfSeries(String volumes) {
    return '$volumes out of their series';
  }

  @override
  String volumesInSeries(String volumes, String name) {
    return '$volumes in “$name”';
  }

  @override
  String scanningProgress(int count, int total) {
    return 'Checking your folders… $count of $total';
  }

  @override
  String get addingBooks => 'Adding books';

  @override
  String addingFromFolder(String name) {
    return 'Folder “$name”';
  }

  @override
  String get addingLooking => 'Looking for books…';

  @override
  String addingProgress(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$count of $total books',
      one: '$count of 1 book',
    );
    return '$_temp0';
  }

  @override
  String addingPercent(int percent) {
    return '$percent%';
  }

  @override
  String addingFile(String name) {
    return 'Reading “$name”';
  }

  @override
  String get keepInBackground => 'Continue in background';

  @override
  String errorDetail(String error) {
    return 'Error: $error';
  }

  @override
  String noResultsFor(String query) {
    return 'No results for “$query”';
  }

  @override
  String bookMissingInFolder(String title) {
    return '“$title” can\'t be found in its folder. Check the folder and refresh the library.';
  }

  @override
  String bookArchived(String title) {
    return '“$title” archived';
  }

  @override
  String bookDeleted(String title) {
    return '“$title” deleted';
  }

  @override
  String archiveBookTitle(String title) {
    return 'Archive “$title”?';
  }

  @override
  String deleteBookTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String addedOn(String date) {
    return 'Added $date';
  }

  @override
  String finishedOn(String date) {
    return 'Finished $date';
  }

  @override
  String readingProgressPercent(int percent) {
    return 'Reading progress: $percent%';
  }

  @override
  String timeRead(String time) {
    return 'Time read: $time';
  }

  @override
  String timeReadRemaining(String read, String time) {
    return '$read · ~$time left';
  }

  @override
  String seriesOf(String title) {
    return 'Series of “$title”';
  }

  @override
  String moveVolumesToSeries(int count) {
    return 'Move $count volumes to a series';
  }

  @override
  String archiveSeriesTitle(String name) {
    return 'Archive “$name”?';
  }

  @override
  String archiveSeriesBody(int count) {
    return 'The $count volumes will no longer appear in the library, but keep their progress, bookmarks and highlights. The files stay in their folder. You can restore them from Settings → Archived books.';
  }

  @override
  String splitSeriesTitle(String name) {
    return 'Split “$name”?';
  }

  @override
  String splitSeriesBody(int count) {
    return 'The $count volumes will appear as separate books in the library again. No files or reading progress are deleted.';
  }

  @override
  String seriesSplit(String name, int count) {
    return '“$name” split into $count volumes';
  }

  @override
  String seriesArchived(String name, int count) {
    return '“$name” archived · $count volumes';
  }

  @override
  String get bookOpenError => 'The book couldn\'t be opened';

  @override
  String get bookOverLimits =>
      'The book couldn\'t be opened: it\'s too large or has too many files to open safely';

  @override
  String get bookDamaged =>
      'The book couldn\'t be opened: the file is damaged or invalid';

  @override
  String get bookFileUnreadable =>
      'The book couldn\'t be opened: the file couldn\'t be read';

  @override
  String pageRange(int first, int last, int total) {
    return 'Pages $first–$last of $total';
  }

  @override
  String pageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String pageShortOf(int page, int total) {
    return 'P. $page of $total';
  }

  @override
  String chapterReadError(int chapter) {
    return 'Chapter $chapter couldn\'t be read';
  }

  @override
  String minutesLeft(int mins) {
    return '~$mins min left';
  }

  @override
  String bookDeletedFromDevice(String title) {
    return '“$title” deleted from the device';
  }

  @override
  String deleteDeniedFolder(String folder) {
    return 'Lanna doesn\'t have permission to delete in “$folder”. Add the folder again from the Library to grant it.';
  }

  @override
  String get deleteDenied =>
      'Lanna doesn\'t have permission to delete in that folder. Add the folder again from the Library to grant it.';

  @override
  String deleteFailed(String title) {
    return '“$title” couldn\'t be deleted. Try again.';
  }

  @override
  String deleteFromDeviceTitle(String title) {
    return 'Delete “$title” from the device?';
  }

  @override
  String deleteFromDeviceBody(String file) {
    return 'The file “$file” will be deleted and removed from Lanna along with its progress, bookmarks, highlights, reading time, favorite, series and its place in your collections. This can\'t be undone.';
  }

  @override
  String deleteFromFolderBody(String file, String folder) {
    return 'The file “$file” will be deleted from the folder “$folder” and removed from Lanna along with its progress, bookmarks, highlights, reading time, favorite, series and its place in your collections. This can\'t be undone.';
  }

  @override
  String removeFolderTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String archivedBooksCount(int count) {
    return 'Archived books · $count';
  }

  @override
  String minutesPerDay(int minutes) {
    return '$minutes min a day';
  }

  @override
  String goalMinutes(int goal) {
    return 'Goal: $goal min';
  }

  @override
  String timeMissing(String time) {
    return '$time to go';
  }

  @override
  String bestStreak(String days) {
    return 'Best: $days';
  }

  @override
  String get comicReadFailed => 'The comic couldn\'t be read';

  @override
  String get weekdayFirst => 'M';

  @override
  String get weekdayThird => 'W';

  @override
  String get weekdayFifth => 'F';

  @override
  String get home => 'Home';

  @override
  String get lastReadMoment => 'You read a moment ago';

  @override
  String lastReadHours(int hours) {
    return 'You read $hours h ago';
  }

  @override
  String get lastReadYesterday => 'You read yesterday';

  @override
  String lastReadDays(int days) {
    return 'You read $days days ago';
  }

  @override
  String percentRead(int percent) {
    return '$percent% read';
  }

  @override
  String timeToFinish(String time) {
    return '$time to finish';
  }

  @override
  String todayMinutes(int done, int goal) {
    return 'Today: $done of your $goal minutes';
  }

  @override
  String todayGoalMet(String time) {
    return 'Goal met today: $time';
  }

  @override
  String get alsoReading => 'Also in progress';

  @override
  String get recentlyAdded => 'Recently added';

  @override
  String seeLibrary(int count) {
    return 'See the library ($count)';
  }

  @override
  String get addedToday => 'added today';

  @override
  String get addedYesterday => 'added yesterday';

  @override
  String addedDaysAgo(int days) {
    return 'added $days days ago';
  }

  @override
  String weekSummary(String time, int days) {
    return '$time, on $days of 7 days';
  }

  @override
  String get seeStats => 'See your stats';

  @override
  String get pickBookToStart => 'Pick a book to start reading.';

  @override
  String get statsView => 'View';

  @override
  String get statsDiary => 'Journal';

  @override
  String get statsSummary => 'Summary';

  @override
  String diaryWeek(String time, int days) {
    return 'This week you read $time, on $days of 7 days.';
  }

  @override
  String get diaryWeekEmpty => 'You haven\'t read yet this week.';

  @override
  String get diaryGoalLine => 'The line marks your goal.';

  @override
  String get whatYouRead => 'What you read';

  @override
  String get diaryEmpty => 'What you read each day will show up here.';

  @override
  String progressGained(int percent) {
    return '$percent% of the book';
  }

  @override
  String readingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days with reading',
      one: '1 day with reading',
    );
    return '$_temp0';
  }

  @override
  String yearSummary(String time, String books) {
    return '$time of reading and $books.';
  }

  @override
  String bestStreakSentence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your best streak: $count days in a row.',
      one: 'Your best streak: 1 day.',
    );
    return '$_temp0';
  }

  @override
  String get yearByMonth => 'Your year, month by month';

  @override
  String finishedIn(String year) {
    return 'Finished in $year';
  }

  @override
  String inYear(String year) {
    return 'In $year';
  }
}
