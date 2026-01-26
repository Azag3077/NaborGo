import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
// asset icons removed from dialog; no longer need asset_path here
import '../../data/enums.dart';
import '../../data/models/feed.dart';
import '../../data/models/offer.dart';
import '../../data/network/api_services/feed.dart';
import '../../data/network/api_services/user.dart';
import '../../data/network/constants.dart';
import '../../providers/pagination.dart';
import '../../routers/app_routes.dart';
import '../../routers/router.dart';
import '../../screens/blocked_users_provider.dart';
import '../../screens/navigation_bar_screen/provider.dart';
import '../../utils/snack_bar.dart';
import '../order_details/providers.dart';
import 'community/provider.dart';
import 'components/bottom_sheet.dart';
import 'my_post/provider.dart';
import 'my_responses/provider.dart';

abstract class FeedBaseNotifier<State> extends PaginatedAsyncNotifier<State> {
  Future<void> onMoreOption(
    BuildContext context,
    dynamic details,
    bool isOwner,
    bool shouldPopPage, {
    bool showEditOffer = false,
    int? postId,
  }) async {
    final action = await showModalBottomSheet<PostAction?>(
      context: context,
      showDragHandle: true,
      builder: (_) => PostMoreOptionsBottomSheetContent(
        isOwner: isOwner,
        showEditOffer: details is Offer,
      ),
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case PostAction.share:
        return onShare(context, details.id, details.title);
      case PostAction.edit:
        if (isOwner) {
          return _onEditPost(
            context,
            id: details.id,
            title: details.title,
            content: details.content,
            fileUris: details.fileUris,
          );
        }

        final offer = details as Offer;
        return _onEditOffer(
          context: context,
          id: postId!,
          offer: offer,
        );
      case PostAction.delete:
        return _onDelete(
          context,
          isOwner ? (postId ?? details.id) : details.id,
          isOwner,
          shouldPopPage,
          postId: postId,
        );
      case PostAction.report:
        return _onReport(context, details);
      case PostAction.block:
        return _onBlock(context, details);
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

  void _onEditPost(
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

  void _onEditOffer({
    required BuildContext context,
    required int id,
    required Offer offer,
  }) {
    final notifier = ref.read(navigationScreenProvider.notifier);
    notifier.showOfferBottomSheet(context, id, true, offer: offer);
  }

  Future<void> _onDelete(
    BuildContext context,
    int id,
    bool isOwner,
    bool shouldPopPage, {
    int? postId,
  }) async {
    final name = isOwner ? 'post' : 'offer';
    final canDelete = await showDialog<bool?>(
      context: context,
      builder: (context) {
        return ConfirmActionBottomSheetContent(
          title: 'Delete this $name?',
          subtitle: 'Are you sure you want to delete this $name?',
          isError: true,
        );
      },
    );

    if (canDelete != true || !context.mounted) return;

    showSpinnerDialog(context);
    final result = await FeedController.deletePostOrOffer(id, isOwner);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    // Pop the page if needed (for detail pages)
    if (shouldPopPage) {
      pop(context);
      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (isOwner) {
      if (ref.exists(myPostTabProvider)) {
        ref.read(myPostTabProvider.notifier).removeSingle(id);
      }
      if (ref.exists(communityTabProvider)) {
        ref.read(communityTabProvider.notifier).removeSingle(id);
      }
    } else {
      // When deleting an offer, id is the offer ID
      if (ref.exists(myResponseTabProvider)) {
        ref.read(myResponseTabProvider.notifier).removeSingle(id);
      }
      // Update community tab with post ID - set hasSubmittedOffer to false
      if (postId != null && ref.exists(communityTabProvider)) {
        const status = RegularOrderStatus.$Available;
        ref.read(communityTabProvider.notifier).updateStatus(postId, status, hasSubmittedOffer: false);
      }
      if (postId != null) {
        ref.invalidate(postAddressAndFilesFutureProvider(postId));
      }
    }
  }

  Future<void> _onReport(BuildContext context, PostDetails post) async {
    final spamType = await showModalBottomSheet<int?>(
      context: context,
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

  Future<void> _onBlock(BuildContext context, PostDetails post) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Block Neighbor'),
        content: Text(
          'Are you sure you want to block ${post.customerName}? They won\'t be able to see your posts or offer help.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Block'),
          ),
        ],
      ),
    );

    if (!context.mounted || confirm != true) return;

    final response = await UserApiService.blockUser(post.userId);

    if (!context.mounted) return;

    if (response.hasError) {
      showSnackBar(
        response.error?.message ?? 'Failed to block neighbor',
        SnackBarType.error,
      );
    } else {
      // Invalidate blocked users list to refresh
      if (ref.exists(blockedUsersProvider(null))) {
        ref.invalidate(blockedUsersProvider(null));
      }

      // Refresh current feed (avoids self-invalidation issue)
      onRefresh();

      // Navigate back to home/community feed - pop all until we reach navigation screen
      Navigator.of(context).popUntil((route) {
        return route.settings.name == AppRoutes.navigation.routeName || route.isFirst;
      });
    }
  }
}

final helpFeedPageTabIndexStateProvider = StateProvider<int>((_) => 0);
