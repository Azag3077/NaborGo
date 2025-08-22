import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/models/feed.dart';
import '../../data/network/api_services/feed.dart';
import '../../data/network/constants.dart';
import '../../providers/pagination.dart';
import '../../routers/router.dart';
import '../../screens/navigation_bar_screen/provider.dart';
import '../../utils/snack_bar.dart';
import 'community/provider.dart';
import 'components/bottom_sheet.dart';
import 'my_post/provider.dart';

abstract class FeedBaseNotifier<State> extends PaginatedAsyncNotifier<State> {
  Future<void> onMoreOption(
    BuildContext context,
    dynamic post,
    bool isOwner,
    bool shouldPopPage,
  ) async {
    final action = await showModalBottomSheet<PostAction?>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => PostMoreOptionsBottomSheetContent(isOwner),
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case PostAction.share:
        return onShare(context, post.id, post.title);
      case PostAction.edit:
        return _onEdit(
          context,
          id: post.id,
          title: post.title,
          content: post.content,
          fileUris: post.fileUris,
        );
      case PostAction.delete:
        return _onDelete(context, post.id, shouldPopPage);
      case PostAction.report:
        return _onReport(context, post);
    }
  }

  void onShare(BuildContext context, int postId, String postTitle) async {
    final link = '$naborGoWebUrl/deeplinks/posts/$postId';
    await SharePlus.instance.share(
      ShareParams(
        text: 'Check out this post: $link',
        subject: postTitle,
      ),
    );
  }

  void _onEdit(
    BuildContext context, {
    required int id,
    required String title,
    String? content,
    List<String>? fileUris,
  }) {
    final notifier = ref.read(navigationScreenProvider.notifier);
    notifier.showPostBottomSheet(
      context,
      id: id,
      title: title,
      content: content,
      fileUris: fileUris,
    );
  }

  Future<void> _onDelete(
    BuildContext context,
    int postId,
    bool shouldPopPage,
  ) async {
    final canDelete = await showDialog<bool?>(
      context: context,
      builder: (context) {
        return const ConfirmActionBottomSheetContent(
          title: 'Delete this post?',
          subtitle: 'Are you sure you want to delete this post?',
          icon: ImageAssetNames.trashCan,
          isError: true,
        );
      },
    );

    if (canDelete != true || !context.mounted) return;

    showSpinnerDialog(context);
    final result = await FeedController.deleteFeed(postId);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }
    if (shouldPopPage) pop(context);

    if (ref.exists(myPostTabProvider)) {
      ref.read(myPostTabProvider.notifier).removeSingle(postId);
    }
    if (ref.exists(communityTabProvider)) {
      ref.read(communityTabProvider.notifier).removeSingle(postId);
    }
  }

  Future<void> _onReport(BuildContext context, PostDetails post) async {
    final spamType = await showModalBottomSheet<int?>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const ReportAsSpamBottomSheetContent(),
    );

    if (!context.mounted || spamType is! int || spamType.isNegative) return;

    showSpinnerDialog(context, canPop: true);
    final result = await FeedController.spamFeed(post.id, spamType);

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    onRefresh();
  }
}

final helpFeedPageTabIndexStateProvider = StateProvider<int>((_) => 0);
