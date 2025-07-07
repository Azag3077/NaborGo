import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text.dart';
import '../../../components/text_fields.dart';
import '../../../core/extensions/animation.dart';
import '../providers/base.dart';

class PhoneDetailsView extends ConsumerWidget {
  const PhoneDetailsView(this.phone, {super.key});

  final String? phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.w,
          vertical: 24.0.h,
        ),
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
              initialValue: state.phone ?? phone,
              onChanged: notifier.onPhoneChanged,
              textInputAction: TextInputAction.next,
            ),
          ),
          48.0.verticalSpace,
          AppButton.filled(
            onPressed: (state.phone ?? phone)?.length != 11
                ? null
                : () => notifier.onSendVerification(context, false, true),
            isLoading: state.isLoading,
            mainAxisSize: MainAxisSize.max,
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            text: 'Continue',
          ).animateBaseButton(),
        ],
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}
