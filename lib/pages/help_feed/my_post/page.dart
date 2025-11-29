import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/error_banner.dart';
import '../../../../components/scrollview.dart';
import '../../../../screens/home_screen/customer/components/home_card.dart';
import '../../../../utils/providers.dart';
import '../../../components/network_error_widget.dart';
import '../../unauthenticated/page.dart';
import '../components/card.dart';
import '../components/empty_feed.dart';
import 'provider.dart';

class MyPostTab extends ConsumerWidget {
  const MyPostTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;

    if (userProfile.isGuest) {
      return const UnAuthenticatedPage('view your posts');
    }

    final stateAsyncValue = ref.watch(myPostTabProvider);
    final notifier = ref.read(myPostTabProvider.notifier);

    // Check if there's an error but we have cached data
    final hasErrorWithData = stateAsyncValue.hasValue && notifier.lastError != null;

    return stateAsyncValue.when(
      loading: () => const ServiceLoadingListView(length: 6),
      error: (Object error, StackTrace stackTrace) {
        return NetworkErrorWidget(
          error: error,
          stackTrace: stackTrace,
          actionCallback: notifier.onRetry,
        );
      },
      data: (data) {
        if (data.data.isEmpty && !hasErrorWithData) {
          return EmptyFeedPage(
            onPostFeed: () => notifier.onPostFeed(context),
            isCustomer: userProfile.roleNames.first.isCurrentUserCustomer,
          );
        }

        return Column(
          children: [
            // Show error banner if there's an error but we have cached data
            if (hasErrorWithData)
              ErrorBanner(
                message: 'Showing cached data. Please check your connection.',
                onRetry: notifier.onRetry,
                onDismiss: notifier.clearError,
              ),
            Expanded(
              child: PaginatedScrollView(
                data: data.data,
                totalCount: data.totalCount,
                onRefresh: notifier.onRefresh,
                onFetch: notifier.onFetch,
                padding: EdgeInsets.fromLTRB(0, 8.0.h, 0, 32.0.h),
                separatorGap: 0,
                itemBuilder: (context, int index) {
                  final details = data.data.elementAt(index);

                  return OwnerTaskDetailsCard(
                    key: ValueKey(details.id),
                    imageUrl: userProfile.photoFileUri,
                    username: userProfile.fullName,
                    title: details.title,
                    content: details.content,
                    createdOn: details.createdOn,
                    fileUris: details.fileUris,
                    status: details.status,
                    offersCount: details.offersCount,
                    onPressed: () => notifier.onPressed(context, details),
                    onThreeDot: () =>
                        notifier.onMoreOption(context, details, true, false),
                    onShare: () =>
                        notifier.onShare(context, details.id, details.title),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
