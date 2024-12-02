import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../routers/app_routes.dart';
import '../../../../services/models/user.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/toast.dart';
import '../../../services/controller/auth.dart';

class _State {
  _State({
    this.form1IsValidated = false,
    this.checkboxValue = false,
    this.obscureText = true,
    this.disableActionButton = true,
  });

  final bool form1IsValidated;
  final bool checkboxValue;
  final bool obscureText;
  final bool disableActionButton;

  _State copyWith({
    bool? form1IsValidated,
    bool? checkboxValue,
    bool? obscureText,
    bool? disableActionButton,
  }) {
    return _State(
      form1IsValidated: form1IsValidated ?? this.form1IsValidated,
      checkboxValue: checkboxValue ?? this.checkboxValue,
      obscureText: obscureText ?? this.obscureText,
      disableActionButton: disableActionButton ?? this.disableActionButton,
    );
  }
}

class _Notifier extends StateNotifier<_State> {
  _Notifier(this._ref) : super(_State()) {
    _initState();
  }

  final StateNotifierProviderRef _ref;
  late AuthController _auth;

  final formKey = GlobalKey<FormState>();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final password1Controller = TextEditingController();
  final password2Controller = TextEditingController();

  Future<void> _initState() async {
    await _initializeAuth();
    firstNameController.addListener(_generalTextEditingListener);
    lastNameController.addListener(_generalTextEditingListener);
    emailController.addListener(_generalTextEditingListener);
    phoneNumberController.addListener(_generalTextEditingListener);
    password1Controller.addListener(_generalTextEditingListener);
    password2Controller.addListener(_generalTextEditingListener);
  }

  @override
  void dispose() {
    // Dispose controllers
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneNumberController.dispose();
    password1Controller.dispose();
    password2Controller.dispose();
    super.dispose();
  }

  Future<void> _initializeAuth() async {
    final apiServices = await _ref.read(apiServiceProvider.future);
    _auth = apiServices.auth;
  }

  void _generalTextEditingListener() {
    final shouldDisable = firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        emailController.text.isEmpty ||
        phoneNumberController.text.isEmpty ||
        password1Controller.text.isEmpty ||
        password2Controller.text.isEmpty;

    state = state.copyWith(disableActionButton: shouldDisable);
  }

  void toggleObscureText() =>
      state = state.copyWith(obscureText: !state.obscureText);

  void toggleCheckbox() =>
      state = state.copyWith(checkboxValue: !state.checkboxValue);

  bool get shouldDisable1 => !state.checkboxValue || state.disableActionButton;

  void onSkip(BuildContext context, Role role) {
    _ref.read(userProfileProvider.notifier).state = UserProfile.guestUser(role);
    pushNamedAndRemoveUntil(context, AppRoutes.navigation.routeName);
  }

  Future<void> onCustomerRegister(BuildContext context) async {
    state = state.copyWith(form1IsValidated: true);

    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }

    showSpinnerDialog(context, canPop: false);

    _handleCustomerRegister(context);
  }

  Future<void> _handleCustomerRegister(BuildContext context) async {
    final response = await _auth.customerRegistration(
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      email: emailController.text.trim(),
      phoneNumber: phoneNumberController.text.trim(),
      password: password1Controller.text.trim(),
    );

    showToast(response.statusMessage!);
    if (!context.mounted) return;
    pop(context);

    if (response.data != null) {
      return _handleSuccess(context, response.data!);
    }
  }

  void _handleSuccess(BuildContext context, UserProfile data) {
    _ref.read(userProfileProvider.notifier).state = data;
    pushReplacementNamed(context, AppRoutes.successful.routeName);
  }
}

final customerRegistrationNotifierProvider =
    StateNotifierProvider.autoDispose<_Notifier, _State>(
        (ref) => _Notifier(ref));
