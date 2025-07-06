import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text_fields.dart';
import '../../../core/extensions/animation.dart';

class BasicDetailsView extends StatelessWidget {
  const BasicDetailsView({
    super.key,
    this.firstname,
    this.lastname,
    required this.onFirstnameChanged,
    required this.onLastnameChanged,
    required this.isLoading,
    required this.onActionButton,
  });

  final String? firstname;
  final String? lastname;
  final ValueChanged<String> onFirstnameChanged;
  final bool isLoading;
  final VoidCallback onActionButton;
  final ValueChanged<String> onLastnameChanged;

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Column(
        children: <Widget>[
          CustomTextFormField(
            label: 'First Name',
            labelIcon: Icons.account_circle,
            hintText: 'Enter your firstname',
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.familyName],
            initialValue: firstname,
            onChanged: onFirstnameChanged,
            textInputAction: TextInputAction.next,
          ),
          CustomTextFormField(
            label: 'Last Name',
            hintText: 'Enter your lastname',
            initialValue: lastname,
            keyboardType: TextInputType.name,
            onChanged: onLastnameChanged,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.givenName],
            labelIcon: Icons.account_circle,
            textInputAction: TextInputAction.next,
          ),
          48.0.verticalSpace,
          AppButton.filled(
            onPressed: (firstname ?? '').isEmpty || (lastname ?? '').isEmpty
                ? null
                : onActionButton,
            isLoading: isLoading,
            mainAxisSize: MainAxisSize.max,
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            text: 'Continue',
          ).animateBaseButton(),
        ],
      ),
    );
  }
}
