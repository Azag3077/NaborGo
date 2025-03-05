import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../core/extensions/string.dart';
import '../../core/services/authenticator.dart';
import '../../data/models/user.dart';
import '../../data/network/api_services/auth.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/toast.dart';
import '../reset_password/page.dart';
import '../select_user_type/screen.dart';
import 'components/bottom_sheets.dart';

class _State {
  _State({
    this.isValidated = false,
    this.passwordObscureText = true,
    this.disableActionButton = true,
    this.showBioSigninButton = false,
    this.isLoading = false,
  });

  final bool isValidated;
  final bool passwordObscureText;
  final bool disableActionButton;
  final bool showBioSigninButton;
  final bool isLoading;

  _State copyWith({
    bool? isValidated,
    bool? passwordObscureText,
    bool? disableActionButton,
    bool? showBioSigninButton,
    bool? isLoading,
  }) {
    return _State(
      isValidated: isValidated ?? this.isValidated,
      passwordObscureText: passwordObscureText ?? this.passwordObscureText,
      disableActionButton: disableActionButton ?? this.disableActionButton,
      showBioSigninButton: showBioSigninButton ?? this.showBioSigninButton,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class LoginStateNotifier extends StateNotifier<_State> {
  LoginStateNotifier(this._ref) : super(_State());

  final Ref _ref;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final passwordController = TextEditingController();
  bool _isInitialized = false;

  final _auth = AuthApiService();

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

    final showBioSigninButton = _auth.hasTokens && await _auth.biometricEnabled;
    state = state.copyWith(showBioSigninButton: showBioSigninButton);

    await Future.delayed(const Duration(milliseconds: 600));
    if (!context.mounted) return;

    shouldShowLocalAuthBottomSheet(context);
  }

  Future<void> shouldShowLocalAuthBottomSheet(BuildContext context) async {
    if (!context.mounted || !state.showBioSigninButton) return;
    showLocalAuthBottomSheet(context);
  }

  Future<void> showLocalAuthBottomSheet(BuildContext context) async {
    if (await authenticate() != AuthResult.success && context.mounted) return;

    state = state.copyWith(isLoading: true);
    final response = await AuthApiService.loginWithTokens();

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.hasError) {
      return showToast(response.error!.message);
    }

    if (response.hasData) {
      return _handleSuccess(context, response.data!);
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
      builder: (_) {
        return BiometricsBottomSheet(
          onLater: () => _onLater(context),
          onEnable: () => _onEnable(context),
        );
      },
    );
  }

  void _onLater(BuildContext context) => _gotoHomePage(context);

  void _gotoHomePage(BuildContext context) {
    _isInitialized = false;
    state = _State();
    nameController.clear();
    passwordController.clear();
    pushNamedAndRemoveUntil(context, AppRoutes.navigation.routeName);
  }

  Future<void> _onEnable(BuildContext context) async {
    pop(context);
    final result = await authenticate();

    late final String message;
    String pryActionButtonText = 'Retry now';
    String? secActionButtonText = 'Proceed to Dashboard';
    Function(BuildContext) pryActionButtonCallback = _onEnable;
    Function(BuildContext) secActionButtonCallback = _gotoHomePage;

    switch (result) {
      case AuthResult.canNotCheckBiometrics:
        message = 'Can not check biometric at '
            'the moment, please try again later.';
      case AuthResult.deviceNotSupported:
        message = 'This device does not support biometric';
        pryActionButtonText = 'Proceed to Dashboard';
        pryActionButtonCallback = _gotoHomePage;
        secActionButtonText = null;
      case AuthResult.noBiometricsAvailable:
        message = "We couldn't find any biometrics available "
            'on this. You can proceed to login or try again';
      case AuthResult.success:
        message = 'The enrollment was successful. Login faster '
            'the next time you sign-in using your biometric.';
        pryActionButtonText = 'Proceed to Dashboard';
        pryActionButtonCallback = _gotoHomePage;
        secActionButtonText = null;
        await _auth.enableBiometric();
      case AuthResult.canceled:
        message = 'You canceled the enrollment process. '
            'Would you still like to enable biometric?';
        pryActionButtonText = 'Yes, re-enroll';
      case AuthResult.failed:
        message = 'An unexpected error occurred. '
            "We could try again when you're ready.";
    }

    if (!context.mounted) return;

    return showDialog(
      context: context,
      builder: (_) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            title: Text(result.name.title),
            content: Text(message),
            actions: <Widget>[
              CustomFilledButton(
                text: pryActionButtonText,
                onPressed: () => pryActionButtonCallback.call(context),
              ),
              if (secActionButtonText != null) ...[
                SizedBox(height: 10.0.h),
                CustomOutlinedButton(
                  text: secActionButtonText,
                  onPressed: () => secActionButtonCallback.call(context),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> onLogin(BuildContext context) async {
    state = state.copyWith(isValidated: true);

    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }

    state = state.copyWith(isLoading: true);
    _handleLogin(context);
  }

  Future<void> loginWithFirebase(BuildContext context, String token) async {
    final response = await AuthApiService.loginWithFirebase(token);

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.hasError) return showToast(response.error!.message);

    if (response.hasData) return _handleSuccess(context, response.data!);
  }

  Future<void> _handleLogin(BuildContext context) async {
    final response = await AuthApiService.loginWithCredentials(
      username: nameController.text.trim(),
      password: passwordController.text.trim(),
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.hasError) {
      return showToast(response.error!.message);
    }

    if (response.hasData) {
      return _handleSuccess(context, response.data!);
    }
  }

  void _handleSuccess(BuildContext context, UserProfile user) {
    _ref.read(userProfileProvider.notifier).state = user;

    if (state.showBioSigninButton) {
      _gotoHomePage(context);
    } else {
      _showBiometricsBottomSheet(context);
    }
  }

  void onSignIn(BuildContext context) =>
      popUntil(context, SelectUserTypeScreen.routeName);

  void onForgotPassword(BuildContext context) =>
      pushNamed(context, ResetPasswordScreen.routeName);
}

final loginNotifierProvider = StateNotifierProvider<LoginStateNotifier, _State>(
    (ref) => LoginStateNotifier(ref));
