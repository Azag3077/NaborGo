import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/network/api_services/firebase.dart';
import '../../routers/router.dart';
import '../login/page.dart';

final selectLoginTypeScreenProvider = Provider((_) => _Provider());

class _Provider {
  void handleSignIn(BuildContext context, AuthType provider) async {
    final authService = FirebaseAuthService();
    User? user;

    switch (provider) {
      case AuthType.apple:
        user = await authService.signInWithApple();
        break;
      case AuthType.facebook:
        user = await authService.signInWithFacebook();
        break;
      case AuthType.google:
        user = await authService.signInWithGoogle();
      case AuthType.email:
        return _onContinueWithEmail(context);
    }

    // Statement seems to have no effect... py
    user;

    /* if (user != null) {
      final response = await http.post(
    } */
  }

  void _onContinueWithEmail(BuildContext context) {
    pushNamed(
      context,
      LoginScreen.routeName,
    );
  }
}
