import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/network_error_widget.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/enums.dart';
import '../../../utils/paginated_provider.dart';
import '../../home_screen/customer/components/home_card.dart';
import '../components/order_card.dart';
import 'provider.dart';

class VendorOrderTabBarView extends ConsumerWidget {
  const VendorOrderTabBarView(this.status, {super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arg = status.serverName;
    final stateAsyncValue = ref.watch(vendorOrdersFutureNotifierProvider(arg));
    final notifier = ref.read(vendorOrdersFutureNotifierProvider(arg).notifier);

    return stateAsyncValue.when(
      loading: () => const ServiceLoadingListView(length: 5),
      error: (Object error, StackTrace stackTrace) {
        return NetworkErrorWidget(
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
                    Icons.blinds_closed,
                    color: Colors.grey.shade300,
                    size: 96.0,
                  ),
                  Text(
                    'Nothing found',
                    style: Work4MeTextStyle.subHeadLine,
                  ),
                  Text(
                    'You have no ${status.title} orders yet. '
                    'Orders that are ${status.title} will be listed here.',
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.0.h),
                  FilledButton(
                    child: const Text('Click to refresh'),
                    onPressed: () => notifier.onRefresh(true),
                  ),
                ],
              ),
            ),
          );
        }

        final id = 'vendor-orders-${status.serverName}';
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
                name: order.customerFullName,
                price: null,
                serviceAction: order.customerFullName,
                datetime: order.acceptedDate,
                // status: status,
                // isOnHold: order.onHold,
                status: RegularOrderStatus.$Completed,
                isOnHold: false,
                isCurrentUserCustomer: false,
                isRegularPostOrder: false,
                onPressed: () => notifier.onPressed(context),
              );
            },
          ),
        );
      },
    );
  }
}
