import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/text_constants.dart';
import '../../routers/app_routes.dart';
import '../../utils/app_bar.dart';
import '../../utils/buttons.dart';
import '../../utils/text_fields.dart';
import '../../utils/validators.dart';
import '../otp_verification_screen/screen.dart';

final _phoneNumberProvider = StateProvider.autoDispose<String>((ref) => '');

class VerificationScreen extends ConsumerWidget {
  const VerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCustomer = ModalRoute.of(context)!.settings.arguments as bool;
    final phoneNumber = ref.watch(_phoneNumberProvider);

    return Scaffold(
      appBar: const CustomAppBar(
        title: Work4MeText.verificationTitle,
        subtitle: Work4MeText.verificationSubtitle,
      ),
      body: Padding(
        padding: EdgeInsets.all(20.0.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CustomTextFormField(
                    labelText: 'Phone Number',
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (value) =>
                        ref.read(_phoneNumberProvider.notifier).state = value,
                  ),
                ],
              ),
            ),
            CustomFilledButton(
              isDisabled: Validator.validatePhoneNumber(phoneNumber) != null,
              text: Work4MeText.continueStr,
              onPressed: () => pushNamed(
                context,
                AppRoutes.otpVerification.routeName,
                arguments: OtpVerificationArgs(
                  phoneNumber: phoneNumber,
                  isCustomer: isCustomer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
