import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/router.dart';
import '../../utils/toast.dart';
import 'components/bottom_sheet.dart';

class _State {
  _State({
    this.pageIndex = 0,
    this.isValidated = false,
    this.checkboxValue = false,
    this.password1ObscureText = true,
    this.password2ObscureText = true,
    this.disableActionButton = true,
    this.documentPath,
  });

  final int pageIndex;
  final bool isValidated;
  final bool checkboxValue;
  final bool password1ObscureText;
  final bool password2ObscureText;
  final bool disableActionButton;
  final String? documentPath;

  _State copyWith({
    int? pageIndex,
    bool? isValidated,
    bool? checkboxValue,
    bool? password1ObscureText,
    bool? password2ObscureText,
    bool? disableActionButton,
    String? documentPath,
  }) {
    return _State(
      pageIndex: pageIndex ?? this.pageIndex,
      isValidated: isValidated ?? this.isValidated,
      checkboxValue: checkboxValue ?? this.checkboxValue,
      password1ObscureText: password1ObscureText ?? this.password1ObscureText,
      password2ObscureText: password2ObscureText ?? this.password2ObscureText,
      disableActionButton: disableActionButton ?? this.disableActionButton,
      documentPath: documentPath ?? this.documentPath,
    );
  }
}

class VendorRegistrationNotifier extends StateNotifier<_State> {
  VendorRegistrationNotifier() : super(_State()) {
    _initState();
  }

  final _duration = const Duration(milliseconds: 300);
  final _curve = Curves.ease;

  final formKey = GlobalKey<FormState>();
  final pageController = PageController();

  // Page 1 Controllers
  final businessNameController = TextEditingController();
  final typeOfServiceController = TextEditingController();
  final stateController = TextEditingController();
  final localGovernmentController = TextEditingController();
  final streetAddressController = TextEditingController();

  // Page 2 Controller
  final identityController = TextEditingController();

  void _initState() {
    businessNameController.addListener(_textEditingListener);
    typeOfServiceController.addListener(_textEditingListener);
    stateController.addListener(_textEditingListener);
    localGovernmentController.addListener(_textEditingListener);
    streetAddressController.addListener(_textEditingListener);
  }

  @override
  void dispose() {
    // Dispose controllers
    pageController.dispose();
    businessNameController.dispose();
    typeOfServiceController.dispose();
    stateController.dispose();
    localGovernmentController.dispose();
    streetAddressController.dispose();

    // Dispose controllers listener
    businessNameController.addListener(_textEditingListener);
    typeOfServiceController.addListener(_textEditingListener);
    stateController.addListener(_textEditingListener);
    localGovernmentController.addListener(_textEditingListener);
    streetAddressController.addListener(_textEditingListener);
    super.dispose();
  }

  void _textEditingListener() {
    final disableActionButton = businessNameController.text.isEmpty ||
        typeOfServiceController.text.isEmpty ||
        stateController.text.isEmpty ||
        localGovernmentController.text.isEmpty ||
        streetAddressController.text.isEmpty;
    state = state.copyWith(disableActionButton: disableActionButton);
  }

  bool get shouldDisable {
    if (state.pageIndex == 0) {
      return !state.checkboxValue || state.disableActionButton;
    }

    return state.documentPath == null;
  }

  void updatePageIndex(int index) => state = state.copyWith(pageIndex: index);

  void toggleCheckBox() =>
      state = state.copyWith(checkboxValue: !state.checkboxValue);

  void gotoNextPage(PageController pageController) =>
      pageController.nextPage(duration: _duration, curve: _curve);

  void gotoPreviousPage() =>
      pageController.previousPage(duration: _duration, curve: _curve);

  Future<void> onContinue(BuildContext context) async {
    if (state.pageIndex == 0) {
      _validatePage1(context, formKey, pageController);
    } else if (state.pageIndex == 1) {
      _validatePage2(context);
    }
  }

  void _validatePage1(
    BuildContext context,
    GlobalKey<FormState> formKey,
    PageController pageController,
  ) {
    state = state.copyWith(isValidated: true);

    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }

    gotoNextPage(pageController);

    state = state.copyWith(isValidated: false);
  }

  Future<void> _validatePage2(BuildContext context) async {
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

  void _onTakeAPicture(BuildContext context) {
    pop(context);
  }

  Future<void> _onUpload(BuildContext context) async {
    pop(context);
    final result = await FilePicker.platform.pickFiles(type: FileType.image);

    if (result != null) {}
  }

  void onPickFile(BuildContext context) {
    if (identityController.text.isEmpty) {
      showToast('Please select a document type');
      return;
    }
    _openFilePicker(context);
  }

  Future<void> _openFilePicker(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);

    if (result != null) {
      state = state.copyWith(documentPath: result.paths.first);
    }
  }
}

final vendorRegistrationNotifierProvider =
    StateNotifierProvider.autoDispose<VendorRegistrationNotifier, _State>(
        (_) => VendorRegistrationNotifier());
