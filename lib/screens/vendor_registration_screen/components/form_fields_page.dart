import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/text_constants.dart';
import '../../../utils/layout.dart';
import '../../../utils/text_fields.dart';
import '../../../utils/validators.dart';
import '../providers.dart';

class FormFieldsPage extends ConsumerWidget {
  const FormFieldsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegistrationNotifierProvider);
    final notifier = ref.read(vendorRegistrationNotifierProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(20.0).dg,
      child: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              child: Form(
                key: notifier.formKey,
                child: Column(
                  children: <Widget>[
                    CustomTextFormField(
                      labelText: Work4MeText.businessName,
                      controller: notifier.businessNameController,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      validator: Validator.validateName,
                      isValidated: state.isValidated,
                      textCapitalization: TextCapitalization.words,
                    ),
                    CustomTextFormField(
                      labelText: Work4MeText.typeOfService,
                      controller: notifier.typeOfServiceController,
                      textInputAction: TextInputAction.next,
                      validator: Validator.validateName,
                      isValidated: state.isValidated,
                      itemData: FormFieldItemData(
                        title: 'Select Service type',
                        items: List.generate(
                            10, (index) => 'Service ${index + 1}'),
                      ),
                    ),
                    CustomTextFormField(
                      labelText: Work4MeText.state,
                      controller: notifier.stateController,
                      textInputAction: TextInputAction.next,
                      validator: Validator.validateName,
                      isValidated: state.isValidated,
                      itemData: FormFieldItemData(
                        title: 'Select State',
                        items:
                            List.generate(10, (index) => 'State ${index + 1}'),
                      ),
                    ),
                    CustomTextFormField(
                      labelText: Work4MeText.localGovernment,
                      controller: notifier.localGovernmentController,
                      textInputAction: TextInputAction.next,
                      validator: Validator.validateName,
                      isValidated: state.isValidated,
                      itemData: FormFieldItemData(
                        title: 'Select Local Government',
                        items: List.generate(
                            10, (index) => 'Local Government ${index + 1}'),
                      ),
                    ),
                    CustomTextFormField(
                      labelText: Work4MeText.streetAddress,
                      hintText: Work4MeText.streetAddress,
                      controller: notifier.streetAddressController,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.done,
                      validator: Validator.validateAddress,
                      isValidated: state.isValidated,
                    ),
                    TermsAndConditionLayout(
                      value: state.checkboxValue,
                      isValidated: state.isValidated,
                      onHypertextTap: () {},
                      onPressed: notifier.toggleCheckBox,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
