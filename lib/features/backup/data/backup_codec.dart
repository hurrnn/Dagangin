import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../domain/backup_json.dart';
import '../domain/backup_snapshot.dart';

class BackupCodec {
  static const formatName = 'dagangin-backup';
  static const formatVersion = 1;

  Uint8List encode(BackupSnapshot snapshot) {
    final payload = snapshot.toJson();
    final checksum = sha256
        .convert(utf8.encode(jsonEncode(_canonicalize(payload))))
        .toString();
    return Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'format': formatName,
          'version': formatVersion,
          'checksum': checksum,
          'payload': payload,
        }),
      ),
    );
  }

  BackupSnapshot decode(List<int> bytes) {
    final envelope = BackupJson.object(
      jsonDecode(utf8.decode(bytes)),
      'file cadangan',
    );
    if (envelope['format'] != formatName ||
        envelope['version'] != formatVersion) {
      throw const FormatException('Format cadangan tidak didukung');
    }
    final checksum = BackupJson.string(envelope['checksum'], 'checksum');
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(checksum)) {
      throw const FormatException('Checksum cadangan tidak valid');
    }
    final payload = BackupJson.object(envelope['payload'], 'data');
    final actual = sha256
        .convert(utf8.encode(jsonEncode(_canonicalize(payload))))
        .toString();
    if (actual != checksum) {
      throw const FormatException('File cadangan rusak atau telah berubah');
    }
    return BackupSnapshot.fromJson(payload);
  }
}

Object? _canonicalize(Object? value) {
  if (value is Map<String, dynamic>) {
    final keys = value.keys.toList()..sort();
    return {for (final key in keys) key: _canonicalize(value[key])};
  }
  if (value is List<dynamic>) {
    return value.map(_canonicalize).toList(growable: false);
  }
  return value;
}
