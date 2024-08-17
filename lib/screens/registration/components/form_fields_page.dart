import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/layout.dart';
import '../../../components/text_fields.dart';
import '../../../constants/text_constants.dart';
import '../../../utils/validators.dart';
import '../provider.dart';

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
              child: Column(
                children: <Widget>[
                  CustomTextFormField(
                    labelText: Work4MeText.businessName,
                    hintText: Work4MeText.businessName,
                    controller: notifier.businessNameController,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                  ),
                  ChevronButton(
                    label: Work4MeText.typeOfService,
                    text: state.serviceType,
                    validator: Validator.validateName,
                    onPressed: () => notifier.onTapServiceType(context),
                  ),
                  ChevronButton(
                    label: Work4MeText.state,
                    text: state.state,
                    validator: Validator.validateName,
                    onPressed: () => notifier.onTapState(context),
                  ),
                  ChevronButton(
                    label: Work4MeText.localGovernment,
                    text: state.localGov,
                    validator: Validator.validateName,
                    onPressed: () => notifier.onTapLocalGovernment(context),
                  ),
                  CustomTextFormField(
                    labelText: Work4MeText.streetAddress,
                    hintText: Work4MeText.streetAddress,
                    controller: notifier.streetAddressController,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.done,
                    validator: Validator.validateAddress,
                  ),
                  TermsAndConditionLayout(
                    value: state.checkboxValue,
                    onHypertextTap: () {},
                    onPressed: notifier.toggleCheckBox,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
