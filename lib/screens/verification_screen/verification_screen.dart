import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/routes.dart';
import '../../utils/buttons.dart';
import '../../utils/text_fields.dart';
import '../../utils/validators.dart';
import '../otp_verification_screen/otp_verification_screen.dart';

final _phoneNumberProvider = StateProvider.autoDispose<String>((ref) => '');

class VerificationScreen extends ConsumerWidget {
  const VerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phoneNumber = ref.watch(_phoneNumberProvider);

    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    Work4MeText.verificationTitle,
                    style: Work4MeTextStyle.h6Medium,
                  ),
                  Text(
                    Work4MeText.verificationSubtitle,
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                      color: const Color(0XFF5A5A5A),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  CustomTextField(
                    labelText: 'Phone Number',
                    keyboardType: TextInputType.phone,
                    onChanged: (value) =>
                        ref.read(_phoneNumberProvider.notifier).state = value,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ],
              ),
            ),
            CustomFilledButton(
              isDisabled: Validator.validatePhoneNumber(phoneNumber) != null,
              text: Work4MeText.continueStr,
              onPressed: () => pushTo(
                  context, OtpVerificationScreen(phoneNumber: phoneNumber)),
            ),
            SizedBox(height: 24.0.h),
          ],
        ),
      ),
    );
  }
}
