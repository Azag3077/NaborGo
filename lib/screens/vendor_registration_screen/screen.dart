import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/text_constants.dart';
import '../../utils/app_bar.dart';
import '../../utils/buttons.dart';
import '../../utils/text_fields.dart';
import '../../utils/validators.dart';
import 'components/layout.dart';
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
  @override
  void initState() {
    widget.initializeTextEditingListener(ref);
    super.initState();
  }

  @override
  void dispose() {
    widget.disposeTextEditingControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isValidated = ref.watch(isValidatedProvider);
    final checkboxValue = ref.watch(checkboxValueProvider);
    final disableActionButton = ref.watch(disableActionButtonProvider);

    return Scaffold(
      appBar: const CustomAppBar(
        title: Work4MeText.vendorReg,
        subtitle: Work4MeText.vendorRegSub,
      ),
      body: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: widget.formKey,
                  child: Column(
                    children: <Widget>[
                      CustomTextFormField(
                        labelText: Work4MeText.businessName,
                        controller: widget.businessNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validateName,
                        isValidated: isValidated,
                        textCapitalization: TextCapitalization.words,
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.typeOfService,
                        controller: widget.typeOfServiceController,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validateName,
                        isValidated: isValidated,
                        itemData: FormFieldItemData(
                          title: 'Select Service type',
                          items: List.generate(
                              10, (index) => 'Service ${index + 1}'),
                        ),
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.state,
                        controller: widget.stateController,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validateName,
                        isValidated: isValidated,
                        itemData: FormFieldItemData(
                          title: 'Select State',
                          items: List.generate(
                              10, (index) => 'State ${index + 1}'),
                        ),
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.localGovernment,
                        controller: widget.localGovernmentController,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validateName,
                        isValidated: isValidated,
                        itemData: FormFieldItemData(
                          title: 'Select Local Government',
                          items: List.generate(
                              10, (index) => 'Local Government ${index + 1}'),
                        ),
                      ),
                      CustomTextFormField(
                        labelText: Work4MeText.streetAddress,
                        controller: widget.streetAddressController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.done,
                        validator: Validator.validateAddress,
                        isValidated: isValidated,
                      ),
                      TermsAndConditionLayout(
                        value: checkboxValue,
                        isValidated: isValidated,
                        onHypertextTap: () {},
                        onPressed: () => ref
                            .read(checkboxValueProvider.notifier)
                            .state = !checkboxValue,
                      ),
                      SizedBox(height: 40.h),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.0.h),
            CustomFilledButton(
              text: Work4MeText.register,
              isDisabled: !checkboxValue || disableActionButton,
              onPressed: () => widget.onRegister(ref),
            ),
          ],
        ),
      ),
    );
  }
}
