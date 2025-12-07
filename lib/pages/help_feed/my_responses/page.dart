import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/error_banner.dart';
import '../../../../components/scrollview.dart';
import '../../../../constants/color_constants.dart';
import '../../../../screens/home_screen/customer/components/home_card.dart';
import '../../../../screens/navigation_bar_screen/bottom_nav_visibility_provider.dart';
import '../../../../utils/providers.dart';
import '../../unauthenticated/page.dart';
import '../components/empty_feed.dart';
import '../providers.dart';
import 'components/card.dart';
import 'provider.dart';

class MyResponseTab extends ConsumerStatefulWidget {
  const MyResponseTab({super.key});

  @override
  ConsumerState<MyResponseTab> createState() => _MyResponseTabState();
}

class _MyResponseTabState extends ConsumerState<MyResponseTab> {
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
      return const UnAuthenticatedPage('see who has responded to your posts');
    }

    final stateAsyncValue = ref.watch(myResponseTabProvider);
    final notifier = ref.read(myResponseTabProvider.notifier);
    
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
          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(24.r),
                    decoration: BoxDecoration(
                      color: epicBlue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.volunteer_activism_rounded,
                      size: 64.sp,
                      color: epicBlue,
                    ),
                  ),
                  24.verticalSpace,
                  Text(
                    'No Offers Yet',
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  12.verticalSpace,
                  Text(
                    'When you offer to help neighbors with their requests, your offers will appear here',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),
                  32.verticalSpace,
                  FilledButton.icon(
                    onPressed: () {
                      // Switch to Feed tab
                      ref.read(helpFeedPageTabIndexStateProvider.notifier).state = 0;
                    },
                    icon: const Icon(Icons.explore_rounded),
                    label: const Text('Browse Neighbor Requests'),
                    style: FilledButton.styleFrom(
                      backgroundColor: epicBlue,
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
                itemBuilder: (context, int index) {
                  final feed = data.data.elementAt(index);

                  return UserResponseFeedCard(feed);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
