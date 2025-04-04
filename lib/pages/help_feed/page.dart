import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/error_widget.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../screens/home_screen/customer/components/home_card.dart';
import '../../utils/paginated_provider.dart';
import 'components/list_tile.dart';
import 'provider.dart';

class HelpFeedPage extends ConsumerWidget {
  const HelpFeedPage({super.key});

  static const routeName = 'help-feed';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsyncValue = ref.watch(helpFeedPageProvider(null));
    final notifier = ref.read(helpFeedPageProvider(null).notifier);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Help feed'),
          surfaceTintColor: Colors.transparent,
        ),
        body: Column(
          children: <Widget>[
            const ColoredBox(
              color: Colors.white,
              child: TabBar(
                tabs: <Widget>[
                  Tab(text: 'Community'),
                  Tab(text: 'My Post'),
                  Tab(text: 'My Response'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: <Widget>[
                  stateAsyncValue.when(
                    loading: () => const ServiceLoadingListView(lenght: 6),
                    error: (Object error, StackTrace stackTrace) {
                      return FutureErrorWidget(
                        error: error,
                        stackTrace: stackTrace,
                        actionCallback: () => notifier.onRefresh(true),
                      );
                    },
                    data: (data) {
                      if (data.isEmpty) {
                        return Center(
                          child: Column(
                            spacing: 8.0.h,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Image.asset(ImageAssetNames.emptyFeed),
                              Text(
                                'Your feed is empty',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 17.0.sp,
                                ),
                              ),
                              Text(
                                'Find people’s post or create your own',
                                style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 14.0.sp,
                                ),
                              ),
                              FilledButton(
                                onPressed: () => notifier.onPostFeed(context),
                                style: FilledButton.styleFrom(
                                  backgroundColor: epicBlue,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 40.0.w),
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
                        );
                      }

                      const ptrId = routeName;
                      final isRefreshing = stateAsyncValue.isRefreshing;
                      final isPullToRefresh =
                          ref.watch(didPullToRefreshProvider(ptrId));
                      final showBottomLoadingSpinner =
                          isRefreshing && !isPullToRefresh;

                      return RefreshIndicator(
                        notificationPredicate: notifier.onNotification,
                        onRefresh: () => notifier.onPullToRefresh(ptrId),
                        child: ListView.separated(
                          itemCount:
                              data.length + (showBottomLoadingSpinner ? 1 : 0),
                          padding: EdgeInsets.fromLTRB(
                            16.0.w,
                            16.0.h,
                            16.0.w,
                            48.0.h,
                          ),
                          separatorBuilder: (_, __) => 8.0.verticalSpace,
                          itemBuilder: (BuildContext context, int index) {
                            if (index == data.length &&
                                showBottomLoadingSpinner) {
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

                            final post = data.elementAt(index);

                            return HelpFeedCard(
                              post: post,
                              onPressed: () =>
                                  notifier.onPressed(context, post),
                              onThreeDot: () =>
                                  notifier.onThreeDot(context, post),
                              onShare: () => notifier.onShare(context, post),
                              onOfferHelp: () =>
                                  notifier.onOfferHelp(context, post),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const Center(
                    child: Text('Azag'),
                  ),
                  const Center(
                    child: Text('Azag'),
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => notifier.onPostFeed(context),
          shape: const CircleBorder(),
          heroTag: 'help-feed-page-tag',
          backgroundColor: epicBlue,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
