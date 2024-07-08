import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/text_constants.dart';
import '../../utils/app_bar.dart';
import '../../utils/buttons.dart';
import 'components/document_page.dart';
import 'components/form_fields_page.dart';
import 'controller.dart';
import 'providers.dart';

class VendorRegistrationScreen extends ConsumerStatefulWidget
    with VendorRegistrationController {
  VendorRegistrationScreen({super.key});

  @override
  ConsumerState<VendorRegistrationScreen> createState() =>
      _VendorRegistrationScreenState();
}

class _VendorRegistrationScreenState
    extends ConsumerState<VendorRegistrationScreen> {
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

  @override
  void initState() {
    businessNameController.addListener(() => _textEditingListener(ref));
    typeOfServiceController.addListener(() => _textEditingListener(ref));
    stateController.addListener(() => _textEditingListener(ref));
    localGovernmentController.addListener(() => _textEditingListener(ref));
    streetAddressController.addListener(() => _textEditingListener(ref));
    super.initState();
  }

  @override
  void dispose() {
    _disposeTextEditingControllers();
    super.dispose();
  }

  void _disposeTextEditingControllers() {
    pageController.dispose();
    businessNameController.dispose();
    typeOfServiceController.dispose();
    stateController.dispose();
    localGovernmentController.dispose();
    streetAddressController.dispose();
  }

  void _textEditingListener(WidgetRef ref) =>
      ref.read(disableActionButtonProvider.notifier).state =
          businessNameController.text.isEmpty ||
              typeOfServiceController.text.isEmpty ||
              stateController.text.isEmpty ||
              localGovernmentController.text.isEmpty ||
              streetAddressController.text.isEmpty;

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(currentIndexProvider);
    final isValidated = ref.watch(isValidatedProvider);
    final checkboxValue = ref.watch(checkboxValueProvider);

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvoked: (_) => widget.gotoPreviousPage(pageController),
      child: Scaffold(
        appBar: const CustomAppBar(
          title: Work4MeText.vendorReg,
          subtitle: Work4MeText.vendorRegSub,
        ),
        body: Column(
          children: <Widget>[
            Expanded(
              child: PageView(
                controller: pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) =>
                    ref.read(currentIndexProvider.notifier).state = index,
                children: <Widget>[
                  FormFieldsPage(
                    formKey: formKey,
                    isValidated: isValidated,
                    checkboxValue: checkboxValue,
                    businessNameController: businessNameController,
                    typeOfServiceController: typeOfServiceController,
                    stateController: stateController,
                    localGovernmentController: localGovernmentController,
                    streetAddressController: streetAddressController,
                    onCheckBoxButton: () => ref
                        .read(checkboxValueProvider.notifier)
                        .state = !checkboxValue,
                  ),
                  DocumentPage(
                    isValidated: isValidated,
                    controller: businessNameController,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0.w),
              child: CustomFilledButton(
                text: Work4MeText.continueStr,
                // isDisabled: !checkboxValue || disableActionButton,
                isDisabled: _shouldDisable,
                onPressed: () =>
                    widget.onContinue(ref, formKey, pageController),
              ),
            ),
            SizedBox(height: 20.0.h),
          ],
        ),
      ),
    );
  }

  bool get _shouldDisable {
    final currentIndex = ref.watch(currentIndexProvider);
    final checkboxValue = ref.watch(checkboxValueProvider);
    final disableActionButton = ref.watch(disableActionButtonProvider);

    if (currentIndex == 0) {
      return !checkboxValue || disableActionButton;
    }

    return ref.read(documentPathProvider) == null;
  }
}
