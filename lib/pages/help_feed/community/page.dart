import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/scrollview.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../screens/home_screen/customer/components/home_card.dart';
import '../../../../utils/providers.dart';
import '../../../components/network_error_widget.dart';
import '../components/card.dart';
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
    final userProfile = ref.watch(userProfileProvider);
    final stateAsyncValue = ref.watch(communityTabProvider);
    final notifier = ref.read(communityTabProvider.notifier);

    final isSilentlyReloading = ref.watch(isSilentlyReloadingStateProvider);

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
        return Column(
          children: <Widget>[
            CustomAnimatedSwitcher(
              value: isSilentlyReloading,
              child: LinearProgressIndicator(
                color: epicBlue,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                minHeight: 2.0.h,
              ),
            ),
            if (data.data.isEmpty)
              Center(
                child: Column(
                  spacing: 8.0.h,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Image.asset(ImageAssetNames.emptyFeed),
                    Text(
                      'Your feed is empty',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 17.0.spMin,
                      ),
                    ),
                    Text(
                      'Find people’s post or create your own',
                      style: TextStyle(
                        fontWeight: FontWeight.normal,
                        fontSize: 14.0.spMin,
                      ),
                    ),
                    FilledButton(
                      onPressed: () => notifier.onPostFeed(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: epicBlue,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.symmetric(horizontal: 40.0.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0.r),
                        ),
                      ),
                      child: Row(
                        spacing: 8.0.w,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Image.asset(
                            ImageAssetNames.postEdit,
                            width: 20.0.w,
                          ),
                          const Text('Post on your feed'),
                        ],
                      ),
                    ),
                    100.verticalSpace,
                  ],
                ),
              )
            else
              Expanded(
                child: PaginatedScrollView(
                  controller: widget.scrollController,
                  data: data.data,
                  totalCount: data.totalCount,
                  onRefresh: notifier.onRefresh,
                  onFetch: notifier.onFetch,
                  padding: EdgeInsets.all(6.0.sp),
                  separatorGap: 0,
                  itemBuilder: (context, int index) {
                    final details = data.data.elementAt(index);
                    final isUserFeed = details.userId == userProfile!.id;

                    if (isUserFeed) {
                      return OwnerTaskDetailsCard(
                        username: userProfile.fullName,
                        imageUrl: userProfile.photoFileUri,
                        title: details.title,
                        content: details.content,
                        createdOn: details.createdOn,
                        fileUris: details.fileUris,
                        onPressed: () => notifier.onPressed(context, details),
                        onThreeDot: () =>
                            notifier.onMoreOption(context, details, true),
                        onShare: () => notifier.onShare(
                            context, details.id, details.title),
                      );
                    }

                    return ViewerTaskDetailsCard(
                      taskDetails: details,
                      onPressed: () => notifier.onPressed(context, details),
                      onThreeDot: () =>
                          notifier.onMoreOption(context, details, false),
                      onShare: () =>
                          notifier.onShare(context, details.id, details.title),
                      onOfferHelp: () =>
                          notifier.onOfferHelp(context, details.id),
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
