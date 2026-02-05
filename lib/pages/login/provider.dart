import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/signing_dialog.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/string.dart';
import '../../core/services/authenticator.dart';
import '../../data/enums.dart';
import '../../data/models/user.dart';
import '../../data/network/api_services/auth.dart';
import '../../data/network/api_services/firebase.dart';
import '../../data/network/api_services/user.dart';
import '../../routers/app_routes.dart';
// signing dialog uses epicBlue via the shared component
import '../../utils/providers.dart';
import '../../main.dart';
import '../../utils/snack_bar.dart';
import '../reset_password/page.dart';
import '../select_user_type/screen.dart';
import 'components/bottom_sheets.dart';

// Provider to store pending Firebase signup info when user tries to login but account doesn't exist
class _PendingFirebaseSignup {
  final User firebaseUser;
  final AuthType authProvider;

  _PendingFirebaseSignup(
      {required this.firebaseUser, required this.authProvider});
}

final pendingFirebaseSignupProvider =
    StateProvider<_PendingFirebaseSignup?>((ref) => null);

class _State {
  _State({
    this.isValidated = false,
    this.passwordObscureText = true,
    this.disableActionButton = true,
    this.showBioSignInButton = false,
    this.isLoading = false,
    this.appleIsLoading = false,
    this.facebookIsLoading = false,
    this.googleIsLoading = false,
  });

  final bool isValidated;
  final bool passwordObscureText;
  final bool disableActionButton;
  final bool showBioSignInButton;
  final bool isLoading;

  final bool appleIsLoading;
  final bool facebookIsLoading;
  final bool googleIsLoading;

  _State copyWith({
    bool? isValidated,
    bool? passwordObscureText,
    bool? disableActionButton,
    bool? showBioSignInButton,
    bool? isLoading,
    bool? appleIsLoading,
    bool? facebookIsLoading,
    bool? googleIsLoading,
  }) {
    return _State(
      isValidated: isValidated ?? this.isValidated,
      passwordObscureText: passwordObscureText ?? this.passwordObscureText,
      disableActionButton: disableActionButton ?? this.disableActionButton,
      showBioSignInButton: showBioSignInButton ?? this.showBioSignInButton,
      isLoading: isLoading ?? this.isLoading,
      appleIsLoading: appleIsLoading ?? this.appleIsLoading,
      facebookIsLoading: facebookIsLoading ?? this.facebookIsLoading,
      googleIsLoading: googleIsLoading ?? this.googleIsLoading,
    );
  }
}

final loginNotifierProvider = StateNotifierProvider<LoginStateNotifier, _State>(
    (ref) => LoginStateNotifier(ref));

class LoginStateNotifier extends StateNotifier<_State> {
  LoginStateNotifier(this._ref) : super(_State());

  final Ref _ref;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final passwordController = TextEditingController();
  bool _isInitialized = false;

  final _auth = AuthApiService();

  // Store Firebase user and provider temporarily for signup flow
  User? _pendingFirebaseUser;
  AuthType? _pendingAuthProvider;

  @override
  void dispose() {
    nameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> initState(BuildContext context) async {
    if (!_isInitialized) {
      nameController.addListener(_textEditingListener);
      passwordController.addListener(_textEditingListener);
      _isInitialized = true;
    }

    final biometricEnabled = await _auth.biometricEnabled;
    final hasSavedCredentials = await _auth.hasSavedCredentials;

    debugPrint(
        '[Biometric] biometricEnabled: $biometricEnabled, hasSavedCredentials: $hasSavedCredentials');

    final showBioSignInButton = biometricEnabled && hasSavedCredentials;
    state = state.copyWith(showBioSignInButton: showBioSignInButton);

    debugPrint('[Biometric] showBioSignInButton: $showBioSignInButton');

    await Future.delayed(const Duration(milliseconds: 600));
    if (!context.mounted) return;

    shouldShowLocalAuthBottomSheet(context);
  }

  Future<void> shouldShowLocalAuthBottomSheet(BuildContext context) async {
    if (!context.mounted || !state.showBioSignInButton) return;
    showLocalAuthBottomSheet(context);
  }

  Future<void> showLocalAuthBottomSheet(BuildContext context) async {
    if (await authenticate() != AuthResult.success) return;
    if (!context.mounted) return;

    // Get saved credentials
    final credentials = await _auth.getSavedCredentials();
    if (credentials == null) {
      return showSnackBar(
        'Session expired. Please login again.',
        SnackBarType.error,
      );
    }

    // Login with saved credentials
    state = state.copyWith(isLoading: true);
    final response = await AuthApiService.loginWithCredentials(
      username: credentials['username']!,
      password: credentials['password']!,
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    if (response.hasData) {
      return await _handleSuccess(context, response.data!);
    }
  }

  void _textEditingListener() {
    final value =
        nameController.text.isEmpty || passwordController.text.isEmpty;

    state = state.copyWith(disableActionButton: value);
  }

  void toggleObscureText() =>
      state = state.copyWith(passwordObscureText: !state.passwordObscureText);

  void _showBiometricsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      elevation: 0,
      clipBehavior: Clip.hardEdge,
      builder: (bottomSheetContext) {
        return BiometricsBottomSheet(
          onLater: () => _onLater(bottomSheetContext, context),
          onEnable: () => _onEnable(bottomSheetContext, context),
        );
      },
    );
  }

  // Signing dialog is provided by shared component `showSigningDialog`.

  Future<void> _onLater(
      BuildContext bottomSheetContext, BuildContext parentContext) async {
    // Close the bottom sheet first
    pop(bottomSheetContext);

    // User chose to skip biometric - update backend to false
    debugPrint('[Biometric] User skipped biometric setup');
    final response = await UserApiService.updateBiometricSetting(false);
    if (response.hasError) {
      debugPrint(
          '[Biometric] Failed to update backend (skip): ${response.error?.message}');
    } else {
      debugPrint('[Biometric] Backend updated to disabled (user skipped)');
    }

    if (!parentContext.mounted) return;
    _gotoHomePage(parentContext);
  }

  void _gotoHomePage(BuildContext context) {
    _isInitialized = false;
    state = _State();
    nameController.clear();
    passwordController.clear();
    pushNamedAndRemoveUntil(context, AppRoutes.navigation.routeName);
  }

  Future<void> _onEnable(
      BuildContext bottomSheetContext, BuildContext parentContext) async {
    pop(bottomSheetContext);
    final result = await authenticate();

    // On success, enable biometric and redirect immediately
    if (result == AuthResult.success) {
      // Store the login credentials for biometric re-login
      await _auth.enableBiometric(
        nameController.text.trim(),
        passwordController.text.trim(),
      );

      // Update backend
      debugPrint('[Biometric] Updating backend setting to enabled');
      final response = await UserApiService.updateBiometricSetting(true);
      if (response.hasError) {
        debugPrint(
            '[Biometric] Failed to update backend: ${response.error?.message}');
      } else {
        debugPrint('[Biometric] Successfully updated backend');
      }

      if (!parentContext.mounted) return;
      _gotoHomePage(parentContext);
      return;
    }

    // For errors, show helpful modal
    late final String message;
    String pryActionButtonText = 'Try again';
    String? secActionButtonText = 'Skip for now';
    Function(BuildContext, BuildContext) pryActionButtonCallback = _onEnable;
    Function(BuildContext, BuildContext) secActionButtonCallback = _onLater;

    switch (result) {
      case AuthResult.canNotCheckBiometrics:
        message =
            'Unable to check biometrics right now. Please try again or skip for now.';
      case AuthResult.deviceNotSupported:
        message = 'Your device doesn\'t support biometric authentication.';
        pryActionButtonText = 'Continue';
        pryActionButtonCallback = _onLater; // Update backend to disabled
        secActionButtonText = null;
      case AuthResult.noBiometricsAvailable:
        message =
            'No biometrics found on your device. Set up fingerprint or face recognition in your device settings first.';
      case AuthResult.canceled:
        message =
            'You canceled biometric setup. You can enable it later in account settings.';
        pryActionButtonText = 'Try again';
      case AuthResult.failed:
        message =
            'Something went wrong while setting up biometrics. Please try again.';
      case AuthResult.success:
        // Already handled above
        return;
    }

    if (!parentContext.mounted) return;

    return showModalBottomSheet(
      context: parentContext,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (errorSheetContext) {
        return PopScope(
          canPop: false,
          child: Container(
            padding: EdgeInsets.fromLTRB(24.0.w, 28.0.h, 24.0.w, 24.0.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.0.r)),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Icon
                  Container(
                    width: 64.0.w,
                    height: 64.0.w,
                    decoration: BoxDecoration(
                      color: result == AuthResult.success
                          ? Colors.green.withValues(alpha: 0.1)
                          : result == AuthResult.failed ||
                                  result == AuthResult.deviceNotSupported
                              ? Colors.red.withValues(alpha: 0.1)
                              : Colors.orange.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      result == AuthResult.success
                          ? Icons.check_circle_outline
                          : result == AuthResult.failed ||
                                  result == AuthResult.deviceNotSupported
                              ? Icons.error_outline
                              : Icons.info_outline,
                      color: result == AuthResult.success
                          ? Colors.green.shade600
                          : result == AuthResult.failed ||
                                  result == AuthResult.deviceNotSupported
                              ? Colors.red.shade600
                              : Colors.orange.shade600,
                      size: 32.0.sp,
                    ),
                  ),

                  SizedBox(height: 20.0.h),

                  // Title
                  Text(
                    result.name.title,
                    style: TextStyle(
                      fontSize: 20.0.spMin,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade900,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 8.0.h),

                  // Message
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 14.0.spMin,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 24.0.h),

                  // Buttons
                  Column(
                    children: <Widget>[
                      SizedBox(
                        width: double.infinity,
                        height: 48.0.h,
                        child: ElevatedButton(
                          onPressed: () => pryActionButtonCallback.call(
                              errorSheetContext, parentContext),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: epicBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0.r),
                            ),
                          ),
                          child: Text(
                            pryActionButtonText,
                            style: TextStyle(
                              fontSize: 15.0.spMin,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (secActionButtonText != null) ...[
                        SizedBox(height: 10.0.h),
                        SizedBox(
                          width: double.infinity,
                          height: 48.0.h,
                          child: OutlinedButton(
                            onPressed: () => secActionButtonCallback.call(
                                errorSheetContext, parentContext),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.grey.shade700,
                              side: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0.r),
                              ),
                            ),
                            child: Text(
                              secActionButtonText,
                              style: TextStyle(
                                fontSize: 15.0.spMin,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> onLogin(BuildContext context) async {
    state = state.copyWith(isValidated: true);

    if (!formKey.currentState!.validate()) {
      HapticFeedback.vibrate();
      return;
    }

    state = state.copyWith(isLoading: true);
    _handleLogin(context);
  }

  Future<void> loginWithFirebase(BuildContext context, String token) async {
    final response = await AuthApiService.loginWithFirebase(token);

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.hasError) {
      final errorMessage = response.error!.message.toLowerCase();
      final errorType = response.error!.errorType?.toLowerCase();

      // Check if it's a "account not found" error from backend (ErrorType.Client)
      if (errorType == 'needsfurtheraction' &&
          (errorMessage.contains('google account not found') ||
              errorMessage.contains('facebook account not found') ||
              errorMessage.contains('apple account not found'))) {
        // Store pending Firebase signup info so we can skip the create account screen
        if (_pendingFirebaseUser != null && _pendingAuthProvider != null) {
          _ref.read(pendingFirebaseSignupProvider.notifier).state =
              _PendingFirebaseSignup(
            firebaseUser: _pendingFirebaseUser!,
            authProvider: _pendingAuthProvider!,
          );
        }
        // User doesn't have an account, redirect to registration
        return onSignUp(context, false);
      }

      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    if (response.hasData) return await _handleSuccess(context, response.data!);
  }

  Future<void> _handleLogin(BuildContext context) async {
    final response = await AuthApiService.loginWithCredentials(
      username: nameController.text.trim(),
      password: passwordController.text.trim(),
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    if (response.hasData) {
      return await _handleSuccess(context, response.data!);
    }
  }

  Future<void> _handleSuccess(BuildContext context, UserProfile user) async {
    _ref.read(userProfileProvider.notifier).state = user;

    // Check if biometric was already enabled (tokens are now saved)
    final biometricAlreadyEnabled = await _auth.biometricEnabled;

    if (!context.mounted) return;

    if (biometricAlreadyEnabled) {
      // User already enrolled biometrics before, just go home
      _gotoHomePage(context);
    } else {
      // First time login or biometric not set up, offer enrollment
      _showBiometricsBottomSheet(context);
    }
  }

  void onSignUp(BuildContext context, bool signingInAsGuest) =>
      pushNamed(context, SelectUserTypeScreen.routeName,
          arguments: signingInAsGuest);

  void handleSignIn(BuildContext context, AuthType provider) async {
    final authService = FirebaseAuthService();
    User? user;
    await authService.signOut();
    bool dialogShown = false;
    try {
      switch (provider) {
        case AuthType.apple:
          state = state.copyWith(appleIsLoading: true);
          // show blocking progress dialog so user sees clear feedback
          showSigningDialog(navigatorKey.currentContext!, provider);
          dialogShown = true;
          final appleResult = await authService.signInWithApple();
          user = appleResult.user;
          state = state.copyWith(appleIsLoading: false);
          break;

        case AuthType.facebook:
          state = state.copyWith(facebookIsLoading: true);
          // show blocking progress dialog so user sees clear feedback
          showSigningDialog(navigatorKey.currentContext!, provider);
          dialogShown = true;
          user = await authService.signInWithFacebook();
          state = state.copyWith(facebookIsLoading: false);
          break;

        case AuthType.google:
          state = state.copyWith(googleIsLoading: true);
          // show blocking progress dialog so user sees clear feedback

          showSigningDialog(navigatorKey.currentContext!, provider);
          dialogShown = true;

          user = await authService.signInWithGoogle();
          state = state.copyWith(googleIsLoading: false);
          break;

        case AuthType.email:
          //   return _onContinueWithEmail(context);
          break;
      }
    } catch (e) {
      debugPrint('[${provider.name} Sign-In] Error: $e');

      // Check if it's a Firebase auth exception with a specific message
      if (e is FirebaseAuthException &&
          e.code == 'account-exists-with-different-credential') {
        showSnackBar(
          e.message!,
          SnackBarType.error,
        );
      } else {
        showSnackBar(
          'Unable to login with ${provider.name} at the moment.',
          SnackBarType.error,
        );
      }

      state = state.copyWith(
        googleIsLoading: false,
        appleIsLoading: false,
        facebookIsLoading: false,
      );
      return;
    } finally {
      // Dismiss the blocking dialog if it was shown and ensure loading flags cleared
      try {
        if (dialogShown) {
          // Dismiss using the global navigatorKey to avoid using the
          // passed BuildContext across async gaps (avoids analyzer warning).
          navigatorKey.currentState?.pop();
        }
      } catch (_) {}

      state = state.copyWith(
        googleIsLoading: false,
        appleIsLoading: false,
        facebookIsLoading: false,
      );
    }

    if (user == null) {
      // User cancelled or dismissed the provider flow (e.g. closed the
      // account picker). Do not show an error in this case — simply stop
      // the flow silently so the user can try again.
      return;
    }

    final token = await user.getIdToken();
    if (!context.mounted) return;

    final notifier = _ref.read(loginNotifierProvider.notifier);
    // Store the Firebase user and provider in case we need it for signup
    notifier._pendingFirebaseUser = user;
    notifier._pendingAuthProvider = provider;
    notifier.loginWithFirebase(context, token!);
  }

  void onForgotPassword(BuildContext context) =>
      pushNamed(context, ResetPasswordScreen.routeName);
}
