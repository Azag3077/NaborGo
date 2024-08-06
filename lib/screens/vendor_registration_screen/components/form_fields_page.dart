import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/layout.dart';
import '../../../components/text_fields.dart';
import '../../../components/validators.dart';
import '../../../constants/text_constants.dart';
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
                  CustomTextFormField(
                    labelText: Work4MeText.typeOfService,
                    controller: notifier.serviceTypeController,
                    itemData: FormFieldItemData(
                      title: 'Select Service type',
                      onSelected: notifier.updateServiceType,
                      items:
                          List.generate(10, (index) => 'Service ${index + 1}'),
                    ),
                  ),
                  CustomTextFormField(
                    labelText: Work4MeText.state,
                    controller: notifier.stateController,
                    itemData: FormFieldItemData(
                      title: 'Select State',
                      onSelected: notifier.updateState,
                      items: notifier.statesAsyncValue.value
                          ?.map((e) => e.name)
                          .toList(),
                    ),
                  ),
                  CustomTextFormField(
                    labelText: Work4MeText.localGovernment,
                    controller: notifier.cityController,
                    canRequestFocus: state.selectedState.isNotEmpty,
                    onTap: notifier.onTapLocalGovernment,
                    itemData: FormFieldItemData(
                      title: 'Select Local Government',
                      items: notifier.citiesAsyncValue?.value
                          ?.map((e) => e.name)
                          .toList(),
                      onSelected: notifier.updateCity,
                    ),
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
