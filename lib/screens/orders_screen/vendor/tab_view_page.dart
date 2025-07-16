import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/network_error_widget.dart';
import '../../../components/scrollview.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/enums.dart';
import '../../../pages/unauthenticated/page.dart';
import '../../../utils/paginated_provider.dart';
import '../../../utils/providers.dart';
import '../../home_screen/customer/components/home_card.dart';
import '../components/order_card.dart';
import 'provider.dart';

class VendorOrderTabBarView extends ConsumerWidget {
  const VendorOrderTabBarView(this.status, {super.key});

  final OrderTab? status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;

    if (userProfile.isGuest) {
      return const UnAuthenticatedPage('view your orders and activities.');
    }

    final provider = vendorOrdersFutureNotifierProvider(status);
    final stateAsyncValue = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    return stateAsyncValue.when(
      loading: () => const ServiceLoadingListView(length: 5),
      error: (Object error, StackTrace stackTrace) {
        return NetworkErrorWidget(
          error: error,
          stackTrace: stackTrace,
          actionCallback: notifier.onRefresh,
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

            // return OrderCard(
            //   imageUrl: order.otherPartyPhotoFileUri,
            //   name: order.otherPartyName,
            //   price: order.price,
            //   serviceAction: order.serviceAction,
            //   datetime: order.statusDateChanged,
            //   status: order.status,
            //   isOnHold: order.onHold,
            //   isCurrentUserCustomer: order.isCurrentUserCustomer,
            //   isRegularPostOrder: order.postId == null,
            //   onPressed: () => notifier.onPressed(context, order),
            // );
          },
        );

        // return RefreshIndicator(
        //   notificationPredicate: notifier.onNotification,
        //   onRefresh: () async => notifier.onPullToRefresh(id),
        //   child: ListView.separated(
        //     padding: EdgeInsets.all(16.0.sp),
        //     itemCount: data.length + (showBottomLoadingSpinner ? 1 : 0),
        //     separatorBuilder: (_, __) => SizedBox(height: 16.h),
        //     itemBuilder: (BuildContext context, int index) {
        //       if (index == data.length && showBottomLoadingSpinner) {
        //         return Padding(
        //           padding: EdgeInsets.symmetric(vertical: 16.0.h),
        //           child: Center(
        //             child: CircularProgressIndicator(
        //               strokeWidth: 3.0.w,
        //               strokeCap: StrokeCap.round,
        //               backgroundColor: epicBlueSecondary,
        //               color: epicBlue,
        //             ),
        //           ),
        //         );
        //       }
        //
        //       final order = data.elementAt(index);
        //
        //       return OrderCard(
        //         imageUrl: order.photoFileUri,
        //         name: order.customerFullName,
        //         price: null,
        //         serviceAction: order.customerFullName,
        //         datetime: order.acceptedDate,
        //         // status: status,
        //         // isOnHold: order.onHold,
        //         status: RegularOrderStatus.$Completed,
        //         isOnHold: false,
        //         isCurrentUserCustomer: false,
        //         isRegularPostOrder: false,
        //         onPressed: () => notifier.onPressed(context),
        //       );
        //     },
        //   ),
        // );
      },
    );
  }
}
