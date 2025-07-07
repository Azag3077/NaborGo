import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text.dart';
import '../../../components/text_fields.dart';
import '../../../core/extensions/animation.dart';
import '../providers/base.dart';

class BasicDetailsView extends ConsumerWidget {
  const BasicDetailsView({
    super.key,
    this.firstname,
    this.lastname,
  });

  final String? firstname;
  final String? lastname;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);

    final firstname = state.firstname ?? this.firstname;
    final lastname = state.lastname ?? this.lastname;

    return Scaffold(
      body: AutofillGroup(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: 16.0.w,
            vertical: 24.0.h,
          ),
          children: <Widget>[
            CustomTextFormField(
              label: 'First Name',
              labelIcon: Icons.account_circle,
              hintText: 'Enter your firstname',
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.familyName],
              initialValue: firstname,
              onChanged: notifier.onFirstnameChanged,
              textInputAction: TextInputAction.next,
            ),
            CustomTextFormField(
              label: 'Last Name',
              hintText: 'Enter your lastname',
              initialValue: lastname,
              keyboardType: TextInputType.name,
              onChanged: notifier.onLastnameChanged,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.givenName],
              labelIcon: Icons.account_circle,
              textInputAction: TextInputAction.next,
            ),
            48.0.verticalSpace,
            AppButton.filled(
              onPressed: (firstname ?? '').isEmpty || (lastname ?? '').isEmpty
                  ? null
                  : notifier.moveToNext,
              isLoading: state.isLoading,
              mainAxisSize: MainAxisSize.max,
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              text: 'Continue',
            ).animateBaseButton(),
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}
