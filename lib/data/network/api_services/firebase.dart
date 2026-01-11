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
      return await _authenticateWithFirebase(credential);
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<User?> signInWithFacebook() async {
    final LoginResult result = await FacebookAuth.instance.login();
    if (result.status != LoginStatus.success) return null;
    final AuthCredential credential =
        FacebookAuthProvider.credential(result.accessToken!.tokenString);
    return _authenticateWithFirebase(credential);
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
    return _authenticateWithFirebase(appleCredential);
  }

  Future<User?> _authenticateWithFirebase(AuthCredential credential) async {
    try {
      UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        // Get the email from the error
        final email = e.email;
        if (email == null) rethrow;

        // Fetch sign-in methods for this email
        final signInMethods = await _auth.fetchSignInMethodsForEmail(email);
        
        if (signInMethods.isEmpty) rethrow;

        // Link the accounts
        final existingUser = _auth.currentUser;
        if (existingUser != null && existingUser.email == email) {
          // User is already signed in with a different provider
          // Link the new credential to the existing account
          await existingUser.linkWithCredential(credential);
          return existingUser;
        } else {
          // Need to sign in with the existing provider first
          throw FirebaseAuthException(
            code: 'account-exists-with-different-credential',
            message: 'This email is already registered with ${signInMethods.first}. '
                'Please sign in with that method first.',
          );
        }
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
