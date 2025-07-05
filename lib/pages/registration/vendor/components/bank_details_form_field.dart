import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/text_fields.dart';
import '../../../../utils/validators.dart';
import '../provider.dart';

class BankDetailsFormField extends ConsumerWidget {
  const BankDetailsFormField({
    super.key
  });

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
            text: state.bankName,
            validator: Validator.validateName,
            onPressed: () => notifier.onBankName(context),
          ),
          CustomTextFormField(
            label: 'Account Number',
            hintText: 'Enter account number',
            initialValue: state.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            keyboardType: TextInputType.number,
            onChanged: notifier.onPhoneChanged,
            maxLength: 10,
          ),
        ],
      ),
    );
  }
}
