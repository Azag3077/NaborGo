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
          32.0.verticalSpace,
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6.0.r),
              boxShadow: [
                BoxShadow(
                  color: (state.phone ?? phone)?.length != 11
                      ? Colors.transparent
                      : const Color(0xFF066DD1).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FilledButton(
              onPressed: (state.phone ?? phone)?.length != 11
                  ? null
                  : () => notifier.onSendVerification(context, false, true),
              style: FilledButton.styleFrom(
                padding:
                    EdgeInsets.symmetric(vertical: 16.0.h, horizontal: 24.0.w),
                disabledForegroundColor: Colors.white,
                backgroundColor: const Color(0xFF066DD1),
                disabledBackgroundColor: const Color(0xFF8BB7F9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: state.isLoading
                  ? SizedBox(
                      height: 20.0.h,
                      width: 20.0.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(width: 8.0.w),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 20.0.sp,
                        ),
                      ],
                    ),
            ),
          ).animateBaseButton(),
        ],
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}
