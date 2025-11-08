import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DocumentApprovalSeenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _keyPrefix = 'seen_document_approved_';

  static Future<bool> hasSeen(String userId) async {
    final key = '$_keyPrefix$userId';
    final value = await _storage.read(key: key);
    return value == 'true';
  }

  static Future<void> markSeen(String userId) async {
    final key = '$_keyPrefix$userId';
    await _storage.write(key: key, value: 'true');
  }
}
