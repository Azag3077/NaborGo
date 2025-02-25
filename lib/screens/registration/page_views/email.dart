import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../components/text_fields.dart';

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
  });

  final FieldType type;
  final TextEditingController controller;
  final TextEditingController? controller2;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onChanged2;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final String hintText;
    late final TextInputType keyboardType;
    int? maxLength;
    List<TextInputFormatter>? inputFormatters;

    switch (type) {
      case FieldType.email:
        label = 'Email';
        hintText = 'Enter email';
        keyboardType = TextInputType.emailAddress;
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
      case FieldType.password:
        label = 'Password';
        hintText = 'Enter password';
        keyboardType = TextInputType.none;
    }

    return Column(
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
        ),
        if (type == FieldType.name)
          CustomTextFormField(
            label: 'First Name',
            hintText: 'Enter your firstname',
            controller: controller2,
            keyboardType: keyboardType,
            onChanged: onChanged2,
          ),
      ],
    );
  }
}
