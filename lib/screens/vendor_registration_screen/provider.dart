import 'package:country_state_city/country_state_city.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart' hide State;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../routers/app_routes.dart';
import '../../utils/toast.dart';
import 'components/bottom_sheet.dart';

final _statesFutureProvider =
    FutureProvider<List<State>>((_) async => await getStatesOfCountry('NG'));

final _citiesFutureProvider = FutureProvider.family<List<City>, State>(
    (ref, state) async =>
        await getStateCities(state.countryCode, state.isoCode));

class _State {
  _State({
    this.pageIndex = 0,
    this.businessName = '',
    this.serviceType = '',
    this.selectedState = '',
    this.selectedCity = '',
    this.streetAddress = '',
    this.checkboxValue = false,
    this.documentType = '',
    this.document,
  });

  final int pageIndex;
  final String businessName;
  final String serviceType;
  final String selectedState;
  final String selectedCity;
  final String streetAddress;
  final bool checkboxValue;
  final String documentType;
  final XFile? document;

  _State copyWith({
    int? pageIndex,
    String? businessName,
    String? serviceType,
    String? selectedState,
    String? selectedCity,
    String? streetAddress,
    bool? checkboxValue,
    String? documentType,
    XFile? document,
  }) {
    return _State(
      pageIndex: pageIndex ?? this.pageIndex,
      businessName: businessName ?? this.businessName,
      serviceType: serviceType ?? this.serviceType,
      selectedState: selectedState ?? this.selectedState,
      selectedCity: selectedCity ?? this.selectedCity,
      streetAddress: streetAddress ?? this.streetAddress,
      checkboxValue: checkboxValue ?? this.checkboxValue,
      documentType: documentType ?? this.documentType,
      document: document ?? this.document,
    );
  }
}

class VendorRegistrationNotifier extends StateNotifier<_State> {
  VendorRegistrationNotifier(this._ref) : super(_State()) {
    _initState();
  }

  final StateNotifierProviderRef _ref;

  final _duration = const Duration(milliseconds: 300);
  final _curve = Curves.ease;

  final pageController = PageController();

  // Page 1 Controllers
  final businessNameController = TextEditingController();
  final serviceTypeController = TextEditingController();
  final stateController = TextEditingController();
  final cityController = TextEditingController();
  final streetAddressController = TextEditingController();
  final documentTypeController = TextEditingController();

  void _initState() {
    businessNameController.addListener(_businessNameControllerListener);
    streetAddressController.addListener(_streetAddressControllerListener);
  }

  @override
  void dispose() {
    // Dispose controllers
    pageController.dispose();
    businessNameController.dispose();
    serviceTypeController.dispose();
    stateController.dispose();
    cityController.dispose();
    streetAddressController.dispose();
    documentTypeController.dispose();

    // Dispose controllers listener
    businessNameController.removeListener(_businessNameControllerListener);
    streetAddressController.removeListener(_streetAddressControllerListener);
    super.dispose();
  }

  void _businessNameControllerListener() =>
      state = state.copyWith(businessName: businessNameController.text);

  void _streetAddressControllerListener() =>
      state = state.copyWith(streetAddress: streetAddressController.text);

  void updateServiceType(String value) =>
      state = state.copyWith(serviceType: value);

  void updateState(String value) {
    if (state.selectedState != value) {
      cityController.clear();
      state = state.copyWith(selectedState: value, selectedCity: '');
    }
  }

  void updateCity(String value) => state = state.copyWith(selectedCity: value);

  void updateDocumentType(String value) =>
      state = state.copyWith(documentType: value);

  bool get shouldDisable {
    if (state.pageIndex == 0) {
      return state.businessName.isEmpty ||
          state.serviceType.isEmpty ||
          state.selectedState.isEmpty ||
          state.selectedCity.isEmpty ||
          state.streetAddress.isEmpty ||
          !state.checkboxValue;
    }

    return state.document == null;
  }

  AsyncValue<List<State>> get statesAsyncValue =>
      _ref.read(_statesFutureProvider);

  AsyncValue<List<City>>? get citiesAsyncValue {
    final states =
        statesAsyncValue.value?.where((e) => e.name == state.selectedState);

    if (states?.isEmpty ?? false) {
      return null;
    }
    return _ref.read(_citiesFutureProvider(states!.first));
  }

  void onTapLocalGovernment() {
    if (state.selectedState.isEmpty) {
      showToast('Please select a state first');
    }
  }

  void updatePageIndex(int index) => state = state.copyWith(pageIndex: index);

  void toggleCheckBox() =>
      state = state.copyWith(checkboxValue: !state.checkboxValue);

  void gotoNextPage() =>
      pageController.nextPage(duration: _duration, curve: _curve);

  void gotoPreviousPage() =>
      pageController.previousPage(duration: _duration, curve: _curve);

  Future<void> onContinue(BuildContext context) async {
    if (state.pageIndex == 0) {
      gotoNextPage();
    } else if (state.pageIndex == 1) {
      showModalBottomSheet(
        context: context,
        builder: (_) {
          return KYCBottomSheet(
            onTakeAPicture: () => _onTakeAPicture(context),
            onUpload: () => _onUpload(context),
          );
        },
      );
    }
  }

  Future<void> _onTakeAPicture(BuildContext context) async {
    pop(context);
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {}
  }

  Future<void> _onUpload(BuildContext context) async {
    pop(context);
    final result = await FilePicker.platform.pickFiles(type: FileType.image);

    if (result != null) {}
  }

  void onPickFile(BuildContext context) {
    if (state.documentType.isEmpty) {
      showToast('Please select a document type');
      return;
    }
    _openFilePicker(context);
  }

  Future<void> _openFilePicker(BuildContext context) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      state = state.copyWith(document: image);
    }
  }
}

final vendorRegistrationNotifierProvider =
    StateNotifierProvider.autoDispose<VendorRegistrationNotifier, _State>(
        (ref) => VendorRegistrationNotifier(ref));
