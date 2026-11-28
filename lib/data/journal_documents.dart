import 'package:flutter/services.dart';

class JournalDocuments {
  const JournalDocuments();
  static const _channel = MethodChannel('teacher_journal/documents');

  Future<Uint8List?> open({String type = '*/*'}) =>
      _channel.invokeMethod<Uint8List>('open', {'type': type});

  Future<bool> save(String name, String type, Uint8List bytes) async =>
      await _channel.invokeMethod<bool>('save', {
        'name': name,
        'type': type,
        'bytes': bytes,
      }) ??
      false;
}
