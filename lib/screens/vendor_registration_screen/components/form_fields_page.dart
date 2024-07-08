import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/text_constants.dart';
import '../../../utils/text_fields.dart';
import '../../../utils/validators.dart';
import '../../../utils/layout.dart';

class FormFieldsPage extends StatelessWidget {
  const FormFieldsPage({
    super.key,
    required this.isValidated,
    required this.checkboxValue,
    required this.onCheckBoxButton,
    required this.formKey,
    required this.businessNameController,
    required this.typeOfServiceController,
    required this.stateController,
    required this.localGovernmentController,
    required this.streetAddressController,
  });
  final bool isValidated;
  final bool checkboxValue;
  final VoidCallback onCheckBoxButton;
  final GlobalKey<FormState> formKey;
  final TextEditingController businessNameController;
  final TextEditingController typeOfServiceController;
  final TextEditingController stateController;
  final TextEditingController localGovernmentController;
  final TextEditingController streetAddressController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0).dg,
      child: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  children: <Widget>[
                    CustomTextFormField(
                      labelText: Work4MeText.businessName,
                      controller: businessNameController,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      validator: Validator.validateName,
                      isValidated: isValidated,
                      textCapitalization: TextCapitalization.words,
                    ),
                    CustomTextFormField(
                      labelText: Work4MeText.typeOfService,
                      controller: typeOfServiceController,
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
                      controller: stateController,
                      textInputAction: TextInputAction.next,
                      validator: Validator.validateName,
                      isValidated: isValidated,
                      itemData: FormFieldItemData(
                        title: 'Select State',
                        items:
                            List.generate(10, (index) => 'State ${index + 1}'),
                      ),
                    ),
                    CustomTextFormField(
                      labelText: Work4MeText.localGovernment,
                      controller: localGovernmentController,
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
                      hintText: Work4MeText.streetAddress,
                      controller: streetAddressController,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.done,
                      validator: Validator.validateAddress,
                      isValidated: isValidated,
                    ),
                    TermsAndConditionLayout(
                      value: checkboxValue,
                      isValidated: isValidated,
                      onHypertextTap: () {},
                      onPressed: onCheckBoxButton,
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
