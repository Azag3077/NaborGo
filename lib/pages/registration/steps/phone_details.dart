import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text_fields.dart';
import '../../../core/extensions/animation.dart';

class PhoneDetailsView extends StatelessWidget {
  const PhoneDetailsView({
    super.key,
    this.phone,
    required this.isLoading,
    required this.onPhoneChanged,
    required this.onActionButton,
  });

  final String? phone;
  final bool isLoading;
  final ValueChanged<String> onPhoneChanged;
  final VoidCallback onActionButton;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        AutofillGroup(
          child: CustomTextFormField(
            label: 'Phone',
            hintText: 'Enter phone',
            labelIcon: Icons.phone,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofillHints: const [AutofillHints.telephoneNumber],
            initialValue: phone,
            onChanged: onPhoneChanged,
            textInputAction: TextInputAction.next,
          ),
        ),
        48.0.verticalSpace,
        AppButton.filled(
          onPressed: phone?.length != 11 ? null : onActionButton,
          isLoading: isLoading,
          mainAxisSize: MainAxisSize.max,
          padding: EdgeInsets.symmetric(vertical: 14.0.h),
          text: 'Continue',
        ).animateBaseButton(),
      ],
    );
  }
}
