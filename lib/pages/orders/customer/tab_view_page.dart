import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/network_error_widget.dart';
import '../../../components/scrollview.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/enums.dart';
import '../../../data/models/orders.dart';
import '../../../pages/unauthenticated/page.dart';
import '../../../screens/home_screen/customer/components/home_card.dart';
import '../../../utils/providers.dart';
import '../components/order_card.dart';
import 'provider.dart';

class CustomerOrderTabBarView extends ConsumerWidget {
  const CustomerOrderTabBarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;

    if (userProfile.isGuest) {
      return const UnAuthenticatedPage('view your orders and activities.');
    }

    final stateAsyncValue =
        ref.watch(customerOrdersPageProvider(OrderTab.$All));
    final notifier =
        ref.read(customerOrdersPageProvider(OrderTab.$All).notifier);

    return stateAsyncValue.when(
      loading: () => const ServiceLoadingListView(length: 7),
      error: (Object error, StackTrace stackTrace) {
        return NetworkErrorWidget(
          error: error,
          stackTrace: stackTrace,
          actionCallback: notifier.onRetry,
        );
      },
      data: (state) {
        if (state.data.isEmpty) {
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

        // --- Group orders ---
        final requiresAttention = <RegularOrder>[];
        final inProgress = <RegularOrder>[];
        final completedCancelled = <RegularOrder>[];

        for (final order in state.data) {
          final bool isCompleted =
              order.status == RegularOrderStatus.$Completed;
          final bool isCancelled =
              order.status == RegularOrderStatus.$Cancelled;
          final bool needsAttention = order.onHold ||
              order.status == RegularOrderStatus.$AwaitingPayment ||
              order.status == RegularOrderStatus.$Created;

          if (needsAttention) {
            requiresAttention.add(order);
          } else if (!isCompleted && !isCancelled) {
            inProgress.add(order);
          } else {
            completedCancelled.add(order);
          }
        }

        // Merge into one list with section markers
        final displayList = <_SectionOrOrder>[
          if (requiresAttention.isNotEmpty)
            _SectionOrOrder.header('Requires Attention'),
          ...requiresAttention.map(_SectionOrOrder.order),
          if (inProgress.isNotEmpty)
            _SectionOrOrder.header('In Progress'),
          ...inProgress.map(_SectionOrOrder.order),
          if (completedCancelled.isNotEmpty)
            _SectionOrOrder.header('Completed / Cancelled'),
          ...completedCancelled.map(_SectionOrOrder.order),
        ];

        return PaginatedScrollView(
          onRefresh: notifier.onRefresh,
          onFetch: notifier.onFetch,
          data: displayList,
          totalCount: state.totalCount,
          padding:
              EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 48.0.h),
          itemBuilder: (_, int index) {
            final item = displayList[index];
            if (item.isHeader) {
              return Padding(
                padding: EdgeInsets.only(
                    top: 16.0.h, bottom: 8.0.h),
                child: Text(
                  item.header!,
                  style: Work4MeTextStyle.body2SemiBold.copyWith(
                    fontSize: 16.0.sp,
                    color: Colors.black87,
                  ),
                ),
              );
            }
            final order = item.order!;
            return OrderCard(
              name: order.otherPartyName,
              price: order.price,
              serviceAction: order.serviceAction,
              datetime: order.statusDateChanged,
              status: order.status,
              isOnHold: order.onHold,
              isCurrentUserCustomer:
                  order.isCurrentUserCustomer,
              isRegularPostOrder: order.postId == null,
              onPressed: () =>
                  notifier.onPressed(context, order),
              // onChat: () => notifier.onChat(context, order),
            );
          },
        );
      },
    );
  }
}

/// Helper model for mixed list of headers and orders
class _SectionOrOrder {
  final String? header;
  final RegularOrder? order;

  bool get isHeader => header != null;

  _SectionOrOrder.header(this.header) : order = null;
  _SectionOrOrder.order(this.order) : header = null;
}
