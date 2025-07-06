import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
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
    this.controller3,
    this.onChanged3,
    this.togglePasswordVisibility,
    this.passwordIsConfirmed = false,
    this.text,
    this.obscureText = false,
  });

  final FieldType type;
  final TextEditingController controller;
  final TextEditingController? controller2;
  final TextEditingController? controller3;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onChanged2;
  final ValueChanged<String>? onChanged3;
  final VoidCallback? togglePasswordVisibility;
  final String? text;
  final bool obscureText;
  final bool passwordIsConfirmed;

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final String hintText;
    late final IconData labelIcon;
    late final TextInputType keyboardType;
    int? maxLength;
    List<TextInputFormatter>? inputFormatters;
    TextCapitalization textCapitalization = TextCapitalization.none;
    Iterable<String>? autofillHints;

    switch (type) {
      case FieldType.email:
        label = 'Email';
        hintText = 'Enter email';
        labelIcon = Icons.email;
        keyboardType = TextInputType.emailAddress;
        autofillHints = [AutofillHints.email];
      case FieldType.phone:
        label = 'Phone';
        hintText = 'Enter phone';
        labelIcon = Icons.phone;
        keyboardType = TextInputType.phone;
        maxLength = 11;
        inputFormatters = [FilteringTextInputFormatter.digitsOnly];
      case FieldType.name:
        label = 'First Name';
        labelIcon = Icons.account_circle;
        hintText = 'Enter your firstname';
        keyboardType = TextInputType.name;
        textCapitalization = TextCapitalization.words;
        autofillHints = [AutofillHints.familyName];
      case FieldType.password:
        label = 'Password';
        labelIcon = Icons.lock;
        hintText = 'Enter password';
        keyboardType = TextInputType.visiblePassword;
    }

    return AutofillGroup(
      child: Column(
        children: <Widget>[
          if (type == FieldType.email) ...[
            CustomTextFormField(
              label: 'Email',
              hintText: 'Enter email',
              labelIcon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.next,
            ),
            CustomTextFormField(
              label: 'Password',
              labelIcon: Icons.lock,
              hintText: 'Enter password',
              keyboardType: TextInputType.visiblePassword,
              controller: controller2,
              onChanged: onChanged2,
              obscureText: obscureText,
              textInputAction: TextInputAction.next,
              suffixIcon: IconButton(
                onPressed: togglePasswordVisibility,
                icon: SvgPicture.asset(
                  obscureText
                      ? Work4MeSvgAssets.eyeSlash
                      : Work4MeSvgAssets.eye,
                ),
              ),
            ),
            CustomTextFormField(
              label: 'Confirm Password',
              labelIcon: Icons.lock,
              hintText: 'Re-enter password',
              keyboardType: TextInputType.visiblePassword,
              controller: controller3,
              onChanged: onChanged3,
              obscureText: obscureText,
              textInputAction: TextInputAction.next,
              suffixIcon: IconButton(
                onPressed: togglePasswordVisibility,
                icon: SvgPicture.asset(
                  obscureText
                      ? Work4MeSvgAssets.eyeSlash
                      : Work4MeSvgAssets.eye,
                ),
              ),
            ),
            PasswordStrengthProgressBar(
              controller2!.text,
              passwordIsConfirmed,
            ),
          ] else ...[
            CustomTextFormField(
              label: label,
              hintText: hintText,
              labelIcon: labelIcon,
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              onChanged: onChanged,
              maxLength: maxLength,
              obscureText: obscureText,
              textCapitalization: textCapitalization,
              autofillHints: autofillHints,
              textInputAction: TextInputAction.next,
            ),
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
        ],
      ),
    );
  }
}
