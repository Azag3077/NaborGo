import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/text_fields.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/router.dart';
import '../../../../utils/toast.dart';
import '../../../../utils/validators.dart';
import '../../../help_feed/tabs/my_post/provider.dart';
import '../../../post_request/page.dart';

final isAcceptingStateProvider =
    StateProvider.family<bool, String>((_, __) => false);
final isCancelingStateProvider =
    StateProvider.family<bool, String>((_, __) => false);

final customerRegularOrderDetailsPageProvider =
    AsyncNotifierProviderFamily<_Notifier, CustomerOrderDetails, String>(
        _Notifier.new);

class _Notifier extends FamilyAsyncNotifier<CustomerOrderDetails, String> {
  @override
  Future<CustomerOrderDetails> build(String args) async {
    ref.onResume(_onResume);

    final hasValue = state.hasValue;
    final data = await OrdersController.getCustomerOrderDetails(args, hasValue);

    if (!hasValue) return data;

    return state.value!.merge(data);
  }

  void _onResume() => ref.invalidateSelf();

  Future<void> retry() async {
    state = const AsyncLoading();
    final value =
        await ref.refresh(customerRegularOrderDetailsPageProvider(arg).future);
    state = AsyncData(value);
  }

  void onDelete(BuildContext context, int detailsId) =>
      ref.read(myPostTabProvider.notifier).onDelete(context, detailsId);

  void onShare(BuildContext context, UserFeed feed) =>
      ref.read(myPostTabProvider.notifier).onShare(context, feed);

  void onEdit(BuildContext context, UserFeed details) =>
      pushNamed(context, PostRequestPage.routeName,
          arguments: PostRequestPageArgs(
            id: details.id,
            title: details.title,
            content: details.content,
            fileUris: details.fileUris,
          ));

  Future<void> onAcceptPrice(BuildContext context, String id) async {
    ref.read(isAcceptingStateProvider(id).notifier).state = true;
    final result = await OrdersController.acceptOrderPrice(id);
    ref.read(isAcceptingStateProvider(id).notifier).state = false;

    if (result.hasError) return showToast(result.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Price accepted!')),
    );

    /// TODO: Update the status at this point.
    // const status = FeedResponseStatus.$Accepted;
    // ref.read(myPostTabProvider.notifier).updateStatus(arg.$1, status);
    // ref.read(communityTabProvider.notifier).updateStatus(arg.$1, status);
  }

  Future<void> _onProposeNewPrice(
    BuildContext context,
    String id,
    String price,
  ) async {
    final result = await OrdersController.priceOrderPrice(id, price);

    if (result.hasError) return showToast(result.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Price proposed successfully!')),
    );

    pop(context);

    /// TODO: Update the status at this point.
    // const status = FeedResponseStatus.$Accepted;
    // ref.read(myPostTabProvider.notifier).updateStatus(arg.$1, status);
    // ref.read(communityTabProvider.notifier).updateStatus(arg.$1, status);
  }

  Future<void> onCancelOrder(BuildContext context, String id) async {
    final canCancel = await showModalBottomSheet<bool?>(
      context: context,
      showDragHandle: true,
      builder: (_) => const CanCancelAlertModal(),
    );

    if (canCancel != true) return;

    ref.read(isCancelingStateProvider(id).notifier).state = true;
    final result = await OrdersController.cancelOrderPrice(id);
    ref.read(isCancelingStateProvider(id).notifier).state = false;

    if (!context.mounted) return;

    if (result.hasError) return showToast(result.error!.message);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order canceled successfully!')),
    );

    pop(context);

    /// TODO: Update the status at this point.
    // const status = FeedResponseStatus.$Accepted;
    // ref.read(myPostTabProvider.notifier).updateStatus(arg.$1, status);
    // ref.read(communityTabProvider.notifier).updateStatus(arg.$1, status);
  }

  Future<void> onProposePrice(
    BuildContext context,
    String id,
    num price,
  ) async {
    final notifier = ValueNotifier<bool>(false);

    final shouldPropose = await showDialog<bool?>(
      context: context,
      builder: (_) => RenegotiateDialog(
        price: price,
        notifier: notifier,
        onCancelOrder: (context) => onCancelOrder(context, id),
      ),
    );

    notifier.dispose();

    if (!context.mounted || shouldPropose == null) return;

    if (shouldPropose) return _showPriceDialog(context, id);
  }

  Future<void> _showPriceDialog(BuildContext context, String id) async {
    final notifier = ValueNotifier<bool>(false);

    await showDialog(
      context: context,
      builder: (_) => ProposeNewPriceDialog(
        notifier: notifier,
        callback: (context, price) => _onProposeNewPrice(context, id, price),
      ),
    );
    notifier.dispose();
  }

  void onChatUser(BuildContext context, String id) {}

  void onEditOrderDetails(BuildContext context, String id) {}
}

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
    notifier.value = false;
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
    notifier.value = false;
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

class CanCancelAlertModal extends StatelessWidget {
  const CanCancelAlertModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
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
            'Are you sure you want to continue?',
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
                  onPressed: () => pop(context, false),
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
                  onPressed: () => pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pryRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.0.r),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
          24.0.verticalSpace,
        ],
      ),
    );
  }
}
