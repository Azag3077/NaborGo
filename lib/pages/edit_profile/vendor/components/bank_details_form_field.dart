import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../components/text_fields.dart';

class BankDetailsFormField extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Column(
        children: <Widget>[
          ChevronButton(
            label: 'Bank Name',
            hintText: 'Select your bank',
            text: bankName,
            onPressed: () {},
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
