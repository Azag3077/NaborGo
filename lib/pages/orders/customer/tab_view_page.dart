import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/network_error_widget.dart';
import '../../../components/scrollview.dart';
import '../../../constants/color_constants.dart';
import '../../../data/enums.dart';
import '../../../pages/unauthenticated/page.dart';
import '../../../screens/home_screen/customer/components/home_card.dart';
import '../../../utils/providers.dart';
import '../components/order_card.dart';
import 'provider.dart';

class CustomerOrderTabBarView extends ConsumerWidget {
  const CustomerOrderTabBarView(this.status, {super.key});

  final OrderTab? status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;

    if (userProfile.isGuest) {
      return const UnAuthenticatedPage('view your orders and activities.');
    }

    final stateAsyncValue = ref.watch(customerOrdersPageProvider(status));
    final notifier = ref.read(customerOrdersPageProvider(status).notifier);

    return stateAsyncValue.when(
      loading: () => const ServiceLoadingListView(length: 5),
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

        return PaginatedScrollView(
          onRefresh: notifier.onRefresh,
          onFetch: notifier.onFetch,
          data: state.data,
          totalCount: state.totalCount,
          padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 48.0.h),
          itemBuilder: (_, int index) {
            final order = state.data.elementAt(index);

            return OrderCard(
              imageUrl: order.otherPartyPhotoFileUri,
              name: order.otherPartyName,
              price: order.price,
              serviceAction: order.serviceAction,
              datetime: order.statusDateChanged,
              status: order.status,
              isOnHold: order.onHold,
              isCurrentUserCustomer: order.isCurrentUserCustomer,
              isRegularPostOrder: order.postId == null,
              onPressed: () => notifier.onPressed(context, order),
            );
          },
        );
      },
    );
  }
}
