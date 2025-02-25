import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text_fields.dart';

enum FieldType { email, phone, password }

class RegFormField extends StatelessWidget {
  const RegFormField({
    super.key,
    required this.type,
    required this.controller,
    required this.onChanged,
  });
  final FieldType type;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final String hintText;
    late final TextInputType keyboardType;

    switch (type) {
      case FieldType.email:
        label = 'Email';
        hintText = 'Enter email';
        keyboardType = TextInputType.emailAddress;
      case FieldType.phone:
        label = 'Phone';
        hintText = 'Enter phone';
        keyboardType = TextInputType.phone;
      case FieldType.password:
        label = 'Password';
        hintText = 'Enter password';
        keyboardType = TextInputType.none;
    }

    return Padding(
      padding: EdgeInsets.all(24.0.sp),
      child: CustomTextFormField(
        label: label,
        hintText: hintText,
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
      ),
    );
  }
}
