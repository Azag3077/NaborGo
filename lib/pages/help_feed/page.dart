import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/text_style_constants.dart';
import 'community/page.dart';
import 'my_post/page.dart';
import 'my_responses/page.dart';

class HelpFeedPage extends ConsumerWidget {
  const HelpFeedPage({super.key});

  static const routeName = 'help-feed';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Help feed'),
          surfaceTintColor: Colors.transparent,
        ),
        body: Column(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.grey.shade200,
                    spreadRadius: 2.32,
                    blurRadius: 3,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  color: Colors.blue.shade50,
                ),
                indicatorPadding:
                    EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.blue,
                unselectedLabelColor: Colors.black54,
                labelStyle:
                    Work4MeTextStyle.body2SemiBold.copyWith(color: Colors.blue),
                unselectedLabelStyle: Work4MeTextStyle.body2SemiBold,
                tabs: <Tab>[
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.group, size: 18),
                          SizedBox(width: 6.w),
                          const Text('Community'),
                        ],
                      ),
                    ),
                  ),
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.edit_note, size: 20),
                          SizedBox(width: 6.w),
                          const Text('My Post'),
                        ],
                      ),
                    ),
                  ),
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.message_outlined, size: 18),
                          SizedBox(width: 6.w),
                          const Text('Response'),
                        ],
                      ),
                    ),
                  ),
                ],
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
      ),
    );
  }
}
