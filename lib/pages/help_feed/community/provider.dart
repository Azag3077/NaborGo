import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import r'package:geolocator/geolocator.dart';

import '../../../../../data/network/api_services/feed.dart';
import '../../../../constants/color_constants.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/documents.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/network/api_response.dart';
import '../../../../data/network/api_services/documents.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/navigation_bar_screen/provider.dart';
import '../../../../utils/providers.dart';
import '../../account/provider.dart';
import '../../customer_identity_verification/page.dart';
import '../../post_and_regular_order_details/page.dart';
import '../providers.dart';

enum FilterKey {
  $Default,
  $Nearest,
  $Newest;

  String get label => name.replaceFirst('\$', '');
}

final filterKeysStateProvider =
    StateProvider<Set<FilterKey>>((_) => {FilterKey.$Default});

final isSilentlyReloadingStateProvider = StateProvider<bool>((_) => false);

final communityTabProvider =
    AsyncNotifierProvider<_AsyncNotifier, PaginatedResponse<PostDetails>>(
        _AsyncNotifier.new);

class _AsyncNotifier extends FeedBaseNotifier<PostDetails> {
  final _pageSize = 20;

  @override
  Future<PaginatedResponse<PostDetails>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    Position? position = await Geolocator.getLastKnownPosition();

    position ??= await Geolocator.getCurrentPosition();

    final filterKeys = ref.read(filterKeysStateProvider);
    final userId = ref.read(userProfileProvider)?.id;
    return await FeedController.getAllFeeds(
      pageSize: _pageSize,
      pageNumber: page,
      filterKeys: filterKeys.contains(FilterKey.$Default)
          ? []
          : filterKeys.map((e) => e.label).toList(),
      longitude: position.longitude,
      latitude: position.latitude,
      userId: userId,
    );
  }

  Future<void> onFilterTabSwitch(
    FilterKey filterKey,
    ScrollController controller,
  ) async {
    final filterKeys = ref.read(filterKeysStateProvider);

    if (filterKey == FilterKey.$Default) {
      ref.read(filterKeysStateProvider.notifier).state = {filterKey};

      if (filterKeys.contains(filterKey)) return;
    } else {
      filterKeys.remove(FilterKey.$Default);
      if (filterKeys.contains(filterKey)) {
        filterKeys.remove(filterKey);

        if (filterKeys.isEmpty) {
          filterKeys.add(FilterKey.$Default);
        }
      } else {
        filterKeys.add(filterKey);
      }
      ref.read(filterKeysStateProvider.notifier).state = filterKeys;
    }

    ref.read(isSilentlyReloadingStateProvider.notifier).state = true;
    final wasSuccessful = await onRefresh();
    ref.read(isSilentlyReloadingStateProvider.notifier).state = false;

    if (wasSuccessful != true || !controller.hasClients) return;
    controller.animateTo(0, duration: Durations.long2, curve: Curves.linear);
  }

  void updateStatus(int postId, RegularOrderStatus status, {bool? hasSubmittedOffer}) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.id == postId).firstOrNull;

    if (item == null) return;

    data[data.indexOf(item)] =
        item.copyWith(status: status, hasSubmittedOffer: hasSubmittedOffer ?? true);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void removeSingle(int postId) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    data.removeWhere((e) => e.id == postId);
    final value = state.value!.copyWith(data: [...data]);
    state = AsyncData(value);
  }

  void updateEditedValue({
    required int postId,
    String? title,
    String? description,
    List<String>? fileUris,
  }) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.id == postId).firstOrNull;

    if (item == null) return;

    data[data.indexOf(item)] = item.copyWith(
      title: title,
      content: description,
      fileUris: fileUris,
    );

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void onPressed(BuildContext context, PostDetails details) {
    final userProfile = ref.read(userProfileProvider);

    pushNamed(
      context,
      OrderDetailsPageBuilder.routeName,
      arguments: OrderDetailsPageBuilderArgs(
        postId: details.id,
        isRegularOrder: false,
        isOwnedByCurrentUser: details.userId == userProfile!.id,
        routedFrom: PostOrderDetailsRoutedFrom.community,
      ),
    );
  }

  Future<void> onOfferHelp(BuildContext context, int postId) async {
    final notifier = ref.read(profileNotifierProvider.notifier);
    if (notifier.isGuestUser(context, 'offer help')) return;

    // Check if user needs to verify identity
    final needsVerification = await _checkIfVerificationNeeded(context);
    if (needsVerification) {
      _showVerificationDialog(context);
      return;
    }

    ref
        .read(navigationScreenProvider.notifier)
        .showOfferBottomSheet(context, postId, false);
  }

  Future<bool> _checkIfVerificationNeeded(BuildContext context) async {
    final userProfile = ref.read(userProfileProvider);

    // First check the cached value from login
    if (userProfile?.isDocumentVerified == true) {
      return false;
    }

    // Then check the API to get the latest status
    try {
      final document = await DocumentsService.getDocuments();

      // Check if document exists and is approved
      if (document != null && document.status.isApproved) {
        return false;
      }
    } catch (e) {
      // If there's an error, require verification
      debugPrint('Error checking document verification: $e');
    }

    return true;
  }

  void _showVerificationDialog(BuildContext context) async {
    // Fetch document status to pass to verification page
    Document? document;
    try {
      document = await DocumentsService.getDocuments();
    } catch (e) {
      debugPrint('Error fetching document: $e');
    }

    if (!context.mounted) return;

    // Check if all documents are uploaded but status is not approved
    final allDocsUploaded = document != null &&
        document.isIdDocUploaded &&
        document.isPhotoFileUploaded &&
        document.isBvnUploaded &&
        document.isBankUpdated;

    String title;
    String content;
    String primaryButtonText;
    IconData icon;
    bool showVerifyButton;

    if (allDocsUploaded && document!.status.isRejected) {
      // Documents rejected - allow retry
      title = 'Verification Rejected';
      content = 'Your identity verification was rejected. Please review your documents and try again with accurate information.';
      primaryButtonText = 'Start Again';
      icon = Icons.error_outline;
      showVerifyButton = true;
    } else if (allDocsUploaded && !document!.status.isApproved) {
      // Documents submitted, pending review
      title = 'Under Review';
      content = 'Your identity verification documents are currently being reviewed. This usually takes 30 minutes or less.\n\nYou\'ll receive a notification once your documents are approved.';
      primaryButtonText = 'OK';
      icon = Icons.schedule;
      showVerifyButton = false;
    } else {
      // No documents or incomplete - start verification
      title = 'Verify Your Identity';
      content = 'To help neighbors and receive payments, we need to confirm your identity.\n\n'
          'This keeps the community safe and ensures your earnings go directly to you.\n\n'
          'Takes less than 2 minutes.';
      primaryButtonText = 'Verify Now';
      icon = Icons.verified_user;
      showVerifyButton = true;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Row(
          children: [
            Icon(icon, color: epicBlue, size: 28.sp),
            12.0.horizontalSpace,
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 18.spMin),
              ),
            ),
          ],
        ),
        content: Text(
          content,
          style: TextStyle(fontSize: 14.spMin, height: 1.5),
        ),
        actions: [
          if (showVerifyButton)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Not Now'),
            ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              if (showVerifyButton) {
                pushNamed(
                  context,
                  CustomerIdentityVerificationPage.routeName,
                  arguments: document,
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: epicBlue,
            ),
            child: Text(primaryButtonText),
          ),
        ],
      ),
    );
  }

  void onPostFeed(BuildContext context) {
    final notifier = ref.read(profileNotifierProvider.notifier);
    if (notifier.isGuestUser(context, 'post your request')) return;

    ref.read(navigationScreenProvider.notifier).showPostBottomSheet(context);
  }
}
