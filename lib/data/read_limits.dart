// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io' as io;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';
import 'package:xml/xml_events.dart'
    show XmlEndElementEvent, XmlStartElementEvent, parseEvents;

final class ReadLimits {
  const ReadLimits({
    this.entries = 20000,
    this.entryBytes = 256 * 1024 * 1024,
    this.totalBytes = 2 * 1024 * 1024 * 1024,
    this.nesting = 256,
    this.imagePixels = 8192 * 8192,
    this.fileBytes = 512 * 1024 * 1024,
  });

  static const standard = ReadLimits();

  final int entries;
  final int entryBytes;
  final int totalBytes;
  final int nesting;
  final int imagePixels;
  final int fileBytes;

  void checkEntries(int count) {
    if (count > entries) {
      throw InputLimitException('The archive has more than $entries entries');
    }
  }

  void checkEntrySize(int bytes, String name) {
    if (bytes > entryBytes) throw _tooLarge(name, entryBytes);
  }

  void checkTotal(int bytes) {
    if (bytes > totalBytes) {
      throw InputLimitException(
        'The book is larger than ${_megabytes(totalBytes)} uncompressed',
      );
    }
  }

  void checkNesting(int depth) {
    if (depth > nesting) {
      throw InputLimitException('Content nested more than $nesting levels');
    }
  }

  void checkFileSize(int bytes) {
    if (bytes > fileBytes) {
      throw InputLimitException(
        'The file is larger than ${_megabytes(fileBytes)}',
      );
    }
  }

  bool fitsImage(int width, int height) =>
      width > 0 && height > 0 && width * height <= imagePixels;

  static String _megabytes(int bytes) => '${bytes ~/ (1024 * 1024)} MB';
}

class InputLimitException extends FormatException {
  const InputLimitException(super.message);
}

Archive decodeZip(
  InputStream input, {
  ReadLimits limits = ReadLimits.standard,
}) {
  final directory = ZipDirectory()..read(input);
  limits.checkEntries(directory.fileHeaders.length);
  final archive = Archive();
  for (final header in directory.fileHeaders) {
    final file = header.file;
    if (file == null || archive.find(file.filename) != null) continue;
    final name = file.filename;
    archive.add(
      name.endsWith('/') || name.endsWith('\\')
          ? ArchiveFile.directory(name)
          : (ArchiveFile.file(name, file.uncompressedSize, file)
              ..compression = file.compressionMethod),
    );
  }
  return archive;
}

Uint8List readEntry(
  ArchiveFile file, {
  ReadLimits limits = ReadLimits.standard,
}) {
  limits.checkEntrySize(file.size, file.name);
  final content = file.rawContent;
  if (content is ZipFile &&
      content.compressionMethod == CompressionType.deflate) {
    return inflate(
      content.getStream(decompress: false),
      limits.entryBytes,
      name: file.name,
      raw: true,
    );
  }
  final output = _BoundedOutput(limits.entryBytes, file.name);
  file.decompress(output);
  return Uint8List.fromList(output.getBytes());
}

Uint8List inflate(
  InputStream input,
  int limit, {
  required String name,
  bool raw = false,
}) {
  final sink = _BoundedSink(limit, name);
  final decoder = io.ZLibDecoder(raw: raw).startChunkedConversion(sink);
  final start = input.position;
  try {
    while (!input.isEOS) {
      final chunk = input.readBytes(math.min(_inflateChunk, input.length));
      decoder.add(chunk.toUint8List());
    }
    decoder.close();
  } finally {
    input.setPosition(start);
  }
  return sink.takeBytes();
}

const _inflateChunk = 64 * 1024;

XmlDocument parseXml(String source, {ReadLimits limits = ReadLimits.standard}) {
  var depth = 0;
  for (final event in parseEvents(source)) {
    if (event is XmlStartElementEvent && !event.isSelfClosing) {
      limits.checkNesting(++depth);
    } else if (event is XmlEndElementEvent) {
      depth--;
    }
  }
  return XmlDocument.parse(source);
}

InputLimitException _tooLarge(String name, int limit) =>
    InputLimitException('$name is larger than ${ReadLimits._megabytes(limit)}');

class _BoundedSink implements Sink<List<int>> {
  _BoundedSink(this.limit, this.name);

  final int limit;
  final String name;
  final BytesBuilder _bytes = BytesBuilder();

  @override
  void add(List<int> chunk) {
    if (_bytes.length + chunk.length > limit) throw _tooLarge(name, limit);
    _bytes.add(chunk);
  }

  @override
  void close() {}

  Uint8List takeBytes() => _bytes.takeBytes();
}

class _BoundedOutput extends OutputMemoryStream {
  _BoundedOutput(this.limit, this.name);

  final int limit;
  final String name;

  void _reserve(int count) {
    if (length + count > limit) throw _tooLarge(name, limit);
  }

  @override
  void writeByte(int value) {
    _reserve(1);
    super.writeByte(value);
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    _reserve(length ?? bytes.length);
    super.writeBytes(bytes, length: length);
  }

  @override
  void writeStream(InputStream stream) {
    _reserve(stream.length);
    super.writeStream(stream);
  }

  @override
  void writeBackReference(int distance, int count) {
    _reserve(count);
    super.writeBackReference(distance, count);
  }
}
