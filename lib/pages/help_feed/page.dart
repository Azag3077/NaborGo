import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color_constants.dart';
import 'provider.dart';
import 'tabs/community/page.dart';
import 'tabs/my_post/page.dart';
import 'tabs/my_responses/page.dart';

class HelpFeedPage extends ConsumerWidget {
  const HelpFeedPage({super.key});

  static const routeName = 'help-feed';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(helpFeedPageProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Help feed'),
          surfaceTintColor: Colors.transparent,
        ),
        body: Column(
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.grey.shade200,
                    spreadRadius: 2.32,
                    blurRadius: 3,
                  ),
                ],
              ),
              child: TabBar(
                dividerHeight: 0,
                unselectedLabelStyle: TextStyle(
                  fontSize: 16.0.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFA5A9B5),
                ),
                indicatorPadding: EdgeInsets.only(bottom: 8.0.h),
                tabs: const <String>[
                  'Community',
                  'My Post',
                  'My Response',
                ].map((text) {
                  return Tab(
                    child: FittedBox(
                      child: Text(text),
                    ),
                  );
                }).toList(),
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: <Widget>[
                  CommunityTab(key: PageStorageKey('CommunityTabPageKey')),
                  MyPostTab(key: PageStorageKey('MyPostTabPageKey')),
                  MyResponseTab(key: PageStorageKey('MyResponseTabPageKey')),
                ],
              ),
            ),
          ],
        ),
        // floatingActionButton: FloatingActionButton(
        //   onPressed: () => notifier.onPostFeed(context),
        //   shape: const CircleBorder(),
        //   heroTag: 'help-feed-page-tag',
        //   backgroundColor: epicBlue,
        //   foregroundColor: Colors.white,
        //   child: const Icon(Icons.add),
        // ),
      ),
    );
  }
}
