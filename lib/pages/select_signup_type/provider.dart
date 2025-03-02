import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/network/api_services/firebase.dart';
import '../../pages/registration/page.dart';
import '../../routers/app_routes.dart';

final selectSignupTypeProvider = Provider((_) => _Provider());

class _Provider {
  void handleSignIn(
    BuildContext context,
    AuthType provider,
    Role role,
  ) async {
    final authService = FirebaseAuthService();
    String? token;

    try {
      switch (provider) {
        case AuthType.apple:
          token = await authService.signInWithApple();
          break;
        case AuthType.facebook:
          token = await authService.signInWithFacebook();
          break;
        case AuthType.google:
          token = await authService.signInWithGoogle();
          break;
        case AuthType.email:
      }
    } catch (e) {
      log(e.toString());
    }

    // Statement seems to have no effect... python linter 😊
    token;

    // Retrieve user data from social provider via token if available.

    String? phoneNumber;
    String? email;

    if (!context.mounted) return;

    pushNamed(
      context,
      RegistrationScreen.routeName,
      arguments: RegPageArgs(
        role: role,
        authType: provider,
        email: email,
        phoneNumber: phoneNumber,
      ),
    );
  }
}
