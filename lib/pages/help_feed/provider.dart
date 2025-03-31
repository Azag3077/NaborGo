import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/asset_path.dart';
import '../../data/models/post.dart';
import '../../../data/network/api_services/post.dart';
import '../../data/network/api_response.dart';
import '../../screens/navigation_bar_screen/provider.dart';
import '../../utils/paginated_provider.dart';

final helpFeedPageProvider =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<Post>, Null>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedNotifier<Post, Null> {
  @override
  Future<PaginatedResponse<Post>> fetchData({
    required int pageNumber,
    required int pageSize,
  }) async {
    // TODO:: Return this guy when ready for production.
    return await PostsController.getPosts(
      pageSize: pageSize,
      pageNumber: pageNumber,
    );

    const datLen = 63;
    final lstLen = min(pageSize, datLen - (pageNumber * pageSize));

    final data = List.generate(lstLen, (i) {
      return Post(
        id: i,
        title: 'Who has a ladder?',
        content: 'I need it to fix my roof tomorrow.',
        customerName: 'Seth Rollins',
        customerPhotoFileUri: Work4MeAssetsPath.profileImg,
        distanceAwayInMetres: 123,
        fileUri: 'fileUri',
      );
    });

    await Future.delayed(const Duration(seconds: 2));
    return PaginatedResponse<Post>(totalCount: datLen, data: data);
  }

  void onTapChatDetails(BuildContext context, int index) {}

  void onPostFeed() =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(2);
}
