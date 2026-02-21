import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/in_app_web_view.dart';
import '../../../components/layout.dart';
import '../../../components/text.dart';
import '../../../components/text_fields.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/animation.dart';
import '../../../data/enums.dart';
import '../../../data/network/constants.dart';
import '../../../routers/router.dart';
import '../providers/base.dart';

class BasicDetailsView extends ConsumerWidget {
  const BasicDetailsView({
    super.key,
    required this.role,
    this.firstname,
    this.lastname,
  });

  final Role role;
  final String? firstname;
  final String? lastname;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);
    final termsUrl = role.isVendor ? vendorTermsUrl : customerTermsUrl;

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
            24.0.verticalSpace,
            TermsAndConditionLayout(
              value: state.termsAccepted,
              isValidated: true,
              onPressed: notifier.toggleTermsAcceptance,
              onHypertextTap: () => pushNamed(
                context,
                InAppWebViewPage.routeName,
                arguments: InAppWebViewPageArgs(
                  url: termsUrl,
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
                    color:
                        ((firstname ?? '').isEmpty || (lastname ?? '').isEmpty)
                            ? Colors.transparent
                            : epicBlue.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: (firstname ?? '').isEmpty || 
                           (lastname ?? '').isEmpty ||
                           !state.termsAccepted
                    ? null
                    : notifier.moveToNext,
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
                child: state.isLoading
                    ? SizedBox(
                        height: 20.0.h,
                        width: 20.0.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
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
      ),
      bottomNavigationBar: PrivacyPolicyText(termsUrl: termsUrl),
    );
  }
}
