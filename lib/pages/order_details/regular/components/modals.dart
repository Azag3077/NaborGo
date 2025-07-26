import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/app_buttons.dart';
import '../../../../components/network_error_widget.dart';
import '../../../../components/spinner.dart';
import '../../../../components/text_fields.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/router.dart';
import '../../../../utils/validators.dart';

class RenegotiateDialog extends StatelessWidget {
  const RenegotiateDialog({
    super.key,
    required this.price,
    required this.notifier,
    required this.onCancelOrder,
    required this.onProposePrice,
  });

  final num price;
  final ValueNotifier<bool> notifier;
  final Future Function(BuildContext) onCancelOrder;
  final Future Function(BuildContext, num) onProposePrice;

  Future<void> _onCancelOrder(BuildContext context) async =>
      await onCancelOrder(context);

  Future<void> _showPriceDialog(BuildContext context) async {
    await showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => ProposePriceDialog(
        price: price,
        notifier: notifier,
        callback: (context, price) => onProposePrice(context, price),
      ),
    );
    notifier.dispose();
    if (context.mounted) pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, isLoading, __) {
        return PopScope(
          canPop: !isLoading,
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0.r),
            ),
            title: Center(
              child: Text(
                'Renegotiate Price?',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 20.0.spMin,
                ),
              ),
            ),
            content: Text.rich(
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
                fontSize: 14.0.spMin,
                fontWeight: FontWeight.w500,
              ),
            ),
            actions: <Widget>[
              AppButton.filled(
                onPressed: isLoading ? null : () => _showPriceDialog(context),
                mainAxisSize: MainAxisSize.max,
                text: 'Propose new price',
              ),
              4.0.verticalSpace,
              AppButton.filledError(
                onPressed: () => _onCancelOrder(context),
                mainAxisSize: MainAxisSize.max,
                isLoading: isLoading,
                text: 'Cancel order',
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProposePriceDialog extends StatelessWidget {
  const ProposePriceDialog({
    super.key,
    this.price,
    required this.notifier,
    required this.callback,
  });

  final num? price;
  final ValueNotifier<bool> notifier;
  final Future Function(BuildContext, num) callback;

  static final _formKey = GlobalKey<FormState>();
  static String _text = '';

  Future<void> _onValidate(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return HapticFeedback.vibrate();
    notifier.value = true;

    final price = num.parse(_text.replaceAll(',', ''));
    await callback(context, price);

    if (context.mounted) notifier.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return BlurryBackground(
      child: ValueListenableBuilder<bool>(
        valueListenable: notifier,
        builder: (context, isLoading, __) {
          return PopScope(
            canPop: !isLoading,
            child: AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                'Propose ${price == null ? '' : 'new '}price',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 20.0.spMin,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0.r),
              ),
              content: Column(
                spacing: 8.0.h,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (price != null)
                    Text.rich(
                      TextSpan(
                        text: 'Current proposed price: ',
                        style: TextStyle(fontSize: 13.0.spMin),
                        children: <InlineSpan>[
                          TextSpan(
                            text: price!.toPrice(),
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  Form(
                    key: _formKey,
                    child: CustomTextFormField(
                      label: 'Enter price (₦)',
                      hintText: '0.0',
                      validator: (value) => Validator.amount(value,
                          minValue: 1000, prevValue: price),
                      inputFormatters: [NumberInputFormatter()],
                      keyboardType: TextInputType.number,
                      margin: EdgeInsets.zero,
                      onChanged: (value) => _text = value,
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                Row(
                  spacing: 8.0.w,
                  children: <Widget>[
                    AppButton.filled(
                      onPressed: () => _onValidate(context),
                      isLoading: isLoading,
                      text: 'Send proposal',
                    ),
                    Expanded(
                      child: AppButton.plain(
                        onPressed: isLoading ? null : () => pop(context),
                        padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                        text: 'Dismiss',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class CancelAlertModal extends StatelessWidget {
  const CancelAlertModal({
    super.key,
    this.id,
    this.title,
    this.message,
    this.pryActBtnText,
    this.secActBtnText,
    this.notifier,
    this.callback,
  });

  final String? id;
  final String? title;
  final String? message;
  final String? pryActBtnText;
  final String? secActBtnText;
  final ValueNotifier<bool>? notifier;
  final Future Function(BuildContext context, [String? id])? callback;

  Future<void> _onCancel(BuildContext context) async {
    if (callback == null) return pop(context, true);

    notifier?.value = true;
    await callback!.call(context);
    if (context.mounted) notifier?.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<bool>(
        valueListenable: notifier ?? ValueNotifier<bool>(false),
        builder: (context, isLoading, __) {
          return PopScope(
            canPop: !isLoading,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title ?? 'Cancel this order?',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 20.0.spMin,
                    ),
                  ),
                  18.0.verticalSpace,
                  Text(
                    message ?? 'Are you sure you want to continue?',
                    style: TextStyle(
                      fontSize: 14.0.spMin,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  16.0.verticalSpace,
                  Row(
                    spacing: 16.0.w,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: AppButton.plain(
                          onPressed: isLoading ? null : () => pop(context),
                          text: secActBtnText ?? 'Dismiss',
                        ),
                      ),
                      Expanded(
                        child: AppButton.filledError(
                          onPressed: () => _onCancel(context),
                          isLoading: isLoading,
                          text: pryActBtnText ?? 'Cancel',
                        ),
                      ),
                    ],
                  ),
                  24.0.verticalSpace,
                ],
              ),
            ),
          );
        },
      ),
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
                      fontSize: 20.0.spMin,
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
                      fontSize: 14.0.spMin,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            16.0.verticalSpace,
            AppButton.outlinedError(
              onPressed: () => pop(context, true),
              mainAxisSize: MainAxisSize.max,
              text: 'Cancel order',
            ),
            4.0.verticalSpace,
            AppButton.filled(
              onPressed: () => pop(context, false),
              mainAxisSize: MainAxisSize.max,
              text: 'Go Back to Order',
            ),
            24.0.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class VendorLocation {
  const VendorLocation({
    required this.address,
    required this.time,
  });

  final String address;
  final String time;
}

final _vendorLocationProvider = FutureProvider.family
    .autoDispose<(String, int), String>(
        (_, id) async => await OrdersController.trackVendor(id));

class WhereIsMyVendorModal extends ConsumerWidget {
  const WhereIsMyVendorModal({
    super.key,
    required this.id,
    required this.vendorName,
  });

  final String id;
  final String vendorName;

  EdgeInsets get _padding => EdgeInsets.symmetric(horizontal: 48.0.w);

  Widget _buildLoadingSpinner(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          CircularProgressIndicator(
            color: epicBlue,
            strokeCap: StrokeCap.round,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
          12.0.verticalSpace,
          Text(
            'Locating for your vendor...',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.blueGrey.shade600,
              fontSize: 15.0.spMin,
            ),
          ),
          48.0.verticalSpace,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorLocationAsyncValue = ref.watch(_vendorLocationProvider(id));

    return SafeArea(
      child: vendorLocationAsyncValue.when(
        loading: () => _buildLoadingSpinner(context),
        error: (error, stackTrace) {
          if (vendorLocationAsyncValue.isLoading) {
            return _buildLoadingSpinner(context);
          }

          return Padding(
            padding: EdgeInsets.only(top: 70.0.h),
            child: NetworkErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: () => ref.refresh(_vendorLocationProvider(id)),
            ),
          );
        },
        data: (data) {
          final (address, lastseen) = data;
          final timeAgo = lastseen;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: _padding,
                child: Text(
                  ' very close to you',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 20.0.spMin,
                  ),
                ),
              ),
              6.0.verticalSpace,
              Padding(
                padding: _padding,
                child: Text(
                  '$vendorName was last seen around $address $timeAgo',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.blueGrey.shade600,
                    fontSize: 15.0.spMin,
                  ),
                ),
              ),
              24.0.verticalSpace,

              ///
              // 24.0.verticalSpace,
              // Padding(
              //   padding: EdgeInsets.symmetric(horizontal: 24.0.w),
              //   child: SizedBox(
              //     width: 200.0.w,
              //     child: CustomFilledButton(
              //       onPressed: () => pop(context, true),
              //       text: 'Skip & Post now',
              //     ),
              //   ),
              // ),
              // 24.0.verticalSpace,
            ],
          );
        },
      ),
    );
  }
}
