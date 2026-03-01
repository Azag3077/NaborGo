import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../constants/asset_path.dart';
import '../../../data/enums.dart';
import '../../../data/network/api_services/verification_codes.dart';
import '../../../routers/router.dart';
import '../../../main.dart';
import '../../../utils/validators.dart';
import '../../../utils/snack_bar.dart';
import 'customer.dart';

class _State {
  const _State({
    this.index = 0,
    this.popIndex = 0,
    this.countdown = 0,
    this.firstname,
    this.lastname,
    this.email,
    this.phone,
    this.phoneCode = '',
    this.emailCode = '',
    this.password1 = '',
    this.password2 = '',
    this.profilePhoto,
    this.obscurePassword = true,
    this.isLoading = false,
    this.phoneVerificationMode = PhoneVerificationMode.sms,
    this.termsAccepted = false,
  });

  final int index;
  final int popIndex;
  final int countdown;
  final String? firstname;
  final String? lastname;
  final String? email;
  final String? phone;
  final String phoneCode;
  final String emailCode;
  final String password1;
  final String password2;
  final String? profilePhoto;
  final bool obscurePassword;
  final bool isLoading;
  final PhoneVerificationMode phoneVerificationMode;
  final bool termsAccepted;

  _State copyWith({
    int? index,
    int? popIndex,
    int? countdown,
    String? firstname,
    String? lastname,
    String? email,
    String? phoneCode,
    String? emailCode,
    String? phone,
    String? password1,
    String? password2,
    String? profilePhoto,
    bool? obscurePassword,
    bool? isLoading,
    PhoneVerificationMode? phoneVerificationMode,
    bool? termsAccepted,
  }) {
    return _State(
      index: index ?? this.index,
      popIndex: popIndex ?? this.popIndex,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      countdown: countdown ?? this.countdown,
      email: email ?? this.email,
      phoneCode: phoneCode ?? this.phoneCode,
      emailCode: emailCode ?? this.emailCode,
      phone: phone ?? this.phone,
      password1: password1 ?? this.password1,
      password2: password2 ?? this.password2,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      isLoading: isLoading ?? this.isLoading,
      phoneVerificationMode: phoneVerificationMode ?? this.phoneVerificationMode,
      termsAccepted: termsAccepted ?? this.termsAccepted,
    );
  }
}

final registrationPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<_State> {
  Timer? _timer;
  final _verificationController = VerificationCodesController();

  late final AuthType authType;
  late final String? token;

  @override
  _State build() => const _State();

  void initializeAuthType(AuthType authType) {
    // Only initialize if not already set
    if (!_isAuthTypeInitialized) {
      this.authType = authType;
    }
  }

  void initializeToken(String? token) {
    // Only initialize if not already set
    if (!_isTokenInitialized) {
      this.token = token;
    }
  }

  // Check if late final fields are initialized
  bool get _isAuthTypeInitialized {
    try {
      authType;
      return true;
    } catch (_) {
      return false;
    }
  }

  bool get _isTokenInitialized {
    try {
      token;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> onPopInvokedWithResult(bool didPop, _) async {
    if (didPop) return;
    
    // If we're past the first page and can go back within the flow
    if (state.index > state.popIndex) {
      _updateIndex(-1);
    }
  }

  void updateIsLoading(bool value) => state = state.copyWith(isLoading: value);

  void resetAfterRegistrationError() {
    // Reset popIndex to allow going back
    state = state.copyWith(popIndex: 0);
    // Restart the timer for phone verification
    _startTimer();
  }

  void onEmailChanged(String? text) =>
      state = state.copyWith(email: text?.trim());

  void onPassword1Changed(String text) =>
      state = state.copyWith(password1: text.trim());

  void onPassword2Changed(String text) =>
      state = state.copyWith(password2: text.trim());

  void togglePasswordVisibility() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);

  void onEmailCodeChanged(String text) {
    if (text == state.emailCode) return;
    state = state.copyWith(emailCode: text);
  }

  void onPhoneCodeChanged(String? value) {
    final phoneCode = value?.trim() ?? '';
    if (phoneCode == state.phoneCode) return;
    state = state.copyWith(phoneCode: phoneCode);
  }

  void onFirstnameChanged(String? value) =>
      state = state.copyWith(firstname: value?.trim());

  void onLastnameChanged(String? value) =>
      state = state.copyWith(lastname: value?.trim());

  void onPhoneChanged(String? value) =>
      state = state.copyWith(phone: value?.trim());

  void updateProfilePhoto(String? value) =>
      state = state.copyWith(profilePhoto: value);

  void updatePhoneVerificationMode(PhoneVerificationMode mode) =>
      state = state.copyWith(phoneVerificationMode: mode);

  void toggleTermsAcceptance() =>
      state = state.copyWith(termsAccepted: !state.termsAccepted);

  void moveToNext() => _updateIndex(1);

  void moveBack() => _updateIndex(-1);

  void _updateIndex(int value) =>
      state = state.copyWith(index: state.index + value);

  Future<void> onVerifyCode(
    BuildContext context,
    bool isEmail, [
    bool shouldRegister = false,
  ]) async {
    state = state.copyWith(isLoading: true);

    late final String provider;
    late final String username;
    late final String code;

    if (isEmail) {
      code = state.emailCode;
      provider = 'Email';
      username = state.email!;
    } else {
      provider = 'Phone number';
      username = state.phone!;
      code = state.phoneCode;
    }

    final response = await _verificationController.validate(
      userName: username,
      code: code,
      forNewUser: true
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (!response.hasError) {
      if (response.data != true) {
      return showSnackBar(
        'Invalid code',
        SnackBarType.error,
      );
      }
    } else {
      return showSnackBar(
      'There was an error verifying your code',
      SnackBarType.error,
      );
    }

    _timer?.cancel();
    onPhoneCodeChanged('');
    state = state.copyWith(popIndex: state.index + 1);

    showSuccessDialog(
      context: context,
      image: ImageAssetNames.successfulVerification,
      title: 'Congratulations',
      subtitle: '$provider successfully verified',
      buttonText: 'Next',
      buttonCallback: () {
        // Dismiss the success dialog using the app-level navigator if
        // available (safer when the original BuildContext may no longer
        // be attached). Fall back to the provided context.
        if (navigatorKey.currentState != null) {
          try {
            navigatorKey.currentState!.pop();
          } catch (_) {
            // ignore
          }
        } else {
          try {
            pop(context);
          } catch (_) {}
        }

        if (shouldRegister) {
          _registerCustomerUser(context);
        } else {
          _updateIndex(1);
        }
      },
    );
  }

  void _registerCustomerUser(BuildContext context) => ref
      .read(customerRegistrationProvider)
      .registerCustomer(context, authType, token);

  Future<void> onSendVerification(
    BuildContext context,
    bool isEmail, [
    bool navigate = false,
    bool forNewUser = true,
    PhoneVerificationMode? mode,
  ]) async {
    state = state.copyWith(
      isLoading: true,
      emailCode: isEmail ? '' : state.emailCode,
      phoneCode: isEmail ? state.phoneCode : '',
      phoneVerificationMode: mode ?? state.phoneVerificationMode,
    );

    String? normalizedPhone;
    if (!isEmail) {
      normalizedPhone = Validator.normalizeNigerianPhone(state.phone);
      if (normalizedPhone == null) {
        state = state.copyWith(isLoading: false);
        if (context.mounted) {
          showSnackBar(
            'Enter a valid Nigerian phone number',
            SnackBarType.error,
          );
        }
        return;
      }

      if (normalizedPhone != state.phone) {
        state = state.copyWith(phone: normalizedPhone);
      }
    }

    final response = await _verificationController.create(
      userName: isEmail ? state.email! : normalizedPhone!,
      isEmail: isEmail,
      forNewUser: forNewUser,
      phoneVerificationMode: mode ?? state.phoneVerificationMode,
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.hasError) {
      final backendMessage = response.error!.message.trim();
      final lowerMessage = backendMessage.toLowerCase();

      final message =
          lowerMessage.contains('the email or phone number is invalid')
              ? (isEmail
                  ? 'The email address is invalid.'
                  : 'The phone number is invalid.')
              : backendMessage;

      return showSnackBar(
        message,
        SnackBarType.error,
      );
    }

    if (navigate) _updateIndex(1);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    state = state.copyWith(countdown: 150);
    const duration = Duration(seconds: 1);
    _timer = Timer.periodic(duration, _timerCallback);
  }

  void _timerCallback(Timer timer) {
    if (state.countdown == 0) return timer.cancel();

    state = state.copyWith(countdown: state.countdown - 1);
  }

  void onSkip(BuildContext context, bool shouldRegister) {
    onPhoneCodeChanged('');

    if (shouldRegister) {
      _registerCustomerUser(context);
    } else {
      _updateIndex(1);
    }
  }
}
