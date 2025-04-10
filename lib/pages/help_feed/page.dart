import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/color_constants.dart';
import 'provider.dart';
import 'tabs/community/page.dart';
import 'tabs/my_post/page.dart';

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
        body: const Column(
          children: <Widget>[
            ColoredBox(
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
                  CommunityTab(),
                  MyPostTab(),
                  CommunityTab(),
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
