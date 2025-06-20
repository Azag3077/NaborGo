import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/app_buttons.dart';
import '../../../../components/error_widget.dart';
import '../../../../constants/color_constants.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../components/details_layout.dart';
import '../components/banner.dart';
import '../components/base_button.dart';
import '../components/profile_and_contact_row.dart';
import 'provider.dart';

final _isInitializedStateProvider =
    StateProvider.family<bool, String>((_, __) => false);

class CustomerRegularOrderDetailsPage extends ConsumerStatefulWidget {
  const CustomerRegularOrderDetailsPage(this.orderDetails, this.id, {super.key});

  // Only one of orderDetails and id can be passed.
  final OrderDetails? orderDetails;
  final String? id;
  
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
      if (widget.orderDetails == null && widget.id != null) {
        final placeholder = OrderDetails(
          id: widget.id!,
          vendorName: '',
          vendorPhotoFileUri: null,
          serviceAction: '',
          createdOn: DateTime.now(),
          statusDateChanged: DateTime.now(),
          status: RegularOrderStatus.$Created,
          reference: '',
          postId: null,
          isCustomer: true,
          hasExtra: false,
          extraDetails: null,
          allFieldsEmpty: true,
        );

        ref.read(orderDetailsStateProvider.notifier).state = placeholder;
        ref.read(_isInitializedStateProvider(widget.id!).notifier).state = false;

        ref.refresh(customerRegularOrderDetailsPageProvider(widget.id!).future).then((fetchedOrderDetails) {
          final updated = fetchedOrderDetails.copyWith(allFieldsEmpty: false);
          ref.read(orderDetailsStateProvider.notifier).state = updated;
          ref.read(_isInitializedStateProvider(widget.id!).notifier).state = true;
        });

        return;
      }

      if (widget.orderDetails!.allFieldsEmpty) {
        ref.read(_isInitializedStateProvider(widget.orderDetails!.id).notifier).state = false;

        ref.refresh(customerRegularOrderDetailsPageProvider(widget.orderDetails!.id).future).then((fetchedOrderDetails) {
          final updated = fetchedOrderDetails.copyWith(allFieldsEmpty: false);
          ref.read(orderDetailsStateProvider.notifier).state = updated;
          ref.read(_isInitializedStateProvider(widget.orderDetails!.id).notifier).state = true;
        });
      }
      else{
        ref.read(orderDetailsStateProvider.notifier).state = widget.orderDetails;
        ref.read(_isInitializedStateProvider(widget.orderDetails!.id).notifier).state = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isInitialized =
        ref.watch(_isInitializedStateProvider(widget.orderDetails!.id));

    if (!isInitialized) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: Center(
          child: CircularProgressIndicator(
            color: epicBlue,
            strokeCap: StrokeCap.round,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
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

    final isSilentlyReloading =
        ref.watch(isSilentlyReloadingStateProvider(orderId));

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

          return Column(
            children: <Widget>[
              CustomAnimatedSwitcher(
                value: isSilentlyReloading,
                child: LinearProgressIndicator(
                  color: epicBlue,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  minHeight: 2.0.h,
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref.refresh(
                      customerRegularOrderDetailsPageProvider(orderId).future),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16.0.w, 8.0.h, 16.0.w, 64.0.h),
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

                      if (!isSilentlyReloading)
                        StatusBanner(
                          orderDetails: orderDetails,
                          username: username,
                          isAccepting: isAccepting,
                          isCanceling: isCanceling,
                          isConfirmingProgress: isConfirmingProgress,
                          isReportingNotStarted: isReportingNotStarted,
                          onAcceptPrice: () => notifier.onAcceptPrice(context),
                          onCancelOrder: () => notifier.onCancelOrder(context),
                          onProposePrice: () =>
                              notifier.onProposePrice(context),
                          onChatUser: () => notifier.onChatUser(context),
                          onViewDisputeThread: () =>
                              notifier.onViewDisputeThread(context),
                          onConfirmInProgress: () =>
                              notifier.onConfirmInProgress(context),
                          onServiceHasStarted: () =>
                              notifier.onServiceHasStarted(context),
                        ),

                      SizedBox(height: 6.0.h),
                      Divider(height: 14.0.h),
                      Text(
                        'Vendor',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 6.0.h),

                      /// 📋 Request Details
                      ProfileAndContactRow(
                        imageUrl: orderDetails.vendorPhotoFileUri,
                        username: username,
                        showStatus: !orderDetailsAsyncValue.isLoading,
                        status: orderDetails.status,
                        statusDateChanged: orderDetails.statusDateChanged,
                        hasDispute: extraDetails.dispute != null,
                        onChatUser: () => notifier.onChatUser(context),
                        onCallUser: () => notifier.onCallUser(context),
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
                                    : () =>
                                        notifier.onEditOrderDetails(context),
                                text: 'Edit',
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 24.0.h),
                      ] else if (extraDetails.status.isStarted &&
                          extraDetails.isVendorPossiblyAwol &&
                          extraDetails.dispute == null) ...[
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
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: ActionButton(
        orderDetails: orderDetailsAsyncValue.value,
        onMakePayment: () => notifier.onMakePayment(context),
        onWhereIsMyVendor: () => notifier.onWhereIsMyVendor(context),
        onReviewOrder: () => notifier.onReviewOrder(context),
      ),
    );
  }
}
