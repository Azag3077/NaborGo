import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/network/constants.dart';
import '../../data/network/dio_client.dart';
import 'auth_redirect.dart';

/// Centralized auth/logout manager used by UI and non-UI code.
class AuthManager {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  /// Clear in-memory state but preserve tokens, user data, and biometric settings
  /// in storage for biometric re-login.
  static Future<void> clearLocalAuth() async {
    try {
      // Clear in-memory tokens (but keep them in storage for biometric login)
      DioClient.tokens = null;

      // Note: We keep tokens in storage for biometric re-login
      // Note: We keep user data in storage so loginWithTokens can return cached user
      // Note: We keep biometricEnabledKey so biometric setting persists
      // Only clear onboarding flag
      await _secureStorage.delete(key: isOnBoardedKey);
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
