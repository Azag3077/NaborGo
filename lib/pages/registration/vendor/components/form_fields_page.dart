import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../components/text_fields.dart';
import '../../../../../constants/text_constants.dart';
import '../../../../../utils/validators.dart';
import '../provider.dart';

class FormFieldsPage extends ConsumerWidget {
  const FormFieldsPage({
    super.key,
    required this.businessNameController,
    required this.addressController,
  });

  final TextEditingController businessNameController;
  final TextEditingController addressController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegScreenProvider);
    final notifier = ref.read(vendorRegScreenProvider.notifier);

    return Column(
      children: <Widget>[
        CustomTextFormField(
          label: Work4MeText.businessName,
          hintText: Work4MeText.businessNameHintText,
          controller: businessNameController,
          onChanged: notifier.onBusinessNameChanged,
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
        ),
        ChevronButton(
          label: Work4MeText.serviceCategory,
          hintText: Work4MeText.serviceCategoryHintText,
          text: state.services.isEmpty
              ? null
              : state.services.map((s) => s.name).join(', '),
          validator: Validator.validateName,
          onPressed: () => notifier.onTapServiceType(context),
        ),
        CustomTextFormField(
          label: Work4MeText.businessAddress,
          hintText: Work4MeText.businessAddressHintText,
          controller: addressController,
          onChanged: notifier.onAddressChanged,
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          autofillHints: const [AutofillHints.addressCityAndState],
        ),
        ChevronButton(
          label: Work4MeText.city,
          hintText: Work4MeText.cityHintText,
          text: state.city,
          validator: Validator.validateName,
          onPressed: () => notifier.onTapLocalGovernment(context),
        ),
        ChevronButton(
          label: Work4MeText.state,
          hintText: Work4MeText.stateHintText,
          text: state.state,
          validator: Validator.validateName,
          onPressed: () => notifier.onTapState(context),
        ),
      ],
    );
  }
}
