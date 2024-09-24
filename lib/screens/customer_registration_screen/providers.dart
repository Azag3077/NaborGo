import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api_services/models/user.dart';
import '../../api_services/service.dart';
import '../../api_services/utils.dart';
import '../../components/spinner.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/toast.dart';

class _State {
  _State({
    this.isValidated = false,
    this.checkboxValue = false,
    this.obscureText = true,
    this.disableActionButton = true,
  });

  final bool isValidated;
  final bool checkboxValue;
  final bool obscureText;
  final bool disableActionButton;

  _State copyWith({
    bool? isValidated,
    bool? checkboxValue,
    bool? obscureText,
    bool? disableActionButton,
  }) {
    return _State(
      isValidated: isValidated ?? this.isValidated,
      checkboxValue: checkboxValue ?? this.checkboxValue,
      obscureText: obscureText ?? this.obscureText,
      disableActionButton: disableActionButton ?? this.disableActionButton,
    );
  }
}

class CustomerRegistrationNotifier extends StateNotifier<_State> {
  CustomerRegistrationNotifier(this._ref) : super(_State()) {
    _initializeTextEditingListener();
  }

  final StateNotifierProviderRef _ref;
  final formKey = GlobalKey<FormState>();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final password1Controller = TextEditingController();
  final password2Controller = TextEditingController();

  void _initializeTextEditingListener() {
    firstNameController.addListener(_textEditingListener);
    lastNameController.addListener(_textEditingListener);
    emailController.addListener(_textEditingListener);
    phoneNumberController.addListener(_textEditingListener);
    password1Controller.addListener(_textEditingListener);
    password2Controller.addListener(_textEditingListener);
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneNumberController.dispose();
    password1Controller.dispose();
    password2Controller.dispose();
    super.dispose();
  }

  void _textEditingListener() {
    final shouldDisable = firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        emailController.text.isEmpty ||
        phoneNumberController.text.isEmpty ||
        password1Controller.text.isEmpty ||
        password2Controller.text.isEmpty;
    state = state.copyWith(disableActionButton: shouldDisable);
  }

  Future<void> onRegister(BuildContext context) async {
    state = state.copyWith(isValidated: true);

    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }

    showSpinnerDialog(context, canPop: false);

    _handleRegister(context);
  }

  Future<void> _handleRegister(BuildContext context) async {
    final response = await ApiServices.auth.customerRegistration(
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      email: emailController.text.trim(),
      phoneNumber: phoneNumberController.text.trim(),
      password: password1Controller.text.trim(),
    );

    if (!context.mounted) return;
    pop(context);

    if (response.data != null) {
      return _handleSuccess(context, response.data!);
    }

    return _handleError(context, response);
  }

  void _handleSuccess(BuildContext context, UserProfile data) {
    _ref.read(userProfileProvider.notifier).state = data;
    pushReplacementNamed(context, AppRoutes.successful.routeName);
  }

  void _handleError(BuildContext context, ApiResponse response) {
    showToast(response.message);
  }

  void toggleObscureText() =>
      state = state.copyWith(obscureText: !state.obscureText);

  void toggleCheckbox() =>
      state = state.copyWith(checkboxValue: !state.checkboxValue);
}

final customerRegistrationNotifierProvider =
    StateNotifierProvider.autoDispose<CustomerRegistrationNotifier, _State>(
        (ref) => CustomerRegistrationNotifier(ref));
