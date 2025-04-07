import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../data/network/api_services/post.dart';
import '../../data/models/post.dart';
import '../../data/network/api_response.dart';
import '../../pages/offer_help/page.dart';
import '../../providers/pagination.dart';
import '../../routers/app_routes.dart';
import '../../screens/navigation_bar_screen/provider.dart';
import '../post_order_details/page.dart';

final helpFeedPageProvider =
    AsyncNotifierProvider<_AsyncNotifier, PaginatedResponse<Post>>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedAsyncNotifier<Post> {
  final _pageSize = 20;

  @override
  Future<PaginatedResponse<Post>> fetchData(int page) async {
    return await PostsController.getPosts(
      pageSize: _pageSize,
      pageNumber: page,
    );
  }

  @override
  void onResume() {
    // TODO: implement onResume
    print([121212132, state.valueOrNull?.data.length]);
    super.onResume();
  }

  void onPressed(BuildContext context, Post post) =>
      pushNamed(context, PostOrderDetailPage.routeName, arguments: post);

  void onThreeDot(BuildContext context, Post post) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Azag(
          onEdit: () => _onEdit(context, post),
          onHide: () => _onHide(context, post),
          onDelete: () => _onDelete(context, post),
        );
      },
    );
  }

  void _onEdit(BuildContext context, Post post) {}

  void _onHide(BuildContext context, Post post) {}

  void _onDelete(BuildContext context, Post post) {}

  void onShare(BuildContext context, Post post) {}

  void onOfferHelp(BuildContext context, Post post) =>
      pushNamed(context, OfferHelpPage.routeName, arguments: post);

  void onPostFeed(BuildContext context) {
    pop(context);
    ref.read(navigationScreenProvider.notifier).updatePageIndex(2);
  }
}

class Azag extends StatelessWidget {
  const Azag({
    super.key,
    required this.onEdit,
    required this.onHide,
    required this.onDelete,
  });

  final VoidCallback onEdit;
  final VoidCallback onHide;
  final VoidCallback onDelete;

  Widget _buildListTile({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon),
      title: Text(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16.0.w,
        vertical: 24.0.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _buildListTile(
            icon: Icons.edit,
            text: 'Edit post',
            onTap: onEdit,
          ),
          _buildListTile(
            icon: CupertinoIcons.eye_slash,
            text: 'Hide this post',
            onTap: onHide,
          ),
          _buildListTile(
            icon: CupertinoIcons.trash,
            text: 'Delete post',
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}
