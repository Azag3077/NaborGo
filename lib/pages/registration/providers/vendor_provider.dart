import 'package:country_state_city/models/city.dart';
import 'package:country_state_city/models/state.dart';
import 'package:flutter/material.dart' hide State;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/list_view.dart';
import '../../../data/models/bank.dart';
import '../../../utils/providers.dart';
import '../../../utils/toast.dart';
import '../vendor/components/form_fields_page.dart';
import 'base_provider.dart';

final vendorRegistrationProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.businessName = '',
    this.state,
    this.city,
    this.businessAddress = '',
    this.services = const [SelectedService()],
    this.bankName,
    this.accountNumber = '',
  });

  final String businessName;
  final String? state;
  final String? city;
  final String businessAddress;
  final List<SelectedService> services;
  final String? bankName;
  final String accountNumber;

  _State copyWith({
    String? businessName,
    List<SelectedService>? services,
    String? businessAddress,
    String? city,
    bool removeCity = false,
    String? state,
    String? bankName,
    String? accountNumber,
  }) {
    return _State(
      businessName: businessName ?? this.businessName,
      services: services ?? this.services,
      businessAddress: businessAddress ?? this.businessAddress,
      city: removeCity ? null : city ?? this.city,
      state: state ?? this.state,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  late final notifier = ref.read(registrationPageProvider.notifier);

  @override
  _State build() => const _State();

  void onBusinessNameChanged(String value) =>
      state = state.copyWith(businessName: value.trim());

  void onAddressChanged(String value) =>
      state = state.copyWith(businessAddress: value.trim());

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
}
