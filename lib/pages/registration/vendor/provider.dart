import 'dart:async';

import 'package:country_state_city/models/city.dart';
import 'package:country_state_city/models/state.dart';
import 'package:flutter/material.dart' hide State;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/list_view.dart';
import '../../../components/spinner.dart';
import '../../../constants/asset_path.dart';
import '../../../data/enums.dart';
import '../../../data/models/bank.dart';
import '../../../data/models/user.dart';
import '../../../data/network/api_services/auth.dart';
import '../../../data/network/api_services/verification_codes.dart';
import '../../../routers/router.dart';
import '../../../utils/enums.dart';
import '../../../utils/providers.dart';
import '../../../utils/toast.dart';
import '../../login/page.dart';
import '../../select_signup_type/page.dart';
import 'components/form_fields_page.dart';

final vendorRegScreenProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.index = 0,
    this.popIndex = 0,
    this.countdown = 0,
    this.email = '',
    this.phoneCode = '',
    this.emailCode = '',
    this.phone = '',
    this.password = '',
    this.password2 = '',
    this.businessName = '',
    this.services = const [SelectedService()],
    this.address = '',
    this.city,
    this.state,
    this.obscurePassword = true,
    this.bankName,
    this.accountNumber = '',
    this.isLoading = false,
  });

  final int index;
  final int popIndex;
  final int countdown;
  final String email;
  final String phoneCode;
  final String emailCode;
  final String phone;
  final String password;
  final String password2;
  final bool obscurePassword;
  final String businessName;
  final List<SelectedService> services;
  final String address;
  final String? city;
  final String? state;
  final String? bankName;
  final String accountNumber;
  final bool isLoading;

  _State copyWith({
    int? index,
    int? popIndex,
    int? countdown,
    String? email,
    String? phoneCode,
    String? emailCode,
    String? phone,
    String? password,
    String? password2,
    bool? obscurePassword,
    String? businessName,
    List<SelectedService>? services,
    String? address,
    String? city,
    bool removeCity = false,
    String? state,
    String? bankName,
    String? accountNumber,
    bool? isLoading,
  }) {
    return _State(
      index: index ?? this.index,
      popIndex: popIndex ?? this.popIndex,
      countdown: countdown ?? this.countdown,
      email: email ?? this.email,
      phoneCode: phoneCode ?? this.phoneCode,
      emailCode: emailCode ?? this.emailCode,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      password2: password2 ?? this.password2,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      businessName: businessName ?? this.businessName,
      services: services ?? this.services,
      address: address ?? this.address,
      city: removeCity ? null : city ?? this.city,
      state: state ?? this.state,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  Timer? _timer;
  final _verificationController = VerificationCodesController();

  @override
  _State build() => const _State();

  void onEmailChanged(String value) =>
      state = state.copyWith(email: value.trim());

  void onEmailCodeChanged(String value) =>
      state = state.copyWith(emailCode: value.trim());

  void onPhoneCodeChanged(String value) =>
      state = state.copyWith(phoneCode: value.trim());

  void onPhoneChanged(String value) =>
      state = state.copyWith(phone: value.trim());

  void onAccountNumberChanged(String value) =>
      state = state.copyWith(accountNumber: value.trim());

  void onPassChanged(String value) =>
      state = state.copyWith(password: value.trim());

  void onPass2Changed(String value) =>
      state = state.copyWith(password2: value.trim());

  void onBusinessNameChanged(String value) =>
      state = state.copyWith(businessName: value.trim());

  void onAddressChanged(String value) =>
      state = state.copyWith(address: value.trim());

  void toggleObscurePassword() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);

  void onPopInvokedWithResult(_, __) {
    if (state.index > state.popIndex) _updateIndex(-1);
  }

  void _updateIndex(int value) =>
      state = state.copyWith(index: state.index + value);

  Future<void> onSendVerification(
    BuildContext context,
    VerificationType verType, [
    bool navigate = false,
  ]) async {
    state = state.copyWith(isLoading: true);

    final response = await _verificationController.create(
      userName: verType.isEmail ? state.email : state.phone,
      verificationType: verType,
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    // TODO: Implement shared error message info.
    if (response.data != true) return showToast(response.error!.message);

    if (navigate) _updateIndex(1);
    _startTimer();
  }

  Future<void> onVerifyCode(
    BuildContext context,
    VerificationType verType,
  ) async {
    state = state.copyWith(isLoading: true);

    late final String provider;
    late final String username;
    late final String code;

    if (verType.isEmail) {
      code = state.emailCode;
      provider = 'Email';
      username = state.email;
    } else {
      provider = 'Phone number';
      username = state.phone;
      code = state.phoneCode;
    }

    final response = await _verificationController.validate(
      userName: username,
      code: code,
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.data != true) return showToast('Invalid code');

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
        pop(context);
        _updateIndex(1);
      },
    );
  }

  void onSkip(BuildContext context) {
    onPhoneCodeChanged('');
    _updateIndex(1);
  }

  void _startTimer() {
    _timer?.cancel();
    state = state.copyWith(countdown: 30);
    const duration = Duration(seconds: 1);
    _timer = Timer.periodic(duration, _timerCallback);
  }

  void _timerCallback(Timer timer) {
    if (state.countdown == 0) return timer.cancel();

    state = state.copyWith(countdown: state.countdown - 1);
  }

  void onActionButton(
    BuildContext context,
    VendorRegistrationScreenStep screen,
    AuthType authType,
    String? token,
  ) async {
    switch (screen) {
      case VendorRegistrationScreenStep.emailInput:
      case VendorRegistrationScreenStep.phoneInput:
        final verificationType = _getVerificationType(screen);
        return onSendVerification(context, verificationType, true);

      case VendorRegistrationScreenStep.phoneVerification:
      case VendorRegistrationScreenStep.emailVerification:
        final verificationType = _getVerificationType(screen);
        return onVerifyCode(context, verificationType);

      case VendorRegistrationScreenStep.bankDetails:
      case VendorRegistrationScreenStep.businessDetails:
        return _updateIndex(1);
      default:
        return _createVendorRegister(context, authType, token);
    }
  }

  VerificationType _getVerificationType(
      VendorRegistrationScreenStep screenStep) {
    return screenStep == VendorRegistrationScreenStep.emailInput
        ? VerificationType.email
        : VerificationType.phone;
  }

  Future<void> _createVendorRegister(
    BuildContext context,
    AuthType authType,
    String? token,
  ) async {
    state = state.copyWith(isLoading: true);

    final response = await AuthApiService.vendorRegistration(
      address: state.address,
      birthDate: DateTime.now(),
      // TODO: Not in new design
      city: state.city!,
      email: state.email,
      lastname: '',
      // TODO: Not in new design
      firstname: '',
      // TODO: Not in new design
      gender: '',
      // TODO: Not in new design
      identificationType: '',
      // TODO: Not in new design
      password: state.password,
      phoneNumber: state.phone,
      state: state.state!,
      vendorName: state.businessName,
      photoFile: '',
      // TODO: Not in new design
      identificationDocumentFile: '',
      // TODO: Not in new design
      servicesId: state.services.map((s) => s.id!).toList(),
      provider: authType.name,
      token: token,
    );

    state = state.copyWith(isLoading: false);
    if (!context.mounted) return;

    if (response.hasError) return showToast(response.error!.message);

    if (response.hasData) return _handleSuccess(context, response.data!);
  }

  void _handleSuccess(BuildContext context, UserProfile data) {
    ref.read(userProfileProvider.notifier).state = data;
    showSuccessDialog(
      context: context,
      image: ImageAssetNames.circleCheckmark,
      title: 'Your account was successfully created!',
      subtitle: 'Only one click to explore '
          'getting yor needed service provider.',
      buttonText: 'Log In',
      buttonCallback: () => pushNamedAndRemoveUntil(
        context,
        LoginScreen.routeName,
        until: SelectSignupType.routeName,
      ),
    );
  }

  void updateService({
    required int index,
    int? id,
    String? name,
    String? description,
    Set<String>? images,
  }) {
    final services = List.from(state.services);
    final service = state.services.elementAt(index);
    services[index] = service.copyWith(
      id: id,
      name: name,
      description: description?.trim(),
      images: images,
    );
    state = state.copyWith(services: [...services]);
  }

  void addService() => state =
      state.copyWith(services: [...state.services, const SelectedService()]);

  void removeService(int index) {
    final services = state.services;
    services.removeAt(index);
    state = state.copyWith(services: [...state.services]);
  }

  Future<void> onBankName(BuildContext context) async {
    final bank = await showModalBottomSheet<Bank?>(
      context: context,
      elevation: 0,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => AsyncListViewBottomSheet<Bank>(
        title: 'Select your bank',
        provider: allBanksFutureProvider,
        textBuilder: (bank) => bank.name,
        isSelected: (bank) => bank.name == state.bankName,
        filterItems: (e, s) => e.name.toLowerCase().contains(s.toLowerCase()),
        sort: (a, b) => a.name.compareTo(b.name),
      ),
    );

    if (!context.mounted || bank is! Bank) return;
    state = state.copyWith(bankName: bank.name);
  }

  Future<void> onTapState(BuildContext context) async {
    final state = await showModalBottomSheet<State?>(
      context: context,
      elevation: 0,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => AsyncListViewBottomSheet<State>(
        title: 'Select State',
        provider: statesFutureProvider,
        textBuilder: (state) => state.name,
        isSelected: (state) => state.name == this.state.state,
        filterItems: (e, s) => e.name.toLowerCase().contains(s.toLowerCase()),
        sort: (a, b) => a.name.compareTo(b.name),
      ),
    );

    if (!context.mounted || state is! State) return;

    if (this.state.state != state.name) {
      ref.read(selectedStateProvider.notifier).state = state;
      this.state = this.state.copyWith(state: state.name);
      this.state = this.state.copyWith(removeCity: true);
    }
  }

  Future<void> onTapLocalGovernment(BuildContext context) async {
    if (state.state == null) {
      return showToast('Please select a state first');
    }

    final city = await showModalBottomSheet<City?>(
      context: context,
      elevation: 0,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => AsyncListViewBottomSheet<City>(
        title: 'Select Local Government',
        provider: citiesFutureProvider,
        textBuilder: (city) => city.name,
        isSelected: (city) => city.name == state.city,
        filterItems: (e, s) => e.name.toLowerCase().contains(s.toLowerCase()),
        sort: (a, b) => a.name.compareTo(b.name),
      ),
    );

    if (!context.mounted || city is! City) return;

    state = state.copyWith(city: city.name);
  }

  Future<void> onTapLocalGovernment1(BuildContext context) async {
    if (state.state == null) {
      showToast('Please select a state first');
    } else {
      showModalBottomSheet(
        context: context,
        elevation: 0,
        isScrollControlled: true,
        builder: (_) {
          return ListViewBottomSheet<City>(
            title: 'Select Local Government',
            itemsAsyncValue: citiesFutureProvider,
            initialValue: ref.read(selectedCityProvider),
            textBuilder: (city) => city.name,
            onSelected: (city) {
              ref.read(selectedCityProvider.notifier).state = city;
              state = state.copyWith(city: city.name);
            },
          );
        },
      );
    }
  }
}
