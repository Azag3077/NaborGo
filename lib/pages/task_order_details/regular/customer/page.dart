import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/app_buttons.dart';
import '../../../../components/buttons.dart';
import '../../../../components/error_widget.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/datetime.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../screens/chat/components/profile_image.dart';
import '../../components/details_layout.dart';
import '../components/banner.dart';
import 'provider.dart';

final _isInitializedStateProvider =
    StateProvider.family<bool, String>((_, __) => false);

class CustomerRegularOrderDetailsPage extends ConsumerStatefulWidget {
  const CustomerRegularOrderDetailsPage(this.orderDetails, {super.key});

  final OrderDetails orderDetails;

  static const routeName = 'customer-regular-order-details';

  @override
  ConsumerState<CustomerRegularOrderDetailsPage> createState() =>
      _CustomerRegularOrderDetailsPageState();
}

class _CustomerRegularOrderDetailsPageState
    extends ConsumerState<CustomerRegularOrderDetailsPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final details = widget.orderDetails;
      ref.read(orderDetailsStateProvider.notifier).state = details;
      ref.read(_isInitializedStateProvider(details.id).notifier).state = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isInitialized =
        ref.watch(_isInitializedStateProvider(widget.orderDetails.id));

    if (!isInitialized) {
      return Center(
        child: CircularProgressIndicator(
          color: epicBlue,
          strokeCap: StrokeCap.round,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        ),
      );
    }
    return const _Page();
  }
}

class _Page extends ConsumerWidget {
  const _Page();

  Widget _buildLoadingSpinner(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: epicBlue,
        strokeCap: StrokeCap.round,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderId = ref.read(orderDetailsStateProvider)!.id;
    final orderDetailsAsyncValue =
        ref.watch(customerRegularOrderDetailsPageProvider(orderId));
    final notifier =
        ref.read(customerRegularOrderDetailsPageProvider(orderId).notifier);

    final loadingButtons = ref.watch(loadingStateProvider(orderId));
    final isAccepting = loadingButtons.contains(LoadableButton.accept);
    final isCanceling = loadingButtons.contains(LoadableButton.cancel);
    final isConfirmingProgress =
        loadingButtons.contains(LoadableButton.confirmInProgress);
    final isReportingNotStarted =
        loadingButtons.contains(LoadableButton.serviceNotStarted);

    final orderDetailsOrNull = orderDetailsAsyncValue.valueOrNull;
    final extraDetails = orderDetailsOrNull?.extraDetails;
    final status = orderDetailsOrNull?.status;
    final price = orderDetailsOrNull?.price;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: orderDetailsAsyncValue.when(
        loading: () => _buildLoadingSpinner(context),
        error: (error, stackTrace) {
          if (orderDetailsAsyncValue.isLoading) {
            return _buildLoadingSpinner(context);
          }

          return Padding(
            padding: EdgeInsets.only(top: 120.0.h),
            child: FutureErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: () =>
                  ref.refresh(customerRegularOrderDetailsPageProvider(orderId)),
            ),
          );
        },
        data: (orderDetails) {
          final extraDetails = orderDetails.extraDetails!;
          final username = orderDetails.vendorName.split(' ').first;

          return RefreshIndicator(
            onRefresh: () => ref.refresh(
                customerRegularOrderDetailsPageProvider(orderId).future),
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: 16.0.w,
                vertical: 8.0.h,
              ),
              children: <Widget>[
                Row(
                  spacing: 6.0.w,
                  children: <Widget>[
                    Text(
                      'Service:',
                      style: TextStyle(
                        color: Colors.blueGrey.shade600,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.0.sp,
                      ),
                    ),
                    Text(
                      extraDetails.serviceName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.0.sp,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Order ID:',
                      style: TextStyle(
                        color: Colors.blueGrey.shade600,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.0.sp,
                      ),
                    ),
                    Text(
                      orderDetails.reference.split('-').first,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.0.sp,
                      ),
                    ),
                  ],
                ),
                8.0.verticalSpace,

                StatusBanner(
                  orderDetails: orderDetails,
                  username: username,
                  isAccepting: isAccepting,
                  isCanceling: isCanceling,
                  isConfirmingProgress: isConfirmingProgress,
                  isReportingNotStarted: isReportingNotStarted,
                  onAcceptPrice: () => notifier.onAcceptPrice(context),
                  onCancelOrder: () => notifier.onCancelOrder(context),
                  onProposePrice: () => notifier.onProposePrice(context),
                  onChatUser: () => notifier.onChatUser(context),
                  onViewDisputeThread: () =>
                      notifier.onViewDisputeThread(context),
                  onConfirmInProgress: () =>
                      notifier.onConfirmInProgress(context),
                  onServiceHasStarted: () =>
                      notifier.onServiceHasStarted(context),
                ),

                SizedBox(height: 12.0.h),
                Divider(height: 8.0.h),
                Text('Vendor', style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: 6.0.h),

                /// 📋 Request Details
                Row(
                  spacing: 8.0.w,
                  children: <Widget>[
                    ProfileImage(
                      imageUrl: orderDetails.vendorPhotoFileUri,
                      dimension: 48.0.w,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            username,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            spacing: 8.0.w,
                            children: <Widget>[
                              CustomAnimatedSwitcher(
                                axis: Axis.horizontal,
                                value: !orderDetailsAsyncValue.isLoading,
                                borderRadius: BorderRadius.circular(5.0.r),
                                placeholder: Center(
                                  child: SizedBox.square(
                                    dimension: 10.0.w,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.6.w,
                                      color: epicBlue,
                                      backgroundColor: epicBlueSecondary,
                                    ),
                                  ),
                                ),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 2.0.h,
                                    horizontal: 8.0.w,
                                  ),
                                  color: Colors.teal,
                                  child: Text(
                                    orderDetails.status.text,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.normal,
                                      fontSize: 11.0.sp,
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                orderDetails.statusDateChanged.timeAgo1(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!extraDetails.status.isCompleted &&
                        !extraDetails.status.isRejected &&
                        !extraDetails.status.isCancelled &&
                        !extraDetails.hasDispute)
                      Row(
                        spacing: 8.0.w,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          IconButton(
                            onPressed: () => notifier.onChatUser(context),
                            style: IconButton.styleFrom(
                              foregroundColor: epicBlue,
                              backgroundColor:
                                  Colors.grey.shade400.withAlpha(50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0.r),
                              ),
                              minimumSize: Size.zero,
                              iconSize: 18.0.sp,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.chat_bubble),
                          ),
                          IconButton(
                            onPressed: () => notifier.onCallUser(context),
                            style: IconButton.styleFrom(
                              foregroundColor: epicBlue,
                              backgroundColor:
                                  Colors.grey.shade400.withAlpha(50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0.r),
                              ),
                              minimumSize: Size.zero,
                              iconSize: 18.0.sp,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(CupertinoIcons.phone_fill),
                          ),
                        ],
                      ),
                  ],
                ),
                8.0.verticalSpace,
                Divider(height: 18.0.h),

                /// 📋 Request Details
                PostDetailLayout(
                  username: 'customerName',
                  title: extraDetails.requestMessage ?? 'No description',
                  address: extraDetails.customerAddress,
                  createdOn: orderDetails.createdOn,
                  fileUris: extraDetails.fileUris,
                  isLoading: false,
                  isCustomer: true,
                  status: FeedResponseStatus.$Completed,
                ),

                if (extraDetails.status.isCreated ||
                    extraDetails.status.isAccepted) ...[
                  4.0.verticalSpace,
                  Row(
                    spacing: 12.0.w,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: AppButton.outlinedError(
                          onPressed: () =>
                              notifier.onCancelOrder(context, orderId),
                          isLoading: isCanceling,
                          text: 'Cancel',
                        ),
                      ),
                      Expanded(
                        child: AppButton.filled(
                          onPressed: isCanceling
                              ? null
                              : () => notifier.onEditOrderDetails(context),
                          text: 'Edit',
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 24.0.h),
                ] else if (extraDetails.status.isStarted &&
                    extraDetails.isVendorPossiblyAwol &&
                    !extraDetails.hasDispute) ...[
                  32.0.verticalSpace,
                  Center(
                    child: Text(
                      'Having issue with this order?',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  8.0.verticalSpace,
                  Center(
                    child: AppButton.outlinedPrimary(
                      text: 'Report a Problem',
                      onPressed: () => notifier.onReportIssue(context),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: orderDetailsAsyncValue.hasValue
          ? ActionButton(
              orderDetails: orderDetailsAsyncValue.value!,
              onMakePayment: () => notifier.onMakePayment(context),
              onWhereIsMyVendor: () => notifier.onWhereIsMyVendor(context),
              onReviewOrder: () => notifier.onReviewOrder(context),
            )
          : null,
      // bottomNavigationBar: orderDetailsAsyncValue.hasValue
      //     ? SafeArea(
      //         child: Column(
      //           mainAxisSize: MainAxisSize.min,
      //           children: <Widget>[
      //             /// ☑️ Make payment Button
      //             if (status!.isAwaitingPayment)
      //               Padding(
      //                 padding: EdgeInsets.symmetric(
      //                   vertical: 16.0.h,
      //                   horizontal: 16.0.w,
      //                 ),
      //                 child: Column(
      //                   spacing: 12.0.h,
      //                   children: <Widget>[
      //                     CustomAnimatedSwitcher(
      //                       value: price != null,
      //                       child: price == null
      //                           ? const SizedBox.shrink()
      //                           : Container(
      //                               padding: EdgeInsets.symmetric(
      //                                 vertical: 16.0.h,
      //                                 horizontal: 16.0.w,
      //                               ),
      //                               decoration: BoxDecoration(
      //                                 color: Colors.grey.shade200,
      //                                 borderRadius:
      //                                     BorderRadius.circular(12.0.r),
      //                               ),
      //                               child: Text(
      //                                 'You are about to pay ${price.toPrice()} '
      //                                 'to complete this request. '
      //                                 'Please confirm payment to proceed',
      //                                 style: TextStyle(
      //                                   fontSize: 14.0.sp,
      //                                   fontWeight: FontWeight.w500,
      //                                 ),
      //                               ),
      //                             ),
      //                     )
      //                         .animate()
      //                         .fadeIn(
      //                             delay: 500.ms,
      //                             duration: 500.ms,
      //                             curve: Curves.easeOut)
      //                         .scaleXY(delay: 500.ms, curve: Curves.easeOut),
      //                     CustomFilledButton(
      //                       isLoading: price == null,
      //                       text: price == null
      //                           ? 'Pay'
      //                           : 'Pay ${price.toPrice()} Now',
      //                       onPressed: () => notifier.onMakePayment(context),
      //                     ),
      //                   ],
      //                 ),
      //               )
      //             else if (status.isStarted)
      //               // else if (extraDetails!.status.isStarted &&
      //               //       extraDetails.isVendorPossiblyAwol &&
      //               //       !extraDetails.hasDispute)
      //               Padding(
      //                 padding: EdgeInsets.symmetric(
      //                   vertical: 16.0.h,
      //                   horizontal: 16.0.w,
      //                 ),
      //                 child: CustomFilledButton(
      //                   icon: const Icon(Icons.location_pin),
      //                   text: 'Where is my vendor?',
      //                   onPressed: () => notifier.onWhereIsMyVendor(context),
      //                 ),
      //               )
      //             else if (status.isCompleted && !extraDetails!.hasReviewed)
      //               Padding(
      //                 padding: EdgeInsets.symmetric(
      //                   vertical: 16.0.h,
      //                   horizontal: 16.0.w,
      //                 ),
      //                 child: CustomFilledButton(
      //                   text: 'Review order',
      //                   onPressed: () => notifier.onReviewOrder(context),
      //                 ),
      //               ),
      //           ],
      //         )
      //             .animate()
      //             .fadeIn(duration: 500.ms, curve: Curves.easeOut)
      //             .slideY(
      //               begin: 0.3,
      //               end: 0.0,
      //               duration: 500.ms,
      //               curve: Curves.easeOut,
      //             )
      //             .then()
      //             .slideY(
      //               begin: 0.0,
      //               end: -0.02,
      //               duration: 200.ms,
      //               curve: Curves.easeOut,
      //             )
      //             .slideY(
      //               begin: -0.02,
      //               end: 0.0,
      //               duration: 150.ms,
      //               curve: Curves.easeIn,
      //             ),
      //       )
      //     : null,
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.orderDetails,
    required this.onMakePayment,
    required this.onWhereIsMyVendor,
    required this.onReviewOrder,
  });

  final OrderDetails orderDetails;
  final VoidCallback onMakePayment;
  final VoidCallback onWhereIsMyVendor;
  final VoidCallback onReviewOrder;

  @override
  Widget build(BuildContext context) {
    final price = orderDetails.extraDetails!.price;

    switch (orderDetails.status) {
      case RegularOrderStatus.$Created:
        break;
      case RegularOrderStatus.$Accepted:
        break;
      case RegularOrderStatus.$PendingStartConfirmation:
        break;
      case RegularOrderStatus.$Started:
        if (orderDetails.status.isStarted &&
            orderDetails.extraDetails!.isVendorPossiblyAwol &&
            !orderDetails.extraDetails!.hasDispute) {
          return Padding(
            padding: EdgeInsets.symmetric(
              vertical: 16.0.h,
              horizontal: 16.0.w,
            ),
            child: CustomFilledButton(
              icon: const Icon(Icons.location_pin),
              text: 'Where is my vendor?',
              onPressed: onWhereIsMyVendor,
            ),
          );
        }
      case RegularOrderStatus.$AwaitingPayment:
        return Padding(
          padding: EdgeInsets.symmetric(
            vertical: 16.0.h,
            horizontal: 16.0.w,
          ),
          child: Column(
            spacing: 12.0.h,
            children: <Widget>[
              CustomAnimatedSwitcher(
                value: price != null,
                child: price == null
                    ? const SizedBox.shrink()
                    : Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 16.0.h,
                          horizontal: 16.0.w,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12.0.r),
                        ),
                        child: Text(
                          'You are about to pay ${price.toPrice()} '
                          'to complete this request. '
                          'Please confirm payment to proceed',
                          style: TextStyle(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
              )
                  .animate()
                  .fadeIn(
                      delay: 500.ms, duration: 500.ms, curve: Curves.easeOut)
                  .scaleXY(delay: 500.ms, curve: Curves.easeOut),
              CustomFilledButton(
                isLoading: price == null,
                text: price == null ? 'Pay' : 'Pay ${price.toPrice()} Now',
                onPressed: onMakePayment,
              ),
            ],
          ),
        );

      case RegularOrderStatus.$Completed:
        if (orderDetails.status.isCompleted &&
            !orderDetails.extraDetails!.hasReviewed) {
          return Padding(
            padding: EdgeInsets.symmetric(
              vertical: 16.0.h,
              horizontal: 16.0.w,
            ),
            child: CustomFilledButton(
              text: 'Review order',
              onPressed: onReviewOrder,
            ),
          );
        }
      case RegularOrderStatus.$Rejected:
        break;
      case RegularOrderStatus.$Cancelled:
        break;
    }
    return const SizedBox.shrink();
    // return SafeArea(
    //   child: Column(
    //     mainAxisSize: MainAxisSize.min,
    //     children: <Widget>[
    //       /// ☑️ Make payment Button
    //       if (status!.isAwaitingPayment)
    //         Padding(
    //           padding: EdgeInsets.symmetric(
    //             vertical: 16.0.h,
    //             horizontal: 16.0.w,
    //           ),
    //           child: Column(
    //             spacing: 12.0.h,
    //             children: <Widget>[
    //               CustomAnimatedSwitcher(
    //                 value: price != null,
    //                 child: price == null
    //                     ? const SizedBox.shrink()
    //                     : Container(
    //                         padding: EdgeInsets.symmetric(
    //                           vertical: 16.0.h,
    //                           horizontal: 16.0.w,
    //                         ),
    //                         decoration: BoxDecoration(
    //                           color: Colors.grey.shade200,
    //                           borderRadius: BorderRadius.circular(12.0.r),
    //                         ),
    //                         child: Text(
    //                           'You are about to pay ${price.toPrice()} '
    //                           'to complete this request. '
    //                           'Please confirm payment to proceed',
    //                           style: TextStyle(
    //                             fontSize: 14.0.sp,
    //                             fontWeight: FontWeight.w500,
    //                           ),
    //                         ),
    //                       ),
    //               )
    //                   .animate()
    //                   .fadeIn(
    //                       delay: 500.ms,
    //                       duration: 500.ms,
    //                       curve: Curves.easeOut)
    //                   .scaleXY(delay: 500.ms, curve: Curves.easeOut),
    //               CustomFilledButton(
    //                 isLoading: price == null,
    //                 text: price == null ? 'Pay' : 'Pay ${price.toPrice()} Now',
    //                 onPressed: () => notifier.onMakePayment(context),
    //               ),
    //             ],
    //           ),
    //         )
    //       else if (status.isStarted)
    //         // else if (extraDetails!.status.isStarted &&
    //         //       extraDetails.isVendorPossiblyAwol &&
    //         //       !extraDetails.hasDispute)
    //         Padding(
    //           padding: EdgeInsets.symmetric(
    //             vertical: 16.0.h,
    //             horizontal: 16.0.w,
    //           ),
    //           child: CustomFilledButton(
    //             icon: const Icon(Icons.location_pin),
    //             text: 'Where is my vendor?',
    //             onPressed: () => notifier.onWhereIsMyVendor(context),
    //           ),
    //         )
    //       else if (status.isCompleted && !extraDetails!.hasReviewed)
    //         Padding(
    //           padding: EdgeInsets.symmetric(
    //             vertical: 16.0.h,
    //             horizontal: 16.0.w,
    //           ),
    //           child: CustomFilledButton(
    //             text: 'Review order',
    //             onPressed: () => notifier.onReviewOrder(context),
    //           ),
    //         ),
    //     ],
    //   )
    //       .animate()
    //       .fadeIn(duration: 500.ms, curve: Curves.easeOut)
    //       .slideY(
    //         begin: 0.3,
    //         end: 0.0,
    //         duration: 500.ms,
    //         curve: Curves.easeOut,
    //       )
    //       .then()
    //       .slideY(
    //         begin: 0.0,
    //         end: -0.02,
    //         duration: 200.ms,
    //         curve: Curves.easeOut,
    //       )
    //       .slideY(
    //         begin: -0.02,
    //         end: 0.0,
    //         duration: 150.ms,
    //         curve: Curves.easeIn,
    //       ),
    // );
  }
}
