import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/network_error_widget.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/models/chat_details.dart';
import '../../screens/home_screen/customer/components/home_card.dart';
import '../../utils/paginated_provider.dart';
import 'components/list_tile.dart';
import 'provider.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  static const routeName = 'chat-list';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsyncValue = ref.watch(chatListPageProvider(null));
    final notifier = ref.read(chatListPageProvider(null).notifier);

    final callLog = <CallDetails>[
      CallDetails(
        id: '1',
        imageUrl: Work4MeAssetsPath.profile,
        username: 'Samantha',
        duration: const Duration(seconds: 39),
        datetime: DateTime.now(),
        status: CallStatus.ongoing,
      ),
      CallDetails(
        id: '2',
        imageUrl: Work4MeAssetsPath.profileImg,
        username: r'Abdul Waahid Fawaz',
        duration: Duration.zero,
        datetime: DateTime.now(),
        status: CallStatus.rejected,
      ),
      CallDetails(
        id: '3',
        imageUrl: Work4MeAssetsPath.profileImg,
        username: r'Abdul Waahid Fawaz',
        duration: Duration.zero,
        datetime: DateTime.now(),
        status: CallStatus.missed,
      ),
      CallDetails(
        id: '4',
        imageUrl: Work4MeAssetsPath.profileImg,
        username: r'Abdul Waahid Fawaz',
        duration: Duration.zero,
        datetime: DateTime.now(),
        status: CallStatus.unanswered,
      ),
      CallDetails(
        id: '5',
        imageUrl: Work4MeAssetsPath.profileImg,
        username: r'Abdul Waahid Fawaz',
        duration: Duration.zero,
        datetime: DateTime.now(),
        status: CallStatus.missed,
      ),
    ];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chats'),
          surfaceTintColor: Colors.transparent,
        ),
        body: Column(
          children: <Widget>[
            const ColoredBox(
              color: Colors.white,
              child: TabBar(
                tabs: <Widget>[
                  Tab(text: 'Chats'),
                  Tab(text: 'Calls'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: <Widget>[
                  stateAsyncValue.when(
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
                              children: <Widget>[
                                const SizedBox(height: 64.0),
                                Icon(
                                  Icons.blinds_closed,
                                  color: Colors.grey.shade300,
                                  size: 96.0,
                                ),
                                Text(
                                  'Nothing found',
                                  style: Work4MeTextStyle.subHeadLine,
                                ),
                                const Text(
                                  'We found no near by vendor for this service. '
                                  'Please check back later.',
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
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

                            final details = data.elementAt(index);

                            return ChatListTile(
                              details: details,
                              onTap: () =>
                                  notifier.onTapChatDetails(context, index),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  ListView.builder(
                    itemCount: callLog.length,
                    itemBuilder: (context, int index) {
                      final details = callLog.elementAt(index);

                      return CallListTile(
                        details: details,
                        onTap: () {},
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
