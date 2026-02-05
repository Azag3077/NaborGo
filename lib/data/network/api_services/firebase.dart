import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../services/apple_credential_storage.dart';

export 'package:firebase_auth/firebase_auth.dart';

/// Holds both Firebase User and Apple-specific credential data
class AppleSignInResult {
  final User? user;
  final String? givenName;
  final String? familyName;
  final String? email;

  AppleSignInResult({
    required this.user,
    this.givenName,
    this.familyName,
    this.email,
  });
}

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      return await _authenticateWithFirebase(credential, 'Google');
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<User?> signInWithFacebook() async {
    final LoginResult result = await FacebookAuth.instance.login();
    if (result.status != LoginStatus.success) return null;
    final AuthCredential credential =
        FacebookAuthProvider.credential(result.accessToken!.tokenString);
    return _authenticateWithFirebase(credential, 'Facebook');
  }

  Future<AppleSignInResult> signInWithApple() async {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName
      ],
    );
    final AuthCredential appleCredential =
        OAuthProvider('apple.com').credential(
      idToken: credential.identityToken,
      accessToken: credential.authorizationCode,
    );
    final user = await _authenticateWithFirebase(appleCredential, 'Apple');

    // CRITICAL: Save Apple credential data immediately
    // Apple only provides name on FIRST sign-in, we must cache it
    if (user != null && (credential.givenName != null || credential.familyName != null)) {
      await AppleCredentialStorage.saveCredential(
        userIdentifier: user.uid,
        givenName: credential.givenName,
        familyName: credential.familyName,
        email: credential.email ?? user.email,
      );
    }

    // Try to retrieve saved credential if current one is null
    String? givenName = credential.givenName;
    String? familyName = credential.familyName;
    String? email = credential.email ?? user?.email;

    if (user != null && (givenName == null || familyName == null)) {
      final savedCredential = await AppleCredentialStorage.getCredential(user.uid);
      if (savedCredential != null) {
        givenName ??= savedCredential['givenName'];
        familyName ??= savedCredential['familyName'];
        email ??= savedCredential['email'];
      }
    }

    // Return Apple-specific info from the credential
    return AppleSignInResult(
      user: user,
      givenName: givenName,
      familyName: familyName,
      email: email,
    );
  }

  Future<User?> _authenticateWithFirebase(
      AuthCredential credential, String currentProvider) async {
    try {
      UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        // User is trying to sign in with a different provider than they originally used
        // Build list of alternative providers excluding the one they just tried
        final allProviders = Platform.isAndroid
            ? ['Google', 'Facebook']
            : ['Google', 'Facebook', 'Apple'];
        final alternatives =
            allProviders.where((p) => p != currentProvider).toList();
        final providerList = alternatives.join(' or ');

        throw FirebaseAuthException(
          code: 'account-exists-with-different-credential',
          message:
              'This email is already registered. Sign in to it with $providerList.',
        );
      }
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await GoogleSignIn().signOut();
    await FacebookAuth.instance.logOut();
  }
}
