import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/network/constants.dart';
import '../../data/network/dio_client.dart';
import 'auth_redirect.dart';

/// Centralized auth/logout manager used by UI and non-UI code.
class AuthManager {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  /// Clear tokens and stored user data from secure storage and in-memory.
  /// This intentionally mirrors the previous behavior in `UserApiService.logout`.
  static Future<void> clearLocalAuth() async {
    try {
      // Clear in-memory tokens
      DioClient.tokens = null;

      // Clear known token keys
      await DioClient().clearToken();

      // Clear user payload and id (mirrors previous updateUser({}) usage)
      await DioClient.updateUser({});
      await DioClient.updateUserId('');

      // Optionally clear onboarding/biometric flags
      await _secureStorage.delete(key: isOnBoardedKey);
      await _secureStorage.delete(key: biometricEnabledKey);
    } catch (_) {
      // Swallow errors; best-effort cleanup
    }
  }

  /// Perform local clear and trigger app-level redirect handler.
  static Future<void> logoutAndRedirect() async {
    await clearLocalAuth();
    // Notify UI to navigate to login / perform provider cleanup.
    AuthRedirect.trigger();
  }
}
