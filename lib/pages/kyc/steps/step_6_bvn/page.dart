import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/app_buttons.dart';
import '../../../../components/text.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../utils/dail_contact.dart';
import '../../../../utils/validators.dart';
import '../../components/page_indicator.dart';
import 'provider.dart';

class KycStep6BvnPage extends ConsumerWidget {
  const KycStep6BvnPage({super.key});

  static const routeName = 'kyc-step-6-bvn';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(kycStep6BvnPageProvider);
    final notifier = ref.read(kycStep6BvnPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const KycPageTitle(
          title: 'Enter your BVN',
          currentStep: 6,
        ),
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 18.0.w),
        children: <Widget>[
          24.0.verticalSpace,

          Form(
            key: notifier.formKey,
            child: CustomTextFormField(
              maxLength: 11,
              initialValue: state,
              label: 'Enter your 11 digit bvn',
              hintText: 'Enter your bvn',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              labelIcon: Icons.numbers,
              onChanged: notifier.onChanged,
              validator: Validator.validateBVN,
            ),
          ),

          16.0.verticalSpace,

          // Instructions
          Text.rich(
            TextSpan(
              text: 'Don\'t know your BVN '
                  '(Bank Verification Number)? Dial ',
              children: <InlineSpan>[
                ClickableTextSpan(
                  text: '*565*0#',
                  onTap: () => dialContact('*565*0#'),
                ),
                const TextSpan(
                  text: ' through your registered number to retrieve it.',
                ),
              ],
            ),
            style: Work4MeTextStyle.caption1Regular.copyWith(
              fontSize: 13.spMin,
            ),
          ),
          32.0.verticalSpace,

          AppButton.filled(
            text: 'Continue',
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            mainAxisSize: MainAxisSize.max,
            onPressed: () => notifier.onConfirm(context),
          ),
          12.0.verticalSpace,
        ],
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}
