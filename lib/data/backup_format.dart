import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show Digest, sha256;
import 'package:cryptography/cryptography.dart';

const backupSizeLimit = 64 * 1024 * 1024;
const _expandedLimit = 160 * 1024 * 1024;
const _magic = 'teacher-journal/2\n';

class BackupTooLarge extends FormatException {
  BackupTooLarge(this.bytes) : super('Backup exceeds the file limit');
  final int bytes;
}

class BackupPasswordRequired extends FormatException {
  const BackupPasswordRequired() : super('Password required');
}

class BackupWrongPassword extends FormatException {
  const BackupWrongPassword() : super('Incorrect password or damaged backup');
}

typedef BackupRows = Map<String, List<Map<String, Object?>>>;

class BackupFormat {
  static final _cipher = AesGcm.with256bits();
  static final _kdf = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );

  static Future<Uint8List> encode(
    BackupRows tables,
    int schema,
    String? password,
  ) => Isolate.run(() => _encode(tables, schema, password));

  static Future<Uint8List> _encode(
    BackupRows tables,
    int schema,
    String? password,
  ) async {
    final json = utf8.encode(
      jsonEncode({
        'schema': schema,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
        'tables': {
          for (final table in tables.entries)
            table.key: [
              for (final row in table.value)
                row.map(
                  (key, value) => MapEntry(
                    key,
                    value is Uint8List ? base64Encode(value) : value,
                  ),
                ),
            ],
        },
      }),
    );
    if (json.length > _expandedLimit) throw BackupTooLarge(json.length);
    final compressed = gzip.encode(json);
    final output = BytesBuilder(copy: false)..add(ascii.encode(_magic));
    if (password == null) {
      output
        ..addByte(0)
        ..add(sha256.convert(compressed).bytes)
        ..add(compressed);
    } else {
      final salt = SecretKeyData.random(length: 16).bytes;
      final key = await _kdf.deriveKeyFromPassword(
        password: password,
        nonce: salt,
      );
      final box = await _cipher.encrypt(
        compressed,
        secretKey: key,
        aad: ascii.encode(_magic),
      );
      output
        ..addByte(1)
        ..add(salt)
        ..add(box.nonce)
        ..add(box.mac.bytes)
        ..add(box.cipherText);
    }
    if (output.length > backupSizeLimit) throw BackupTooLarge(output.length);
    return output.takeBytes();
  }

  static Future<(DateTime, BackupRows)> decode(
    Uint8List bytes,
    String? password,
    Map<String, Map<String, String>> columns,
    int schema,
    Map<int, List<String>> addedTables,
  ) =>
      Isolate.run(() => _decode(bytes, password, columns, schema, addedTables));

  static Future<(DateTime, BackupRows)> _decode(
    Uint8List bytes,
    String? password,
    Map<String, Map<String, String>> columns,
    int schema,
    Map<int, List<String>> addedTables,
  ) async {
    if (bytes.length > backupSizeLimit) throw BackupTooLarge(bytes.length);
    final Map<String, Object?> data;
    final header = ascii.encode(_magic);
    if (bytes.length > header.length &&
        Iterable<int>.generate(
          header.length,
        ).every((i) => bytes[i] == header[i])) {
      var offset = header.length;
      final mode = bytes[offset++];
      final List<int> compressed;
      switch (mode) {
        case 0:
          if (bytes.length <= offset + 32)
            throw const FormatException('Truncated backup');
          final hash = Uint8List.sublistView(bytes, offset, offset + 32);
          compressed = Uint8List.sublistView(bytes, offset + 32);
          if (Digest(hash) != sha256.convert(compressed))
            throw const FormatException('Invalid checksum');
        case 1:
          if (bytes.length <= offset + 44)
            throw const FormatException('Truncated backup');
          if (password == null) throw const BackupPasswordRequired();
          final key = await _kdf.deriveKeyFromPassword(
            password: password,
            nonce: Uint8List.sublistView(bytes, offset, offset + 16),
          );
          try {
            compressed = await _cipher.decrypt(
              SecretBox(
                Uint8List.sublistView(bytes, offset + 44),
                nonce: Uint8List.sublistView(bytes, offset + 16, offset + 28),
                mac: Mac(
                  Uint8List.sublistView(bytes, offset + 28, offset + 44),
                ),
              ),
              secretKey: key,
              aad: header,
            );
          } on SecretBoxAuthenticationError {
            throw const BackupWrongPassword();
          }
        default:
          throw const FormatException('Unknown backup mode');
      }
      final sink = _BoundedBackupSink();
      gzip.decoder
          .startChunkedConversion(sink)
          .addSlice(compressed, 0, compressed.length, true);
      data =
          jsonDecode(utf8.decode(sink.bytes.takeBytes()))
              as Map<String, Object?>;
    } else {
      final envelope = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
      final payload = envelope['payload'] as String;
      if (envelope['format'] != 'teacher-journal/1' ||
          sha256.convert(ascii.encode(payload)).toString() !=
              envelope['checksum']) {
        throw const FormatException('Invalid backup or checksum');
      }
      data =
          jsonDecode(utf8.decode(base64Decode(payload)))
              as Map<String, Object?>;
    }
    final version = data['schema'];
    final missing = version == schema ? const <String>[] : addedTables[version];
    if (missing == null) throw const FormatException('Unsupported schema');
    final tables = data['tables'] as Map<String, Object?>;
    final expected = columns.length - missing.length;
    if (tables.length != expected)
      throw const FormatException('Invalid tables');
    return (
      DateTime.parse(data['createdAt'] as String),
      <String, List<Map<String, Object?>>>{
        for (final table in columns.entries)
          table.key: missing.contains(table.key)
              ? []
              : [
                  for (final row in tables[table.key] as List<Object?>)
                    _readRow(
                      version is int && version < 6 && table.key == 'grades'
                          ? {
                              'work_type_id': null,
                              ...row as Map<String, Object?>,
                            }
                          : row as Map<String, Object?>,
                      table.value,
                    ),
                ],
      },
    );
  }

  static Map<String, Object?> _readRow(
    Map<String, Object?> row,
    Map<String, String> columns,
  ) {
    if (row.length != columns.length || !columns.keys.every(row.containsKey)) {
      throw const FormatException('Invalid column');
    }
    return {
      for (final key in columns.keys)
        key: switch ((columns[key], row[key])) {
          (_, null) => null,
          ('INTEGER', final int value) => value,
          ('TEXT', final String value) => value,
          ('BLOB', final String value) => base64Decode(value),
          _ => throw const FormatException('Invalid column type'),
        },
    };
  }
}

class _BoundedBackupSink extends ByteConversionSink {
  final bytes = BytesBuilder(copy: false);

  @override
  void add(List<int> chunk) {
    if (bytes.length + chunk.length > _expandedLimit) {
      throw const FormatException('Expanded backup exceeds limit');
    }
    bytes.add(chunk);
  }

  @override
  void close() {}
}
