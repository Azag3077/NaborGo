import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/text_fields.dart';
import '../../../../utils/validators.dart';
import '../provider.dart';

class BankDetailsFormField extends ConsumerWidget {
  const BankDetailsFormField({
    super.key,
    this.bankName,
    required this.controller,
    required this.onChanged,
  });

  final String? bankName;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegScreenProvider);
    final notifier = ref.read(vendorRegScreenProvider.notifier);

    return AutofillGroup(
      child: Column(
        children: <Widget>[
          ChevronButton(
            label: 'Bank Name',
            hintText: 'Select your bank',
            text: bankName,
            // text: state.services.isEmpty
            validator: Validator.validateName,
            onPressed: () => notifier.onBankName(context),
          ),
          CustomTextFormField(
            label: 'Account Number',
            hintText: 'Enter account number',
            controller: controller,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            keyboardType: TextInputType.number,
            onChanged: onChanged,
            maxLength: 10,
          ),
        ],
      ),
    );
  }
}
