import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/network_error_widget.dart';
import '../../components/scrollview.dart';
import '../../data/models/feed.dart';
import '../../screens/home_screen/components/loading_shimmer.dart';
// import '../post_order_details/components/scrollable_clipped_text.dart';
import '../experiment/components/scrollable_clipped_text.dart';
import 'components/card.dart';
import 'provider.dart';

class MyPostResponsePage extends ConsumerWidget {
  const MyPostResponsePage({super.key});

  static const routeName = 'my-post-response';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userFeed = ModalRoute.of(context)!.settings.arguments as UserFeed;

    final postAsyncValue = ref.watch(myPostResponsePageProvider(userFeed.id));
    final notifier = ref.read(myPostResponsePageProvider(userFeed.id).notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Response'),
        surfaceTintColor: Colors.transparent,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: postAsyncValue.when(
          loading: () => const CustomerHomeLoadingShimmer(),
          error: (error, stackTrace) {
            return NetworkErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: notifier.onRetry,
            );
          },
          data: (state) {
            return PaginatedScrollView(
              data: state.data,
              totalCount: state.totalCount,
              onFetch: notifier.onFetch,
              onRefresh: notifier.onRefresh,
              padding: EdgeInsets.fromLTRB(6.0.w, 0, 6.0.w, 24.0.h),
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.0.w,
                      vertical: 8.0.h,
                    ),
                    child: ScrollableClippedText(
                      title: userFeed.title,
                      content: userFeed.content,
                      // imageUrl: userFeed.customerPhotoFileUri,
                    ),
                  ),
                ),
              ],
              itemBuilder: (context, int index) {
                final feed = state.data.elementAt(index);

                return MyResponseCard(
                  feed: feed,
                  onPressed: () => notifier.onPressed(context, feed),
                  onThreeDot: () => notifier.onThreeDot(context, feed),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
