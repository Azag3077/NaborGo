import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/error_widget.dart';
import '../../../constants/color_constants.dart';
import '../../../data/enums.dart';
import '../../../data/models/customer_orders.dart';
import '../../../utils/paginated_provider.dart';
import '../../home_screen/customer/components/home_card.dart';
import '../components/order_card.dart';
import 'provider.dart';

class CustomerOrderTabBarView extends ConsumerWidget {
  const CustomerOrderTabBarView(this.status, {super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arg = status.serverName;
    ref.watch(openedCardsStateProvider(arg));
    final stateAsyncValue =
        ref.watch(customerOrdersFutureNotifierProvider(arg));
    final notifier =
        ref.read(customerOrdersFutureNotifierProvider(arg).notifier);

    final id = 'customer-orders-${status.serverName}';
    final isRefreshing = stateAsyncValue.isRefreshing;
    final isPullToRefresh = ref.watch(didPullToRefreshProvider(id));
    final showBottomLoadingSpinner = isRefreshing && !isPullToRefresh;

    final data = List.generate(10, (i) {
      return CustomerOrder(
        id: id,
        vendorName: 'vendorName',
        photoFileUri: 'photoFileUri',
        createdOn: DateTime.now(),
        acceptedDate: DateTime.now(),
      );
    });

    return RefreshIndicator(
      notificationPredicate: notifier.onNotification,
      onRefresh: () async => notifier.onPullToRefresh(id),
      child: ListView.separated(
        padding: EdgeInsets.all(16.0.sp),
        itemCount: data.length + (showBottomLoadingSpinner ? 1 : 0),
        separatorBuilder: (_, __) => SizedBox(height: 16.h),
        itemBuilder: (BuildContext context, int index) {
          if (index == data.length && showBottomLoadingSpinner) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0.h),
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 3.0.w,
                  strokeCap: StrokeCap.round,
                  backgroundColor: epicBlueSecondary,
                  color: epicBlue,
                ),
              ),
            );
          }

          final order = data.elementAt(index);
          return OrderCard(
            imageUrl: order.photoFileUri,
            name: order.vendorName,
            datetime: order.acceptedDate,
            address: order.city,
            status: status,
            isCustomer: true,
            onPressed: () => notifier.onPressed(context, order.id, status),
            isExpanded: notifier.appointmentCardIsExpanded(order.id),
            onExpand: () => notifier.onExpandOrderCard(order.id),
            onCall: () => notifier.onContact(context, order),
            onChat: () => notifier.onChat(context, order),
            onCancel: () => notifier.onCancel(context, order.id),
            onComplete: () => notifier.onComplete(context, order.id),
          );
        },
      ),
    );

    return stateAsyncValue.when(
      loading: () => const ServiceLoadingListView(lenght: 5),
      error: (Object error, StackTrace stackTrace) {
        return FutureErrorWidget(
          error: error,
          stackTrace: stackTrace,
          actionCallback: () => notifier.onRefresh(true),
        );
      },
      data: (data) {
        if (data.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(16.0.sp),
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 64.0),
                  Icon(
                    Icons.calendar_month,
                    color: epicBlue,
                    size: 96.0,
                  ),
                  SizedBox(height: 8.0.h),
                  const Text(
                    'Your booking history is empty',
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.0.h),
                  FilledButton(
                    onPressed: () => notifier.onRequestVendor(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: epicBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.0.r),
                      ),
                    ),
                    child: Row(
                      spacing: 8.0.w,
                      mainAxisSize: MainAxisSize.min,
                      children: const <Widget>[
                        Icon(Icons.add),
                        Text('Request a vendor now'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final id = 'customer-orders-${status.serverName}';
        final isRefreshing = stateAsyncValue.isRefreshing;
        final isPullToRefresh = ref.watch(didPullToRefreshProvider(id));
        final showBottomLoadingSpinner = isRefreshing && !isPullToRefresh;

        return RefreshIndicator(
          notificationPredicate: notifier.onNotification,
          onRefresh: () async => notifier.onPullToRefresh(id),
          child: ListView.separated(
            padding: EdgeInsets.all(16.0.sp),
            itemCount: data.length + (showBottomLoadingSpinner ? 1 : 0),
            separatorBuilder: (_, __) => SizedBox(height: 16.h),
            itemBuilder: (BuildContext context, int index) {
              if (index == data.length && showBottomLoadingSpinner) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0.h),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 3.0.w,
                      strokeCap: StrokeCap.round,
                      backgroundColor: epicBlueSecondary,
                      color: epicBlue,
                    ),
                  ),
                );
              }

              final order = data.elementAt(index);
              return OrderCard(
                imageUrl: order.photoFileUri,
                name: order.vendorName,
                datetime: order.acceptedDate,
                address: order.city,
                status: status,
                isCustomer: true,
                onPressed: () => notifier.onPressed(context, order.id, status),
                isExpanded: notifier.appointmentCardIsExpanded(order.id),
                onExpand: () => notifier.onExpandOrderCard(order.id),
                onCall: () => notifier.onContact(context, order),
                onChat: () => notifier.onChat(context, order),
                onCancel: () => notifier.onCancel(context, order.id),
                onComplete: () => notifier.onComplete(context, order.id),
              );
            },
          ),
        );
      },
    );
  }
}
