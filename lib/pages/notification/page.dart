import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/network_error_widget.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../screens/home_screen/customer/components/home_card.dart';
import '../../utils/paginated_provider.dart';
import 'components/list_tile.dart';
import 'provider.dart';

class NotificationPage extends ConsumerWidget {
  const NotificationPage({super.key});

  static const routeName = 'notification';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsyncValue = ref.watch(notificationPageProvider(null));
    final notifier = ref.read(notificationPageProvider(null).notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: stateAsyncValue.when(
        loading: () => const ServiceLoadingListView(length: 6),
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
                    const Text(
                      'We found no near by vendor for this service. '
                      'Please check back later.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          const ptrId = routeName;
          final isRefreshing = stateAsyncValue.isRefreshing;
          final isPullToRefresh = ref.watch(didPullToRefreshProvider(ptrId));
          final showBottomLoadingSpinner = isRefreshing && !isPullToRefresh;

          return RefreshIndicator(
            notificationPredicate: notifier.onNotification,
            onRefresh: () => notifier.onPullToRefresh(ptrId),
            child: ListView.separated(
              itemCount: data.length + (showBottomLoadingSpinner ? 1 : 0),
              padding: EdgeInsets.all(16.0.sp),
              separatorBuilder: (_, __) => 8.0.verticalSpace,
              itemBuilder: (BuildContext context, int index) {
                if (index == data.length && showBottomLoadingSpinner) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0.h),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: epicBlue,
                        strokeWidth: 3.0.w,
                        strokeCap: StrokeCap.round,
                        backgroundColor: epicBlueSecondary,
                      ),
                    ),
                  );
                }

                final notification = data.elementAt(index);

                return NotificationListTile(
                  notification: notification,
                  onTap: () => notifier.onTapNotification(context, index),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
