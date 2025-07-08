import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/scrollview.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../screens/home_screen/customer/components/home_card.dart';
import '../../../../utils/providers.dart';
import '../../../components/network_error_widget.dart';
import '../../unauthenticated/page.dart';
import 'components/card.dart';
import 'provider.dart';

class MyResponseTab extends ConsumerWidget {
  const MyResponseTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;

    if (userProfile.isGuest) {
      return const UnAuthenticatedPage('see who has responded to your posts');
    }

    final stateAsyncValue = ref.watch(myResponseTabProvider);
    final notifier = ref.read(myResponseTabProvider.notifier);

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
        if (data.data.isEmpty) {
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
          );
        }

        return PaginatedScrollView(
          data: data.data,
          totalCount: data.totalCount,
          onRefresh: notifier.onRefresh,
          onFetch: notifier.onFetch,
          padding: EdgeInsets.all(16.0.sp),
          itemBuilder: (context, int index) {
            final feed = data.data.elementAt(index);

            return UserResponseFeedCard(feed);
          },
        );
      },
    );
  }
}
