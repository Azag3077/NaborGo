import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

Future<AuthResult> authenticate() async {
  final LocalAuthentication auth = LocalAuthentication();

  if (!await auth.canCheckBiometrics) {
    return AuthResult.canNotCheckBiometrics;
  }

  if (!await auth.isDeviceSupported()) {
    return AuthResult.deviceNotSupported;
  }

  final availableBiometrics = await auth.getAvailableBiometrics();

  if (availableBiometrics.isEmpty) {
    return AuthResult.noBiometricsAvailable;
  }

  try {
    const reason = 'Please authenticate to show account balance';
    const options = AuthenticationOptions(
      biometricOnly: true,
      stickyAuth: true,
    );
    final didAuthenticate = await auth.authenticate(
      localizedReason: reason,
      options: options,
    );
    return didAuthenticate ? AuthResult.success : AuthResult.canceled;
  } on PlatformException catch (e) {
    log('[PlatformException]: Failed to authenticate. $e');
    return AuthResult.failed;
  } catch (e) {
    log('[UnknownException]: Failed to authenticate. $e');
    return AuthResult.failed;
  }
}

enum AuthResult {
  canNotCheckBiometrics,
  deviceNotSupported,
  noBiometricsAvailable,
  success,
  canceled,
  failed,
}
