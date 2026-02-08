import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/in_app_web_view.dart';
import '../../../components/layout.dart';
import '../../../components/text_fields.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/animation.dart';
import '../../../data/network/constants.dart';
import '../../../routers/router.dart';
import '../../../utils/validators.dart';
import '../providers/vendor.dart';

class BankDetailsFormField extends ConsumerWidget {
  const BankDetailsFormField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegistrationProvider);
    final notifier = ref.read(vendorRegistrationProvider.notifier);

    return Scaffold(
      body: AutofillGroup(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: 16.0.w,
            vertical: 24.0.h,
          ),
          children: <Widget>[
            ChevronButton(
              label: 'Bank Name',
              hintText: 'Select your bank',
              text: state.bank?.name,
              validator: Validator.validateName,
              onPressed: () => notifier.onBank(context),
            ),
            CustomTextFormField(
              label: 'Account Number',
              hintText: 'Enter account number',
              initialValue: state.accountNumber,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              keyboardType: TextInputType.number,
              onChanged: notifier.onAccountNumber,
              maxLength: 10,
            ),
            24.0.verticalSpace,
            TermsAndConditionLayout(
              value: state.termsAccepted,
              isValidated: true,
              onPressed: notifier.toggleTermsAcceptance,
              onHypertextTap: () => pushNamed(
                context,
                InAppWebViewPage.routeName,
                arguments: InAppWebViewPageArgs(
                  url: vendorTermsUrl,
                  title: 'Terms of Use',
                ),
              ),
            ),
            48.0.verticalSpace,
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.0.r),
                boxShadow: [
                  BoxShadow(
                    color: (state.bank == null || state.accountNumber.length != 10)
                        ? Colors.transparent
                        : epicBlue.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: state.bank == null || 
                           state.accountNumber.length != 10 ||
                           !state.termsAccepted
                    ? null
                    : () => notifier.createVendorRegister(context),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                      vertical: 16.0.h, horizontal: 24.0.w),
                  disabledForegroundColor: Colors.white,
                  backgroundColor: epicBlue,
                  disabledBackgroundColor: disabledButtonBgColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      'Finish',
                      style: TextStyle(
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(width: 8.0.w),
                    Icon(
                      Icons.check_circle_rounded,
                      size: 20.0.sp,
                    ),
                  ],
                ),
              ),
            ).animateBaseButton(),
          ],
        ),
      ),
    );
  }
}
