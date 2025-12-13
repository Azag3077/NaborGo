import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/network_error_widget.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../screens/home_screen/customer/components/home_card.dart';
import '../../utils/paginated_provider.dart';
import '../../utils/providers.dart';
import '../unauthenticated/page.dart';
import 'components/list_tile.dart';
import 'provider.dart';

/// Notifications page showing a paginated list of [NotificationListTile].
class NotificationPage extends ConsumerWidget {
  const NotificationPage({super.key});

  static const routeName = 'notification';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;

    if (userProfile.isGuest) {
      return const Center(
        child: UnAuthenticatedPage('view your orders and activities.'),
      );
    }

    final stateAsyncValue = ref.watch(notificationPageProvider(null));
    final notifier = ref.read(notificationPageProvider(null).notifier);

    final hasUnreadNotifications =
        stateAsyncValue.valueOrNull?.any((n) => !n.isRead) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: hasUnreadNotifications
            ? [
                IconButton(
                  onPressed: () async {
                    try {
                      await notifier.markAllAsRead();
                    } catch (e) {
                      // Error is already handled in the provider
                    }
                  },
                  icon: Icon(
                    Icons.done_all,
                    color: epicBlue,
                  ),
                  tooltip: 'Mark all as read',
                ),
              ]
            : null,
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
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.notifications_none,
                      color: Colors.grey.shade300,
                      size: 96.0,
                    ),
                    12.0.verticalSpace,
                    Text(
                      'No notifications yet',
                      style: Work4MeTextStyle.subHeadLine,
                    ),
                    6.0.verticalSpace,
                    const Text(
                      'When there’s something new, it’ll show up here.',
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
