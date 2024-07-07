import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../utils/app_bar.dart';
import '../../utils/buttons.dart';
import 'components/providers.dart';
import 'controller.dart';

class OtpVerificationArgs {
  OtpVerificationArgs({
    required this.phoneNumber,
    required this.isCustomer,
  });
  final String phoneNumber;
  final bool isCustomer;
}

class OtpVerificationScreen extends ConsumerWidget
    with OtpVerificationController {
  const OtpVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args =
        ModalRoute.of(context)!.settings.arguments as OtpVerificationArgs;
    final isLoading = ref.watch(isLoadingProvider);
    final hasError = ref.watch(hasErrorProvider);
    final countdown = ref.watch(timerProvider);
    final countdownStr = '00:${countdown.toString().padLeft(2, '0')}s';

    return Scaffold(
      appBar: CustomAppBar(
        title: Work4MeText.otpVerificationTitle,
        subtitle:
            '${Work4MeText.otpVerificationSubtitle} +234${args.phoneNumber}',
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(height: 24.h),
                  PinCodeTextField(
                    appContext: context,
                    length: 6,
                    autoFocus: true,
                    enabled: !isLoading,
                    cursorColor: epicBlue,
                    keyboardType: TextInputType.number,
                    errorTextSpace: 0,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onCompleted: (code) =>
                        onValidate(ref, code, args.isCustomer),
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      fieldWidth: 49.w,
                      fieldHeight: 56.h,
                      activeFillColor: whiteText,
                      activeColor:
                          hasError ? Colors.red : epicBlue.withAlpha(150),
                      inactiveColor: borderColor,
                      selectedColor: epicBlue,
                      borderRadius: BorderRadius.circular(4.0.r),
                    ),
                  ),
                  if (hasError) ...[
                    SizedBox(height: 8.h),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.error,
                          size: 18.sp,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        SizedBox(width: 4.0.w),
                        Text(
                          Work4MeText.incorrectCode,
                          style: Work4MeTextStyle.caption1Regular.copyWith(
                              color: Theme.of(context).colorScheme.error),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: 14.h),
                  if (countdown > 0)
                    Text('${Work4MeText.resendCodeIn} $countdownStr')
                  else ...[
                    CustomTextButton(
                      text: Work4MeText.resendCode,
                      onPressed: () => onResendCode(ref),
                    ),
                    CustomTextButton(
                      text: Work4MeText.contactSupport,
                      onPressed: () => onContactSupport(context),
                    ),
                  ],
                  SizedBox(height: 40.h),
                  if (isLoading)
                    Center(
                      child: Column(
                        children: <Widget>[
                          CircularProgressIndicator(
                            strokeWidth: 3.0.w,
                            strokeCap: StrokeCap.round,
                            backgroundColor: epicBlueSecondary,
                            color: epicBlue,
                          ),
                          SizedBox(height: 16.0.h),
                          Text(
                            Work4MeText.pleaseWait,
                            style: Work4MeTextStyle.caption1Regular
                                .copyWith(color: epicBlue),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 24.0.h),
          ],
        ),
      ),
    );
  }
}
