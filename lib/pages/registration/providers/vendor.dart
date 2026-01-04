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
import '../../../routers/router.dart';
import '../../../utils/providers.dart';
import '../../../utils/snack_bar.dart';
import '../../kyc/page.dart';
import '../form_fields/business_details.dart';
import 'base.dart';

final vendorRegistrationProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.businessName = '',
    this.state,
    this.city,
    this.businessAddress = '',
    this.services = const [],
    this.bank,
    this.accountNumber = '',
  });

  final String businessName;
  final String? state;
  final String? city;
  final String businessAddress;
  final List<SelectedService> services;
  final Bank? bank;
  final String accountNumber;

  _State copyWith({
    String? businessName,
    List<SelectedService>? services,
    String? businessAddress,
    String? city,
    bool removeCity = false,
    String? state,
    Bank? bank,
    String? accountNumber,
  }) {
    return _State(
      businessName: businessName ?? this.businessName,
      services: services ?? this.services,
      businessAddress: businessAddress ?? this.businessAddress,
      city: removeCity ? null : city ?? this.city,
      state: state ?? this.state,
      bank: bank ?? this.bank,
      accountNumber: accountNumber ?? this.accountNumber,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  @override
  _State build() {
    // Ensure we have at least one service with a stable uid when the
    // registration flow starts.
    final initialService = SelectedService(
      uid: DateTime.now().microsecondsSinceEpoch.toString(),
    );
    return _State(services: [initialService]);
  }

  void onBusinessNameChanged(String value) =>
      state = state.copyWith(businessName: value.trim());

  void onAddressChanged(String value) =>
      state = state.copyWith(businessAddress: value.trim());

  void onAccountNumber(String value) =>
      state = state.copyWith(accountNumber: value.trim());

  void updateService({
    required int index,
    int? id,
    String? name,
    String? description,
    Set<String>? images,
    VendorServicePricingType? pricingType,
    double? startingPrice,
    List<String>? priceItemNames,
    List<double>? priceItemAmounts,
    List<bool>? priceItemIsNegotiables,
    bool? needsPhysicalInspection,
  }) {
    if (images != null) {
      debugPrint('vendor.updateService index=$index images=${images.length}');
    }
    final services = List.from(state.services);
    final service = state.services.elementAt(index);
    services[index] = service.copyWith(
      id: id,
      name: name,
      description: description?.trim(),
      images: images,
      pricingType: pricingType,
      startingPrice: startingPrice,
      priceItemNames: priceItemNames,
      priceItemAmounts: priceItemAmounts,
      priceItemIsNegotiables: priceItemIsNegotiables,
      needsPhysicalInspection: needsPhysicalInspection,
    );
    state = state.copyWith(services: [...services]);
  }

  void addService() {
    final newService =
        SelectedService(uid: DateTime.now().microsecondsSinceEpoch.toString());
    state = state.copyWith(services: [...state.services, newService]);
  }

  void removeService(int index) {
    final services = state.services;
    services.removeAt(index);
    state = state.copyWith(services: [...state.services]);
  }

  Future<void> onBank(BuildContext context) async {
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
        isSelected: (bank) => bank.code == state.bank?.code,
        filterItems: (e, s) => e.name.toLowerCase().contains(s.toLowerCase()),
        sort: (a, b) => a.name.compareTo(b.name),
      ),
    );

    if (!context.mounted || bank is! Bank) return;
    state = state.copyWith(bank: bank);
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
      return showSnackBar('Please select a state first');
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

  Future<void> createVendorRegister(BuildContext context) async {
    final regState = ref.read(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);

    showSpinnerDialog(context, canPop: false);
    FocusManager.instance.primaryFocus?.unfocus();
    final response = await AuthApiService.vendorRegistration(
      address: state.businessAddress,
      city: state.city!,
      email: regState.email!,
      emailCode: regState.emailCode,
      lastname: regState.lastname!,
      firstname: regState.firstname!,
      password: regState.password1,
      phoneNumber: regState.phone!,
      phoneCode: regState.phoneCode,
      state: state.state!,
      bankAccountNumber: state.accountNumber,
      bankCode: state.bank!.code,
      vendorName: state.businessName,
      photoFile: regState.profilePhoto,
      services: state.services,
      provider: notifier.authType.name,
      token: notifier.token,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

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
      buttonText: 'Continue',
      buttonCallback: () => pushNamedAndRemoveUntil(
        context,
        KycGetStartedPage.routeName,
      ),
    );
  }
}
