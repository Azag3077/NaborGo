import 'package:country_state_city/country_state_city.dart';
import 'package:flutter/material.dart' hide State;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:inapp_flutter_kyc/inapp_flutter_kyc.dart';

import '../../components/bottom_sheet_layout.dart';
import '../../components/spinner.dart';
import '../../constants/color_constants.dart';
import '../../routers/app_routes.dart';
import '../../utils/toast.dart';
import 'components/bottom_sheet.dart';

final _statesFutureProvider =
    FutureProvider<List<State>>((_) async => await getStatesOfCountry('NG'));

final _citiesFutureProvider = FutureProvider<List<City>>((ref) async {
  final state = ref.watch(_selectedStateProvider);
  if (state == null) return List.empty();
  return await getStateCities(state.countryCode, state.isoCode);
});

final _selectedStateProvider = StateProvider<State?>((_) => null);

final _selectedCityProvider = StateProvider<City?>((_) => null);

class _State {
  _State({
    this.pageIndex = 0,
    this.businessName = '',
    this.serviceType = '',
    this.streetAddress = '',
    this.checkboxValue = false,
    this.documentType = '',
    this.document,
  });

  final int pageIndex;
  final String businessName;
  final String serviceType;
  final String streetAddress;
  final bool checkboxValue;
  final String documentType;
  final XFile? document;

  _State copyWith({
    int? pageIndex,
    String? businessName,
    String? serviceType,
    String? streetAddress,
    bool? checkboxValue,
    String? documentType,
    XFile? document,
  }) {
    return _State(
      pageIndex: pageIndex ?? this.pageIndex,
      businessName: businessName ?? this.businessName,
      serviceType: serviceType ?? this.serviceType,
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

  void updateDocumentType(String value) =>
      state = state.copyWith(documentType: value);

  bool get shouldDisable {
    if (state.pageIndex == 0) {
      return state.businessName.isEmpty ||
          state.serviceType.isEmpty ||
          _ref.read(_selectedStateProvider) == null ||
          _ref.read(_selectedCityProvider) == null ||
          state.streetAddress.isEmpty ||
          !state.checkboxValue;
    }

    return state.document == null;
  }

  bool get hasState => _ref.read(_selectedStateProvider) != null;

  Future<void> onTapState(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      elevation: 0,
      isScrollControlled: true,
      builder: (_) {
        return ListViewBottomSheet<State>(
          title: 'Select State',
          itemsAsyncValue: _statesFutureProvider,
          initialValue: _ref.read(_selectedStateProvider),
          textBuilder: (state) => state.name,
          onSelected: (state) {
            if (_ref.read(_selectedStateProvider) != state) {
              _ref.read(_selectedStateProvider.notifier).state = state;
              // _ref.read(_selectedCityProvider.notifier).state = null;
              stateController.text = state.name;
              cityController.text = '';
            }
          },
        );
      },
    );
  }

  Future<void> onTapLocalGovernment(BuildContext context) async {
    if (_ref.read(_selectedStateProvider) == null) {
      showToast('Please select a state first');
    } else {
      showModalBottomSheet(
        context: context,
        elevation: 0,
        isScrollControlled: true,
        builder: (_) {
          return ListViewBottomSheet<City>(
            title: 'Select Local Government',
            itemsAsyncValue: _citiesFutureProvider,
            initialValue: _ref.read(_selectedCityProvider),
            textBuilder: (city) => city.name,
            onSelected: (city) {
              _ref.read(_selectedCityProvider.notifier).state = city;
              cityController.text = city.name;
            },
          );
        },
      );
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

  Future<void> _performKYC(BuildContext context) async {
    final keyWordData = <String, bool>{
      'Name': false,
      'Date of Birth': true,
      'NID No': false
    };
    // final az = await EkycServices().runFaceMatch(
    //   'https://www.google.com',
    //   'selfieImagePath',
    //   'scannedImagePath',
    // );
    showSpinnerDialog(context, canPop: false);
    final az = await EkycServices().livenessDetct();
    // final az = await EkycServices().openImageScanner(keyWordData);
    print(az);
    await Future.delayed(const Duration(seconds: 2));
    if (context.mounted) {
      pushReplacementNamed(context, AppRoutes.successful.routeName);
    }
  }

  Future<void> _onTakeAPicture(BuildContext context) async {
    pop(context);
    _performKYC(context);
    return;
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {}
  }

  Future<void> _onUpload(BuildContext context) async {
    pop(context);
    final result = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (result != null && context.mounted) {
      showSpinnerDialog(context, canPop: false);
      await EkycServices().runFaceMatch(
        'https://api-us.faceplusplus.com/facepp/v3/compare',
        result.path,
        state.document!.path,
      );

      if (context.mounted) {
        pushReplacementNamed(context, AppRoutes.successful.routeName);
      }
    }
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

class Azag extends ConsumerWidget {
  const Azag({
    super.key,
    required this.selectedState,
    // required this.citiesAsyncValue,
  });

  final String selectedState;

  // final AsyncValue<List<City>> citiesAsyncValue;

  Widget _buildSpinner() {
    return Padding(
      padding: EdgeInsets.all(50.0.sp),
      child: Center(
        child: CircularProgressIndicator(
          backgroundColor: epicBlue,
          color: epicBlueSecondary,
          strokeWidth: 3,
        ),
      ),
    );
  }

  Widget _buildNoItemLayout() {
    return Container(
      height: 200.0.h,
      padding: EdgeInsets.all(50.0.sp),
      alignment: Alignment.center,
      child: const Text('No item to select from'),
    );
  }

  Widget _buildError(Object obj, StackTrace stackTrace) {
    return Container(
      height: 200.0.h,
      alignment: Alignment.center,
      padding: EdgeInsets.all(50.0.sp),
      child: const Text(
        'An error occurred while fetching the data. '
        'Please try again',
      ),
    );
  }

  Widget _buildItems(List<City> cities) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: cities.length,
      itemBuilder: (BuildContext context, int index) {
        final city = cities.elementAt(index);
        return ListTile(
          // onTap: () => onSelected(item),
          title: Text(city.name),
          trailing: IgnorePointer(
            child: Radio(
              value: city,
              groupValue: selectedState,
              onChanged: (_) {},
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final citiesAsyncValue = ref.watch(_citiesFutureProvider);
    return BottomSheetLayout(
      title: 'Select Local Government',
      contentPadding: EdgeInsets.symmetric(horizontal: 8.0.w),
      content: citiesAsyncValue.when(
        data: (cities) {
          // Never going to occur because the button is block
          // To Make sure user selects a state before proceeding.
          if (cities == null) {
            return Container(
              height: 200.0.h,
              alignment: Alignment.center,
              padding: EdgeInsets.all(50.0.sp),
              child: const Text('State has not be selected'),
            );
          }
          if (cities.isEmpty) {
            // if (true) {
            return _buildNoItemLayout();
          }
          return _buildItems(cities);
        },
        error: _buildError,
        loading: _buildSpinner,
      ),
    );
  }
}

class ListViewBottomSheet<T> extends ConsumerWidget {
  const ListViewBottomSheet({
    super.key,
    required this.title,
    required this.itemsAsyncValue,
    required this.onSelected,
    required this.textBuilder,
    required this.initialValue,
  });

  final String title;

  // final AsyncValue<List<T>> itemsAsyncValue;
  final FutureProvider<List<T>> itemsAsyncValue;
  final ValueChanged<T> onSelected;
  final String Function(T t) textBuilder;
  final T? initialValue;

  Widget _buildSpinner() {
    return Padding(
      padding: EdgeInsets.all(50.0.sp),
      child: Center(
        child: CircularProgressIndicator(
          backgroundColor: epicBlue,
          color: epicBlueSecondary,
          strokeWidth: 3,
        ),
      ),
    );
  }

  Widget _buildNoItemLayout() {
    return Container(
      height: 200.0.h,
      padding: EdgeInsets.all(50.0.sp),
      alignment: Alignment.center,
      child: const Text('No item to select from'),
    );
  }

  Widget _buildError(Object obj, StackTrace stackTrace) {
    return Container(
      height: 200.0.h,
      alignment: Alignment.center,
      padding: EdgeInsets.all(50.0.sp),
      child: const Text(
        'An error occurred while fetching the data. '
        'Please try again',
      ),
    );
  }

  void _onSelected(BuildContext context, T item) {
    onSelected.call(item);
    pop(context);
  }

  Widget _buildItems(List<T> items) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: items.length,
      itemBuilder: (BuildContext context, int index) {
        final item = items.elementAt(index);
        return ListTile(
          onTap: () => _onSelected(context, item),
          title: Text(textBuilder(item)),
          trailing: IgnorePointer(
            child: Radio(
              value: item,
              groupValue: initialValue,
              onChanged: (_) {},
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BottomSheetLayout(
      title: title,
      contentPadding: EdgeInsets.symmetric(horizontal: 8.0.w),
      content: ref.watch(itemsAsyncValue).when(
            data: (items) {
              if (items.isEmpty) {
                return _buildNoItemLayout();
              }
              // return Text('Azag');
              return _buildItems(items);
            },
            error: _buildError,
            loading: _buildSpinner,
          ),
    );
  }
}
