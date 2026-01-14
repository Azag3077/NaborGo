import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

export 'package:firebase_auth/firebase_auth.dart';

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

  Future<User?> signInWithApple() async {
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
    return _authenticateWithFirebase(appleCredential, 'Apple');
  }

  Future<User?> _authenticateWithFirebase(AuthCredential credential, String currentProvider) async {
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
        final alternatives = allProviders.where((p) => p != currentProvider).toList();
        final providerList = alternatives.join(' or ');
        
        throw FirebaseAuthException(
          code: 'account-exists-with-different-credential',
          message: 'This email is already registered. Sign in to it with $providerList.',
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
