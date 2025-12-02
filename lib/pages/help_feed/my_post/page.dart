import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/error_banner.dart';
import '../../../../components/scrollview.dart';
import '../../../../screens/home_screen/customer/components/home_card.dart';
import '../../../../screens/navigation_bar_screen/bottom_nav_visibility_provider.dart';
import '../../../../utils/providers.dart';
import '../../unauthenticated/page.dart';
import '../components/card.dart';
import '../components/empty_feed.dart';
import 'provider.dart';

class MyPostTab extends ConsumerStatefulWidget {
  const MyPostTab({super.key});

  @override
  ConsumerState<MyPostTab> createState() => _MyPostTabState();
}

class _MyPostTabState extends ConsumerState<MyPostTab> {
  final ScrollController _scrollController = ScrollController();
  double _lastScrollOffset = 0.0;
  
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }
  
  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }
  
  void _onScroll() {
    final currentOffset = _scrollController.offset;
    
    // Only update if scroll offset difference is significant (> 5 pixels)
    if ((currentOffset - _lastScrollOffset).abs() > 5) {
      final isScrollingDown = currentOffset > _lastScrollOffset;
      
      if (isScrollingDown && currentOffset > 50) {
        // Hide bottom nav when scrolling down past 50 pixels
        ref.read(bottomNavVisibilityProvider.notifier).state = false;
      } else if (!isScrollingDown || currentOffset <= 50) {
        // Show bottom nav when scrolling up or near top
        ref.read(bottomNavVisibilityProvider.notifier).state = true;
      }
      
      _lastScrollOffset = currentOffset;
    }
  }

  @override
  Widget build(BuildContext context) {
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
        // Show banner with loading indicator instead of full error screen
        return Column(
          children: [
            ErrorBanner(message: getErrorMessage(error)),
            const Expanded(
              child: ServiceLoadingListView(length: 6),
            ),
          ],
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
              ErrorBanner(message: getErrorMessage(notifier.lastError)),
            Expanded(
              child: PaginatedScrollView(
                controller: _scrollController,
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
