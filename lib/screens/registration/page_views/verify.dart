import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../constants/color_constants.dart';

class Verify extends StatelessWidget {
  const Verify({
    super.key,
    required this.provider,
  });

  final String provider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.0.sp),
      child: Column(
        children: <Widget>[
          Text.rich(
            TextSpan(
              text: 'OTP code has been sent to ',
              style: const TextStyle(color: Color(0xFF2B2B2B)),
              children: <InlineSpan>[
                TextSpan(
                  text: provider,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          24.0.verticalSpace,
          PinCodeTextField(
            appContext: context,
            length: 4,
            autoFocus: true,
            // enabled: !state.isLoading,
            cursorColor: epicBlue,
            keyboardType: TextInputType.number,
            errorTextSpace: 0,
            mainAxisAlignment: MainAxisAlignment.center,
            separatorBuilder: (_, __) => 16.0.horizontalSpace,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            // onCompleted: (code) => notifier.onValidate(context, code),
            pinTheme: PinTheme(
              shape: PinCodeFieldShape.box,
              fieldWidth: 49.w,
              fieldHeight: 56.h,
              activeFillColor: whiteText,
              // activeColor:
              // state.hasError ? Colors.red : epicBlue.withAlpha(150),
              inactiveColor: borderColor,
              selectedColor: epicBlue,
              borderRadius: BorderRadius.circular(4.0.r),
            ),
          ),
          24.0.verticalSpace,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(CupertinoIcons.stopwatch),
              4.0.horizontalSpace,
              Text('00:30'),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('Didn’t get the code?'),
            ],
          ),
          // if (state.hasError) ...[
          //   SizedBox(height: 8.h),
          //   Row(
          //     children: <Widget>[
          //       Icon(
          //         Icons.error,
          //         size: 18.sp,
          //         color: Theme.of(context).colorScheme.error,
          //       ),
          //       SizedBox(width: 4.0.w),
          //       Text(
          //         Work4MeText.incorrectCode,
          //         style: Work4MeTextStyle.caption1Regular.copyWith(
          //             color: Theme.of(context).colorScheme.error),
          //       ),
          //     ],
          //   ),
          // ],
          SizedBox(height: 14.h),
          // if (state.countdown > 0)
          //   Text('${Work4MeText.resendCodeIn} $countdownStr')
          // else ...[
          //   CustomTextButton(
          //     text: Work4MeText.resendCode,
          //     onPressed: notifier.onResendCode,
          //   ),
          //   CustomTextButton(
          //     text: Work4MeText.contactSupport,
          //     onPressed: () => notifier.onContactSupport(context),
          //   ),
          // ],
          // SizedBox(height: 40.h),
          // if (state.isLoading)
          //   Center(
          //     child: Column(
          //       children: <Widget>[
          //         CircularProgressIndicator(
          //           strokeWidth: 3.0.w,
          //           strokeCap: StrokeCap.round,
          //           backgroundColor: epicBlueSecondary,
          //           color: epicBlue,
          //         ),
          //         SizedBox(height: 16.0.h),
          //         Text(
          //           Work4MeText.pleaseWait,
          //           style: Work4MeTextStyle.caption1Regular
          //               .copyWith(color: epicBlue),
          //         ),
          //       ],
          //     ),
          //   ),
        ],
      ),
    );
  }
}
