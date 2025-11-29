import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/error_banner.dart';
import '../../../../components/scrollview.dart';
import '../../../../constants/color_constants.dart';
import '../../../../screens/home_screen/customer/components/home_card.dart';
import '../../../../utils/providers.dart';
import '../../../components/network_error_widget.dart';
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
          return NetworkErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: notifier.onRetry,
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
                ErrorBanner(
                  message: 'Showing cached data. Please check your connection.',
                  onRetry: notifier.onRetry,
                  onDismiss: notifier.clearError,
                ),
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
