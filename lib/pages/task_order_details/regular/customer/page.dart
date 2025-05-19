import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/error_widget.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/datetime.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../screens/chat/components/profile_image.dart';
import '../../../../screens/orders_screen/customer/provider.dart';
import '../../components/details_layout.dart';
import '../components/banner.dart';
import 'provider.dart';

class CustomerRegularOrderDetailsPage extends ConsumerWidget {
  const CustomerRegularOrderDetailsPage(this.pageArgs, {super.key});

  static const routeName = 'customer-regular-order-details';
  final (String?, RegularOrderStatus?, CustomerFullOrderDetails?) pageArgs;

  String? get _id => pageArgs.$1;

  RegularOrderStatus? get _status => pageArgs.$2;

  // Usually, this is used to send full data from push notification
  // and would be null for all other navigational cases.

  CustomerFullOrderDetails? get _fullOrderDetails => pageArgs.$3;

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
    final id = _id ?? _fullOrderDetails?.id;
    final stateAsyncValue = _fullOrderDetails != null
        ? AsyncValue<CustomerOrderDetails>.data(_fullOrderDetails!.toOrderDetails())
        : ref.watch(customerRegularOrderDetailsPageProvider(_id!));

    final notifier = ref.read(customerRegularOrderDetailsPageProvider(id!).notifier);

    CustomerOrder order;
    final data = ref.watch(customerOrdersPageProvider(_status)).valueOrNull;
    if (_fullOrderDetails == null){
      order = data?.data.singleWhere((e) => e.id == _id) ?? (throw Exception('Order not found'));
    }
    else{
      order = _fullOrderDetails!.toOrder();
    }
    
    final username = order.vendorName.split(' ').first;

    final isLoading = stateAsyncValue.isLoading;
    final isAccepting = ref.watch(isAcceptingStateProvider(order.id));

    return Scaffold(
      body: stateAsyncValue.when(
        loading: () => _buildLoadingSpinner(context),
        error: (error, stackTrace) {
          if (stateAsyncValue.isLoading) return _buildLoadingSpinner(context);

          return Padding(
            padding: EdgeInsets.only(top: 120.0.h),
            child: FutureErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: () =>
                  ref.refresh(customerRegularOrderDetailsPageProvider(order.id)),
            ),
          );
        },
        data: (details) {
          return Scaffold(
            appBar: AppBar(title: const Text('Order Details')),
            body: RefreshIndicator(
              onRefresh: () => ref
                  .refresh(customerRegularOrderDetailsPageProvider(order.id).future),
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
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
                        details.serviceName,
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
                        order.reference.split('-').last,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.0.sp,
                        ),
                      ),
                    ],
                  ),
                  8.0.verticalSpace,

                  StatusBanner(
                    order: order,
                    details: details,
                    username: username,
                    onAcceptPrice: isAccepting
                        ? null
                        : () => notifier.onAcceptPrice(context, id),
                    onProposePrice: () =>
                        notifier.onProposePrice(context, order.id, details.price!),
                    onChatUser: () => notifier.onChatUser(context, order.id),
                  ),

                  Divider(height: 32.0.h),

                  /// 📋 Request Details
                  if (order.status.isAccepted) ...[
                    Row(
                      spacing: 8.0.w,
                      children: <Widget>[
                        ProfileImage(
                          imageUrl: order.vendorPhotoFileUri,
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
                                  if (isLoading)
                                    Center(
                                      child: SizedBox.square(
                                        dimension: 10.0.w,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 1.6.w,
                                          color: epicBlue,
                                          backgroundColor: epicBlueSecondary,
                                        ),
                                      ),
                                    ),
                                  CustomAnimatedSwitcher(
                                    axis: Axis.horizontal,
                                    value: !isLoading,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 2.0.h,
                                        horizontal: 8.0.w,
                                      ),
                                      decoration: BoxDecoration(
                                        // color: order.status!.bgColor,
                                        color: Colors.teal,
                                        borderRadius:
                                            BorderRadius.circular(5.0.r),
                                      ),
                                      child: Text(
                                        order.status.label,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.normal,
                                          fontSize: 11.0.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    order.statusDateChanged.timeAgo1(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                    8.0.verticalSpace,
                    Divider(height: 18.0.h),
                  ],

                  /// 📋 Request Details
                  PostDetailLayout(
                    username: 'customerName',
                    title: details.requestMessage ?? 'No description',
                    address: details.customerAddress,
                    createdOn: order.createdOn,
                    fileUris: details.fileUris,
                    isLoading: false,
                    isCustomer: true,
                    status: FeedResponseStatus.$Completed,
                  ),

                  if (order.status.isCreated) ...[
                    4.0.verticalSpace,
                    Row(
                      spacing: 12.0.w,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            // onPressed: acceptIsLoading || ignoreIsLoading ? null : onIgnore,
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: pryRed,
                              side: BorderSide(color: pryRed),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6.0.r),
                              ),
                            ),
                            // child: _buildLabel('Ignore', ignoreIsLoading),
                            child: _buildLabel('Ignore', false),
                          ),
                        ),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {},
                            // onPressed: acceptIsLoading || ignoreIsLoading ? null : onAccept,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: epicBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6.0.r),
                              ),
                            ),
                            // child: _buildLabel('Accept', acceptIsLoading),
                            child: _buildLabel('Accept', false),
                          ),
                        ),
                      ],
                    ),
                    Divider(height: 24.0.h),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabel(String text, bool isLoading) {
    if (isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.0.w),
        child: const SizedBox.square(
          dimension: 12.0,
          child: CircularProgressIndicator(
            strokeWidth: 2.0,
          ),
        ),
      );
    }

    return Text(text);
  }
}
