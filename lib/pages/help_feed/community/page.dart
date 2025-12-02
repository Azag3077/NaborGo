import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/error_banner.dart';
import '../../../../components/scrollview.dart';
import '../../../../constants/color_constants.dart';
import '../../../../screens/home_screen/customer/components/home_card.dart';
import '../../../../screens/navigation_bar_screen/bottom_nav_visibility_provider.dart';
import '../../../../utils/providers.dart';
import '../components/card.dart';
import '../components/empty_feed.dart';
import 'provider.dart';

class CommunityTab extends ConsumerStatefulWidget {
  final ScrollController scrollController;

  const CommunityTab({
    super.key,
    required this.scrollController,
  });

  @override
  ConsumerState<CommunityTab> createState() => _CommunityTabState();
}

class _CommunityTabState extends ConsumerState<CommunityTab> {
  double _lastScrollOffset = 0.0;
  
  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }
  
  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }
  
  void _onScroll() {
    final currentOffset = widget.scrollController.offset;
    final isScrollingDown = currentOffset > _lastScrollOffset;
    final isScrollingUp = currentOffset < _lastScrollOffset;
    
    // Only update if scroll offset difference is significant (> 5 pixels)
    if ((currentOffset - _lastScrollOffset).abs() > 5) {
      if (isScrollingDown && currentOffset > 50) {
        // Hide bottom nav when scrolling down past 50 pixels
        ref.read(bottomNavVisibilityProvider.notifier).state = false;
      } else if (isScrollingUp || currentOffset <= 50) {
        // Show bottom nav when scrolling up or near top
        ref.read(bottomNavVisibilityProvider.notifier).state = true;
      }
      
      _lastScrollOffset = currentOffset;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider)!;
    final stateAsyncValue = ref.watch(communityTabProvider);
    final notifier = ref.read(communityTabProvider.notifier);

    final isSilentlyReloading = ref.watch(isSilentlyReloadingStateProvider);
    
    // Check if there's an error but we have cached data
    final hasErrorWithData = stateAsyncValue.hasValue && notifier.lastError != null;

    return Container(
      color: const Color(0xFFF6F7FA),
      child: stateAsyncValue.when(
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
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              CustomAnimatedSwitcher(
                value: isSilentlyReloading,
                child: LinearProgressIndicator(
                  color: epicBlue,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  minHeight: 2.0.h,
                ),
              ),
              // Show error banner if there's an error but we have cached data
              if (hasErrorWithData)
                ErrorBanner(message: getErrorMessage(notifier.lastError)),
              if (data.data.isEmpty && !hasErrorWithData)
                EmptyFeedPage(
                  onPostFeed: () => notifier.onPostFeed(context),
                  isCustomer: userProfile.roleNames.first.isCurrentUserCustomer,
                )
              else
                Expanded(
                  child: PaginatedScrollView(
                    controller: widget.scrollController,
                    data: data.data,
                    totalCount: data.totalCount,
                    onRefresh: notifier.onRefresh,
                    onFetch: notifier.onFetch,
                    padding: EdgeInsets.fromLTRB(0, 8.0.h, 0, 32.0.h),
                    separatorGap: 0,
                    itemBuilder: (context, int index) {
                      final details = data.data.elementAt(index);
                      final isUserFeed = details.userId == userProfile.id;

                      if (isUserFeed) {
                        return OwnerTaskDetailsCard(
                          username: userProfile.fullName,
                          imageUrl: userProfile.photoFileUri,
                          title: details.title,
                          content: details.content,
                          createdOn: details.createdOn,
                          fileUris: details.fileUris,
                          onPressed: () => notifier.onPressed(context, details),
                          onThreeDot: () => notifier.onMoreOption(
                              context, details, true, false),
                          onShare: () => notifier.onShare(
                              context, details.id, details.title),
                        );
                      }

                      return ViewerTaskDetailsCard(
                        taskDetails: details,
                        onPressed: () => notifier.onPressed(context, details),
                        onThreeDot: () => notifier.onMoreOption(
                            context, details, false, false),
                        onShare: () => notifier.onShare(
                            context, details.id, details.title),
                        onOfferHelp: () =>
                            notifier.onOfferHelp(context, details.id),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
