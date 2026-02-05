import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

/// Service to persist Apple Sign In credential data
/// Apple only provides name on FIRST sign-in, so we must cache it
class AppleCredentialStorage {
  static const _storage = FlutterSecureStorage();
  static const _keyPrefix = 'apple_credential_';

  /// Save Apple credential data when received (first sign-in)
  static Future<void> saveCredential({
    required String userIdentifier,
    String? givenName,
    String? familyName,
    String? email,
  }) async {
    final data = {
      'givenName': givenName,
      'familyName': familyName,
      'email': email,
      'savedAt': DateTime.now().toIso8601String(),
    };
    
    await _storage.write(
      key: '$_keyPrefix$userIdentifier',
      value: jsonEncode(data),
    );
  }

  /// Retrieve saved Apple credential data
  static Future<Map<String, String?>?> getCredential(String userIdentifier) async {
    final jsonStr = await _storage.read(key: '$_keyPrefix$userIdentifier');
    if (jsonStr == null) return null;
    
    try {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      return {
        'givenName': data['givenName'] as String?,
        'familyName': data['familyName'] as String?,
        'email': data['email'] as String?,
      };
    } catch (e) {
      return null;
    }
  }

  /// Clear saved credential (after successful registration)
  static Future<void> clearCredential(String userIdentifier) async {
    await _storage.delete(key: '$_keyPrefix$userIdentifier');
  }

  /// Clear all Apple credentials
  static Future<void> clearAll() async {
    final allKeys = await _storage.readAll();
    for (final key in allKeys.keys) {
      if (key.startsWith(_keyPrefix)) {
        await _storage.delete(key: key);
      }
    }
  }
}
