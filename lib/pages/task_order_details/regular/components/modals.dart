import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/text_fields.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/num.dart';
import '../../../../routers/router.dart';
import '../../../../utils/validators.dart';

class RenegotiateDialog extends StatelessWidget {
  const RenegotiateDialog({
    super.key,
    required this.price,
    required this.notifier,
    required this.onCancelOrder,
  });

  final num price;
  final ValueNotifier<bool> notifier;
  final Future Function(BuildContext) onCancelOrder;

  Future<void> _onCancelOrder(BuildContext context) async {
    notifier.value = true;
    await onCancelOrder(context);
    if (context.mounted) notifier.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, isLoading, __) {
        return PopScope(
          canPop: !isLoading,
          child: AlertDialog(
            title: Center(
              child: Text(
                'Renegotiate Price?',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 20.0.sp,
                ),
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    text: 'You rejected the price of ',
                    children: <InlineSpan>[
                      TextSpan(
                        text: price.toPrice(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const TextSpan(text: '. What will you like to do?'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.0.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              FilledButton(
                onPressed: isLoading ? null : () => pop(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: epicBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6.0.r),
                  ),
                ),
                child: const Center(child: Text('Propose new price')),
              ),
              4.0.verticalSpace,
              FilledButton(
                onPressed: isLoading ? null : () => _onCancelOrder(context),
                style: FilledButton.styleFrom(
                  backgroundColor: pryRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6.0.r),
                  ),
                ),
                child: isLoading
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                          child: SizedBox.square(
                            dimension: 12.0.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.0.w,
                              color: epicBlue,
                              backgroundColor: epicBlueSecondary,
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                        ),
                      )
                    : const Center(child: Text('Cancel order')),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProposeNewPriceDialog extends StatelessWidget {
  const ProposeNewPriceDialog({
    super.key,
    required this.notifier,
    required this.callback,
  });

  final ValueNotifier<bool> notifier;
  final Future Function(BuildContext, String) callback;

  static final _formKey = GlobalKey<FormState>();
  static String _text = '';

  Future<void> _onValidate(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return HapticFeedback.vibrate();
    notifier.value = true;
    await callback(context, _text.replaceAll(',', ''));
    if (context.mounted) notifier.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, isLoading, __) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Propose new price',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 20.0.sp,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0.r),
          ),
          content: Form(
            key: _formKey,
            child: CustomTextFormField(
              label: 'Enter price (₦)',
              hintText: '0.0',
              validator: (value) => Validator.amount(value, minValue: 1000),
              inputFormatters: [NumberInputFormatter()],
              keyboardType: TextInputType.number,
              margin: EdgeInsets.zero,
              onChanged: (value) => _text = value,
            ),
          ),
          actions: <Widget>[
            Row(
              spacing: 8.0.w,
              children: <Widget>[
                FilledButton(
                  onPressed: isLoading ? null : () => _onValidate(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: epicBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.0.r),
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      FittedBox(
                        child: Opacity(
                          opacity: isLoading ? .5 : 1,
                          child: const Text('Send proposal'),
                        ),
                      ),
                      if (isLoading)
                        SizedBox.square(
                          dimension: 12.0.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0.w,
                            color: epicBlue,
                            backgroundColor: epicBlueSecondary,
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () => pop(context),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6.0.r),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                    ),
                    child: const FittedBox(child: Text('Cancel')),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class CancelAlertModal extends StatelessWidget {
  const CancelAlertModal({
    super.key,
    this.message,
    required this.notifier,
    required this.callback,
  });

  final String? message;
  final ValueNotifier<bool> notifier;
  final Future Function(BuildContext context) callback;

  Future<void> _onCancel(BuildContext context) async {
    notifier.value = true;
    await callback(context);
    if (context.mounted) notifier.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, isLoading, __) {
        return PopScope(
          canPop: !isLoading,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Cancel this order?',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 20.0.sp,
                    ),
                  ),
                  18.0.verticalSpace,
                  Text(
                    message ?? 'Are you sure you want to continue?',
                    style: TextStyle(
                      fontSize: 14.0.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  16.0.verticalSpace,
                  Row(
                    spacing: 16.0.w,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isLoading ? null : () => pop(context),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6.0.r),
                            ),
                          ),
                          child: const Text('Dismiss'),
                        ),
                      ),
                      Expanded(
                        child: FilledButton(
                          onPressed:
                              isLoading ? null : () => _onCancel(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: pryRed,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6.0.r),
                            ),
                          ),
                          child: isLoading
                              ? Center(
                                  child: Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 8.0.w),
                                    child: SizedBox.square(
                                      dimension: 12.0.w,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.0.w,
                                        color: epicBlue,
                                        backgroundColor: epicBlueSecondary,
                                        strokeCap: StrokeCap.round,
                                      ),
                                    ),
                                  ),
                                )
                              : const Text('Cancel'),
                        ),
                      ),
                    ],
                  ),
                  24.0.verticalSpace,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class OrderNotStartedModal extends StatelessWidget {
  const OrderNotStartedModal({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0.w),
              child: Column(
                children: <Widget>[
                  Text(
                    'Thanks for your\nresponse',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 20.0.sp,
                    ),
                  ),
                  18.0.verticalSpace,
                  Text(
                    "We've noted that the service hasn't started yet.\n\n"
                    'The vendor has been notified. They may contact '
                    'you or try again when ready\n\n'
                    'You can still cancel this order '
                    'or wait for the vendor to begin',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.0.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            16.0.verticalSpace,
            OutlinedButton(
              onPressed: () => pop(context, true),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: pryRed),
                foregroundColor: pryRed,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.0.r),
                ),
              ),
              child: const Center(child: Text('Cancel order')),
            ),
            4.0.verticalSpace,
            FilledButton(
              onPressed: () => pop(context, false),
              style: ElevatedButton.styleFrom(
                backgroundColor: epicBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.0.r),
                ),
              ),
              child: const Center(child: Text('Go Back to Order')),
            ),
            24.0.verticalSpace,
          ],
        ),
      ),
    );
  }
}
