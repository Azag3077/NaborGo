import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../components/text_fields.dart';
import 'progress_bar.dart';

enum FieldType { email, phone, name, password }

class RegFormField extends StatelessWidget {
  const RegFormField({
    super.key,
    required this.type,
    required this.controller,
    required this.onChanged,
    this.controller2,
    this.onChanged2,
    this.suffixIcon,
    this.text,
    this.obscureText = false,
  });

  final FieldType type;
  final TextEditingController controller;
  final TextEditingController? controller2;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onChanged2;
  final Widget? suffixIcon;
  final String? text;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final String hintText;
    late final TextInputType keyboardType;
    int? maxLength;
    List<TextInputFormatter>? inputFormatters;
    TextCapitalization textCapitalization = TextCapitalization.none;
    Iterable<String>? autofillHints;

    switch (type) {
      case FieldType.email:
        label = 'Email';
        hintText = 'Enter email';
        keyboardType = TextInputType.emailAddress;
        autofillHints = [AutofillHints.email];
      case FieldType.phone:
        label = 'Phone';
        hintText = 'Enter phone';
        keyboardType = TextInputType.phone;
        maxLength = 11;
        inputFormatters = [FilteringTextInputFormatter.digitsOnly];
      case FieldType.name:
        label = 'First Name';
        hintText = 'Enter your firstname';
        keyboardType = TextInputType.name;
        textCapitalization = TextCapitalization.words;
        autofillHints = [AutofillHints.familyName];
      case FieldType.password:
        label = 'Password';
        hintText = 'Enter password';
        keyboardType = TextInputType.visiblePassword;
    }

    return AutofillGroup(
      child: Column(
        children: <Widget>[
          CustomTextFormField(
            label: label,
            hintText: hintText,
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
            maxLength: maxLength,
            suffixIcon: suffixIcon,
            obscureText: obscureText,
            textCapitalization: textCapitalization,
            autofillHints: autofillHints,
            textInputAction: TextInputAction.next,
          ),
          if (type == FieldType.password)
            PasswordStrengthProgressBar(controller.text),
          if (type == FieldType.name)
            CustomTextFormField(
              label: 'Last Name',
              hintText: 'Enter your lastname',
              controller: controller2,
              keyboardType: keyboardType,
              onChanged: onChanged2,
              textCapitalization: textCapitalization,
              autofillHints: const [AutofillHints.givenName],
            ),
        ],
      ),
    );
  }
}
