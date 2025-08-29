import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/enums.dart';
import '../../data/models/feed.dart';
import '../../data/models/offer.dart';
import '../../data/network/api_services/feed.dart';
import '../../data/network/constants.dart';
import '../../providers/pagination.dart';
import '../../routers/router.dart';
import '../../screens/navigation_bar_screen/provider.dart';
import '../../utils/snack_bar.dart';
import '../order_details/providers.dart';
import 'community/provider.dart';
import 'components/bottom_sheet.dart';
import 'my_post/provider.dart';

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
          context,
          id: postId!,
          price: offer.price,
          response: offer.response,
        );
      case PostAction.delete:
        return _onDelete(
          context,
          postId ?? details.id,
          isOwner,
          shouldPopPage,
        );
      case PostAction.report:
        return _onReport(context, details);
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

  void _onEditOffer(
    BuildContext context, {
    required int id,
    required num price,
    String? response,
  }) {
    final notifier = ref.read(navigationScreenProvider.notifier);
    notifier.showOfferBottomSheet(
      context,
      id,
      true,
      price: price,
      response: response,
    );
  }

  Future<void> _onDelete(
    BuildContext context,
    int postId,
    bool isOwner,
    bool shouldPopPage,
  ) async {
    final name = isOwner ? 'post' : 'offer';
    final canDelete = await showDialog<bool?>(
      context: context,
      builder: (context) {
        return ConfirmActionBottomSheetContent(
          title: 'Delete this $name?',
          subtitle: 'Are you sure you want to delete this $name?',
          icon: ImageAssetNames.trashCan,
          isError: true,
        );
      },
    );

    if (canDelete != true || !context.mounted) return;

    showSpinnerDialog(context);
    final result = await FeedController.deletePostOrOffer(postId, isOwner);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    if (isOwner) {
      if (shouldPopPage) pop(context);

      if (ref.exists(myPostTabProvider)) {
        ref.read(myPostTabProvider.notifier).removeSingle(postId);
      }
      if (ref.exists(communityTabProvider)) {
        ref.read(communityTabProvider.notifier).removeSingle(postId);
      }
    } else {
      const status = RegularOrderStatus.$Available;
      final notifier = ref.read(communityTabProvider.notifier);
      notifier.updateStatus(postId, status);
      ref.invalidate(postAddressAndFilesFutureProvider(postId));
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
}

final helpFeedPageTabIndexStateProvider = StateProvider<int>((_) => 0);
