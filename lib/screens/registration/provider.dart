// import 'package:country_state_city/country_state_city.dart';
// import 'package:flutter/material.dart' hide State;
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:image_picker/image_picker.dart';
//
// import '../../api_services/models/service.dart';
// import '../../api_services/service.dart';
// import '../../components/list_view.dart';
// import '../../components/spinner.dart';
// import '../../core/extensions/string.dart';
// import '../../routers/app_routes.dart';
// import '../../utils/enums.dart';
// import '../../utils/toast.dart';
// import 'components/bottom_sheet.dart';
//
// final _servicesFutureProvider = FutureProvider<List<Service>>(
//         (_) async => await ApiServices.services.getServices() ?? []);
//
// final documentTypeFutureProviderAz = FutureProvider<List<String>>(
//         (_) =>
//         DocumentType.values.map((e) => e.name.camelCaseToWords).toList());
//
// final _statesFutureProvider =
// FutureProvider<List<State>>((_) async => await getStatesOfCountry('NG'));
//
// final _citiesFutureProvider = FutureProvider<List<City>>((ref) async {
//   final state = ref.watch(_selectedStateProvider);
//   if (state == null) return List.empty();
//   return await getStateCities(state.countryCode, state.isoCode);
// });
//
// final _selectedStateProvider = StateProvider<State?>((_) => null);
//
// final _selectedCityProvider = StateProvider<City?>((_) => null);
//
// class _State {
//   _State({
//     // GENERAL
//     this.pageIndex = 0,
//
//     // FOR PAGE 1
//     this.disableActionButton = true,
//     this.obscureText = true,
//     this.businessName = '',
//     this.serviceType,
//     this.state,
//     this.localGov,
//     this.streetAddress = '',
//     this.checkboxValue = false,
//
//     // FOR PAGE 2
//     this.documentType,
//     this.document,
//   });
//
//   // GENERAL
//   final int pageIndex;
//
//   // FOR PAGE 1
//   final bool disableActionButton;
//   final bool obscureText;
//   final String businessName;
//   final Service? serviceType;
//   final String? state;
//   final String? localGov;
//   final String streetAddress;
//   final bool checkboxValue;
//
//   // FOR PAGE 1
//   final String? documentType;
//   final XFile? document;
//
//   _State copyWith({
//     int? pageIndex,
//     String? businessName,
//     Service? serviceType,
//     String? state,
//     String? localGov,
//     String? streetAddress,
//     bool? checkboxValue,
//     bool? disableActionButton,
//     bool? obscureText,
//     String? documentType,
//     XFile? document,
//     bool removeCity = false,
//   }) {
//     return _State(
//       pageIndex: pageIndex ?? this.pageIndex,
//       businessName: businessName ?? this.businessName,
//       serviceType: serviceType ?? this.serviceType,
//       state: state ?? this.state,
//       localGov: removeCity ? null : localGov ?? this.localGov,
//       streetAddress: streetAddress ?? this.streetAddress,
//       checkboxValue: checkboxValue ?? this.checkboxValue,
//       disableActionButton: disableActionButton ?? this.disableActionButton,
//       obscureText: obscureText ?? this.obscureText,
//       documentType: documentType ?? this.documentType,
//       document: document ?? this.document,
//     );
//   }
// }
//
// class VendorRegistrationNotifier extends StateNotifier<_State> {
//   VendorRegistrationNotifier(this._ref) : super(_State()) {
//     _initState();
//   }
//
//   final StateNotifierProviderRef _ref;
//
//   final _duration = const Duration(milliseconds: 300);
//   final _curve = Curves.ease;
//
//   final pageController = PageController();
//
//   // Page 1 Controllers
//   final businessNameController = TextEditingController();
//   final streetAddressController = TextEditingController();
//
//   void _initState() {
//     firstNameController.addListener(_textEditingListener);
//     lastNameController.addListener(_textEditingListener);
//     emailController.addListener(_textEditingListener);
//     phoneNumberController.addListener(_textEditingListener);
//     password1Controller.addListener(_textEditingListener);
//     password2Controller.addListener(_textEditingListener);
//
//     businessNameController.addListener(_businessNameControllerListener);
//     streetAddressController.addListener(_streetAddressControllerListener);
//   }
//
//   final firstNameController = TextEditingController();
//   final lastNameController = TextEditingController();
//   final emailController = TextEditingController();
//   final phoneNumberController = TextEditingController();
//   final password1Controller = TextEditingController();
//   final password2Controller = TextEditingController();
//
//   void _textEditingListener() {
//     final shouldDisable = firstNameController.text.isEmpty ||
//         lastNameController.text.isEmpty ||
//         emailController.text.isEmpty ||
//         phoneNumberController.text.isEmpty ||
//         password1Controller.text.isEmpty ||
//         password2Controller.text.isEmpty;
//     state = state.copyWith(disableActionButton: shouldDisable);
//   }
//
//   @override
//   void dispose() {
//     // Dispose controllers
//     firstNameController.dispose();
//     lastNameController.dispose();
//     emailController.dispose();
//     phoneNumberController.dispose();
//     password1Controller.dispose();
//     password2Controller.dispose();
//
//     pageController.dispose();
//     businessNameController.dispose();
//     streetAddressController.dispose();
//
//     // Dispose controllers listener
//     businessNameController.removeListener(_businessNameControllerListener);
//     streetAddressController.removeListener(_streetAddressControllerListener);
//     super.dispose();
//   }
//
//   void _businessNameControllerListener() =>
//       state = state.copyWith(businessName: businessNameController.text);
//
//   void _streetAddressControllerListener() =>
//       state = state.copyWith(streetAddress: streetAddressController.text);
//
//   void updateServiceType(Service value) =>
//       state = state.copyWith(serviceType: value);
//
//   void updateDocumentType(String value) =>
//       state = state.copyWith(documentType: value);
//
//   bool get shouldDisable {
//     if (state.pageIndex == 0) {
//       return state.businessName.isEmpty ||
//           state.serviceType == null ||
//           state.state == null ||
//           state.localGov == null ||
//           state.streetAddress.isEmpty ||
//           !state.checkboxValue;
//     }
//
//     return state.document == null;
//   }
//
//   bool get hasState => state.state != null;
//
//   Future<void> onTapServiceType(BuildContext context) async {
//     showModalBottomSheet(
//       context: context,
//       elevation: 0,
//       isScrollControlled: true,
//       builder: (_) {
//         return ListViewBottomSheet<Service>(
//           title: 'Select Service type',
//           itemsAsyncValue: _servicesFutureProvider,
//           initialValue: state.serviceType,
//           textBuilder: (s) => s.name,
//           onSelected: (selectedService) =>
//           state = state.copyWith(serviceType: selectedService),
//         );
//       },
//     );
//   }
//
//   Future<void> onTapState(BuildContext context) async {
//     showModalBottomSheet(
//       context: context,
//       elevation: 0,
//       isScrollControlled: true,
//       builder: (_) {
//         return ListViewBottomSheet<State>(
//           title: 'Select State',
//           itemsAsyncValue: _statesFutureProvider,
//           initialValue: _ref.read(_selectedStateProvider),
//           textBuilder: (state) => state.name,
//           onSelected: (state) {
//             if (_ref.read(_selectedStateProvider) != state) {
//               _ref
//                   .read(_selectedStateProvider.notifier)
//                   .state = state;
//               this.state = this.state.copyWith(state: state.name);
//               this.state = this.state.copyWith(removeCity: true);
//             }
//           },
//         );
//       },
//     );
//   }
//
//   Future<void> onTapLocalGovernment(BuildContext context) async {
//     if (state.state == null) {
//       showToast('Please select a state first');
//     } else {
//       showModalBottomSheet(
//         context: context,
//         elevation: 0,
//         isScrollControlled: true,
//         builder: (_) {
//           return ListViewBottomSheet<City>(
//             title: 'Select Local Government',
//             itemsAsyncValue: _citiesFutureProvider,
//             initialValue: _ref.read(_selectedCityProvider),
//             textBuilder: (city) => city.name,
//             onSelected: (city) {
//               _ref
//                   .read(_selectedCityProvider.notifier)
//                   .state = city;
//               state = state.copyWith(localGov: city.name);
//             },
//           );
//         },
//       );
//     }
//   }
//
//   Future<void> onTapDocumentType(BuildContext context) async {
//     showModalBottomSheet(
//       context: context,
//       elevation: 0,
//       isScrollControlled: true,
//       builder: (_) {
//         return ListViewBottomSheet<String>(
//           title: 'Choose Identity Type',
//           itemsAsyncValue: documentTypeFutureProviderAz,
//           initialValue: state.documentType,
//           onSelected: (value) => state = state.copyWith(documentType: value),
//         );
//       },
//     );
//   }
//
//   void updatePageIndex(int index) => state = state.copyWith(pageIndex: index);
//
//   void toggleCheckBox() =>
//       state = state.copyWith(checkboxValue: !state.checkboxValue);
//
//   void toggleObscureText() =>
//       state = state.copyWith(obscureText: !state.obscureText);
//
//   void gotoNextPage() =>
//       pageController.nextPage(duration: _duration, curve: _curve);
//
//   void gotoPreviousPage() =>
//       pageController.previousPage(duration: _duration, curve: _curve);
//
//   Future<void> onContinue(BuildContext context) async {
//     if (state.pageIndex == 0) {
//       gotoNextPage();
//     } else if (state.pageIndex == 1) {
//       showModalBottomSheet(
//         context: context,
//         builder: (_) {
//           return KYCBottomSheet(
//             onTakeAPicture: () => _onTakeAPicture(context),
//             onUpload: () => _onUpload(context),
//           );
//         },
//       );
//     }
//   }
//
//   Future<void> _onTakeAPicture(BuildContext context) async {
//     pop(context);
//     // final keyWordData = <String, bool>{
//     //   'Name': false,
//     //   'Date of Birth': true,
//     //   'NID No': false
//     // };
//     // final az = await EkycServices().runFaceMatch(
//     //   'https://www.google.com',
//     //   'selfieImagePath',
//     //   'scannedImagePath',
//     // );
//     // await EkycServices().livenessDetct();
//     if (context.mounted) {
//       _registerUser(context);
//     }
//   }
//
//   Future<void> _onUpload(BuildContext context) async {
//     pop(context);
//     final result = await ImagePicker().pickImage(source: ImageSource.gallery);
//
//     if (result != null && context.mounted) {
//       // await EkycServices().runFaceMatch(
//       //   'https://api-us.faceplusplus.com/facepp/v3/compare',
//       //   result.path,
//       //   state.document!.path,
//       // );
//
//       if (context.mounted) {
//         _registerUser(context);
//       }
//     }
//   }
//
//   void onPickFile(BuildContext context) {
//     if (state.documentType == null) {
//       showToast('Please select a document type');
//       return;
//     }
//     _openFilePicker(context);
//   }
//
//   Future<void> _openFilePicker(BuildContext context) async {
//     final picker = ImagePicker();
//     final image = await picker.pickImage(source: ImageSource.gallery);
//
//     if (image != null) {
//       state = state.copyWith(document: image);
//     }
//   }
//
//   void _registerUser(BuildContext context) {
//     showSpinnerDialog(context, canPop: false);
//
//     final result = ApiServices.auth.vendorRegistration(
//       address: state.streetAddress,
//       birthDate: DateTime.now(),
//       city: state.localGov!,
//       email: state.state!,
//       lastname: lastNameController.text.trim(),
//       firstname: firstNameController.text.trim(),
//       gender: 'gender',
//       identificationType: 'identificationType',
//       password: password1Controller.text.trim(),
//       phoneNumber: phoneNumberController.text.trim(),
//       state: state.state!,
//       vendorName: state.businessName,
//       photoFile: '',
//       identificationDocumentFile: state.document!.path,
//       servicesId: [],
//     );
//     // pushReplacementNamed(context, AppRoutes.successful.routeName);
//   }
// }
//
// final vendorRegistrationNotifierProvider =
// StateNotifierProvider.autoDispose<VendorRegistrationNotifier, _State>(
//         (ref) => VendorRegistrationNotifier(ref));
