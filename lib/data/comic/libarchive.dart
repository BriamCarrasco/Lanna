// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import '../read_limits.dart';
import '../storage/random_source.dart';

typedef _NewC = Pointer<Void> Function();
typedef _ArchiveC = Int32 Function(Pointer<Void>);
typedef _ArchiveDart = int Function(Pointer<Void>);
typedef _SetCallbackC = Int32 Function(Pointer<Void>, Pointer<Void>);
typedef _SetCallbackDart = int Function(Pointer<Void>, Pointer<Void>);
typedef _ReadCallback = IntPtr Function(
  Pointer<Void>,
  Pointer<Void>,
  Pointer<Pointer<Void>>,
);
typedef _SeekCallback = Int64 Function(
  Pointer<Void>,
  Pointer<Void>,
  Int64,
  Int32,
);
typedef _SkipCallback = Int64 Function(Pointer<Void>, Pointer<Void>, Int64);
typedef _NextHeaderC = Int32 Function(Pointer<Void>, Pointer<Pointer<Void>>);
typedef _NextHeaderDart = int Function(Pointer<Void>, Pointer<Pointer<Void>>);
typedef _EntryStringC = Pointer<Void> Function(Pointer<Void>);
typedef _EntrySizeC = Int64 Function(Pointer<Void>);
typedef _EntrySizeDart = int Function(Pointer<Void>);
typedef _ReadDataC = IntPtr Function(Pointer<Void>, Pointer<Uint8>, Size);
typedef _ReadDataDart = int Function(Pointer<Void>, Pointer<Uint8>, int);
typedef _ErrorC = Pointer<Utf8> Function(Pointer<Void>);

const _ok = 0;
const _eof = 1;
const _warn = -20;

final class LibArchive {
  LibArchive._(DynamicLibrary lib)
    : _new = lib.lookupFunction<_NewC, _NewC>('archive_read_new'),
      _supportRar = lib.lookupFunction<_ArchiveC, _ArchiveDart>(
        'archive_read_support_format_rar',
      ),
      _supportRar5 = lib.lookupFunction<_ArchiveC, _ArchiveDart>(
        'archive_read_support_format_rar5',
      ),
      _setRead = lib.lookupFunction<_SetCallbackC, _SetCallbackDart>(
        'archive_read_set_read_callback',
      ),
      _setSeek = lib.lookupFunction<_SetCallbackC, _SetCallbackDart>(
        'archive_read_set_seek_callback',
      ),
      _setSkip = lib.lookupFunction<_SetCallbackC, _SetCallbackDart>(
        'archive_read_set_skip_callback',
      ),
      _setData = lib.lookupFunction<_SetCallbackC, _SetCallbackDart>(
        'archive_read_set_callback_data',
      ),
      _open = lib.lookupFunction<_ArchiveC, _ArchiveDart>('archive_read_open1'),
      _nextHeader = lib.lookupFunction<_NextHeaderC, _NextHeaderDart>(
        'archive_read_next_header',
      ),
      _pathnameW = Platform.isWindows
          ? lib.lookupFunction<_EntryStringC, _EntryStringC>(
              'archive_entry_pathname_w',
            )
          : null,
      _pathnameUtf8 = lib.lookupFunction<_EntryStringC, _EntryStringC>(
        'archive_entry_pathname_utf8',
      ),
      _entrySize = lib.lookupFunction<_EntrySizeC, _EntrySizeDart>(
        'archive_entry_size',
      ),
      _readData = lib.lookupFunction<_ReadDataC, _ReadDataDart>(
        'archive_read_data',
      ),
      _free = lib.lookupFunction<_ArchiveC, _ArchiveDart>('archive_read_free'),
      _error = lib.lookupFunction<_ErrorC, _ErrorC>('archive_error_string');

  final Pointer<Void> Function() _new;
  final _ArchiveDart _supportRar;
  final _ArchiveDart _supportRar5;
  final _SetCallbackDart _setRead;
  final _SetCallbackDart _setSeek;
  final _SetCallbackDart _setSkip;
  final _SetCallbackDart _setData;
  final _ArchiveDart _open;
  final _NextHeaderDart _nextHeader;
  final Pointer<Void> Function(Pointer<Void>)? _pathnameW;
  final Pointer<Void> Function(Pointer<Void>) _pathnameUtf8;
  final _EntrySizeDart _entrySize;
  final _ReadDataDart _readData;
  final _ArchiveDart _free;
  final Pointer<Utf8> Function(Pointer<Void>) _error;

  static final LibArchive? instance = _load();

  static LibArchive? _load() {
    final name = switch (Platform.operatingSystem) {
      'windows' => 'archiveint.dll',
      'macos' => '/usr/lib/libarchive.2.dylib',
      'linux' => 'libarchive.so.13',
      'android' => 'liblanna_archive.so',
      _ => null,
    };
    if (name == null) return null;
    try {
      return LibArchive._(DynamicLibrary.open(name));
    } catch (_) {
      return null;
    }
  }
}

class LibArchiveException implements Exception {
  const LibArchiveException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RarReader {
  RarReader(this.source, {LibArchive? api, this.limits = ReadLimits.standard})
    : _api = api ?? LibArchive.instance! {
    _readCallback = NativeCallable<_ReadCallback>.isolateLocal(
      _onRead,
      exceptionalReturn: -1,
    );
    _seekCallback = NativeCallable<_SeekCallback>.isolateLocal(
      _onSeek,
      exceptionalReturn: -30,
    );
    _skipCallback = NativeCallable<_SkipCallback>.isolateLocal(
      _onSkip,
      exceptionalReturn: 0,
    );
    try {
      _reopen();
      final names = <String>[];
      while (_advance()) {
        names.add(_entryName());
        limits.checkEntries(names.length);
      }
      this.names = names;
    } catch (_) {
      close();
      rethrow;
    }
  }

  final RandomSource source;
  final ReadLimits limits;
  final LibArchive _api;
  late final List<String> names;

  static const _blockSize = 1 << 16;

  late final NativeCallable<_ReadCallback> _readCallback;
  late final NativeCallable<_SeekCallback> _seekCallback;
  late final NativeCallable<_SkipCallback> _skipCallback;
  final Pointer<Uint8> _block = malloc<Uint8>(_blockSize);
  int _offset = 0;

  Pointer<Void> _archive = nullptr;
  final Pointer<Pointer<Void>> _entry = calloc<Pointer<Void>>();
  int _position = -1;
  bool _atEnd = false;

  int _onRead(Pointer<Void> _, Pointer<Void> _, Pointer<Pointer<Void>> out) {
    final n = source.readInto(_block.asTypedList(_blockSize), _offset);
    _offset += n;
    out.value = _block.cast();
    return n;
  }

  int _onSeek(Pointer<Void> _, Pointer<Void> _, int offset, int whence) {
    final base = switch (whence) {
      1 => _offset,
      2 => source.length,
      _ => 0,
    };
    final target = base + offset;
    if (target < 0) return -30;
    _offset = target;
    return target;
  }

  int _onSkip(Pointer<Void> _, Pointer<Void> _, int request) {
    final skipped = request.clamp(0, source.length - _offset);
    _offset += skipped;
    return skipped;
  }

  void _reopen() {
    _release();
    final archive = _api._new();
    if (archive == nullptr) {
      throw const LibArchiveException('libarchive could not allocate memory');
    }
    _archive = archive;
    _api._supportRar(archive);
    _api._supportRar5(archive);
    _offset = 0;
    _api._setRead(archive, _readCallback.nativeFunction.cast());
    _api._setSeek(archive, _seekCallback.nativeFunction.cast());
    _api._setSkip(archive, _skipCallback.nativeFunction.cast());
    _api._setData(archive, nullptr);
    final result = _api._open(archive);
    if (result != _ok && result != _warn) throw _failure();
    _position = -1;
    _atEnd = false;
  }

  bool _advance() {
    if (_atEnd) return false;
    final result = _api._nextHeader(_archive, _entry);
    if (result == _eof) {
      _atEnd = true;
      return false;
    }
    if (result != _ok && result != _warn) throw _failure();
    _position++;
    return true;
  }

  String _entryName() {
    final entry = _entry.value;
    final wide = _api._pathnameW?.call(entry) ?? nullptr;
    if (wide != nullptr) return wide.cast<Utf16>().toDartString();
    final utf8 = _api._pathnameUtf8(entry);
    if (utf8 != nullptr) return utf8.cast<Utf8>().toDartString();
    return '';
  }

  Uint8List read(int index) {
    if (index < 0 || index >= names.length) {
      throw RangeError.index(index, names, 'index');
    }
    if (index <= _position || _atEnd) _reopen();
    while (_position < index) {
      if (!_advance()) {
        throw LibArchiveException('Missing entry ${names[index]}');
      }
    }
    final expected = _api._entrySize(_entry.value);
    limits.checkEntrySize(expected, names[index]);
    final out = BytesBuilder(copy: false);
    const chunk = 1 << 18;
    final buffer = malloc<Uint8>(chunk);
    try {
      while (true) {
        final read = _api._readData(_archive, buffer, chunk);
        if (read < 0) throw _failure();
        if (read == 0) break;
        limits.checkEntrySize(out.length + read, names[index]);
        out.add(Uint8List.fromList(buffer.asTypedList(read)));
      }
    } finally {
      malloc.free(buffer);
    }
    final bytes = out.takeBytes();
    if (expected > 0 && bytes.length != expected) {
      throw LibArchiveException('Entry ${names[index]} is incomplete');
    }
    return bytes;
  }

  LibArchiveException _failure() {
    final message = _api._error(_archive);
    return LibArchiveException(
      message == nullptr ? 'Error de libarchive' : message.toDartString(),
    );
  }

  void _release() {
    if (_archive != nullptr) {
      _api._free(_archive);
      _archive = nullptr;
    }
  }

  void close() {
    _release();
    calloc.free(_entry);
    malloc.free(_block);
    _readCallback.close();
    _seekCallback.close();
    _skipCallback.close();
  }
}
