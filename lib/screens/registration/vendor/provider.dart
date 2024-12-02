import 'package:country_state_city/models/city.dart';
import 'package:country_state_city/models/state.dart';
import 'package:flutter/material.dart' hide State;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../components/list_view.dart';
import '../../../../components/spinner.dart';
import '../../../../core/extensions/string.dart';
import '../../../../routers/app_routes.dart';
import '../../../../services/models/service.dart';
import '../../../../services/models/user.dart';
import '../../../../utils/enums.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/toast.dart';
import 'components/bottom_sheets/azag.dart';
import 'components/bottom_sheets/bottom_sheet.dart';

class _State {
  _State({
    // GENERAL
    this.form1IsValidated = false,
    this.checkboxValue = false,
    this.obscureText = true,
    this.disableActionButton = true,

    // GENERAL FOR VENDOR
    this.pageIndex = 0,

    // FOR VENDOR PAGE 1
    this.businessName = '',
    this.services = const {},
    this.gender,
    this.dob,
    this.state,
    this.localGov,
    this.streetAddress = '',

    // FOR VENDOR PAGE 2
    this.documentType,
    this.profileImage,
    this.document,
  });

  // GENERAL
  final bool form1IsValidated;
  final bool checkboxValue;
  final bool obscureText;
  final bool disableActionButton;

  // GENERAL FOR VENDOR
  final int pageIndex;

  // FOR VENDOR PAGE 1
  final String businessName;
  final Set<Service> services;
  final Gender? gender;
  final DateTime? dob;
  final String? state;
  final String? localGov;
  final String streetAddress;

  // FOR VENDOR PAGE 2
  final String? documentType;
  final XFile? document;
  final XFile? profileImage;

  _State copyWith({
    bool? form1IsValidated,
    bool? checkboxValue,
    bool? obscureText,
    bool? disableActionButton,
    int? pageIndex,
    String? businessName,
    Set<Service>? services,
    Gender? gender,
    DateTime? dob,
    String? state,
    String? localGov,
    String? streetAddress,
    String? documentType,
    XFile? document,
    XFile? profileImage,
    bool removeCity = false,
  }) {
    return _State(
      form1IsValidated: form1IsValidated ?? this.form1IsValidated,
      checkboxValue: checkboxValue ?? this.checkboxValue,
      obscureText: obscureText ?? this.obscureText,
      disableActionButton: disableActionButton ?? this.disableActionButton,
      pageIndex: pageIndex ?? this.pageIndex,
      businessName: businessName ?? this.businessName,
      services: services ?? this.services,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      state: state ?? this.state,
      localGov: removeCity ? null : localGov ?? this.localGov,
      streetAddress: streetAddress ?? this.streetAddress,
      documentType: documentType ?? this.documentType,
      profileImage: profileImage ?? this.profileImage,
      document: document ?? this.document,
    );
  }
}

class _Notifier extends StateNotifier<_State> {
  _Notifier(this._ref) : super(_State()) {
    _initState();
  }

  final StateNotifierProviderRef _ref;
  late final _auth = _ref.watch(apiServiceProvider).maybeWhen(
    data: (apiServices) => apiServices.auth,
    orElse: () => throw StateError('ApiServices not yet available'),
  );


  final servicesFutureProvider = FutureProvider<ServicesModel>((ref) async {
    final apiServices = await ref.read(apiServiceProvider.future);
    
    return await apiServices.services.getServices();
  });

  ////////////////////////////////////////////////////
  /////////////////// GENERAL FIELDS /////////////////
  ////////////////////////////////////////////////////
  final formKey = GlobalKey<FormState>();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final password1Controller = TextEditingController();
  final password2Controller = TextEditingController();

  ////////////////////////////////////////////////////
  //////////// VENDOR REGISTRATION FIELDS ////////////
  ////////////////////////////////////////////////////
  final pageController = PageController();

  // Page 1 Controllers
  final businessNameController = TextEditingController();
  final streetAddressController = TextEditingController();

  //////////// VENDOR REGISTRATION FIELDS ////////////

  void _initState() {
    firstNameController.addListener(_generalTextEditingListener);
    lastNameController.addListener(_generalTextEditingListener);
    emailController.addListener(_generalTextEditingListener);
    phoneNumberController.addListener(_generalTextEditingListener);
    password1Controller.addListener(_generalTextEditingListener);
    password2Controller.addListener(_generalTextEditingListener);

    businessNameController.addListener(_businessNameControllerListener);
    streetAddressController.addListener(_streetAddressControllerListener);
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

    pageController.dispose();
    businessNameController.dispose();
    streetAddressController.dispose();

    // Dispose controllers listener
    businessNameController.removeListener(_businessNameControllerListener);
    streetAddressController.removeListener(_streetAddressControllerListener);
    super.dispose();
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

  /////////////////////////////////////////////////////
  //////////////////// BREAK POINT ///////////////////
  ///////////////////////////////////////////////////

  final _duration = const Duration(milliseconds: 300);
  final _curve = Curves.ease;

  void _businessNameControllerListener() =>
      state = state.copyWith(businessName: businessNameController.text);

  void _streetAddressControllerListener() =>
      state = state.copyWith(streetAddress: streetAddressController.text);

  void updateDocumentType(String value) =>
      state = state.copyWith(documentType: value);

  bool get shouldDisable1 => !state.checkboxValue || state.disableActionButton;

  bool get shouldDisable2 {
    if (state.pageIndex == 0) {
      return shouldDisable1 || state.gender == null || state.dob == null;
    }

    if (state.pageIndex == 1) {
      return state.businessName.isEmpty ||
          state.services.isEmpty ||
          state.state == null ||
          state.localGov == null ||
          state.profileImage == null ||
          state.streetAddress.isEmpty ||
          !state.checkboxValue;
    }

    return state.document == null;
  }

  bool get hasState => state.state != null;

  Future<void> onTapServiceType(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      elevation: 0,
      isScrollControlled: true,
      builder: (_) {
        return AzagBottomSheet(
          initialValues: state.services,
          onNext: (services) => state = state.copyWith(services: services),
        );
      },
    );
  }

  Future<void> onTapGender(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      elevation: 0,
      isScrollControlled: true,
      builder: (_) {
        return ListViewBottomSheet<Gender>(
          title: 'Select gender',
          itemsAsyncValue: FutureProvider<List<Gender>>((_) => Gender.values),
          initialValue: state.gender,
          textBuilder: (s) => s.name.title,
          onSelected: (gender) => state = state.copyWith(gender: gender),
        );
      },
    );
  }

  Future<void> onTapDOB(BuildContext context) async {
    final result = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 60)),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
    );

    state = state.copyWith(dob: result);
  }

  Future<void> onProfilePicture() async => state = state.copyWith(
      profileImage: await ImagePicker().pickImage(source: ImageSource.gallery));

  Future<void> onTapState(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      elevation: 0,
      isScrollControlled: true,
      builder: (_) {
        return ListViewBottomSheet<State>(
          title: 'Select State',
          itemsAsyncValue: statesFutureProvider,
          initialValue: _ref.read(selectedStateProvider),
          textBuilder: (state) => state.name,
          onSelected: (state) {
            if (_ref.read(selectedStateProvider) != state) {
              _ref.read(selectedStateProvider.notifier).state = state;
              this.state = this.state.copyWith(state: state.name);
              this.state = this.state.copyWith(removeCity: true);
            }
          },
        );
      },
    );
  }

  Future<void> onTapLocalGovernment(BuildContext context) async {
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
            initialValue: _ref.read(selectedCityProvider),
            textBuilder: (city) => city.name,
            onSelected: (city) {
              _ref.read(selectedCityProvider.notifier).state = city;
              state = state.copyWith(localGov: city.name);
            },
          );
        },
      );
    }
  }

  Future<void> onTapDocumentType(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      elevation: 0,
      isScrollControlled: true,
      builder: (_) {
        return ListViewBottomSheet<String>(
          title: 'Choose Identity Type',
          itemsAsyncValue: documentTypeFutureProvider,
          initialValue: state.documentType,
          onSelected: (value) => state = state.copyWith(documentType: value),
        );
      },
    );
  }

  void updatePageIndex(int index) => state = state.copyWith(pageIndex: index);

  void _gotoNextPage() =>
      pageController.nextPage(duration: _duration, curve: _curve);

  void onArrowBack(BuildContext context) {
    if (state.pageIndex == 0) return pop(context);
    gotoPreviousPage();
  }

  void gotoPreviousPage() =>
      pageController.previousPage(duration: _duration, curve: _curve);

  Future<void> onContinue(BuildContext context) async {
    if (state.pageIndex == 0) {
      if (!formKey.currentState!.validate()) return;
      _gotoNextPage();
    }
    if (state.pageIndex == 1) {
      _gotoNextPage();
    } else if (state.pageIndex == 2) {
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
    // final keyWordData = <String, bool>{
    //   'Name': false,
    //   'Date of Birth': true,
    //   'NID No': false
    // };
    // final az = await EkycServices().runFaceMatch(
    //   'https://www.google.com',
    //   'selfieImagePath',
    //   'scannedImagePath',
    // );
    // await EkycServices().livenessDetct();
    if (context.mounted) {
      _handleVendorRegister(context);
    }
  }

  Future<void> _onUpload(BuildContext context) async {
    pop(context);
    final result = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (result != null && context.mounted) {
      // await EkycServices().runFaceMatch(
      //   'https://api-us.faceplusplus.com/facepp/v3/compare',
      //   result.path,
      //   state.document!.path,
      // );

      if (context.mounted) {
        _handleVendorRegister(context);
      }
    }
  }

  void onPickFile(BuildContext context) {
    if (state.documentType == null) {
      showToast('Please select a document type');
      return;
    }
    _openFilePicker(context);
  }

  void _openFilePicker(BuildContext context) async => state = state.copyWith(
      document: await ImagePicker().pickImage(source: ImageSource.gallery));

  Future<void> _handleVendorRegister(BuildContext context) async {
    showSpinnerDialog(context, canPop: false);

    final response = await _auth.vendorRegistration(
      address: state.streetAddress,
      birthDate: state.dob!,
      city: state.localGov!,
      email: emailController.text.trim(),
      lastname: lastNameController.text.trim(),
      firstname: firstNameController.text.trim(),
      gender: state.gender!.name.title,
      identificationType: state.documentType!.replaceAll(' ', ''),
      password: password1Controller.text.trim(),
      phoneNumber: phoneNumberController.text.trim(),
      state: state.state!,
      vendorName: state.businessName,
      photoFile: state.profileImage!.path,
      identificationDocumentFile: state.document!.path,
      servicesId: state.services.map((s) => s.id).toList(),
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

  void onSkip(BuildContext context, Role role) {
    _ref.read(userProfileProvider.notifier).state = UserProfile.guestUser(role);
    pushNamedAndRemoveUntil(context, AppRoutes.navigation.routeName);
  }
}

final vendorRegistrationNotifierProvider =
    StateNotifierProvider.autoDispose<_Notifier, _State>(
        (ref) => _Notifier(ref));
